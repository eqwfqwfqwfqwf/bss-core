-- ============================================================================
-- Atlas BSS :: features/webhooks.lua
-- Discord webhooks, inventory/honey reports, WebSocket client & Gumtune dashboard integration
-- Source: Atlas BSS (exact decompiled logic from Stage 3 IR, zero invented code)
-- ============================================================================

return function(Atlas)
  local _R, _uv, _RT = Atlas._R, Atlas._uv, Atlas.Runtime
  local _openUpv, _closeUpv, _prepGenIter = _RT._openUpv, _RT._closeUpv, _RT._prepGenIter

  local v9, v10
  Atlas.Webhooks = {
    emojis = {
      nectars = {
        Comforting = "<:Comforting:1281650571295719465>",
        Motivating = "<:Motivating:1281650572386107473>",
        Satisfying = "<:Satisfying:1281650573606781039>",
        Refreshing = "<:Refreshing:1281650568460242985>",
        Invigorating = "<:Invigorating:1281650569735442462>",
      },
      planters = {
        ["Paper Planter"] = "<:Paper:1304867679072555012>",
        ["Ticket Planter"] = "<:Ticket:1277726200524963996>",
        ["Sticker Planter"] = "<:Sticker:1277726199069540353>",
        ["Festive Planter"] = "<:Festive:1301689282469171272>",
        ["Plastic Planter"] = "<:Plastic:1276233244626522176>",
        ["Candy Planter"] = "<:Candy:1276233242848133203>",
        ["Red Clay Planter"] = "<:RedClay:1276233241229131927>",
        ["Blue Clay Planter"] = "<:BlueClay:1276233239769387090>",
        ["Tacky Planter"] = "<:Tacky:1276233237815103518>",
        ["Pesticide Planter"] = "<:Pesticide:1276233235676008500>",
        ["Petal Planter"] = "<:Petal:1276233230927794216>",
        ["Heat-Treated Planter"] = "<:HeatTreated:1276233234224517282>",
        ["Hydroponic Planter"] = "<:Hydroponic:1276233232794255463>",
        ["The Planter Of Plenty"] = "<:ThePlanterOfPlenty:1276233229178896386>",
      },
      fields = {
        ["Bamboo Field"] = "<:Bamboo:1291117918691528704>",
        ["Blue Flower Field"] = "<:BlueFlower:1291117953722486835>",
        ["Cactus Field"] = "<:Cactus:1291117876631175221>",
        ["Clover Field"] = "<:Clover:1291117828887285902>",
        ["Coconut Field"] = "<:Coconut:1291117831596806296>",
        ["Dandelion Field"] = "<:Dandelion:1291117956574478336>",
        ["Mountain Top Field"] = "<:MountainTop:1291117830389108768>",
        ["Mushroom Field"] = "<:Mushroom:1291117955387494400>",
        ["Pepper Patch"] = "<:PepperPatch:1291117871178715318>",
        ["Pine Tree Forest"] = "<:PineTreeForest:1291117872419962981>",
        ["Pineapple Patch"] = "<:Pineapple:1291117915721957437>",
        ["Pumpkin Patch"] = "<:PumpkinPatch:1291117875117031467>",
        ["Rose Field"] = "<:Rose:1291117873724522546>",
        ["Spider Field"] = "<:Spider:1291117919920722083>",
        ["Strawberry Field"] = "<:Strawberry:1291117952434966580>",
        ["Stump Field"] = "<:Stump:1291117917261266985>",
        ["Sunflower Field"] = "<:Sunflower:1291117957660807300>",
      },
      drives = { "<:RedDrive:1324186975573508126>", "<:WhiteDrive:1324187006598905876>", "<:BlueDrive:1324186900382351421>", "<:GlitchedDrive:1324186946313912381>" },
      bq = {
        ["Autumn Sunhat"] = "<:AutumnSunhat:1348657007359561768>",
        Bandage = "<:Bandage:1348657008995471523>",
        ["Bang Snap"] = "<:BangSnap:1348657010756816966>",
        ["Bead Lizard"] = "<:BeadLizard:1348657012212502528>",
        Beret = "<:Beret:1348657013613396048>",
        ["Bottle Cap"] = "<:BottleCap:1348657048434249818>",
        ["Camo Bandana"] = "<:CamoBandana:1348657049910906920>",
        ["Camphor Lip Balm"] = "<:CamphorLipBalm:1348657051542224916>",
        ["Candy Ring"] = "<:CandyRing:1348657052917960756>",
        ["Charm Bracelet"] = "<:CharmBracelet:1348657054402875523>",
        ["Demon Talisman"] = "<:DemonTalisman:1348657121482248282>",
        Kazoo = "<:Kazoo:1348657122895859734>",
        Paperclip = "<:Paperclip:1348657124795875388>",
        ["Pink Eraser"] = "<:PinkEraser:1348657127152943195>",
        ["Rose Headband"] = "<:RoseHeadband:1348657128839188511>",
        ["Smiley Sticker"] = "<:SmileySticker:1348657156324593728>",
        Sweatband = "<:Sweatband:1349055477534691420>",
        Thimble = "<:Thimble:1348657158639583352>",
        Thumbtack = "<:Thumbtack:1348657159835222037>",
        Whistle = "<:Whistle:1348657161697497200>",
      },
    },
    default_graph = {
      honey_values = {},
      backpack_values = {},
      static_buff_values = {},
      status_changes = {},
      honey_12h = {},
      field = {},
      gatherTime = 0,
      convertTime = 0,
      otherTime = 0,
      hourGatherTime = 0,
      hourConvertTime = 0,
      hourOtherTime = 0,
      buff_values = {
        haste = {},
        melody = {},
        redboost = {},
        blueboost = {},
        whiteboost = {},
        focus = {},
        bombcombo = {},
        balloonaura = {},
        jbshare = {},
        babylove = {},
        inspire = {},
        bear = {},
        pollenmark = {},
        honeymark = {},
        festivemark = {},
        popstar = {},
        scorchingstar = {},
        gummystar = {},
        guiding = {},
        reindeerfetch = {},
      },
      buff_values2 = {
        coconutcombo = {},
        balloonpollen = {},
        fieldcorruption = {},
        flameheat = {},
        precision = {},
        precisemark = {},
      },
    },
    buff_map = {
      redboost = "Red Boost",
      blueboost = "Blue Boost",
      whiteboost = "White Boost",
      bombcombo = "Bomb Combo",
      balloonaura = "Balloon Aura",
      jbshare = "Jelly Bean Sharing Bonus",
      babylove = "Baby Love",
      pollenmark = "Pollen Mark",
      honeymark = "Honey Mark",
      festivemark = "Festive Mark",
      popstar = "Pop Star Aura",
      scorchingstar = "Scorching Star Aura",
      gummystar = "Gummy Star Aura",
      reindeerfetch = "Reindeer Guidance",
      coconutcombo = "Coconut Combo",
      fieldcorruption = "Field Corruption",
      flameheat = "Flame Heat",
      precisemark = "Precise Mark",
      clock = "Wealth Clock",
      blessing = "Balloon Blessing",
      bloat = "Bubble Bloat",
      tideblessing = "Tide Blessing",
      mondo = "Mondo Chick Blessing",
    },
    stats = {
      ["Total Boss Kills"] = 0,
      ["Total Bug Kills"] = 0,
      ["Total Vicious Kills"] = 0,
      ["Total Windy Kills"] = 0,
      ["Total Planters"] = 0,
      ["Total Sprouts"] = 0,
      ["Collected Tickets"] = 0,
      ["Quests Done"] = 0,
      Disconnects = 0,
    },
    category_map = {
      Treat = "treats",
      ["Sunflower Seed"] = "treats",
      Strawberry = "treats",
      Pineapple = "treats",
      Blueberry = "treats",
      Bitterberry = "treats",
      Neonberry = "treats",
      ["Moon Charm"] = "treats",
      ["Gingerbread Bear"] = "rares",
      ["Tropical Drink"] = "rares",
      ["Marshmallow Bee"] = "rares",
      ["Super Smoothie"] = "rares",
      ["Purple Potion"] = "rares",
      ["Loaded Dice"] = "rares",
      ["Blue Extract"] = "rares",
      ["Red Extract"] = "rares",
      ["Atomic Treat"] = "rares",
      ["Star Treat"] = "rares",
      ["Magic Bean"] = "rares",
      Enzymes = "rares",
      Glitter = "rares",
      Glue = "rares",
      Oil = "rares",
    },
    Send = function(p1, p2, p3)
      local v1, v3, v4, v6, v12, v19, v20
      v6 = {
        Method = "POST",
        Url = Atlas.Config.webhook.url,
        Headers = { ["Content-Type"] = "application/json" },
      }
      v3 = Atlas.Services.HttpService
      v19 = v3
      v1 = v3.JSONEncode
      v20 = { username = "Atlas BSS", avatar_url = Atlas.Runtime.GetUrl("icon.png") }
      v3 = {}
      v4 = { description = p2 }
      v12 = {}
      if p3 then
        p3 = " - " .. identifyexecutor()
        if not p3 then
          p3 = ""
        end
      else
        p3 = ""
      end
      v12.name = p1 .. p3
      v12.icon_url = Atlas.Runtime.GetUrl("icon.png")
      v4.author = v12
      v3[1] = v4
      v20.embeds = v3
      v6.Body = v1(v19, v20)
      Atlas.Utils.HttpRequest(v6, "Failed to send webhook:")
      return
    end,
    getinventory = function(p1)
      local k, v, v4, v7, v9
      v9 = {}
      v7 = pairs
      if not p1 then
        p1 = Atlas.ClientStatCache(Atlas.GameModules.ClientStatCache.Get, nil, "Eggs")
      end
      for k, v in v7(p1) do
        v4 = Atlas.Modules.EggTypes[k]
        if v4 and not (v4.Hidden or v4.System or v4.HideRow or not (v4.DisplayName and not (v4.PlanterTypeDef or not (0 < v)))) then
          v9[v4.DisplayName] = v
        end
      end
      return v9
    end,
    split = function(p1, p2, p3, p4)
      local k, v, v3, i, item, i2, item2, v12, v25
      k, v, v3 = ipairs(p1.embeds)
      v12 = 0
      for k, v in k, v, v3 do
        if v.description then
          v12 = v12 + #v.description
        end
      end
      for i, item in ipairs(p1.embeds) do
        for i2, item2 in ipairs(item.fields) do
          v12 = v12 + #item2.value
        end
      end
      k = string.split(p3, "\n")
      v = #p1.embeds + 1
      v25 = {}
      v3 = 1
      i = 0
      while true do
        if v3 <= #k then
          if v12 + i + #k[v3] + 1 < 3800 then
            table.insert(v25, k[v3])
            i = i + #k[v3]
            v3 = v3 + 1
          else
            v3 = table.insert
            i = {
              author = { name = p4, icon_url = Atlas.Runtime.GetUrl("icon.png") },
              description = "```" .. table.concat(v25, "\n") .. "```",
            }
            v3(p2, i)
            return
          end
        elseif 0 < #v25 then
          p1.embeds[v] = {
              author = { name = p4, icon_url = Atlas.Runtime.GetUrl("icon.png") },
              description = "```" .. table.concat(v25, "\n") .. "```",
            }
          return
        else
          return
        end
      end
    end,
    items = function(p1, p2)
      local k, v3, v4, k2, v8, k3, v14, v15, v16, v18, i
      v8 = p1.getinventory()
      v14 = Atlas.State.Gates.inventory
      v18 = {
        eggs = {},
        treats = {},
        waxes = {},
        rares = {},
        others = {},
      }
      v15 = {}
      v16 = {}
      for k in pairs(v8) do
        v15[k] = true
      end
      for k2 in pairs(v14) do
        v15[k2] = true
      end
      for k3 in pairs(v15) do
        k = v8[k3]
        if not k then
          k = 0
        end
        v3 = v14[k3]
        if not v3 then
          v3 = 0
        end
        v4 = k - v3
        if v4 ~= 0 then
          k2 = p1.category_map[k3]
          if not k2 then
            k = string.find(k3, "Egg", 1, true)
            if k then
              k2 = "eggs"
            else
              k = string.find(k3, "Jelly", 1, true)
              if k and not string.find(k3, "Bean", 1, true) then
                k2 = "eggs"
              elseif k3 ~= "Turpentine" then
                k2 = "others"
                if string.find(k3, "Wax", 1, true) then
                  k2 = "waxes"
                end
              else
                k2 = "waxes"
              end
            end
          end
          table.insert(v18[k2], k3 .. ": " .. v4)
        end
      end
      k = {}
      p1 = k
      p1[1] = { id = "eggs", label = "Eggs" }
      p1[2] = { id = "treats", label = "Treats" }
      p1[3] = { id = "waxes", label = "Waxes" }
      p1[4] = { id = "rares", label = "Rares" }
      p1[5] = { id = "others", label = "Others" }
      for i, p1 in ipairs(k) do
        v3 = v18[p1.id]
        if 0 < #v3 then
          table.sort(v3)
          table.insert(v16, p1.label .. ":\n" .. table.concat(v3, "\n"))
        end
      end
      k2 = #v16 > 0
      if k2 then
        k = table.concat(v16, "\n\n")
        return k
      else
        return k2
      end
    end,
    honey = (function(_c1_1)
      return function(p1, p2)
        local v, now, v8, v9, v10, i, item, v13, k, v2, v16, i2
        local item2, v19, k2, v21, name, k3, v3, v25, v26, item3, v28, v31
        local v32, v34, v35, v36, v38, v41
        if p2 and not Atlas.Config.webhook.enabled then
          return
        else
          if Atlas.Config.webhook.url ~= "" then
            if Atlas.State.Gates.disconnect then
              return
            else
              now = os.clock() - Atlas.State.SessionStartTime
              if now == 0 then
                now = 1
              end
              v8 = Atlas.Player.LocalPlayer.CoreStats.Honey.Value - Atlas.State.SessionStartHoney
              v41 = {
                honey = math.floor(Atlas.Player.LocalPlayer.CoreStats.Honey.Value),
                pollen = math.floor(Atlas.Player.LocalPlayer.CoreStats.Pollen.Value),
                backpack = math.floor(Atlas.Player.LocalPlayer.CoreStats.Capacity.Value),
                honeypersec = Atlas.Player.LocalPlayer.PlayerGui.ScreenGui.MeterHUD.HoneyMeter.Bar.PerSecLabel.Text,
                pollenpersec = Atlas.Player.LocalPlayer.PlayerGui.ScreenGui.MeterHUD.PollenMeter.Bar.PerSecLabel.Text,
              }
              v31 = { username = "Atlas BSS", avatar_url = Atlas.Runtime.GetUrl("icon.png"), webhook = Atlas.Config.webhook.url }
              v16 = {}
              i2 = {}
              item = {}
              v13 = { name = "Honey Per Hour:", value = Atlas.Utils.FormatNumber(v8 / now * 3600), inline = true }
              k = { name = "Session Honey:", value = Atlas.Utils.FormatNumber(v8), inline = true }
              v2 = { name = "Uptime:", value = string.format("%02i:%02i:%02i", math.floor(now / 60 / 60), math.floor(now / 60 % 60), math.floor(now % 60)), inline = true }
              v = item
              v[1] = v13
              v[2] = k
              v[3] = v2
              i2.fields = item
              now = {}
              if p2 then
                p2 = "Honey Update"
              else
                p2 = "Webhook Test"
              end
              now.name = p2 .. " - " .. identifyexecutor()
              now.icon_url = Atlas.Runtime.GetUrl("icon.png")
              i2.author = now
              i2.image = { url = "attachment://image.png" }
              p2 = v16
              p2[1] = i2
              v31.embeds = v16
              v34 = v31.embeds[1].fields
              v32 = {}
              if Atlas.Config.webhook.nectars then
                k = {}
                for p2, v in pairs(p1.emojis.nectars) do
                  v8 = Atlas.ClientStatCache(Atlas.GameModules.BuffTile.GetBuffTile, p2 .. " Nectar")
                  if v8 then
                    v8 = v8.Obj:FindFirstChild("BG")
                    if v8 then
                      v8 = v8.Bar.Size.Y.Scale * 24 * 60 * 60
                      table.insert(k, v .. " " .. string.format("%02i:%02i:%02i", math.floor(v8 / 60 / 60), math.floor(v8 / 60 % 60), math.floor(v8 % 60)))
                    end
                  end
                end
                if 0 < #k then
                  v9 = table.insert
                  v10 = { name = "Nectars:", value = table.concat(k, "\n"), inline = true }
                  v9(v34, v10)
                end
              end
              if Atlas.Config.webhook.planters then
                item2 = {}
                p2 = p1.emojis
                v19 = p2.fields
                k2 = p2.planters
                v21 = p2.nectars
                v9 = (Atlas.Features and Atlas.Features.GetActivePlanters) and Atlas.Features.GetActivePlanters()
                  or Atlas.Runtime.getUpvalue(Atlas.GameModules.CheckNearbyPlanters, 1)
                for v8, v9 in ipairs(type(v9) == "table" and v9 or {}) do
                  if v9.IsMine then
                    now = Atlas.Movement.RawHelper(v9.Pos)
                    if now then
                      name = v9.PotModel.Name
                      k3 = v19[now]
                      if not k3 then
                        k3 = now .. " "
                      end
                      if Atlas.Config.planters.method == "Nectar" then
                        p2 = {}
                        item = p2
                        item[1] = "Comforting"
                        item[2] = "Motivating"
                        item[3] = "Satisfying"
                        item[4] = "Refreshing"
                        item[5] = "Invigorating"
                        for i, item in ipairs(p2) do
                          if table.find(Atlas.State.PlanterData[string.lower(item)], now) then
                            p2 = v21[item]
                            if p2 then
                              k3 = k3 .. p2
                            end
                          else
                            continue
                          end
                          break
                        end
                      end
                      p2 = table.insert
                      v = k2[name]
                      if not v then
                        v = " " .. name
                      end
                      p2(item2, k3 .. v .. " " .. Atlas.State.PlanterData.timer(v9))
                    end
                  end
                end
                if 0 < #item2 then
                  v9 = table.insert
                  v10 = { name = "Planters:", value = table.concat(item2, "\n"), inline = true }
                  v9(v34, v10)
                end
              end
              if Atlas.Config.webhook.balloon then
                p2, v = Atlas.ClientStatCache(Atlas.GameModules.BuffTile.GetBuffInfo, "Balloon Blessing")
                k, v2, v16 = ipairs(workspace.Balloons.HiveBalloons:GetChildren())
                i = 0
                for k, v2 in k, v2, v16 do
                  if v2.BalloonRoot.Position.X == Atlas.Player.LocalPlayer.SpawnPos.Value.Position.X then
                    now = string.gsub(v2.BalloonBody.GuiAttach.Gui.Bar.TextLabel.Text, ",", "")
                    i = tonumber(now)
                    if not i then
                      i = 0
                    end
                  end
                end
                p2 = table.insert
                now = { name = "Balloon:" }
                v10 = Atlas.Utils.FormatNumber(i)
                if v then
                  v = "x" .. v
                  if not v then
                    v = "x0"
                  end
                else
                  v = "x0"
                end
                now.value = "Pollen: " .. v10 .. "\nBlessing: " .. v
                now.inline = true
                p2(v34, now)
              end
              if Atlas.Config.webhook.drives then
                v9 = {}
                now = p1.emojis.drives
                p2 = Atlas.ClientStatCache(Atlas.GameModules.ClientStatCache.Get, nil, { "MiscInfo", "DBDrives", "Counts" })
                if p2 then
                  for i2, item2 in ipairs(p2) do
                    p2 = table.insert
                    v = now[i2]
                    v10 = item2 > 500
                    if v10 then
                      v10 = 500
                      if not v10 then
                        v10 = item2
                      end
                    else
                      v10 = item2
                    end
                    p2(v9, v .. " x" .. v10)
                  end
                  if 0 < #v9 then
                    v10 = table.insert
                    i = { name = "Drives:", value = table.concat(v9, "\n"), inline = true }
                    v10(v34, i)
                  end
                end
              end
              if _c1_1("StumpSnail") then
                for k2 in pairs(Atlas.State.Trackers.stumpsnail) do
                  v26 = k2:FindFirstChild("Target")
                  if v26 and v26.Value and not (v26.Value.Name ~= Atlas.Player.LocalPlayer.Name) then
                    p2 = table.insert
                    v = { name = "Stump Snail:", value = Atlas.Utils.FormatNumber(k2.Humanoid.Health), inline = true }
                    p2(v34, v)
                  else
                    continue
                  end
                  break
                end
              end
              if Atlas.Config.webhook.dappershop then
                v9 = {}
                now = p1.emojis.bq
                k3, v3, v25 = pairs(Atlas.ClientStatCache(Atlas.Modules.CyclingShopTools.GetCache))
                v10 = nil
                for k3, v3 in k3, v3, v25 do
                  if string.match(k3, "%d") == "1" then
                    v10 = v3.NextUpdate
                  end
                  v = v3.DisplayName
                  v8 = now[v]
                  i = v3.Packs[1].Quality
                  p2 = tonumber(string.match(k3, "%d"))
                  if v8 then
                    v8 = v8 .. " "
                    if not v8 then
                      v8 = ""
                    end
                  else
                    v8 = ""
                  end
                  v9[p2] = v8 .. v .. " - " .. math.round(i * 5 * 10) / 10 .. " potential"
                end
                if 0 < #v9 then
                  i = table.insert
                  item = { name = "Dapper Shop:", value = "Resets in <t:" .. v10 .. ":R>\n" .. table.concat(v9, "\n"), inline = true }
                  i(v34, item)
                end
              end
              if not (#v34 ~= 5 and #v34 ~= 8) then
                v = table.insert
                now = { name = utf8.char(8203), value = utf8.char(8203), inline = true }
                v(v34, now)
              end
              if Atlas.Config.webhook.items then
                v28 = p1:items()
                if v28 then
                  if 1000 < #v28 then
                    p1.split(v31, v32, v28, "Items")
                  elseif v28 then
                    table.insert(v34, { name = "Items:", value = "```" .. v28 .. "```", inline = false })
                  end
                end
              end
              v34, v35 = Atlas.Services.HttpService:JSONEncode({ username = v31.username, avatar_url = v31.avatar_url, embeds = v31.embeds })
              if Atlas.Net.MainSocket then
                v8 = math.random(1000000)
                v38 = (function(_c2_1)
                  return function(p1)
                    local ok, res, v21
                    if string.sub(p1, 1, 1) == "h" then
                      ok, res, v21 = pcall(string.unpack, ">I8", string.sub(p1, 2))
                      if ok and not (_c2_1 ~= res) then
                        v35 = string.sub(p1, v21 + 1)
                        return
                      end
                    end
                    return
                  end
                end)(v8)
                v36 = Atlas.Net.MainSocket.OnMessage:Connect(v38)
                Atlas.Net.MainSocket:Send(Atlas.Services.HttpService:JSONEncode({ type = "honey_image", data = v41, id = v8 }))
                now = os.clock()
                while os.clock() - now < 5 and not v35 do
                  Atlas.Services.RunService.Heartbeat:Wait()
                end
                v36:Disconnect()
                if v35 then
                  p2 = v34 .. "\n" .. "--boundary\nContent-Disposition: form-data; name=\"file[0]\"; filename=\"image.png\"\n" .. "Content-Type: image/png\n\n" .. v35 .. "\n--boundary--"
                  v35 = Atlas.Utils.HttpRequest
                  v35 = v35({
                    Method = "POST",
                    Url = Atlas.Config.webhook.url,
                    Headers = { ["Content-Type"] = "multipart/form-data; boundary=boundary" },
                    Body = "--boundary\nContent-Disposition: form-data; name=\"payload_json\"\n\n" .. p2,
                  }, "Failed to send webhook:")
                else
                  Atlas.UI.Console.error("Failed to get honey image")
                end
              end
              if not v35 and not Atlas.Utils.HttpRequest({
                Method = "POST",
                Url = Atlas.Config.webhook.url,
                Headers = { ["Content-Type"] = "application/json" },
                Body = v34,
              }, "Failed to send webhook:") then
                return
              else
                for v26, item3 in ipairs(v32) do
                  if Atlas.Utils.HttpRequest({
                    Method = "POST",
                    Url = Atlas.Config.webhook.url,
                    Headers = { ["Content-Type"] = "application/json" },
                    Body = Atlas.Services.HttpService:JSONEncode({
                      username = v31.username,
                      avatar_url = v31.avatar_url,
                      embeds = { item3 },
                    }),
                  }, "Failed to send webhook2:") then
                    continue
                  end
                  break
                end
                return
              end
            end
          else
            return
          end
        end
      end
    end)(Atlas.Features.IsMonsterReady),
  }
  _R[6] = nil
  _R[132] = (function(_u1_1, _u1_2)
    return function()
      local ok, res, v4, v5, v8, now, v14, v15
      now = os.clock()
      ok, res = pcall(WebSocket.connect, Atlas.Runtime.GetUrl(Atlas.Player.LocalPlayer.UserId, true))
      if Atlas.UI.ScreenGui.Parent then
        if ok then
          Atlas.UI.Console.log("Connected to websocket in", math.floor((os.clock() - now) * 100) / 100, "seconds")
          Atlas.Net.MainSocket = res
          ok = Atlas.Net.MainSocket.OnMessage
          v5 = ok
          v4 = ok.Connect
          ok = function(p1)
            local v2, v3, v4, v5, v9, v10, ok, res, v26, v27
            if Atlas.UI.ScreenGui.Parent then
              v2 = string.sub(p1, 1, 1)
              if v2 ~= "{" then
                if v2 == "g" then
                  v3 = Atlas.Services.HttpService
                  v26 = v3
                  v3 = v3.JSONEncode
                  v27 = { username = "Atlas BSS", avatar_url = Atlas.Runtime.GetUrl("icon.png") }
                  v4 = {}
                  v5 = {}
                  v9 = {}
                  if string.sub(p1, 2, 2) ~= "t" then
                    v2 = "Atlas BSS"
                  else
                    v2 = "Webhook Test"
                  end
                  v9.name = v2 .. " - " .. identifyexecutor()
                  v9.icon_url = Atlas.Runtime.GetUrl("icon.png")
                  v5.author = v9
                  v5.image = { url = "attachment://image.png" }
                  v4[1] = v5
                  v27.embeds = v4
                  Atlas.Utils.HttpRequest({
                    Method = "POST",
                    Url = Atlas.Config.webhook.graphurl,
                    Headers = { ["Content-Type"] = "multipart/form-data; boundary=boundary" },
                    Body = "--boundary\nContent-Disposition: form-data; name=\"payload_json\"\n\n" .. v3(v26, v27) .. "\n" .. "--boundary\nContent-Disposition: form-data; name=\"file[0]\"; filename=\"image.png\"\n" .. "Content-Type: image/png\n\n" .. string.sub(p1, 3) .. "\n--boundary--",
                  }, "Failed to send graph:")
                end
                return
              else
                ok, res = pcall(Atlas.Services.HttpService.JSONDecode, Atlas.Services.HttpService, p1)
                if ok then
                  if res.type then
                    if res.type ~= "error" then
                      if res.type ~= "farm_field" then
                        if res.type ~= "follow_stop" then
                          if res.type ~= "followed" then
                            if res.type ~= "online_users" or not Atlas.UI.Elements.dev then
                              if res.type == "planter_times" then
                                Atlas.State.PlanterData.timers = res.data
                                Atlas.Net.MainSocket:Send(Atlas.Services.HttpService:JSONEncode({ _id = res._id, type = "ack" }))
                              end
                            else
                              Atlas.UI.Elements.dev.onlineusers.Text = "Online users: " .. res.value
                              Atlas.Net.MainSocket:Send(Atlas.Services.HttpService:JSONEncode({ _id = res._id, type = "ack" }))
                            end
                          else
                            Atlas.State.Gates.followed = res.value
                            Atlas.Net.MainSocket:Send(Atlas.Services.HttpService:JSONEncode({ _id = res._id, type = "ack" }))
                          end
                        else
                          Atlas.State.Gates.following = v10
                          Atlas.Net.MainSocket:Send(Atlas.Services.HttpService:JSONEncode({ _id = res._id, type = "ack" }))
                        end
                        return
                      else
                        Atlas.State.Gates.following = true
                        if Atlas.TaskManager.task1 and not (Atlas.TaskManager.task1.name ~= "setfield") then
                          Atlas.TaskManager.context.cancelled = true
                        end
                        if Atlas.State.FieldTokens[res.field] then
                          if Atlas.Config.misc.followfieldsbl then
                            if not Atlas.Config.misc.followfieldsbl[res.field] then
                              Atlas.State.Gates.followfield = res.field
                            end
                          else
                            Atlas.State.Gates.followfield = res.field
                          end
                        end
                        Atlas.Net.MainSocket:Send(Atlas.Services.HttpService:JSONEncode({ _id = res._id, type = "ack" }))
                        return
                      end
                    else
                      Atlas.UI.Console.error(res.message)
                      Atlas.Net.MainSocket:Send(Atlas.Services.HttpService:JSONEncode({ _id = res._id, type = "ack" }))
                      return
                    end
                  else
                    return
                  end
                else
                  return
                end
              end
            else
              return
            end
          end
          v4(v5, ok)
          ok = Atlas.Net.MainSocket.OnClose
          v5 = ok
          v4 = ok.Connect
          ok = function()
            if Atlas.State.Gates then
              Atlas.State.Gates.followfield = nil
              Atlas.State.Gates.following = nil
              Atlas.State.Gates.followed = nil
              if Atlas.TaskManager.task1 and not (Atlas.TaskManager.task1.name ~= "setfield") then
                Atlas.TaskManager.context.cancelled = true
              end
            end
            Atlas.Net.MainSocket = nil
            if Atlas.UI.ScreenGui.Parent then
              Atlas.UI.Console.warn("Connection to websocket closed")
              if _u1_2[1][_u1_2[2]] then
                _u1_2[1][_u1_2[2]] = nil
                return
              else
                task.wait(15)
                _u1_1[1][_u1_1[2]]()
                return
              end
            else
              return
            end
          end
          v4(v5, ok)
          v8 = Atlas.Config.misc.follow
          if v8 then
            v4 = v8 ~= "None"
            if v4 then
              v4 = Atlas.Services.Players:FindFirstChild(v8)
            end
          else
            v4 = v8
          end
          v5 = Atlas.Services.HttpService
          v14 = v5
          ok = v5.JSONEncode
          v15 = { type = "follow" }
          if v8 and (v8 ~= "None" and v4) then
            v4 = v4.UserId
            if not v4 then
              v4 = nil
            end
          else
            v4 = nil
          end
          v15.data = v4
          now = ok(v14, v15)
          Atlas.Net.MainSocket:Send(now)
          return
        else
          Atlas.UI.Console.error("Failed to connect to websocket:", res)
          task.wait(15)
          _u1_1[1][_u1_1[2]]()
          return
        end
      else
        return
      end
    end
  end)(_openUpv(_uv, _R, 132), _openUpv(_uv, _R, 6))
  _R[7] = (function(_u1_1)
    return function()
      if Atlas.Net.MainSocket then
        _u1_1[1][_u1_1[2]] = true
        Atlas.Net.MainSocket:Close()
        Atlas.Net.MainSocket = nil
        return
      else
        return
      end
    end
  end)(_openUpv(_uv, _R, 6))
  _R[8] = (function(_c1_1, _c1_2)
    return function(p1)
      if p1 then
        _c1_1()
        Atlas.ThreadManager:Cancel("websocket")
        Atlas.ThreadManager:Add("websocket", _c1_2)
        return
      else
        Atlas.ThreadManager:Cancel("websocket")
        _c1_1()
        return
      end
    end
  end)(_R[7], _R[132])
  _closeUpv(_uv, _R, 6)
  _closeUpv(_uv, _R, 132)
  Atlas.Net.ToggleMain = _R[8]
  _R[6] = true
  _R[7] = nil
  _R[8] = nil
  _R[134] = (function(_u1_1, _u1_2, _u1_3, _u1_4)
    return function()
      local ok, res, v5, v6, v7, now
      if not Atlas.Utils.HttpRequest({
        Method = "GET",
        Url = "https://api.gumtune.net/accounts/" .. tostring(Atlas.Player.LocalPlayer.UserId),
        Headers = { ["X-API-Key"] = _u1_1[1][_u1_1[2]] },
      }) then
        v7 = {
          Method = "POST",
          Url = "https://api.gumtune.net/accounts",
          Headers = { ["Content-Type"] = "application/json", ["X-API-Key"] = _u1_1[1][_u1_1[2]] },
        }
        v6 = Atlas.Services.HttpService
        res = v6
        v6 = v6.JSONEncode
        v5 = { roblox_account_id = tostring(Atlas.Player.LocalPlayer.UserId), roblox_account_name = Atlas.Player.LocalPlayer.Name }
        v7.Body = v6(res, v5)
        if not Atlas.Utils.HttpRequest(v7, "Failed to create account in dashboard:") then
          _u1_2[1][_u1_2[2]] = nil
          return
        end
      end
      v6 = Atlas.Utils.HttpRequest({
        Method = "GET",
        Url = "https://api.gumtune.net/auth/api_key/me/tier",
        Headers = { ["X-API-Key"] = _u1_1[1][_u1_1[2]] },
      }, "Failed to get account tier for dashboard:")
      if v6 then
        ok, res = pcall(Atlas.Services.HttpService.JSONDecode, Atlas.Services.HttpService, v6)
        if ok then
          if res.remote_control then
            now = os.clock()
            ok, res = pcall(WebSocket.connect, "wss://api.gumtune.net/websocket/" .. Atlas.Player.LocalPlayer.UserId .. "?api_key=" .. _u1_1[1][_u1_1[2]])
            if Atlas.UI.ScreenGui.Parent then
              if ok then
                Atlas.UI.Console.log("Connected to dashboard in", math.floor((os.clock() - now) * 100) / 100, "seconds")
                Atlas.Net.DashboardSocket = res
                ok = Atlas.Net.DashboardSocket.OnMessage
                v6 = ok
                v5 = ok.Connect
                ok = function(p1)
                  local ok, res
                  if Atlas.UI.ScreenGui.Parent then
                    ok, res = pcall(Atlas.Services.HttpService.JSONDecode, Atlas.Services.HttpService, p1)
                    if ok then
                      if res.type then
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
                v5(v6, ok)
                ok = Atlas.Net.DashboardSocket.OnClose
                v6 = ok
                v5 = ok.Connect
                ok = function()
                  Atlas.Net.DashboardSocket = nil
                  if Atlas.UI.ScreenGui.Parent then
                    Atlas.UI.Console.warn("Connection to dashboard closed")
                    if _u1_4[1][_u1_4[2]] then
                      _u1_4[1][_u1_4[2]] = nil
                      return
                    else
                      task.wait(15)
                      _u1_3[1][_u1_3[2]]()
                      return
                    end
                  else
                    return
                  end
                end
                v5(v6, ok)
                return
              else
                Atlas.UI.Console.error("Failed to connect to dashboard:", res)
                task.wait(15)
                _u1_3[1][_u1_3[2]]()
                return
              end
            else
              return
            end
          else
            _u1_2[1][_u1_2[2]] = nil
            return
          end
        else
          _u1_2[1][_u1_2[2]] = nil
          return
        end
      else
        _u1_2[1][_u1_2[2]] = nil
        return
      end
    end
  end)(_openUpv(_uv, _R, 7), _openUpv(_uv, _R, 6), _openUpv(_uv, _R, 134), _openUpv(_uv, _R, 8))
  v9 = (function(_u1_1, _u1_2, _u1_3)
    return function()
      local v9
      _u1_1[1][_u1_1[2]] = true
      _u1_2[1][_u1_2[2]] = v9
      if Atlas.Net.DashboardSocket then
        _u1_3[1][_u1_3[2]] = true
        Atlas.Net.DashboardSocket:Close()
        Atlas.Net.DashboardSocket = nil
        return
      else
        return
      end
    end
  end)(_openUpv(_uv, _R, 6), _openUpv(_uv, _R, 7), _openUpv(_uv, _R, 8))
  v10 = (function(_c1_1, _u1_2, _u1_3, _c1_4)
    return function(p1)
      if p1 and (Atlas.Config.webhook.dashboard and Atlas.Config.webhook.key ~= "") then
        if Atlas.Config.webhook.key ~= _u1_2[1][_u1_2[2]] then
          if _u1_3[1][_u1_3[2]] then
            _c1_1()
            _u1_2[1][_u1_2[2]] = Atlas.Config.webhook.key
            Atlas.ThreadManager:Cancel("websocketrose")
            Atlas.ThreadManager:Add("websocketrose", _c1_4)
            return
          else
            return
          end
        else
          return
        end
      else
        Atlas.ThreadManager:Cancel("websocketrose")
        _c1_1()
        return
      end
    end
  end)(v9, _openUpv(_uv, _R, 7), _openUpv(_uv, _R, 6), _R[134])
  _closeUpv(_uv, _R, 6)
  _closeUpv(_uv, _R, 7)
  _closeUpv(_uv, _R, 8)
  _closeUpv(_uv, _R, 134)
  Atlas.Net.ToggleDashboard = v10
  Atlas.State.Timers.dashboard = function(p1)
    local v10
    if p1 then
      if Atlas.ThreadManager:Get("dashboard") then
        if p1 then
          return
        end
      else
        v10 = function()
          while true do
            Atlas.Webhooks:dashboard()
            task.wait(240)
          end
        end
        Atlas.ThreadManager:Add("dashboard", v10)
        return
      end
    end
    Atlas.ThreadManager:Cancel("dashboard")
    return
  end
  Atlas.Webhooks.getmodifier = function(p1, p2, p3)
    local v1
    v1 = string.find(p1, "%", 1, true)
    if v1 then
      if string.find(p1, "%-%d") then
        if p2 < 1 then
          p2 = 1 - p2
        end
        return "-%", p2 * 100
      elseif v1 then
        if 1 < p2 then
          p2 = p2 - 1
        end
        return "+%", p2 * 100
      end
    end
    if p3 ~= "Mul" then
      return "+", p2
    else
      return "x", p2
    end
  end
  Atlas.Webhooks.dashboard = function(p1)
    local v2, v4, item, v6, i, v8, v9, k, v, v12, k2, v14
    local v15, k3, v17, v18, k4, v3, v22, i2, item2, i3, item3, k5
    local v5, i4, item4, i5, item5, k6, v7, i6, item6, i7, item7, k7
    local v10, k8, v11, k9, k10, k11, k12, v13, k13, v16, k14, v19
    local i8, item8, k15, v20, i9, item9, i10, item10, v86, k16, v21, i11
    local item11, v92, k17, v23, v95, v96, v97, v98, v99, v100, v103
    local _forStack = {}
    local _pc = 9
    while _pc do
      if _pc <= 1191 then
        if _pc <= 635 then
          if _pc <= 408 then
            if _pc <= 255 then
              if _pc <= 168 then
                if _pc <= 57 then
                  if _pc <= 21 then
                    if _pc <= 9 then
                      if Atlas.Config.webhook.key ~= "" then
                        _pc = 2023
                      else
                        _pc = 2027
                      end
                    else
                      item = {
                        Method = "POST",
                        Url = "https://api.gumtune.net/accounts",
                        Headers = { ["Content-Type"] = "application/json", ["X-API-Key"] = Atlas.Config.webhook.key },
                      }
                      v6 = Atlas.Services.HttpService
                      v2 = v6.JSONEncode
                      v95 = { roblox_account_id = tostring(Atlas.Player.LocalPlayer.UserId), roblox_account_name = Atlas.Player.LocalPlayer.Name }
                      item.Body = v2(v6, v95)
                      if Atlas.Utils.HttpRequest(item, "Failed to create account in dashboard:") then
                        _pc = 31
                      else
                        _pc = 57
                      end
                    end
                  else
                    if _pc <= 31 then
                      _pc = 82
                    else
                      return
                    end
                  end
                else
                  if _pc <= 81 then
                    if _pc <= 73 then
                      if Atlas.Utils.HttpRequest({
                        Method = "GET",
                        Url = "https://api.gumtune.net/accounts/" .. tostring(Atlas.Player.LocalPlayer.UserId),
                        Headers = { ["X-API-Key"] = Atlas.Config.webhook.key },
                      }) then
                        _pc = 82
                      else
                        _pc = 21
                      end
                    else
                      return
                    end
                  else
                    if _pc <= 82 then
                      v96 = Atlas.ClientStatCache(Atlas.GameModules.ClientStatCache.Get)
                      Atlas.State.Gates.dashboard = true
                      v2 = os.clock() - Atlas.State.SessionStartTime
                      v99 = {
                        roblox_account_id = tostring(Atlas.Player.LocalPlayer.UserId),
                        honey = Atlas.Player.LocalPlayer.CoreStats.Honey.Value,
                        honey_per_hour = math.floor((Atlas.Player.LocalPlayer.CoreStats.Honey.Value - Atlas.State.SessionStartHoney) / v2 * 3600),
                        macro_uptime_seconds = math.floor(v2),
                        planter_states = {},
                        badges = {},
                      }
                      v2 = {}
                      item = v2
                      item[1] = "Comforting"
                      item[2] = "Motivating"
                      item[3] = "Satisfying"
                      item[4] = "Refreshing"
                      item[5] = "Invigorating"
                      do local _i, _s, _c = ipairs(v2); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                      _pc = 177
                    else
                      v2 = Atlas.ClientStatCache(Atlas.GameModules.BuffTile.GetBuffTile, item .. " Nectar")
                      if v2 then
                        _pc = 178
                      else
                        _pc = 237
                      end
                    end
                  end
                end
              else
                if _pc <= 237 then
                  if _pc <= 178 then
                    if _pc <= 177 then
                      local _lf = _forStack[#_forStack]
                      local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                      if _gv0 ~= nil then
                        _lf.ctrl = _gv0
                        v4 = _gv0
                        item = _gv1
                        _pc = 168
                      else
                        _pc = 227
                      end
                    else
                      v2 = v2.Obj:FindFirstChild("BG")
                      _pc = 237
                    end
                  else
                    if _pc <= 227 then
                      table.remove(_forStack)
                      v8 = (Atlas.Features and Atlas.Features.GetActivePlanters) and Atlas.Features.GetActivePlanters()
                        or Atlas.Runtime.getUpvalue(Atlas.GameModules.CheckNearbyPlanters, 1)
                      do local _i, _s, _c = ipairs(type(v8) == "table" and v8 or {}); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                      _pc = 284
                    else
                      i = "nectar_" .. string.lower(item) .. "_seconds"
                      if v2 then
                        _pc = 255
                      else
                        _pc = 246
                      end
                    end
                  end
                else
                  if _pc <= 253 then
                    if _pc <= 246 then
                      v2 = 0
                      _pc = 253
                    else
                      v99[i] = v2
                      _pc = 177
                    end
                  else
                    v2 = math.floor(v2.Bar.Size.Y.Scale * 24 * 60 * 60)
                    _pc = 2028
                  end
                end
              end
            else
              if _pc <= 341 then
                if _pc <= 301 then
                  if _pc <= 294 then
                    if _pc <= 284 then
                      local _lf = _forStack[#_forStack]
                      local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                      if _gv0 ~= nil then
                        _lf.ctrl = _gv0
                        i = _gv0
                        v8 = _gv1
                        _pc = 1977
                      else
                        _pc = 501
                      end
                    else
                      v2 = item2
                      _pc = 301
                    end
                  else
                    if _pc <= 299 then
                      if item2.FetchBeequip then
                        _pc = 325
                      else
                        _pc = 294
                      end
                    else
                      v15 = Atlas.Modules.BeequipTypes[v2.T]
                      item11, v92, k17 = Atlas.ClientStatCache(v2.GenerateModifiers, v2)
                      v4 = item11
                      item = v92
                      v6 = k17
                      k3 = {}
                      v17 = {}
                      v18 = math.round(v2.Q * 5 * 1000) / 1000
                      if v2.W then
                        _pc = 341
                      else
                        _pc = 448
                      end
                    end
                  end
                else
                  if _pc <= 325 then
                    if _pc <= 311 then
                      table.insert(k3, { wax_type = Atlas.Modules.WaxTypes[item3[1]].Name .. " Wax", success = item3[2] })
                      _pc = 346
                    else
                      v2 = Atlas.ClientStatCache(item2.FetchBeequip, item2, v96)
                      _pc = 301
                    end
                  else
                    do local _i, _s, _c = ipairs(v2.W); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                    _pc = 346
                  end
                end
              else
                if _pc <= 372 then
                  if _pc <= 361 then
                    if _pc <= 346 then
                      local _lf = _forStack[#_forStack]
                      local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                      if _gv0 ~= nil then
                        _lf.ctrl = _gv0
                        i3 = _gv0
                        item3 = _gv1
                        _pc = 311
                      else
                        _pc = 1935
                      end
                    else
                      v99.amulets = v8
                      _pc = 1917
                    end
                  else
                    if _pc <= 366 then
                      local _lf = _forStack[#_forStack]
                      local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                      if _gv0 ~= nil then
                        _lf.ctrl = _gv0
                        k = _gv0
                        v = _gv1
                        _pc = 649
                      else
                        _pc = 488
                      end
                    else
                      local _lf = _forStack[#_forStack]
                      local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                      if _gv0 ~= nil then
                        _lf.ctrl = _gv0
                        k5 = _gv0
                        v5 = _gv1
                        _pc = 386
                      else
                        _pc = 401
                      end
                    end
                  end
                else
                  if _pc <= 401 then
                    if _pc <= 386 then
                      v4 = Atlas.Modules.BeeStatModsTypes[v5.Stat]
                      i = Atlas.ClientStatCache(v4.Desc, v5)
                      v8, v9 = p1.getmodifier(i, v5.Value, v4.Op)
                      v4 = table.insert
                      i3 = { stat_name = string.match(i, "%s(.+)"), value = math.round(v9 * 1000) / 1000, modifier = v8 }
                      v4(v17, i3)
                      _pc = 372
                    else
                      table.remove(_forStack)
                      do local _i, _s, _c = ipairs(v6); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                      _pc = 437
                    end
                  else
                    table.insert(v17, { stat_name = "+Ability: " .. item4[1], value = 0, modifier = "+" })
                    _pc = 437
                  end
                end
              end
            end
          else
            if _pc <= 488 then
              if _pc <= 461 then
                if _pc <= 439 then
                  if _pc <= 437 then
                    if _pc <= 431 then
                      do local _i, _s, _c = ipairs(item); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                      _pc = 438
                    else
                      local _lf = _forStack[#_forStack]
                      local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                      if _gv0 ~= nil then
                        _lf.ctrl = _gv0
                        i4 = _gv0
                        item4 = _gv1
                        _pc = 408
                      else
                        _pc = 439
                      end
                    end
                  else
                    if _pc <= 438 then
                      local _lf = _forStack[#_forStack]
                      local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                      if _gv0 ~= nil then
                        _lf.ctrl = _gv0
                        i5 = _gv0
                        item5 = _gv1
                        _pc = 661
                      else
                        _pc = 458
                      end
                    else
                      table.remove(_forStack)
                      if item then
                        _pc = 431
                      else
                        _pc = 1979
                      end
                    end
                  end
                else
                  if _pc <= 458 then
                    if _pc <= 448 then
                      do local _i, _s, _c = pairs(v4); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                      _pc = 372
                    else
                      table.remove(_forStack)
                      _pc = 1979
                    end
                  else
                    item.limit = i
                    i = v18 > 5
                    if i then
                      _pc = 467
                    else
                      _pc = 478
                    end
                  end
                end
              else
                if _pc <= 478 then
                  if _pc <= 469 then
                    if _pc <= 467 then
                      i = 5
                      _pc = 2029
                    else
                      table.remove(_forStack)
                      _pc = 1956
                    end
                  else
                    if _pc <= 472 then
                      item.potential = i
                      item.stats = v17
                      item.waxes = k3
                      v2(v4, item)
                      v14 = true
                      _pc = 481
                    else
                      i = v18
                      _pc = 472
                    end
                  end
                else
                  if _pc <= 482 then
                    if _pc <= 481 then
                      local _lf = _forStack[#_forStack]
                      local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                      if _gv0 ~= nil then
                        _lf.ctrl = _gv0
                        i2 = _gv0
                        item2 = _gv1
                        _pc = 299
                      else
                        _pc = 469
                      end
                    else
                      do local _i, _s, _c = ipairs(v96.Beequips[v3]); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                      _pc = 481
                    end
                  else
                    table.remove(_forStack)
                    if next(v8) then
                      _pc = 361
                    else
                      _pc = 1917
                    end
                  end
                end
              end
            else
              if _pc <= 581 then
                if _pc <= 544 then
                  if _pc <= 519 then
                    if _pc <= 501 then
                      table.remove(_forStack)
                      v8 = {}
                      do local _i, _s, _c = pairs(v96.Amulets); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                      _pc = 366
                    else
                      item11 = "Silver"
                      _pc = 2033
                    end
                  else
                    if _pc <= 538 then
                      item.tier = item11
                      item.passives = v9
                      item.stats = v18
                      v8[v4] = item
                      _pc = 366
                    else
                      item11 = string.find(v.Type, "Diamond", 1, true)
                      if item11 then
                        _pc = 599
                      else
                        _pc = 564
                      end
                    end
                  end
                else
                  if _pc <= 564 then
                    if _pc <= 562 then
                      item11 = "Supreme"
                      _pc = 2031
                    else
                      item11 = string.find(v.Type, "Supreme", 1, true)
                      if item11 then
                        _pc = 562
                      else
                        _pc = 595
                      end
                    end
                  else
                    item11 = string.find(v.Type, "Gold", 1, true)
                    if item11 then
                      _pc = 593
                    else
                      _pc = 544
                    end
                  end
                end
              else
                if _pc <= 601 then
                  if _pc <= 595 then
                    if _pc <= 593 then
                      item11 = "Gold"
                      _pc = 2032
                    else
                      item11 = "Bronze"
                      _pc = 538
                    end
                  else
                    if _pc <= 599 then
                      item11 = "Diamond"
                      _pc = 2030
                    else
                      table.remove(_forStack)
                      v4 = string.gsub(string.lower(k), " ", "_")
                      item = {}
                      item11 = string.find(v.Type, "Silver", 1, true)
                      if item11 then
                        _pc = 519
                      else
                        _pc = 581
                      end
                    end
                  end
                else
                  if _pc <= 626 then
                    if _pc <= 609 then
                      table.insert(v9, string.match(k2, "Passive:%s(.+)"))
                      _pc = 642
                    else
                      v4 = v.Mods[v6]
                      v92, k17 = p1.getmodifier(k2, v4.Value, v4.Op)
                      v6 = v6 + 1
                      i = table.insert
                      k3 = { name = string.match(k2, "%s(.+)"), value = math.round(k17 * 1000) / 1000, modifier = v92 }
                      i(v18, k3)
                      _pc = 642
                    end
                  else
                    if string.find(k2, "Passive:") then
                      _pc = 609
                    else
                      _pc = 626
                    end
                  end
                end
              end
            end
          end
        else
          if _pc <= 986 then
            if _pc <= 851 then
              if _pc <= 730 then
                if _pc <= 708 then
                  if _pc <= 649 then
                    if _pc <= 642 then
                      local _lf = _forStack[#_forStack]
                      local _gv0 = _lf.iter(_lf.state, _lf.ctrl)
                      if _gv0 ~= nil then
                        _lf.ctrl = _gv0
                        k2 = _gv0
                        _pc = 635
                      else
                        _pc = 601
                      end
                    else
                      v9 = {}
                      v18 = {}
                      k2, v14, v15 = string.gmatch(Atlas.ClientStatCache(Atlas.Modules.Amulets, v), "[^\r\n]+")
                      v6 = 1
                      table.insert(_forStack, _prepGenIter(k2, v14, v15))
                      _pc = 642
                    end
                  else
                    if _pc <= 661 then
                      v4 = Atlas.ClientStatCache(Atlas.Modules.StatModifiers.Description, item5)
                      item, v6 = p1.getmodifier(v4, item5.Value, item5.Op)
                      k = table.insert
                      v = { hive_bonus = true, stat_name = string.match(v4, "%s(.+)"), value = math.round(v6 * 1000) / 1000, modifier = item }
                      k(v17, v)
                      _pc = 438
                    else
                      v4 = table.insert
                      item = v99.planter_states
                      v6 = { field = Atlas.Movement.RawHelper(v8.Pos), name = v8.PotModel.Name, time_left_seconds = Atlas.State.PlanterData.timer(v8, nil, true) }
                      v4(item, v6)
                      _pc = 284
                    end
                  end
                else
                  if _pc <= 725 then
                    if _pc <= 719 then
                      local _lf = _forStack[#_forStack]
                      local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                      if _gv0 ~= nil then
                        _lf.ctrl = _gv0
                        k6 = _gv0
                        v7 = _gv1
                        _pc = 730
                      else
                        _pc = 788
                      end
                    else
                      table.remove(_forStack)
                      if v14 then
                        _pc = 838
                      else
                        _pc = 1876
                      end
                    end
                  else
                    v8 = table.insert
                    v9 = { index = tonumber(string.match(k6, "%d")), name = v7.DisplayName, potential = math.round(v7.Packs[1].Quality * 5 * 100) / 100 }
                    v4 = v7.Requirements
                    if v4 then
                      _pc = 871
                    else
                      _pc = 867
                    end
                  end
                end
              else
                if _pc <= 801 then
                  if _pc <= 755 then
                    if _pc <= 743 then
                      v6 = 0
                      _pc = 755
                    else
                      v2 = v2((item + v6 + (os.time() - v96.LoadTime) - v8.StartTime) / (v8.Count * v4.Time), 0, 1) * v8.Count
                      k.ready = v12(v2)
                      v99.blender_data = k
                      _pc = 810
                    end
                  else
                    if _pc <= 788 then
                      table.remove(_forStack)
                      if 0 < #i then
                        _pc = 801
                      else
                        _pc = 1839
                      end
                    else
                      v99.dapper_bear_shop = { items = i }
                      _pc = 1839
                    end
                  end
                else
                  if _pc <= 838 then
                    if _pc <= 810 then
                      i = {}
                      v4 = table.pack(Atlas.ClientStatCache(Atlas.Modules.CyclingShopTools.GetCache))
                      do local _i, _s, _c = pairs(table.unpack(v4, 1, v4.n)); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                      _pc = 719
                    else
                      v99.beequips = k2
                      _pc = 1876
                    end
                  else
                    v9.quest_requirement = v4
                    v9.resets_at = v7.NextUpdate
                    v8(i, v9)
                    _pc = 719
                  end
                end
              end
            else
              if _pc <= 927 then
                if _pc <= 912 then
                  if _pc <= 871 then
                    if _pc <= 867 then
                      v4 = 0
                      _pc = 851
                    else
                      v4 = v7.Requirements[1].Amount
                      _pc = 2034
                    end
                  else
                    if _pc <= 884 then
                      local _lf = _forStack[#_forStack]
                      local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                      if _gv0 ~= nil then
                        _lf.ctrl = _gv0
                        k12 = _gv0
                        v13 = _gv1
                        _pc = 976
                      else
                        _pc = 1711
                      end
                    else
                      v4 = Atlas.ClientStatCache(item7.GetTypeDef, item7)
                      do local _i, _s, _c = ipairs(v96.Stickers.Stack.IDs); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                      _pc = 1685
                    end
                  end
                else
                  if _pc <= 924 then
                    if _pc <= 919 then
                      k[k11] = v2
                      _pc = 1228
                    else
                      v2 = v2 - item
                      if v2 ~= 0 then
                        _pc = 919
                      else
                        _pc = 1228
                      end
                    end
                  else
                    item = 0
                    _pc = 924
                  end
                end
              else
                if _pc <= 969 then
                  if _pc <= 949 then
                    if _pc <= 930 then
                      table.remove(_forStack)
                      _pc = 1281
                    else
                      v2 = v4[k11]
                      if v2 then
                        _pc = 1301
                      else
                        _pc = 1345
                      end
                    end
                  else
                    if _pc <= 968 then
                      local _lf = _forStack[#_forStack]
                      local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                      if _gv0 ~= nil then
                        _lf.ctrl = _gv0
                        k16 = _gv0
                        v21 = _gv1
                        _pc = 1761
                      else
                        _pc = 1770
                      end
                    else
                      table.remove(_forStack)
                      i = table.insert
                      v = v103.slots
                      k2 = {
                        bee_type = v16.Type .. " Bee",
                        is_gifted = v2,
                        mutation = v8,
                        beequip = v12,
                        drives = k,
                        level = v16.Lvl,
                        x = tonumber(string.sub(k12, 2)),
                        y = tonumber(string.sub(k13, 2)),
                      }
                      i(v, k2)
                      _pc = 1463
                    end
                  end
                else
                  if _pc <= 984 then
                    if _pc <= 976 then
                      do local _i, _s, _c = pairs(v13); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                      _pc = 1463
                    else
                      item = "Blue Drive"
                      _pc = 2036
                    end
                  else
                    item = i11 == 2
                    if item then
                      _pc = 989
                    else
                      _pc = 992
                    end
                  end
                end
              end
            end
          else
            if _pc <= 1090 then
              if _pc <= 1034 then
                if _pc <= 1030 then
                  if _pc <= 992 then
                    if _pc <= 989 then
                      item = "White Drive"
                      _pc = 2035
                    else
                      item = i11 == 3
                      if item then
                        _pc = 984
                      else
                        _pc = 1196
                      end
                    end
                  else
                    if _pc <= 1022 then
                      v4, item, v6 = pairs(v16.Mutas)
                      v8 = nil
                      table.insert(_forStack, _prepGenIter(v4, item, v6))
                      _pc = 968
                    else
                      v2 = false
                      _pc = 1031
                    end
                  end
                else
                  if _pc <= 1032 then
                    if _pc <= 1031 then
                      local _lf = _forStack[#_forStack]
                      local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                      if _gv0 ~= nil then
                        _lf.ctrl = _gv0
                        k17 = _gv0
                        v23 = _gv1
                        _pc = 1116
                      else
                        _pc = 969
                      end
                    else
                      item = "Red Drive"
                      _pc = 2037
                    end
                  else
                    table.remove(_forStack)
                    v99 = { roblox_account_id = tostring(Atlas.Player.LocalPlayer.UserId), inventory = v }
                    if next(k) then
                      _pc = 1090
                    else
                      _pc = 1151
                    end
                  end
                end
              else
                if _pc <= 1071 then
                  if _pc <= 1055 then
                    if _pc <= 1054 then
                      local _lf = _forStack[#_forStack]
                      local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                      if _gv0 ~= nil then
                        _lf.ctrl = _gv0
                        i11 = _gv0
                        item11 = _gv1
                        _pc = 1071
                      else
                        _pc = 930
                      end
                    else
                      table.remove(_forStack)
                      _pc = 1732
                    end
                  else
                    if _pc <= 1065 then
                      table.remove(_forStack)
                      if v96.Totals.DBQuests then
                        _pc = 1340
                      else
                        _pc = 1132
                      end
                    else
                      v2 = {}
                      item = i11 == 1
                      if item then
                        _pc = 1032
                      else
                        _pc = 986
                      end
                    end
                  end
                else
                  if _pc <= 1083 then
                    if _pc <= 1080 then
                      k = {}
                      do local _i, _s, _c = ipairs(v9); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                      _pc = 1054
                    else
                      v8 = {}
                      do local _i, _s, _c = pairs(v96.Totals.QuestPoolCounts); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                      _pc = 1280
                    end
                  else
                    v99.changes = k
                    _pc = 1151
                  end
                end
              end
            else
              if _pc <= 1138 then
                if _pc <= 1116 then
                  if _pc <= 1105 then
                    if _pc <= 1097 then
                      table.remove(_forStack)
                      do local _i, _s, _c = pairs(v9); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                      _pc = 1228
                    else
                      Atlas.Utils.HttpRequest({
                        Headers = { ["Content-Type"] = "application/json", ["X-API-Key"] = Atlas.Config.webhook.key },
                        Method = "POST",
                        Url = "https://api.gumtune.net/hive-state",
                        Body = Atlas.Services.HttpService:JSONEncode(v103),
                      }, "Failed to send hive state to dashboard:")
                      _pc = 1289
                    end
                  else
                    if _pc <= 1113 then
                      v12 = nil
                      if v16.Equips then
                        _pc = 1124
                      else
                        _pc = 1732
                      end
                    else
                      if v23 ~= "Gifted" then
                        _pc = 1030
                      else
                        _pc = 1326
                      end
                    end
                  end
                else
                  if _pc <= 1132 then
                    if _pc <= 1124 then
                      v4, item, v6 = ipairs(v16.Equips)
                      v12 = nil
                      table.insert(_forStack, _prepGenIter(v4, item, v6))
                      _pc = 1655
                    else
                      if next(v8) then
                        _pc = 1337
                      else
                        _pc = 1349
                      end
                    end
                  else
                    v99.next_ticket_price = k17.Amount
                    _pc = 1164
                  end
                end
              else
                if _pc <= 1174 then
                  if _pc <= 1151 then
                    if _pc <= 1142 then
                      v9[k9] = true
                      _pc = 1823
                    else
                      Atlas.Utils.HttpRequest({
                        Headers = { ["Content-Type"] = "application/json", ["X-API-Key"] = Atlas.Config.webhook.key },
                        Method = "POST",
                        Url = "https://api.gumtune.net/inventory",
                        Body = Atlas.Services.HttpService:JSONEncode(v99),
                      }, "Failed to send inventory to dashboard:")
                      v103 = { roblox_account_id = tostring(Atlas.Player.LocalPlayer.UserId), slots = {} }
                      k = v96.Honeycomb
                      v9 = Atlas.ClientStatCache(Atlas.GameModules.ClientStatCache.Get, nil, { "MiscInfo", "DBDrives", "Counts" })
                      do local _i, _s, _c = pairs(k); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                      _pc = 884
                    end
                  else
                    if _pc <= 1164 then
                      Atlas.Utils.HttpRequest({
                        Headers = { ["Content-Type"] = "application/json", ["X-API-Key"] = Atlas.Config.webhook.key },
                        Method = "POST",
                        Url = "https://api.gumtune.net/macro-stats",
                        Body = Atlas.Services.HttpService:JSONEncode(v99),
                      }, "Failed to send macro stats to dashboard:")
                      v4 = p1.getinventory(v96.Eggs)
                      v8 = Atlas.State.Gates.inventory
                      k = {}
                      v = {}
                      v9 = {}
                      do local _i, _s, _c = pairs(v4); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                      _pc = 1823
                    else
                      v99.stickers = i
                      _pc = 1083
                    end
                  end
                else
                  if _pc <= 1188 then
                    if _pc <= 1176 then
                      if 0 < #i.inbox then
                        _pc = 1174
                      else
                        _pc = 1083
                      end
                    else
                      item = item11
                      _pc = 1202
                    end
                  else
                    item = 500
                    _pc = 2038
                  end
                end
              end
            end
          end
        end
      else
        if _pc <= 1587 then
          if _pc <= 1365 then
            if _pc <= 1281 then
              if _pc <= 1247 then
                if _pc <= 1202 then
                  if _pc <= 1196 then
                    if _pc <= 1193 then
                      item = "Glitched Drive"
                      _pc = 1198
                    else
                      item = i11 == 4
                      if item then
                        _pc = 1193
                      else
                        _pc = 1198
                      end
                    end
                  else
                    if _pc <= 1198 then
                      v2.name = item
                      item = item11 > 500
                      if item then
                        _pc = 1191
                      else
                        _pc = 1188
                      end
                    else
                      v2.count = item
                      k[i11] = v2
                      _pc = 1054
                    end
                  end
                else
                  if _pc <= 1211 then
                    if _pc <= 1205 then
                      v99.stickers = i
                      _pc = 1083
                    else
                      local _lf = _forStack[#_forStack]
                      local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                      if _gv0 ~= nil then
                        _lf.ctrl = _gv0
                        i6 = _gv0
                        item6 = _gv1
                        _pc = 1311
                      else
                        _pc = 1693
                      end
                    end
                  else
                    if _pc <= 1228 then
                      local _lf = _forStack[#_forStack]
                      local _gv0 = _lf.iter(_lf.state, _lf.ctrl)
                      if _gv0 ~= nil then
                        _lf.ctrl = _gv0
                        k11 = _gv0
                        _pc = 949
                      else
                        _pc = 1034
                      end
                    else
                      table.remove(_forStack)
                      do local _i, _s, _c = pairs(v8); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                      _pc = 1348
                    end
                  end
                end
              else
                if _pc <= 1268 then
                  if _pc <= 1263 then
                    if _pc <= 1255 then
                      v4 = string.gsub(k8, " 2", " ")
                      v2 = k8 == "Polar Bear"
                      if v2 then
                        _pc = 1266
                      else
                        _pc = 1263
                      end
                    else
                      v2 = 0
                      _pc = 1270
                    end
                  else
                    if _pc <= 1266 then
                      v2 = 1
                      _pc = 2039
                    else
                      if k8 ~= "Sticker-Seeker" then
                        _pc = 1255
                      else
                        _pc = 1280
                      end
                    end
                  end
                else
                  if _pc <= 1280 then
                    if _pc <= 1270 then
                      v8[v4] = v11 + v2
                      _pc = 1280
                    else
                      local _lf = _forStack[#_forStack]
                      local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                      if _gv0 ~= nil then
                        _lf.ctrl = _gv0
                        k8 = _gv0
                        v11 = _gv1
                        _pc = 1268
                      else
                        _pc = 1065
                      end
                    end
                  else
                    do local _i, _s, _c = ipairs(v16.Traits); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                    _pc = 1030
                  end
                end
              end
            else
              if _pc <= 1331 then
                if _pc <= 1310 then
                  if _pc <= 1301 then
                    if _pc <= 1289 then
                      v103 = { roblox_account_id = tostring(Atlas.Player.LocalPlayer.UserId), stickers = {} }
                      v23 = Atlas.ClientStatCache(Atlas.Modules.StickerStack.GetStickerStackMap, v96)
                      do local _i, _s, _c = pairs(Atlas.Modules.StickerTypes); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                      _pc = 1413
                    else
                      v[k11] = v2
                      item = v8[k11]
                      if item then
                        _pc = 924
                      else
                        _pc = 927
                      end
                    end
                  else
                    if _pc <= 1305 then
                      k = nil
                      if v9 then
                        _pc = 1333
                      else
                        _pc = 1281
                      end
                    else
                      local _lf = _forStack[#_forStack]
                      local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                      if _gv0 ~= nil then
                        _lf.ctrl = _gv0
                        i7 = _gv0
                        item7 = _gv1
                        _pc = 912
                      else
                        _pc = 1680
                      end
                    end
                  end
                else
                  if _pc <= 1326 then
                    if _pc <= 1311 then
                      do local _i, _s, _c = ipairs(v96.Stickers[item6]); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                      _pc = 1310
                    else
                      v2 = true
                      _pc = 969
                    end
                  else
                    table.remove(_forStack)
                    _pc = 884
                  end
                end
              else
                if _pc <= 1345 then
                  if _pc <= 1337 then
                    if _pc <= 1333 then
                      k = nil
                      if v16.Type ~= "Digital" then
                        _pc = 1281
                      else
                        _pc = 1080
                      end
                    else
                      v99.quests_completed = v8
                      _pc = 1349
                    end
                  else
                    if _pc <= 1340 then
                      v8["Dapper Bear"] = v96.Totals.DBQuests
                      _pc = 1132
                    else
                      v2 = 0
                      _pc = 1301
                    end
                  end
                else
                  if _pc <= 1349 then
                    if _pc <= 1348 then
                      local _lf = _forStack[#_forStack]
                      local _gv0 = _lf.iter(_lf.state, _lf.ctrl)
                      if _gv0 ~= nil then
                        _lf.ctrl = _gv0
                        k10 = _gv0
                        _pc = 1820
                      else
                        _pc = 1097
                      end
                    else
                      k17 = Atlas.ClientStatCache(Atlas.Modules.ItemPackages.GetCost, { Category = "Eggs", Type = "Ticket", Amount = 1 }, v96)
                      if k17 then
                        _pc = 1138
                      else
                        _pc = 1164
                      end
                    end
                  else
                    v9 = true
                    _pc = 2040
                  end
                end
              end
            end
          else
            if _pc <= 1495 then
              if _pc <= 1418 then
                if _pc <= 1397 then
                  if _pc <= 1377 then
                    if _pc <= 1367 then
                      item = table.insert
                      v6 = v103.stickers
                      i = { name = v2 }
                      v9 = v23[v2]
                      if v9 then
                        _pc = 1365
                      else
                        _pc = 1377
                      end
                    else
                      v9 = false
                      _pc = 1429
                    end
                  else
                    if _pc <= 1380 then
                      Atlas.Utils.HttpRequest({
                        Headers = { ["Content-Type"] = "application/json", ["X-API-Key"] = Atlas.Config.webhook.key },
                        Method = "POST",
                        Url = "https://api.gumtune.net/sticker-index",
                        Body = Atlas.Services.HttpService:JSONEncode(v103),
                      }, "Failed to send sticker index to dashboard:")
                      return
                    else
                      v9 = p1.CosmeticType .. "s"
                      _pc = 1401
                    end
                  end
                else
                  if _pc <= 1413 then
                    if _pc <= 1401 then
                      i.category = v9
                      item(v6, i)
                      _pc = 1413
                    else
                      local _lf = _forStack[#_forStack]
                      local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                      if _gv0 ~= nil then
                        _lf.ctrl = _gv0
                        v2 = _gv0
                        p1 = _gv1
                        _pc = 1367
                      else
                        _pc = 1380
                      end
                    end
                  else
                    v9 = "Hive Stickers"
                    _pc = 2041
                  end
                end
              else
                if _pc <= 1473 then
                  if _pc <= 1441 then
                    if _pc <= 1429 then
                      i.stacked = v9
                      v9 = p1.CosmeticType == "Sticker"
                      if v9 then
                        _pc = 1418
                      else
                        _pc = 1397
                      end
                    else
                      table.remove(_forStack)
                      table.insert(i[string.lower(item6)], { name = v4.Name, stacked = v2 })
                      _pc = 1310
                    end
                  else
                    if _pc <= 1463 then
                      local _lf = _forStack[#_forStack]
                      local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                      if _gv0 ~= nil then
                        _lf.ctrl = _gv0
                        k13 = _gv0
                        v16 = _gv1
                        _pc = 1113
                      else
                        _pc = 1331
                      end
                    else
                      table.remove(_forStack)
                      _pc = 1663
                    end
                  end
                else
                  if _pc <= 1486 then
                    if _pc <= 1483 then
                      table.remove(_forStack)
                      _pc = 1608
                    else
                      table.insert(v15, { stat_name = "+Ability: " .. item9[1], value = 0, modifier = "+" })
                      _pc = 1526
                    end
                  else
                    table.insert(v14, { wax_type = Atlas.Modules.WaxTypes[item8[1]].Name .. " Wax", success = item8[2] })
                    _pc = 1636
                  end
                end
              end
            else
              if _pc <= 1549 then
                if _pc <= 1526 then
                  if _pc <= 1511 then
                    if _pc <= 1504 then
                      v12.potential = v4
                      v12.stats = v15
                      v12.waxes = v14
                      _pc = 1655
                    else
                      v2 = Atlas.ClientStatCache(Atlas.Modules.StatModifiers.Description, item10)
                      v97, v98 = p1.getmodifier(v2, item10.Value, item10.Op)
                      i = table.insert
                      v8 = { hive_bonus = true, stat_name = string.match(v2, "%s(.+)"), value = math.round(v98 * 1000) / 1000, modifier = v97 }
                      i(v15, v8)
                      _pc = 1568
                    end
                  else
                    if _pc <= 1518 then
                      i = Atlas.Modules.BeeStatModsTypes[v20.Stat]
                      v2 = Atlas.ClientStatCache(i.Desc, v20)
                      v97, v98 = p1.getmodifier(v2, v20.Value, i.Op)
                      k = table.insert
                      v = { stat_name = string.match(v2, "%s(.+)"), value = math.round(v98 * 1000) / 1000, modifier = v97 }
                      k(v15, v)
                      _pc = 1579
                    else
                      local _lf = _forStack[#_forStack]
                      local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                      if _gv0 ~= nil then
                        _lf.ctrl = _gv0
                        i9 = _gv0
                        item9 = _gv1
                        _pc = 1486
                      else
                        _pc = 1573
                      end
                    end
                  end
                else
                  if _pc <= 1542 then
                    if _pc <= 1527 then
                      v4 = 5
                      _pc = 2042
                    else
                      table.remove(_forStack)
                      do local _i, _s, _c = ipairs(item); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                      _pc = 1526
                    end
                  else
                    v12.limit = v4
                    v4 = k3 > 5
                    if v4 then
                      _pc = 1527
                    else
                      _pc = 1552
                    end
                  end
                end
              else
                if _pc <= 1575 then
                  if _pc <= 1568 then
                    if _pc <= 1552 then
                      v4 = k3
                      _pc = 1504
                    else
                      local _lf = _forStack[#_forStack]
                      local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                      if _gv0 ~= nil then
                        _lf.ctrl = _gv0
                        i10 = _gv0
                        item10 = _gv1
                        _pc = 1511
                      else
                        _pc = 1483
                      end
                    end
                  else
                    if _pc <= 1573 then
                      table.remove(_forStack)
                      if v4 then
                        _pc = 1575
                      else
                        _pc = 1608
                      end
                    else
                      do local _i, _s, _c = ipairs(v4); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                      _pc = 1568
                    end
                  end
                else
                  if _pc <= 1580 then
                    if _pc <= 1579 then
                      local _lf = _forStack[#_forStack]
                      local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                      if _gv0 ~= nil then
                        _lf.ctrl = _gv0
                        k15 = _gv0
                        v20 = _gv1
                        _pc = 1518
                      else
                        _pc = 1542
                      end
                    else
                      do local _i, _s, _c = ipairs(v19.W); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                      _pc = 1636
                    end
                  else
                    v12.level = v4
                    v4 = k2.EquipLimit
                    if v4 then
                      _pc = 1549
                    else
                      _pc = 1632
                    end
                  end
                end
              end
            end
          end
        else
          if _pc <= 1928 then
            if _pc <= 1711 then
              if _pc <= 1672 then
                if _pc <= 1636 then
                  if _pc <= 1622 then
                    if _pc <= 1608 then
                      v12 = { name = k2.DisplayName }
                      v4 = k2.Requirements.Lvl
                      if v4 then
                        _pc = 1587
                      else
                        _pc = 1622
                      end
                    else
                      v4 = 1
                      _pc = 1587
                    end
                  else
                    if _pc <= 1632 then
                      v4 = 1
                      _pc = 1549
                    else
                      local _lf = _forStack[#_forStack]
                      local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                      if _gv0 ~= nil then
                        _lf.ctrl = _gv0
                        i8 = _gv0
                        item8 = _gv1
                        _pc = 1495
                      else
                        _pc = 1473
                      end
                    end
                  end
                else
                  if _pc <= 1663 then
                    if _pc <= 1655 then
                      local _lf = _forStack[#_forStack]
                      local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                      if _gv0 ~= nil then
                        _lf.ctrl = _gv0
                        k14 = _gv0
                        v19 = _gv1
                        _pc = 1672
                      else
                        _pc = 1055
                      end
                    else
                      do local _i, _s, _c = pairs(v2); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                      _pc = 1579
                    end
                  else
                    k2 = Atlas.Modules.BeequipTypes[v19.T]
                    i10, item10, v86 = Atlas.ClientStatCache(v19.GenerateModifiers, v19)
                    v2 = i10
                    v4 = item10
                    item = v86
                    v14 = {}
                    v15 = {}
                    k3 = math.round(v19.Q * 5 * 1000) / 1000
                    if v19.W then
                      _pc = 1580
                    else
                      _pc = 1663
                    end
                  end
                end
              else
                if _pc <= 1686 then
                  if _pc <= 1683 then
                    if _pc <= 1680 then
                      table.remove(_forStack)
                      _pc = 1211
                    else
                      v2 = true
                      _pc = 1441
                    end
                  else
                    if _pc <= 1685 then
                      v2 = false
                      _pc = 1686
                    else
                      local _lf = _forStack[#_forStack]
                      local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                      if _gv0 ~= nil then
                        _lf.ctrl = _gv0
                        k7 = _gv0
                        v10 = _gv1
                        _pc = 1687
                      else
                        _pc = 1441
                      end
                    end
                  end
                else
                  if _pc <= 1693 then
                    if _pc <= 1687 then
                      if v4.ID ~= v10 then
                        _pc = 1685
                      else
                        _pc = 1683
                      end
                    else
                      table.remove(_forStack)
                      if 0 < #i.book then
                        _pc = 1205
                      else
                        _pc = 1176
                      end
                    end
                  else
                    table.remove(_forStack)
                    if #v103.slots > 0 then
                      _pc = 1105
                    else
                      _pc = 1289
                    end
                  end
                end
              end
            else
              if _pc <= 1846 then
                if _pc <= 1820 then
                  if _pc <= 1761 then
                    if _pc <= 1732 then
                      v8 = nil
                      if v16.Mutas then
                        _pc = 1022
                      else
                        _pc = 1305
                      end
                    else
                      v98 = Atlas.ClientStatCache(Atlas.Modules.BeeMutations, k16, v21)
                      v99, v100 = p1.getmodifier(v98, v21, Atlas.Modules.BeeMutationTypes[k16].Op)
                      v8 = { stat_name = string.match(v98, "%s(.+)"), value = math.round(v100 * 1000) / 1000, modifier = v99 }
                      _pc = 968
                    end
                  else
                    if _pc <= 1770 then
                      table.remove(_forStack)
                      _pc = 1305
                    else
                      v9[k10] = true
                      _pc = 1348
                    end
                  end
                else
                  if _pc <= 1839 then
                    if _pc <= 1823 then
                      local _lf = _forStack[#_forStack]
                      local _gv0 = _lf.iter(_lf.state, _lf.ctrl)
                      if _gv0 ~= nil then
                        _lf.ctrl = _gv0
                        k9 = _gv0
                        _pc = 1142
                      else
                        _pc = 1247
                      end
                    else
                      i = { book = {}, inbox = {} }
                      v2 = {}
                      item6 = v2
                      item6[1] = "Book"
                      item6[2] = "Inbox"
                      do local _i, _s, _c = ipairs(v2); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                      _pc = 1211
                    end
                  else
                    v4 = Atlas.Modules.BlenderRecipes[v8.Recipe]
                    k = { amount = v8.Count, item = v8.Recipe }
                    v12 = math.floor
                    v2 = math.clamp
                    item = v96.PlaytimeAtLoad
                    v6 = v96.OfflineProgressTime
                    if v6 then
                      _pc = 755
                    else
                      _pc = 743
                    end
                  end
                end
              else
                if _pc <= 1895 then
                  if _pc <= 1889 then
                    if _pc <= 1876 then
                      v8 = v96.BlenderState
                      if v8 then
                        _pc = 1846
                      else
                        _pc = 810
                      end
                    else
                      v8 = v4[k17.LastTier]
                      _pc = 2043
                    end
                  else
                    if _pc <= 1892 then
                      v8 = "Junior"
                      _pc = 1902
                    else
                      k2 = { case = {}, storage = {}, inbox = {} }
                      v2 = {}
                      v3 = v2
                      v3[1] = "Case"
                      v3[2] = "Storage"
                      v3[3] = "Inbox"
                      k4, v3, v22 = ipairs(v2)
                      v14 = nil
                      table.insert(_forStack, _prepGenIter(k4, v3, v22))
                      _pc = 1956
                    end
                  end
                else
                  if _pc <= 1917 then
                    if _pc <= 1902 then
                      v6.tier = v8
                      v6.value = math.floor(k17.CurrentAmount)
                      v6.goal = k17.GoalAmount
                      v2(item, v6)
                      _pc = 1928
                    else
                      k = Atlas.ClientStatCache(Atlas.Modules.Badges.GetSets)
                      if k then
                        _pc = 1969
                      else
                        _pc = 1895
                      end
                    end
                  else
                    local _lf = _forStack[#_forStack]
                    local _gv0 = _lf.iter(_lf.state, _lf.ctrl)
                    if _gv0 ~= nil then
                      _lf.ctrl = _gv0
                      k3 = _gv0
                      _pc = 1939
                    else
                      _pc = 1950
                    end
                  end
                end
              end
            end
          else
            if _pc <= 2029 then
              if _pc <= 1979 then
                if _pc <= 1956 then
                  if _pc <= 1939 then
                    if _pc <= 1935 then
                      table.remove(_forStack)
                      _pc = 448
                    else
                      k17 = Atlas.ClientStatCache(Atlas.Modules.Badges.GetSetData, k3, v96)
                      v2 = table.insert
                      item = v99.badges
                      v6 = { name = k3 }
                      v8 = k17.LastTier
                      if v8 then
                        _pc = 1889
                      else
                        _pc = 1892
                      end
                    end
                  else
                    if _pc <= 1950 then
                      table.remove(_forStack)
                      _pc = 1895
                    else
                      local _lf = _forStack[#_forStack]
                      local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                      if _gv0 ~= nil then
                        _lf.ctrl = _gv0
                        k4 = _gv0
                        v3 = _gv1
                        _pc = 482
                      else
                        _pc = 725
                      end
                    end
                  end
                else
                  if _pc <= 1977 then
                    if _pc <= 1969 then
                      v4 = {
                        "Cadet",
                        "Hotshot",
                        "Ace",
                        "Master",
                        "Grandmaster",
                      }
                      do local _i, _s, _c = pairs(k); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                      _pc = 1928
                    else
                      if v8.IsMine then
                        _pc = 708
                      else
                        _pc = 284
                      end
                    end
                  else
                    v2 = table.insert
                    v4 = k2[string.lower(v3)]
                    item = { name = v15.DisplayName }
                    i = v15.Requirements.Lvl
                    if i then
                      _pc = 1986
                    else
                      _pc = 1992
                    end
                  end
                end
              else
                if _pc <= 2023 then
                  if _pc <= 1989 then
                    if _pc <= 1986 then
                      item.level = i
                      i = v15.EquipLimit
                      if i then
                        _pc = 461
                      else
                        _pc = 1989
                      end
                    else
                      i = 1
                      _pc = 461
                    end
                  else
                    if _pc <= 1992 then
                      i = 1
                      _pc = 1986
                    else
                      if Atlas.State.Gates.disconnect then
                        _pc = 81
                      else
                        _pc = 73
                      end
                    end
                  end
                else
                  if _pc <= 2028 then
                    if _pc <= 2027 then
                      return
                    else
                      if v2 then
                        _pc = 253
                      else
                        _pc = 246
                      end
                    end
                  else
                    if i then
                      _pc = 472
                    else
                      _pc = 478
                    end
                  end
                end
              end
            else
              if _pc <= 2036 then
                if _pc <= 2033 then
                  if _pc <= 2031 then
                    if _pc <= 2030 then
                      if item11 then
                        _pc = 538
                      else
                        _pc = 564
                      end
                    else
                      if item11 then
                        _pc = 538
                      else
                        _pc = 595
                      end
                    end
                  else
                    if _pc <= 2032 then
                      if item11 then
                        _pc = 538
                      else
                        _pc = 544
                      end
                    else
                      if item11 then
                        _pc = 538
                      else
                        _pc = 581
                      end
                    end
                  end
                else
                  if _pc <= 2035 then
                    if _pc <= 2034 then
                      if v4 then
                        _pc = 851
                      else
                        _pc = 867
                      end
                    else
                      if item then
                        _pc = 1198
                      else
                        _pc = 992
                      end
                    end
                  else
                    if item then
                      _pc = 1198
                    else
                      _pc = 1196
                    end
                  end
                end
              else
                if _pc <= 2040 then
                  if _pc <= 2038 then
                    if _pc <= 2037 then
                      if item then
                        _pc = 1198
                      else
                        _pc = 986
                      end
                    else
                      if item then
                        _pc = 1202
                      else
                        _pc = 1188
                      end
                    end
                  else
                    if _pc <= 2039 then
                      if v2 then
                        _pc = 1270
                      else
                        _pc = 1263
                      end
                    else
                      if v9 then
                        _pc = 1429
                      else
                        _pc = 1377
                      end
                    end
                  end
                else
                  if _pc <= 2042 then
                    if _pc <= 2041 then
                      if v9 then
                        _pc = 1401
                      else
                        _pc = 1397
                      end
                    else
                      if v4 then
                        _pc = 1504
                      else
                        _pc = 1552
                      end
                    end
                  else
                    if v8 then
                      _pc = 1902
                    else
                      _pc = 1892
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
  Atlas.Webhooks.sendgraph = function(p1, p2)
    local v4, v5, now, i, item, k, v, v12, k2, v2, k3, v17
    local v18, i2, item2, v25, v26, v28, v30
    if Atlas.State.Gates.disconnect then
      return
    else
      if not (Atlas.Config.webhook.graph and Atlas.Config.webhook.graphurl ~= "") then
        if Atlas.Config.webhook.dashboard then
          if Atlas.Config.webhook.key == "" then
            return
          end
        else
          return
        end
      end
      v30 = p1.graph
      v4 = Atlas.Player.LocalPlayer.CoreStats.Honey.Value
      if not v30.honey_values["0"] then
        v30.honey_values["0"] = v4
      end
      if not v30.status_changes["0"] then
        v30.status_changes["0"] = 3
      end
      v5 = os.time()
      now = p1.start
      if not now then
        now = os.time()
      end
      v18 = v5 - now
      i2 = v4 - Atlas.State.SessionStartHoney
      v5 = v4 - v30.honey_values["0"]
      now = Atlas.State.Gates.honey_earned
      if not now then
        now = 0
      end
      item2 = v5 > now
      if Atlas.State.Gates.honey_average then
        v5 = i2 / v18 * 3600 - Atlas.State.Gates.honey_average
        if not v5 then
          v5 = 0
        end
      else
        v5 = 0
      end
      if v5 ~= 0 then
        if 0 < v5 then
          v25 = "(+" .. math.floor(v5 * 100 / math.abs(Atlas.State.Gates.honey_average)) .. "%)"
          if not v25 then
            v25 = "(" .. math.floor(v5 * 100 / math.abs(Atlas.State.Gates.honey_average)) .. "%)"
          end
        else
          v25 = "(" .. math.floor(v5 * 100 / math.abs(Atlas.State.Gates.honey_average)) .. "%)"
        end
      else
        v25 = "(+0%)"
      end
      Atlas.State.Gates.honey_earned = v4 - v30.honey_values["0"]
      Atlas.State.Gates.honey_average = i2 / v18 * 3600
      v26 = {}
      v5 = (Atlas.Features and Atlas.Features.GetActivePlanters) and Atlas.Features.GetActivePlanters()
        or Atlas.Runtime.getUpvalue(Atlas.GameModules.CheckNearbyPlanters, 1)
      for v4, v5 in ipairs(type(v5) == "table" and v5 or {}) do
        if v5.IsMine then
          i, item = Atlas.Movement.RawHelper(v5.Pos)
          k3 = i
          v17 = item
          if k3 then
            v2 = {}
            item = v2
            item[1] = "Comforting"
            item[2] = "Motivating"
            item[3] = "Satisfying"
            item[4] = "Refreshing"
            item[5] = "Invigorating"
            for i, item in ipairs(v2) do
              if table.find(Atlas.State.PlanterData[string.lower(item)], k3) then
                v17 = item
              else
                continue
              end
              break
            end
            v12 = table.insert
            k2 = { name = v5.PotModel.Name, field = k3 }
            if not v17 then
              v17 = "Unknown"
            end
            k2.nectar = v17
            k2.time = string.gsub(Atlas.State.PlanterData.timer(v5), " left", "")
            v12(v26, k2)
          end
        end
      end
      i = {
        time = os.time(),
        status_changes = v30.status_changes,
        honey_12h = v30.honey_12h,
        honey_values = v30.honey_values,
        backpack_values = v30.backpack_values,
        static_buff_values = v30.static_buff_values,
        buff_values = v30.buff_values,
        gatherTime = v30.gatherTime,
        convertTime = v30.convertTime,
        otherTime = v30.otherTime,
        hourGatherTime = v30.hourGatherTime,
        hourConvertTime = v30.hourConvertTime,
        hourOtherTime = v30.hourOtherTime,
        session_total = i2,
        session_time = v18,
        hour_increase = item2,
        honey_change = v25,
        honey_earned = Atlas.State.Gates.honey_earned,
        honey_average = Atlas.State.Gates.honey_average,
        planters = v26,
        statsold = p1.statsold,
        stats = p1.stats,
      }
      v4 = {}
      v = v4
      v[1] = "scorchingstar"
      v[2] = "gummystar"
      k, v, v12 = ipairs(v4)
      now = "popstar"
      for k, v in k, v, v12 do
        v5 = i.buff_values[v]
        if v5 then
          for k2, v2 in pairs(v5) do
            if 0 < v2 then
              now = v
            else
              continue
            end
            break
          end
          if now == "popstar" then
            continue
          end
        else
          continue
        end
        break
      end
      if now ~= "scorchingstar" then
        if now ~= "gummystar" then
          i.buff_values.scorchingstar = nil
          i.buff_values.gummystar = nil
        else
          i.buff_values.popstar = nil
          i.buff_values.scorchingstar = nil
        end
      else
        i.buff_values.popstar = nil
        i.buff_values.gummystar = nil
      end
      i.passive = now
      now = {}
      for k3 in pairs(i.status_changes) do
        table.insert(now, tonumber(k3))
      end
      table.sort(now)
      for i2, item2 in ipairs(now) do
        v4 = i.status_changes[tostring(item2)]
        v5 = now[i2 + 1]
        if v5 then
          if v4 ~= 1 then
            if v4 ~= 2 then
              i.hourOtherTime = i.hourOtherTime + (v5 - item2)
              i.otherTime = i.otherTime + (v5 - item2)
            else
              i.hourConvertTime = i.hourConvertTime + (v5 - item2)
              i.convertTime = i.convertTime + (v5 - item2)
            end
          else
            i.hourGatherTime = i.hourGatherTime + (v5 - item2)
            i.gatherTime = i.gatherTime + (v5 - item2)
          end
        else
          v5 = 3600
          if v4 ~= 1 then
            if v4 ~= 2 then
              i.hourOtherTime = i.hourOtherTime + (v5 - item2)
              i.otherTime = i.otherTime + (v5 - item2)
            else
              i.hourConvertTime = i.hourConvertTime + (v5 - item2)
              i.convertTime = i.convertTime + (v5 - item2)
            end
          else
            i.hourGatherTime = i.hourGatherTime + (v5 - item2)
            i.gatherTime = i.gatherTime + (v5 - item2)
          end
        end
      end
      if p2 then
        v30.hourGatherTime = i.hourGatherTime
        v30.hourConvertTime = i.hourConvertTime
        v30.hourOtherTime = i.hourOtherTime
        v30.gatherTime = i.gatherTime
        v30.convertTime = i.convertTime
        v30.otherTime = i.otherTime
      end
      if Atlas.Config.webhook.graph and Atlas.Config.webhook.graphurl ~= "" then
        if Atlas.Net.MainSocket then
          v28 = (function(_c2_1)
            return function()
              Atlas.Net.MainSocket:Send(Atlas.Services.HttpService:JSONEncode({ type = "graph_image", test = not p2, data = _c2_1 }))
              return
            end
          end)(i)
          Atlas.ThreadManager:Add("graphsend", v28)
        else
          Atlas.UI.Console.error("Failed to get graph image: Not connected to websocket")
        end
      end
      if Atlas.Config.webhook.dashboard and Atlas.Config.webhook.key ~= "" and Atlas.State.Gates.dashboard then
        v28 = (function(_c2_1)
          return function()
            local i, item, k, v, k2, v2
            if not _c2_1.statsold then
              _c2_1.statsold = _c2_1.stats
            end
            _c2_1.buff_values = Atlas.Utils.DeepCopy(_c2_1.buff_values)
            _c2_1.roblox_account_id = tostring(Atlas.Player.LocalPlayer.UserId)
            _c2_1.honey_12h = {}
            if next(v30.field) then
              _c2_1.field = v30.field
            end
            if not next(_c2_1.static_buff_values) then
              v2 = {}
              item = v2
              item[1] = "Comforting"
              item[2] = "Motivating"
              item[3] = "Satisfying"
              item[4] = "Refreshing"
              item[5] = "Invigorating"
              for i, item in ipairs(v2) do
                _c2_1.static_buff_values[string.lower(item)] = 0
              end
            end
            for k, v in pairs(v30.buff_values2) do
              _c2_1.buff_values[k] = v
            end
            for k2, v2 in pairs(_c2_1.buff_values) do
              if not next(v2) then
                _c2_1.buff_values[k2] = nil
              end
            end
            Atlas.Utils.HttpRequest({
              Headers = { ["Content-Type"] = "application/json", ["X-API-Key"] = Atlas.Config.webhook.key },
              Method = "POST",
              Url = "https://api.gumtune.net/graph",
              Body = Atlas.Services.HttpService:JSONEncode(_c2_1),
            }, "Failed to send graph to dashboard:")
            return
          end
        end)(i)
        Atlas.ThreadManager:Add("graphsend2", v28)
      end
      return
    end
  end
  Atlas.Webhooks.graphtask = function(p1, p2)
    local k, v37
    if p2 then
      if Atlas.ThreadManager:Get("graph") then
        if p2 then
          return
        end
      else
        Atlas.TaskManager.tasks.graphstatus1 = true
        Atlas.TaskManager.tasks.graphstatus2 = true
        p1.graph = Atlas.Utils.DeepCopy(p1.default_graph)
        for k in pairs(p1.stats) do
          p1.stats[k] = 0
        end
        v37 = function()
          local v2, k2, v, v5, v7, v3, v9, k3, v4, k4, v6, i
          local item, i2, item2, k5, v8, v28, v30, v31
          local _forStack = {}
          local _pc = 38
          while _pc do
            if _pc <= 407 then
              if _pc <= 266 then
                if _pc <= 208 then
                  if _pc <= 180 then
                    if _pc <= 175 then
                      if _pc <= 144 then
                        if _pc <= 38 then
                          p1.hourstart = os.time()
                          p1.start = os.time()
                          v28 = -1
                          _pc = 597
                        else
                          v3 = Atlas.ClientStatCache
                          v9 = Atlas.GameModules.BuffTile.GetBuffInfo
                          v2 = p1.buff_map[k2]
                          if v2 then
                            _pc = 516
                          else
                            _pc = 577
                          end
                        end
                      else
                        local _lf = _forStack[#_forStack]
                        _lf.cur = _lf.cur + _lf.step
                        if (if _lf.step <= 0 then _lf.cur >= _lf.lim else _lf.cur <= _lf.lim) then
                          v2 = _lf.cur
                          _pc = 556
                        else
                          _pc = 176
                        end
                      end
                    else
                      if _pc <= 176 then
                        table.remove(_forStack)
                        v28 = v30
                        _pc = 197
                      else
                        k5 = Atlas.ClientStatCache(Atlas.GameModules.BuffTile.GetBuffTile, "Flame Heat")
                        if k5 then
                          _pc = 229
                        else
                          _pc = 226
                        end
                      end
                    end
                  else
                    if _pc <= 197 then
                      if _pc <= 195 then
                        if _pc <= 190 then
                          do local _i, _s, _c = ipairs(Atlas.State.WorldObjects.morphs); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                          _pc = 512
                        else
                          if k3 ~= "flameheat" then
                            _pc = 423
                          else
                            _pc = 180
                          end
                        end
                      else
                        v31.honey_12h["180"] = v7
                        i = tostring(math.floor(v5 / 6))
                        do local _i, _s, _c = pairs(v31.buff_values); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                        _pc = 531
                      end
                    else
                      if _pc <= 207 then
                        local _lf = _forStack[#_forStack]
                        local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                        if _gv0 ~= nil then
                          _lf.ctrl = _gv0
                          k3 = _gv0
                          v4 = _gv1
                          _pc = 495
                        else
                          _pc = 251
                        end
                      else
                        v2 = string.gsub(k3, "^%l", string.upper)
                        _pc = 490
                      end
                    end
                  end
                else
                  if _pc <= 229 then
                    if _pc <= 222 then
                      if _pc <= 220 then
                        if _pc <= 218 then
                          table.insert(_forStack, { kind = "num", cur = 1 - 1, lim = 180, step = 1 })
                          _pc = 175
                        else
                          if k2 ~= "bear" then
                            _pc = 144
                          else
                            _pc = 190
                          end
                        end
                      else
                        if k2 ~= "guiding" then
                          _pc = 220
                        else
                          _pc = 430
                        end
                      end
                    else
                      if _pc <= 226 then
                        k5 = nil
                        _pc = 238
                      else
                        k5 = Atlas.ClientStatCache(Atlas.Modules.StatModifiers.ResolveModValue, k5.ScalingMod)
                        _pc = 598
                      end
                    end
                  else
                    if _pc <= 248 then
                      if _pc <= 238 then
                        v4[i] = k5
                        _pc = 207
                      else
                        v8 = nil
                        _pc = 438
                      end
                    else
                      if _pc <= 251 then
                        table.remove(_forStack)
                        v2 = {}
                        item = v2
                        item[1] = "clock"
                        item[2] = "blessing"
                        item[3] = "bloat"
                        item[4] = "tideblessing"
                        item[5] = "mondo"
                        do local _i, _s, _c = ipairs(v2); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                        _pc = 303
                      else
                        v2 = Atlas.State.Gates.inventory.Ticket
                        if v2 then
                          _pc = 269
                        else
                          _pc = 388
                        end
                      end
                    end
                  end
                end
              else
                if _pc <= 327 then
                  if _pc <= 298 then
                    if _pc <= 288 then
                      if _pc <= 281 then
                        if _pc <= 269 then
                          p1.stats["Collected Tickets"] = item2 - v2
                          p1:sendgraph(true)
                          p1.hourstart = os.time()
                          p1.statsold = {}
                          do local _i, _s, _c = pairs(p1.stats); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                          _pc = 364
                        else
                          k2 = nil
                          _pc = 386
                        end
                      else
                        k2[v] = v2
                        _pc = 319
                      end
                    else
                      if _pc <= 290 then
                        v2 = math.floor(v2.Bar.Size.Y.Scale * 100)
                        _pc = 599
                      else
                        task.wait(1)
                        _pc = 597
                      end
                    end
                  else
                    if _pc <= 319 then
                      if _pc <= 304 then
                        if _pc <= 303 then
                          local _lf = _forStack[#_forStack]
                          local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                          if _gv0 ~= nil then
                            _lf.ctrl = _gv0
                            i = _gv0
                            item = _gv1
                            _pc = 338
                          else
                            _pc = 409
                          end
                        else
                          k2 = v31.static_buff_values
                          v = string.lower(item2)
                          if v2 then
                            _pc = 290
                          else
                            _pc = 335
                          end
                        end
                      else
                        local _lf = _forStack[#_forStack]
                        local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                        if _gv0 ~= nil then
                          _lf.ctrl = _gv0
                          i2 = _gv0
                          item2 = _gv1
                          _pc = 320
                        else
                          _pc = 420
                        end
                      end
                    else
                      if _pc <= 320 then
                        v2 = Atlas.ClientStatCache(Atlas.GameModules.BuffTile.GetBuffTile, item2 .. " Nectar")
                        if v2 then
                          _pc = 327
                        else
                          _pc = 304
                        end
                      else
                        v2 = v2.Obj:FindFirstChild("BG")
                        _pc = 304
                      end
                    end
                  end
                else
                  if _pc <= 372 then
                    if _pc <= 361 then
                      if _pc <= 338 then
                        if _pc <= 335 then
                          v2 = nil
                          _pc = 288
                        else
                          v2, k2 = Atlas.ClientStatCache(Atlas.GameModules.BuffTile.GetBuffInfo, p1.buff_map[item])
                          v2 = v31.static_buff_values
                          if k2 then
                            _pc = 386
                          else
                            _pc = 281
                          end
                        end
                      else
                        p1.statsold[k5] = v8
                        _pc = 364
                      end
                    else
                      if _pc <= 364 then
                        local _lf = _forStack[#_forStack]
                        local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                        if _gv0 ~= nil then
                          _lf.ctrl = _gv0
                          k5 = _gv0
                          v8 = _gv1
                          _pc = 361
                        else
                          _pc = 372
                        end
                      else
                        table.remove(_forStack)
                        v2 = Atlas.Utils.DeepCopy(p1.default_graph)
                        v2.honey_12h = v31.honey_12h
                        v2.gatherTime = v31.gatherTime
                        v2.convertTime = v31.convertTime
                        v2.otherTime = v31.otherTime
                        p1.graph = v2
                        v28 = -1
                        _pc = 597
                      end
                    end
                  else
                    if _pc <= 388 then
                      if _pc <= 386 then
                        v2[item] = k2
                        _pc = 303
                      else
                        v2 = 0
                        _pc = 269
                      end
                    else
                      if _pc <= 391 then
                        item2 = 0
                        _pc = 266
                      else
                        item2 = Atlas.ClientStatCache(Atlas.GameModules.ClientStatCache.Get, nil, { "Eggs", "Ticket" })
                        if item2 then
                          _pc = 266
                        else
                          _pc = 391
                        end
                      end
                    end
                  end
                end
              end
            else
              if _pc <= 495 then
                if _pc <= 454 then
                  if _pc <= 432 then
                    if _pc <= 423 then
                      if _pc <= 420 then
                        if _pc <= 409 then
                          table.remove(_forStack)
                          v2 = {}
                          item2 = v2
                          item2[1] = "Comforting"
                          item2[2] = "Motivating"
                          item2[3] = "Satisfying"
                          item2[4] = "Refreshing"
                          item2[5] = "Invigorating"
                          do local _i, _s, _c = ipairs(v2); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                          _pc = 319
                        else
                          table.remove(_forStack)
                          if 59 < v30 then
                            _pc = 407
                          else
                            _pc = 298
                          end
                        end
                      else
                        v = Atlas.ClientStatCache
                        v5 = Atlas.GameModules.BuffTile.GetBuffInfo
                        v2 = p1.buff_map[k3]
                        if v2 then
                          _pc = 490
                        else
                          _pc = 208
                        end
                      end
                    else
                      if _pc <= 430 then
                        k5, v8 = Atlas.ClientStatCache(Atlas.GameModules.BuffTile.GetBuffInfo, "Guiding Star Aura")
                        if v8 then
                          _pc = 438
                        else
                          _pc = 525
                        end
                      else
                        table.remove(_forStack)
                        do local _i, _s, _c = pairs(v31.buff_values2); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                        _pc = 207
                      end
                    end
                  else
                    if _pc <= 450 then
                      if _pc <= 441 then
                        if _pc <= 438 then
                          v[i] = v8
                          _pc = 531
                        else
                          v2 = 100
                          _pc = 532
                        end
                      else
                        v2 = nil
                        _pc = 481
                      end
                    else
                      if _pc <= 453 then
                        v3 = nil
                        _pc = 454
                      else
                        local _lf = _forStack[#_forStack]
                        local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                        if _gv0 ~= nil then
                          _lf.ctrl = _gv0
                          k4 = _gv0
                          v6 = _gv1
                          _pc = 460
                        else
                          _pc = 471
                        end
                      end
                    end
                  end
                else
                  if _pc <= 481 then
                    if _pc <= 469 then
                      if _pc <= 460 then
                        if _pc <= 458 then
                          v2 = string.gsub(v6.BalloonBody.GuiAttach.Gui.Bar.TextLabel.Text, ",", "")
                          v2 = tonumber(v2)
                          if v2 then
                            _pc = 481
                          else
                            _pc = 450
                          end
                        else
                          if v6.BalloonRoot.Position.X ~= Atlas.Player.LocalPlayer.SpawnPos.Value.Position.X then
                            _pc = 453
                          else
                            _pc = 458
                          end
                        end
                      else
                        v4[i] = nil
                        _pc = 207
                      end
                    else
                      if _pc <= 471 then
                        table.remove(_forStack)
                        if v3 then
                          _pc = 207
                        else
                          _pc = 469
                        end
                      else
                        v4[i] = v2
                        v3 = true
                        _pc = 471
                      end
                    end
                  else
                    if _pc <= 487 then
                      if _pc <= 485 then
                        v4[i] = item2
                        _pc = 207
                      else
                        item2 = nil
                        _pc = 485
                      end
                    else
                      if _pc <= 490 then
                        i2, item2 = v(v5, v2)
                        if item2 then
                          _pc = 485
                        else
                          _pc = 487
                        end
                      else
                        if k3 ~= "balloonpollen" then
                          _pc = 195
                        else
                          _pc = 496
                        end
                      end
                    end
                  end
                end
              else
                if _pc <= 523 then
                  if _pc <= 510 then
                    if _pc <= 500 then
                      if _pc <= 498 then
                        if _pc <= 496 then
                          v2 = table.pack(workspace.Balloons.HiveBalloons:GetChildren())
                          do local _i, _s, _c = ipairs(table.unpack(v2, 1, v2.n)); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                          _pc = 453
                        else
                          table.remove(_forStack)
                          if v2 then
                            _pc = 510
                          else
                            _pc = 507
                          end
                        end
                      else
                        k3, v4 = Atlas.ClientStatCache(Atlas.GameModules.BuffTile.GetBuffInfo, v3)
                        v2 = v4
                        if v2 then
                          _pc = 498
                        else
                          _pc = 512
                        end
                      end
                    else
                      if _pc <= 507 then
                        v2 = nil
                        _pc = 510
                      else
                        v[i] = v2
                        _pc = 531
                      end
                    end
                  else
                    if _pc <= 516 then
                      if _pc <= 513 then
                        if _pc <= 512 then
                          v2 = nil
                          _pc = 513
                        else
                          local _lf = _forStack[#_forStack]
                          local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                          if _gv0 ~= nil then
                            _lf.ctrl = _gv0
                            v7 = _gv0
                            v3 = _gv1
                            _pc = 500
                          else
                            _pc = 498
                          end
                        end
                      else
                        i2, item2 = v3(v9, v2)
                        if item2 then
                          _pc = 523
                        else
                          _pc = 520
                        end
                      end
                    else
                      if _pc <= 520 then
                        item2 = nil
                        _pc = 523
                      else
                        v[i] = item2
                        _pc = 531
                      end
                    end
                  end
                else
                  if _pc <= 577 then
                    if _pc <= 532 then
                      if _pc <= 531 then
                        if _pc <= 525 then
                          k5, v8 = Atlas.ClientStatCache(Atlas.GameModules.BuffTile.GetBuffInfo, "Guiding Star Aura+")
                          _pc = 600
                        else
                          local _lf = _forStack[#_forStack]
                          local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                          if _gv0 ~= nil then
                            _lf.ctrl = _gv0
                            k2 = _gv0
                            v = _gv1
                            _pc = 222
                          else
                            _pc = 432
                          end
                        end
                      else
                        v31.honey_values[tostring(v30)] = v7
                        v31.backpack_values[tostring(v5)] = v2
                        if math.floor(v28 / 4) < math.floor(v30 / 4) then
                          _pc = 218
                        else
                          _pc = 197
                        end
                      end
                    else
                      if _pc <= 556 then
                        v31.honey_12h[tostring(v2 - 1)] = v31.honey_12h[tostring(v2)]
                        _pc = 175
                      else
                        v2 = string.gsub(k2, "^%l", string.upper)
                        _pc = 516
                      end
                    end
                  else
                    if _pc <= 598 then
                      if _pc <= 597 then
                        v5 = os.time() - p1.hourstart
                        v30 = math.floor(v5 / 60)
                        v31 = p1.graph
                        v7 = Atlas.Player.LocalPlayer.CoreStats.Honey.Value
                        v2 = math.floor(Atlas.Player.LocalPlayer.CoreStats.Pollen.Value / Atlas.Player.LocalPlayer.CoreStats.Capacity.Value * 100)
                        if 100 < v2 then
                          _pc = 441
                        else
                          _pc = 532
                        end
                      else
                        if k5 then
                          _pc = 238
                        else
                          _pc = 226
                        end
                      end
                    else
                      if _pc <= 599 then
                        if v2 then
                          _pc = 288
                        else
                          _pc = 335
                        end
                      else
                        if v8 then
                          _pc = 438
                        else
                          _pc = 248
                        end
                      end
                    end
                  end
                end
              end
            end
          end
        end
        Atlas.ThreadManager:Add("graph", v37)
        return
      end
    end
    if not (Atlas.Config.webhook.graph or Atlas.Config.webhook.dashboard) then
      Atlas.TaskManager.tasks.graphstatus1 = nil
      Atlas.TaskManager.tasks.graphstatus2 = nil
      Atlas.ThreadManager:Cancel("graph")
    end
    return
  end
  return
end
