-- ============================================================================
-- Atlas BSS :: features/webhooks.lua
-- Discord webhooks, inventory/honey reports, WebSocket client & Gumtune dashboard integration
-- ============================================================================

return function(Atlas)
  local MAX_WEBHOOK_URL_LEN = 2048
  local MAX_API_KEY_LEN = 256
  local RATE_LIMIT_WINDOW_SEC = 5
  local RATE_LIMIT_MAX_REQUESTS = 5
  local DISCORD_HOSTS = {
    ["discord.com"] = true,
    ["discordapp.com"] = true,
    ["ptb.discord.com"] = true,
    ["canary.discord.com"] = true,
  }
  local NECTAR_NAMES = {
    "Comforting",
    "Motivating",
    "Satisfying",
    "Refreshing",
    "Invigorating",
  }
  local BADGE_TIERS = {
    "Cadet",
    "Hotshot",
    "Ace",
    "Master",
    "Grandmaster",
  }
  local DRIVE_NAMES = {
    "Red Drive",
    "White Drive",
    "Blue Drive",
    "Glitched Drive",
  }
  local STATIC_BUFF_KEYS = {
    "clock",
    "blessing",
    "bloat",
    "tideblessing",
    "mondo",
  }

  local _rateTimestamps = {}
  local _sendingHoney = false
  local _sendingDashboard = false
  local _sendingGraph = false

  local function trimString(s)
    if type(s) ~= "string" then
      return ""
    end
    return string.match(s, "^%s*(.-)%s*$") or ""
  end

  local function safeExecutorName()
    if type(identifyexecutor) == "function" then
      local ok, name = pcall(identifyexecutor)
      if ok and type(name) == "string" and name ~= "" then
        return name
      end
    end
    return "Executor"
  end

  local function safeJsonEncode(tbl)
    local http = Atlas.Services and Atlas.Services.HttpService
    if not http or type(http.JSONEncode) ~= "function" then
      return nil, "HttpService.JSONEncode unavailable"
    end
    local ok, encoded = pcall(http.JSONEncode, http, tbl)
    if ok and type(encoded) == "string" then
      return encoded, nil
    end
    return nil, tostring(encoded)
  end

  local function safeJsonDecode(raw)
    if type(raw) ~= "string" or raw == "" then
      return nil, "empty JSON input"
    end
    local http = Atlas.Services and Atlas.Services.HttpService
    if not http or type(http.JSONDecode) ~= "function" then
      return nil, "HttpService.JSONDecode unavailable"
    end
    local ok, decoded = pcall(http.JSONDecode, http, raw)
    if ok then
      return decoded, nil
    end
    return nil, tostring(decoded)
  end

  local function safeCallStat(fn, ...)
    if type(fn) ~= "function" then
      return false, nil
    end
    if type(Atlas.ClientStatCache) == "function" then
      return pcall(Atlas.ClientStatCache, fn, ...)
    end
    return pcall(fn, ...)
  end

  local function safeConsoleError(...)
    if Atlas.UI and Atlas.UI.Console and type(Atlas.UI.Console.error) == "function" then
      pcall(Atlas.UI.Console.error, ...)
    end
  end

  local function safeConsoleWarn(...)
    if Atlas.UI and Atlas.UI.Console and type(Atlas.UI.Console.warn) == "function" then
      pcall(Atlas.UI.Console.warn, ...)
    end
  end

  local function safeConsoleLog(...)
    if Atlas.UI and Atlas.UI.Console and type(Atlas.UI.Console.log) == "function" then
      pcall(Atlas.UI.Console.log, ...)
    end
  end

  local function isScreenGuiAlive()
    return Atlas.UI ~= nil and Atlas.UI.ScreenGui ~= nil and Atlas.UI.ScreenGui.Parent ~= nil
  end

  local function getFiniteNumber(val, fallback)
    if type(val) == "number" and val == val and val ~= math.huge and val ~= -math.huge then
      return val
    end
    return fallback or 0
  end

  local function redactSecrets(msg)
    local s = tostring(msg or "")
    s = string.gsub(s, "([?&]api_key=)[^&%s]+", "%1[REDACTED]")
    s = string.gsub(s, "(https?://[^/%s]+/api/webhooks/%d+/)[^/%s?&]+", "%1[REDACTED]")
    local cfgKey = Atlas.Config and Atlas.Config.webhook and Atlas.Config.webhook.key
    if type(cfgKey) == "string" and #cfgKey >= 4 then
      local escaped = string.gsub(cfgKey, "([%^%$%(%)%%%.%[%]%*%+%-%?])", "%%%1")
      s = string.gsub(s, escaped, "[REDACTED]")
    end
    return s
  end

  local function isBlockedHost(host)
    if type(host) ~= "string" or host == "" then
      return true
    end
    -- Reject IPv6 brackets, invalid characters, consecutive/leading/trailing dots or hyphens
    if string.find(host, "[", 1, true) or string.find(host, "]", 1, true) then
      return true
    end
    if not string.match(host, "^[a-z0-9%.%-]+$") then
      return true
    end
    if string.sub(host, 1, 1) == "." or string.sub(host, -1) == "." or string.find(host, "..", 1, true) then
      return true
    end
    if string.sub(host, 1, 1) == "-" or string.sub(host, -1) == "-" then
      return true
    end
    -- Must be an FQDN with at least one dot (blocks localhost, metadata, bare hostnames, decimal/hex integer IPs)
    if not string.find(host, ".", 1, true) then
      return true
    end
    -- Block local/internal domains and DNS metadata aliases
    if host == "localhost"
      or string.sub(host, -10) == ".localhost"
      or string.sub(host, -6) == ".local"
      or string.sub(host, -9) == ".internal"
      or string.sub(host, -4) == ".lan"
      or string.sub(host, -5) == ".arpa"
      or host == "metadata.goog" then
      return true
    end
    -- Block raw numeric/octal/hex IPv4 literals (TLD must be alphabetic, >= 2 chars)
    local tld = string.match(host, "%.([^%.]+)$")
    if not tld or #tld < 2 or not string.match(tld, "^[a-z]+$") then
      return true
    end
    -- Explicitly verify no dotted-quad private/loopback/link-local IP slipped through
    local a, b, c, d = string.match(host, "^(%d+)%.(%d+)%.(%d+)%.(%d+)$")
    if a then
      local oa, ob, oc, od = tonumber(a), tonumber(b), tonumber(c), tonumber(d)
      if not oa or not ob or not oc or not od or oa > 255 or ob > 255 or oc > 255 or od > 255 then
        return true
      end
      if oa == 0 or oa == 10 or oa == 127 or oa >= 224
        or (oa == 169 and ob == 254)
        or (oa == 172 and ob >= 16 and ob <= 31)
        or (oa == 192 and ob == 168)
        or (oa == 100 and ob >= 64 and ob <= 127) then
        return true
      end
      return true
    end
    return false
  end

  local function validateWebhookUrl(url)
    if type(url) ~= "string" then
      return false, "Webhook URL is missing"
    end
    local cleaned = trimString(url)
    if cleaned == "" then
      return false, "Webhook URL is empty"
    end
    if #cleaned > MAX_WEBHOOK_URL_LEN then
      return false, "Webhook URL exceeds maximum length"
    end
    if string.find(cleaned, "[%c%s]") then
      return false, "Webhook URL contains whitespace or control characters"
    end
    local scheme, rest = string.match(cleaned, "^([Hh][Tt][Tt][Pp][Ss])://(.+)$")
    if not scheme or not rest then
      return false, "Webhook URL must use https://"
    end
    local normalized = "https://" .. rest
    local authority, pathAndQuery = string.match(rest, "^([^/%?#]+)(.*)$")
    if not authority or authority == "" then
      return false, "Webhook URL missing host"
    end
    if string.find(authority, "@", 1, true) or string.find(authority, "\\", 1, true) then
      return false, "Webhook URL authority contains forbidden characters"
    end
    local host, portStr = string.match(authority, "^([^:]+):(.*)$")
    if host then
      local port = tonumber(portStr)
      if not port or portStr ~= tostring(math.floor(port)) or port < 1 or port > 65535 then
        return false, "Webhook URL has invalid port"
      end
    else
      host = authority
    end
    host = string.lower(host)
    if isBlockedHost(host) then
      return false, "Webhook URL host is blocked or not a public domain"
    end
    if string.find(pathAndQuery or "", "://", 1, true) then
      return false, "Webhook URL path must not contain nested URL scheme"
    end
    if DISCORD_HOSTS[host] then
      if portStr and portStr ~= "443" then
        return false, "Discord webhook URL must use standard HTTPS port"
      end
      if not string.match(pathAndQuery or "", "^/api/webhooks/%d+/[%w_%-]+") then
        return false, "Discord webhook URL must match /api/webhooks/<id>/<token>"
      end
    end
    return true, normalized
  end

  Atlas.Webhooks = Atlas.Webhooks or {}
  Atlas.Webhooks.ValidateWebhookUrl = validateWebhookUrl

  local function validateApiKey(key)
    if type(key) ~= "string" then
      return false, "API key is missing"
    end
    local cleaned = trimString(key)
    if cleaned == "" then
      return false, "API key is empty"
    end
    if #cleaned > MAX_API_KEY_LEN then
      return false, "API key exceeds maximum length"
    end
    if string.find(cleaned, "[%c%s&?#/\\:]") then
      return false, "API key contains invalid characters"
    end
    return true, cleaned
  end

  local function validateWsUrl(url)
    if type(url) ~= "string" then
      return false, "WebSocket URL is missing"
    end
    local cleaned = trimString(url)
    if cleaned == "" or #cleaned > MAX_WEBHOOK_URL_LEN or string.find(cleaned, "[%c%s]") then
      return false, "WebSocket URL is invalid"
    end
    local scheme = string.match(cleaned, "^([Ww][Ss][Ss]?)://")
    if not scheme then
      return false, "WebSocket URL must use ws:// or wss://"
    end
    return true, cleaned
  end

  local function acquireRateSlot()
    local now = os.clock()
    local writeIdx = 1
    for i = 1, #_rateTimestamps do
      if now - _rateTimestamps[i] < RATE_LIMIT_WINDOW_SEC then
        _rateTimestamps[writeIdx] = _rateTimestamps[i]
        writeIdx = writeIdx + 1
      end
    end
    for i = writeIdx, #_rateTimestamps do
      _rateTimestamps[i] = nil
    end
    if #_rateTimestamps >= RATE_LIMIT_MAX_REQUESTS then
      return false
    end
    table.insert(_rateTimestamps, now)
    return true
  end

  local function safeWsSend(sock, payload)
    if not sock then
      return false
    end
    local data = payload
    if type(payload) == "table" then
      local encoded, encErr = safeJsonEncode(payload)
      if not encoded then
        safeConsoleWarn("WebSocket JSON encode failed:", redactSecrets(encErr))
        return false
      end
      data = encoded
    end
    if type(data) ~= "string" then
      return false
    end
    local ok, err = pcall(function()
      sock:Send(data)
    end)
    if not ok then
      safeConsoleWarn("WebSocket send failed:", redactSecrets(err))
      return false
    end
    return true
  end

  local function safeHttpPost(url, headers, bodyObj, errLabel, checkRate)
    if checkRate and not acquireRateSlot() then
      safeConsoleWarn("Webhook rate limit reached; dropping request")
      return nil
    end
    local bodyStr = bodyObj
    if type(bodyObj) == "table" then
      local encoded, encErr = safeJsonEncode(bodyObj)
      if not encoded then
        safeConsoleError(errLabel or "HTTP JSON encode failed:", redactSecrets(encErr))
        return nil
      end
      bodyStr = encoded
    end
    if not (Atlas.Utils and type(Atlas.Utils.HttpRequest) == "function") then
      return nil
    end
    return Atlas.Utils.HttpRequest({
      Method = "POST",
      Url = url,
      Headers = headers,
      Body = bodyStr,
    }, errLabel)
  end

  local function getCoreStatValue(statName)
    local lp = Atlas.Player and Atlas.Player.LocalPlayer
    local cs = lp and lp:FindFirstChild("CoreStats")
    local stat = cs and cs:FindFirstChild(statName)
    if stat and type(stat.Value) == "number" then
      return getFiniteNumber(stat.Value, 0)
    end
    return 0
  end

  local function getMeterLabelText(meterName)
    local lp = Atlas.Player and Atlas.Player.LocalPlayer
    local pg = lp and lp:FindFirstChild("PlayerGui")
    local sg = pg and pg:FindFirstChild("ScreenGui")
    local hud = sg and sg:FindFirstChild("MeterHUD")
    local meter = hud and hud:FindFirstChild(meterName)
    local bar = meter and meter:FindFirstChild("Bar")
    local lbl = bar and bar:FindFirstChild("PerSecLabel")
    if lbl and type(lbl.Text) == "string" then
      return lbl.Text
    end
    return "0/s"
  end

  local function getNectarScale(nectarName)
    local buffTile = Atlas.GameModules and Atlas.GameModules.BuffTile
    if not (buffTile and type(buffTile.GetBuffTile) == "function") then
      return nil
    end
    local ok, tile = safeCallStat(buffTile.GetBuffTile, nectarName .. " Nectar")
    if not ok or not tile or not tile.Obj then
      return nil
    end
    local bg = tile.Obj:FindFirstChild("BG")
    local bar = bg and bg:FindFirstChild("Bar")
    if bar and bar.Size and bar.Size.Y and type(bar.Size.Y.Scale) == "number" then
      return getFiniteNumber(bar.Size.Y.Scale, 0)
    end
    return nil
  end

  local function getActivePlantersSafe()
    if Atlas.Features and type(Atlas.Features.GetActivePlanters) == "function" then
      local ok, res = pcall(Atlas.Features.GetActivePlanters)
      if ok and type(res) == "table" then
        return res
      end
    end
    if Atlas.Runtime and type(Atlas.Runtime.getUpvalue) == "function" and Atlas.GameModules and Atlas.GameModules.CheckNearbyPlanters then
      local res = Atlas.Runtime.getUpvalue(Atlas.GameModules.CheckNearbyPlanters, 1)
      if type(res) == "table" then
        return res
      end
    end
    return {}
  end

  local function getOwnHiveBalloonPollen()
    local lp = Atlas.Player and Atlas.Player.LocalPlayer
    local spawnPos = lp and lp:FindFirstChild("SpawnPos")
    local spawnVal = spawnPos and spawnPos.Value
    if not spawnVal then
      return nil
    end
    local spawnX = spawnVal.Position.X
    local balloons = workspace:FindFirstChild("Balloons")
    local hiveBalloons = balloons and balloons:FindFirstChild("HiveBalloons")
    if not hiveBalloons then
      return nil
    end
    for _, b in ipairs(hiveBalloons:GetChildren()) do
      local root = b:FindFirstChild("BalloonRoot")
      if root and root.Position and math.abs(root.Position.X - spawnX) < 0.5 then
        local body = b:FindFirstChild("BalloonBody")
        local attach = body and body:FindFirstChild("GuiAttach")
        local gui = attach and attach:FindFirstChild("Gui")
        local bar = gui and gui:FindFirstChild("Bar")
        local lbl = bar and bar:FindFirstChild("TextLabel")
        if lbl and type(lbl.Text) == "string" then
          local cleaned = string.gsub(lbl.Text, ",", "")
          local num = tonumber(cleaned)
          if num then
            return num
          end
        end
      end
    end
    return nil
  end

  local function formatBeequipData(bqObj, statsCache, getmodifierFn)
    if type(bqObj) ~= "table" then
      return nil
    end
    local bq = bqObj
    if type(bqObj.FetchBeequip) == "function" then
      local okFetch, fetched = safeCallStat(bqObj.FetchBeequip, bqObj, statsCache)
      if not okFetch or type(fetched) ~= "table" then
        return nil
      end
      bq = fetched
    end
    local bqTypes = Atlas.Modules and Atlas.Modules.BeequipTypes
    local bqDef = bqTypes and bq.T ~= nil and bqTypes[bq.T]
    if type(bqDef) ~= "table" then
      return nil
    end
    local okMod, baseMods, hiveMods, abilities = safeCallStat(bq.GenerateModifiers, bq)
    if not okMod then
      baseMods, hiveMods, abilities = nil, nil, nil
    end
    local waxes = {}
    if type(bq.W) == "table" then
      local waxTypes = Atlas.Modules and Atlas.Modules.WaxTypes
      for _, w in ipairs(bq.W) do
        if type(w) == "table" and w[1] ~= nil then
          local wt = waxTypes and waxTypes[w[1]]
          local wName = (type(wt) == "table" and wt.Name) and tostring(wt.Name) or tostring(w[1])
          table.insert(waxes, { wax_type = wName .. " Wax", success = w[2] })
        end
      end
    end
    local statsList = {}
    if type(baseMods) == "table" then
      local statModTypes = Atlas.Modules and Atlas.Modules.BeeStatModsTypes
      for _, m in pairs(baseMods) do
        if type(m) == "table" and m.Stat ~= nil then
          local stDef = statModTypes and statModTypes[m.Stat]
          if type(stDef) == "table" and type(stDef.Desc) == "function" then
            local okD, desc = safeCallStat(stDef.Desc, m)
            if okD and type(desc) == "string" then
              local modSym, modVal = getmodifierFn(desc, getFiniteNumber(m.Value, 0), stDef.Op)
              table.insert(statsList, {
                stat_name = string.match(desc, "%s(.+)") or desc,
                value = math.round(getFiniteNumber(modVal, 0) * 1000) / 1000,
                modifier = modSym,
              })
            end
          end
        end
      end
    end
    if type(abilities) == "table" then
      for _, ab in ipairs(abilities) do
        if type(ab) == "table" and ab[1] ~= nil then
          table.insert(statsList, { stat_name = "+Ability: " .. tostring(ab[1]), value = 0, modifier = "+" })
        end
      end
    end
    if type(hiveMods) == "table" then
      local smDesc = Atlas.Modules and Atlas.Modules.StatModifiers and Atlas.Modules.StatModifiers.Description
      if type(smDesc) == "function" then
        for _, hm in ipairs(hiveMods) do
          if type(hm) == "table" then
            local okD, desc = safeCallStat(smDesc, hm)
            if okD and type(desc) == "string" then
              local modSym, modVal = getmodifierFn(desc, getFiniteNumber(hm.Value, 0), hm.Op)
              table.insert(statsList, {
                hive_bonus = true,
                stat_name = string.match(desc, "%s(.+)") or desc,
                value = math.round(getFiniteNumber(modVal, 0) * 1000) / 1000,
                modifier = modSym,
              })
            end
          end
        end
      end
    end
    local rawPot = math.round(getFiniteNumber(bq.Q, 0) * 5 * 1000) / 1000
    local reqLvl = (type(bqDef.Requirements) == "table" and bqDef.Requirements.Lvl) or 1
    return {
      name = bqDef.DisplayName or tostring(bq.T),
      level = reqLvl,
      limit = bqDef.EquipLimit or 1,
      potential = rawPot > 5 and 5 or rawPot,
      stats = statsList,
      waxes = waxes,
    }
  end

  Atlas.Webhooks = {
    ValidateWebhookUrl = validateWebhookUrl,
    ValidateApiKey = validateApiKey,
    RedactSecrets = redactSecrets,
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
      drives = {
        "<:RedDrive:1324186975573508126>",
        "<:WhiteDrive:1324187006598905876>",
        "<:BlueDrive:1324186900382351421>",
        "<:GlitchedDrive:1324186946313912381>",
      },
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
      local rawUrl = Atlas.Config and Atlas.Config.webhook and Atlas.Config.webhook.url
      local okUrl, validUrl = validateWebhookUrl(rawUrl)
      if not okUrl then
        safeConsoleWarn("Blocked invalid webhook URL:", validUrl)
        return
      end
      local title = tostring(p1 or "Atlas BSS")
      local desc = tostring(p2 or "")
      if #desc > 4000 then
        desc = string.sub(desc, 1, 3997) .. "..."
      end
      local suffix = p3 and (" - " .. safeExecutorName()) or ""
      local iconUrl = Atlas.Runtime and Atlas.Runtime.GetUrl and Atlas.Runtime.GetUrl("icon.png") or nil
      local payload = {
        username = "Atlas BSS",
        avatar_url = iconUrl,
        embeds = {
          {
            description = desc,
            author = {
              name = title .. suffix,
              icon_url = iconUrl,
            },
          },
        },
      }
      safeHttpPost(validUrl, { ["Content-Type"] = "application/json" }, payload, "Failed to send webhook:", true)
      return
    end,
    getinventory = function(p1)
      local inv = {}
      local eggs = p1
      if type(eggs) ~= "table" then
        local csc = Atlas.GameModules and Atlas.GameModules.ClientStatCache
        if csc and type(csc.Get) == "function" then
          local ok, res = safeCallStat(csc.Get, nil, "Eggs")
          if ok and type(res) == "table" then
            eggs = res
          end
        end
      end
      if type(eggs) ~= "table" then
        return inv
      end
      local eggTypes = Atlas.Modules and Atlas.Modules.EggTypes
      if type(eggTypes) ~= "table" then
        return inv
      end
      for k, v in pairs(eggs) do
        local def = eggTypes[k]
        if type(def) == "table"
          and not def.Hidden
          and not def.System
          and not def.HideRow
          and def.DisplayName
          and not def.PlanterTypeDef
          and type(v) == "number"
          and v > 0 then
          inv[def.DisplayName] = v
        end
      end
      return inv
    end,
    split = function(p1, p2, p3, p4)
      if type(p1) ~= "table" or type(p2) ~= "table" or type(p3) ~= "string" then
        return
      end
      if type(p1.embeds) ~= "table" then
        p1.embeds = {}
      end
      local existingLen = 0
      for _, emb in ipairs(p1.embeds) do
        if type(emb) == "table" then
          if type(emb.description) == "string" then
            existingLen = existingLen + #emb.description
          end
          if type(emb.fields) == "table" then
            for _, field in ipairs(emb.fields) do
              if type(field) == "table" and type(field.value) == "string" then
                existingLen = existingLen + #field.value
              end
            end
          end
        end
      end
      local lines = string.split(p3, "\n")
      local iconUrl = Atlas.Runtime and Atlas.Runtime.GetUrl and Atlas.Runtime.GetUrl("icon.png") or nil
      local authorName = tostring(p4 or "Items")
      local firstTargetIsPrimary = existingLen < 3600
      local budget = firstTargetIsPrimary and (3800 - existingLen) or 3800
      if budget < 200 then
        firstTargetIsPrimary = false
        budget = 3800
      end
      local chunk = {}
      local chunkLen = 0
      local overflowCount = 0
      local maxOverflow = 10

      local function flushChunk(toPrimary)
        if #chunk == 0 then
          return
        end
        local embed = {
          author = { name = authorName, icon_url = iconUrl },
          description = "```" .. table.concat(chunk, "\n") .. "```",
        }
        if toPrimary then
          p1.embeds[#p1.embeds + 1] = embed
        elseif overflowCount < maxOverflow then
          overflowCount = overflowCount + 1
          table.insert(p2, embed)
        end
        chunk = {}
        chunkLen = 0
      end

      local usedPrimary = false
      for _, line in ipairs(lines) do
        if #line > 3700 then
          line = string.sub(line, 1, 3697) .. "..."
        end
        local needed = #line + (#chunk > 0 and 1 or 0)
        if chunkLen + needed >= budget and #chunk > 0 then
          if firstTargetIsPrimary and not usedPrimary then
            flushChunk(true)
            usedPrimary = true
          else
            flushChunk(false)
          end
          budget = 3800
        end
        table.insert(chunk, line)
        chunkLen = chunkLen + needed
      end
      if #chunk > 0 then
        if firstTargetIsPrimary and not usedPrimary then
          flushChunk(true)
        else
          flushChunk(false)
        end
      end
      return
    end,
    items = function(p1)
      local current = p1.getinventory()
      local baseline = (Atlas.State and Atlas.State.Gates and type(Atlas.State.Gates.inventory) == "table")
        and Atlas.State.Gates.inventory
        or {}
      local buckets = {
        eggs = {},
        treats = {},
        waxes = {},
        rares = {},
        others = {},
      }
      local allKeys = {}
      for k in pairs(current) do
        allKeys[k] = true
      end
      for k in pairs(baseline) do
        allKeys[k] = true
      end
      for k in pairs(allKeys) do
        local curVal = type(current[k]) == "number" and current[k] or 0
        local oldVal = type(baseline[k]) == "number" and baseline[k] or 0
        local diff = curVal - oldVal
        if diff ~= 0 then
          local cat = p1.category_map[k]
          if not cat then
            if string.find(k, "Egg", 1, true) then
              cat = "eggs"
            elseif string.find(k, "Jelly", 1, true) and not string.find(k, "Bean", 1, true) then
              cat = "eggs"
            elseif k == "Turpentine" or string.find(k, "Wax", 1, true) then
              cat = "waxes"
            else
              cat = "others"
            end
          end
          table.insert(buckets[cat], k .. ": " .. diff)
        end
      end
      local sections = {}
      local order = {
        { id = "eggs", label = "Eggs" },
        { id = "treats", label = "Treats" },
        { id = "waxes", label = "Waxes" },
        { id = "rares", label = "Rares" },
        { id = "others", label = "Others" },
      }
      for _, info in ipairs(order) do
        local list = buckets[info.id]
        if #list > 0 then
          table.sort(list)
          table.insert(sections, info.label .. ":\n" .. table.concat(list, "\n"))
        end
      end
      if #sections > 0 then
        return table.concat(sections, "\n\n")
      end
      return false
    end,
    honey = (function(isMonsterReady)
      return function(p1, p2)
        if p2 and not (Atlas.Config and Atlas.Config.webhook and Atlas.Config.webhook.enabled) then
          return
        end
        if Atlas.State and Atlas.State.Gates and Atlas.State.Gates.disconnect then
          return
        end
        local rawUrl = Atlas.Config and Atlas.Config.webhook and Atlas.Config.webhook.url
        local okUrl, validUrl = validateWebhookUrl(rawUrl)
        if not okUrl then
          if not p2 then
            safeConsoleWarn("Invalid webhook URL:", validUrl)
          end
          return
        end
        if _sendingHoney then
          return
        end
        _sendingHoney = true
        local okRun, runErr = pcall(function()
          local startTime = (Atlas.State and type(Atlas.State.SessionStartTime) == "number") and Atlas.State.SessionStartTime or os.clock()
          local elapsed = os.clock() - startTime
          if elapsed <= 0 then
            elapsed = 1
          end
          local curHoney = getCoreStatValue("Honey")
          local startHoney = (Atlas.State and type(Atlas.State.SessionStartHoney) == "number") and Atlas.State.SessionStartHoney or curHoney
          local sessionHoney = curHoney - startHoney
          local honeyImageData = {
            honey = math.floor(curHoney),
            pollen = math.floor(getCoreStatValue("Pollen")),
            backpack = math.floor(getCoreStatValue("Capacity")),
            honeypersec = getMeterLabelText("HoneyMeter"),
            pollenpersec = getMeterLabelText("PollenMeter"),
          }
          local iconUrl = Atlas.Runtime and Atlas.Runtime.GetUrl and Atlas.Runtime.GetUrl("icon.png") or nil
          local fmtNum = (Atlas.Utils and Atlas.Utils.FormatNumber) or tostring
          local payload = {
            username = "Atlas BSS",
            avatar_url = iconUrl,
            embeds = {
              {
                fields = {
                  { name = "Honey Per Hour:", value = fmtNum(sessionHoney / elapsed * 3600), inline = true },
                  { name = "Session Honey:", value = fmtNum(sessionHoney), inline = true },
                  {
                    name = "Uptime:",
                    value = string.format("%02i:%02i:%02i", math.floor(elapsed / 3600), math.floor(elapsed / 60 % 60), math.floor(elapsed % 60)),
                    inline = true,
                  },
                },
                author = {
                  name = (p2 and "Honey Update" or "Webhook Test") .. " - " .. safeExecutorName(),
                  icon_url = iconUrl,
                },
                image = { url = "attachment://image.png" },
              },
            },
          }
          local fields = payload.embeds[1].fields
          local overflowEmbeds = {}

          if Atlas.Config.webhook.nectars then
            local lines = {}
            for _, nectarName in ipairs(NECTAR_NAMES) do
              local emoji = p1.emojis.nectars[nectarName] or nectarName
              local scale = getNectarScale(nectarName)
              if scale then
                local secs = math.max(0, scale * 24 * 60 * 60)
                table.insert(lines, emoji .. " " .. string.format("%02i:%02i:%02i", math.floor(secs / 3600), math.floor(secs / 60 % 60), math.floor(secs % 60)))
              end
            end
            if #lines > 0 then
              table.insert(fields, { name = "Nectars:", value = table.concat(lines, "\n"), inline = true })
            end
          end

          if Atlas.Config.webhook.planters then
            local lines = {}
            local fieldEmojis = p1.emojis.fields
            local planterEmojis = p1.emojis.planters
            local nectarEmojis = p1.emojis.nectars
            local planterData = Atlas.State and Atlas.State.PlanterData
            local rawHelper = Atlas.Movement and Atlas.Movement.RawHelper
            for _, pl in ipairs(getActivePlantersSafe()) do
              if type(pl) == "table" and pl.IsMine and pl.Pos and pl.PotModel and rawHelper then
                local fieldName = rawHelper(pl.Pos)
                if fieldName then
                  local potName = pl.PotModel.Name
                  local prefix = fieldEmojis[fieldName] or (fieldName .. " ")
                  if Atlas.Config.planters and Atlas.Config.planters.method == "Nectar" and type(planterData) == "table" then
                    for _, nName in ipairs(NECTAR_NAMES) do
                      local nFields = planterData[string.lower(nName)]
                      if type(nFields) == "table" and table.find(nFields, fieldName) then
                        if nectarEmojis[nName] then
                          prefix = prefix .. nectarEmojis[nName]
                        end
                        break
                      end
                    end
                  end
                  local pEmoji = planterEmojis[potName] or (" " .. potName)
                  local tStr = (type(planterData) == "table" and type(planterData.timer) == "function")
                    and tostring(planterData.timer(pl) or "")
                    or ""
                  table.insert(lines, prefix .. pEmoji .. " " .. tStr)
                end
              end
            end
            if #lines > 0 then
              table.insert(fields, { name = "Planters:", value = table.concat(lines, "\n"), inline = true })
            end
          end

          if Atlas.Config.webhook.balloon then
            local buffTile = Atlas.GameModules and Atlas.GameModules.BuffTile
            local okB, _, stacks = safeCallStat(buffTile and buffTile.GetBuffInfo, "Balloon Blessing")
            local blessingStr = (okB and stacks ~= nil) and ("x" .. tostring(stacks)) or "x0"
            local balloonPollen = getOwnHiveBalloonPollen() or 0
            table.insert(fields, {
              name = "Balloon:",
              value = "Pollen: " .. fmtNum(balloonPollen) .. "\nBlessing: " .. blessingStr,
              inline = true,
            })
          end

          if Atlas.Config.webhook.drives then
            local lines = {}
            local driveEmojis = p1.emojis.drives
            local csc = Atlas.GameModules and Atlas.GameModules.ClientStatCache
            local okD, counts = safeCallStat(csc and csc.Get, nil, { "MiscInfo", "DBDrives", "Counts" })
            if okD and type(counts) == "table" then
              for idx, count in ipairs(counts) do
                local emoji = driveEmojis[idx]
                if emoji and type(count) == "number" then
                  local clamped = count > 500 and 500 or count
                  table.insert(lines, emoji .. " x" .. clamped)
                end
              end
              if #lines > 0 then
                table.insert(fields, { name = "Drives:", value = table.concat(lines, "\n"), inline = true })
              end
            end
          end

          if type(isMonsterReady) == "function" then
            local okM, ready = pcall(isMonsterReady, "StumpSnail")
            local snails = Atlas.State and Atlas.State.Trackers and Atlas.State.Trackers.stumpsnail
            if okM and ready and type(snails) == "table" then
              local lpName = Atlas.Player and Atlas.Player.LocalPlayer and Atlas.Player.LocalPlayer.Name
              for snail in pairs(snails) do
                if snail and snail.Parent then
                  local target = snail:FindFirstChild("Target")
                  local hum = snail:FindFirstChild("Humanoid")
                  if target and target.Value and target.Value.Name == lpName and hum then
                    table.insert(fields, { name = "Stump Snail:", value = fmtNum(hum.Health), inline = true })
                    break
                  end
                end
              end
            end
          end

          if Atlas.Config.webhook.dappershop then
            local cst = Atlas.Modules and Atlas.Modules.CyclingShopTools
            local okC, cache = safeCallStat(cst and cst.GetCache)
            if okC and type(cache) == "table" then
              local entries = {}
              local resetTs = nil
              local bqEmojis = p1.emojis.bq
              for k3, v3 in pairs(cache) do
                if type(v3) == "table" then
                  local slotIdx = tonumber(string.match(tostring(k3), "%d+"))
                  if slotIdx == 1 and v3.NextUpdate then
                    resetTs = v3.NextUpdate
                  end
                  local disp = v3.DisplayName
                  local pack1 = type(v3.Packs) == "table" and v3.Packs[1]
                  local quality = (type(pack1) == "table" and type(pack1.Quality) == "number") and pack1.Quality or nil
                  if disp and quality and slotIdx then
                    local icon = bqEmojis[disp] and (bqEmojis[disp] .. " ") or ""
                    table.insert(entries, {
                      idx = slotIdx,
                      text = icon .. disp .. " - " .. (math.round(quality * 5 * 10) / 10) .. " potential",
                    })
                  end
                end
              end
              if #entries > 0 then
                table.sort(entries, function(a, b) return a.idx < b.idx end)
                local lines = {}
                for _, e in ipairs(entries) do
                  table.insert(lines, e.text)
                end
                local header = resetTs and ("Resets in <t:" .. tostring(resetTs) .. ":R>\n") or ""
                table.insert(fields, { name = "Dapper Shop:", value = header .. table.concat(lines, "\n"), inline = true })
              end
            end
          end

          if #fields == 5 or #fields == 8 then
            table.insert(fields, { name = utf8.char(8203), value = utf8.char(8203), inline = true })
          end

          if Atlas.Config.webhook.items then
            local diffStr = p1:items()
            if type(diffStr) == "string" and #diffStr > 0 then
              if #diffStr > 1000 then
                p1.split(payload, overflowEmbeds, diffStr, "Items")
              else
                table.insert(fields, { name = "Items:", value = "```" .. diffStr .. "```", inline = false })
              end
            end
          end

          local payloadJson, encErr = safeJsonEncode(payload)
          if not payloadJson then
            safeConsoleError("Failed to encode honey webhook payload:", redactSecrets(encErr))
            return
          end

          local sentWithImage = false
          local sock = Atlas.Net and Atlas.Net.MainSocket
          if sock and sock.OnMessage then
            local reqId = math.random(1000000)
            local imgBytes = nil
            local msgConn = nil
            local okSub, subRes = pcall(function()
              return sock.OnMessage:Connect(function(rawMsg)
                if type(rawMsg) == "string" and string.sub(rawMsg, 1, 1) == "h" then
                  local okU, idVal, nextPos = pcall(string.unpack, ">I8", string.sub(rawMsg, 2))
                  if okU and idVal == reqId and type(nextPos) == "number" then
                    imgBytes = string.sub(rawMsg, nextPos + 1)
                  end
                end
              end)
            end)
            if okSub and subRes then
              msgConn = subRes
            end
            if msgConn then
              local sentReq = safeWsSend(sock, { type = "honey_image", data = honeyImageData, id = reqId })
              if sentReq then
                local waitStart = os.clock()
                while os.clock() - waitStart < 5 and not imgBytes and Atlas.Net.MainSocket == sock do
                  Atlas.Services.RunService.Heartbeat:Wait()
                end
              end
              pcall(function() msgConn:Disconnect() end)
            end
            if type(imgBytes) == "string" and #imgBytes > 0 then
              local boundary = "atlas_b_" .. tostring(reqId)
              local multipart = "--" .. boundary
                .. "\r\nContent-Disposition: form-data; name=\"payload_json\"\r\n\r\n"
                .. payloadJson
                .. "\r\n--" .. boundary
                .. "\r\nContent-Disposition: form-data; name=\"file[0]\"; filename=\"image.png\"\r\n"
                .. "Content-Type: image/png\r\n\r\n"
                .. imgBytes
                .. "\r\n--" .. boundary .. "--"
              if safeHttpPost(validUrl, { ["Content-Type"] = "multipart/form-data; boundary=" .. boundary }, multipart, "Failed to send webhook:", true) then
                sentWithImage = true
              end
            else
              safeConsoleError("Failed to get honey image")
            end
          end

          if not sentWithImage then
            payload.embeds[1].image = nil
            local fallbackJson = safeJsonEncode(payload)
            if not fallbackJson or not safeHttpPost(validUrl, { ["Content-Type"] = "application/json" }, fallbackJson, "Failed to send webhook:", true) then
              return
            end
          end

          for _, extraEmbed in ipairs(overflowEmbeds) do
            if not safeHttpPost(validUrl, { ["Content-Type"] = "application/json" }, {
              username = payload.username,
              avatar_url = payload.avatar_url,
              embeds = { extraEmbed },
            }, "Failed to send webhook2:", true) then
              break
            end
          end
        end)
        _sendingHoney = false
        if not okRun then
          safeConsoleError("Honey webhook error:", redactSecrets(runErr))
        end
        return
      end
    end)(Atlas.Features and Atlas.Features.IsMonsterReady),
  }

  -- ==========================================================================
  -- Main WebSocket Client (with backoff, generation guard, leak-free cleanup)
  -- ==========================================================================
  local _mainGen = 0
  local _mainConns = {}

  local function disconnectMainConns()
    for i = #_mainConns, 1, -1 do
      local c = _mainConns[i]
      _mainConns[i] = nil
      pcall(function() c:Disconnect() end)
    end
  end

  local function closeMainSocket()
    _mainGen = _mainGen + 1
    disconnectMainConns()
    local sock = Atlas.Net.MainSocket
    Atlas.Net.MainSocket = nil
    if sock then
      pcall(function() sock:Close() end)
    end
  end

  local function runMainSocketLoop(myGen)
    if type(WebSocket) ~= "table" or type(WebSocket.connect) ~= "function" then
      safeConsoleWarn("WebSocket API unavailable; skipping main websocket connection")
      return
    end
    local backoff = 15
    while myGen == _mainGen and isScreenGuiAlive() do
      local userId = Atlas.Player and Atlas.Player.LocalPlayer and Atlas.Player.LocalPlayer.UserId
      local rawWsUrl = Atlas.Runtime and Atlas.Runtime.GetUrl and Atlas.Runtime.GetUrl(userId, true)
      local okUrl, wsUrl = validateWsUrl(rawWsUrl)
      if not okUrl then
        safeConsoleError("Invalid main websocket URL:", wsUrl)
        return
      end
      local startClock = os.clock()
      local okConn, sock = pcall(WebSocket.connect, wsUrl)
      if myGen ~= _mainGen or not isScreenGuiAlive() then
        if okConn and sock then
          pcall(function() sock:Close() end)
        end
        return
      end
      if okConn and sock then
        backoff = 15
        safeConsoleLog("Connected to websocket in", math.floor((os.clock() - startClock) * 100) / 100, "seconds")
        Atlas.Net.MainSocket = sock
        local closed = false

        local okMsg, msgConn = pcall(function()
          return sock.OnMessage:Connect(function(rawMsg)
            if myGen ~= _mainGen or not isScreenGuiAlive() or type(rawMsg) ~= "string" or #rawMsg == 0 then
              return
            end
            local firstChar = string.sub(rawMsg, 1, 1)
            if firstChar == "{" then
              local decoded = safeJsonDecode(rawMsg)
              if type(decoded) ~= "table" or type(decoded.type) ~= "string" then
                return
              end
              local msgType = decoded.type
              if msgType == "error" then
                safeConsoleError(redactSecrets(decoded.message))
                safeWsSend(Atlas.Net.MainSocket, { _id = decoded._id, type = "ack" })
              elseif msgType == "farm_field" then
                if Atlas.State and Atlas.State.Gates then
                  Atlas.State.Gates.following = true
                end
                if Atlas.TaskManager and Atlas.TaskManager.task1 and Atlas.TaskManager.task1.name == "setfield" and Atlas.TaskManager.context then
                  Atlas.TaskManager.context.cancelled = true
                end
                local fieldName = decoded.field
                if type(fieldName) == "string" and Atlas.State and Atlas.State.FieldTokens and Atlas.State.FieldTokens[fieldName] then
                  local bl = Atlas.Config and Atlas.Config.misc and Atlas.Config.misc.followfieldsbl
                  if not (type(bl) == "table" and bl[fieldName]) then
                    Atlas.State.Gates.followfield = fieldName
                  end
                end
                safeWsSend(Atlas.Net.MainSocket, { _id = decoded._id, type = "ack" })
              elseif msgType == "follow_stop" then
                if Atlas.State and Atlas.State.Gates then
                  Atlas.State.Gates.following = nil
                end
                safeWsSend(Atlas.Net.MainSocket, { _id = decoded._id, type = "ack" })
              elseif msgType == "followed" then
                if Atlas.State and Atlas.State.Gates then
                  Atlas.State.Gates.followed = decoded.value
                end
                safeWsSend(Atlas.Net.MainSocket, { _id = decoded._id, type = "ack" })
              elseif msgType == "online_users" then
                if Atlas.UI and Atlas.UI.Elements and Atlas.UI.Elements.dev and Atlas.UI.Elements.dev.onlineusers then
                  Atlas.UI.Elements.dev.onlineusers.Text = "Online users: " .. tostring(decoded.value or 0)
                  safeWsSend(Atlas.Net.MainSocket, { _id = decoded._id, type = "ack" })
                end
              elseif msgType == "planter_times" then
                if type(decoded.data) == "table" and Atlas.State and Atlas.State.PlanterData then
                  Atlas.State.PlanterData.timers = decoded.data
                end
                safeWsSend(Atlas.Net.MainSocket, { _id = decoded._id, type = "ack" })
              end
            elseif firstChar == "g" and #rawMsg > 2 then
              if not (Atlas.Config and Atlas.Config.webhook and Atlas.Config.webhook.graph) then
                return
              end
              local okGUrl, validGUrl = validateWebhookUrl(Atlas.Config.webhook.graphurl)
              if not okGUrl then
                safeConsoleWarn("Blocked invalid graph webhook URL:", validGUrl)
                return
              end
              local iconUrl = Atlas.Runtime and Atlas.Runtime.GetUrl and Atlas.Runtime.GetUrl("icon.png") or nil
              local title = string.sub(rawMsg, 2, 2) == "t" and "Webhook Test" or "Atlas BSS"
              local gPayloadJson = safeJsonEncode({
                username = "Atlas BSS",
                avatar_url = iconUrl,
                embeds = {
                  {
                    author = {
                      name = title .. " - " .. safeExecutorName(),
                      icon_url = iconUrl,
                    },
                    image = { url = "attachment://image.png" },
                  },
                },
              })
              if gPayloadJson then
                local boundary = "atlas_g_" .. tostring(math.random(1000000))
                local body = "--" .. boundary
                  .. "\r\nContent-Disposition: form-data; name=\"payload_json\"\r\n\r\n"
                  .. gPayloadJson
                  .. "\r\n--" .. boundary
                  .. "\r\nContent-Disposition: form-data; name=\"file[0]\"; filename=\"image.png\"\r\n"
                  .. "Content-Type: image/png\r\n\r\n"
                  .. string.sub(rawMsg, 3)
                  .. "\r\n--" .. boundary .. "--"
                safeHttpPost(validGUrl, { ["Content-Type"] = "multipart/form-data; boundary=" .. boundary }, body, "Failed to send graph:", true)
              end
            end
          end)
        end)
        if okMsg and msgConn then
          table.insert(_mainConns, msgConn)
        end

        local okClose, closeConn = pcall(function()
          return sock.OnClose:Connect(function()
            if Atlas.State and Atlas.State.Gates then
              Atlas.State.Gates.followfield = nil
              Atlas.State.Gates.following = nil
              Atlas.State.Gates.followed = nil
              if Atlas.TaskManager and Atlas.TaskManager.task1 and Atlas.TaskManager.task1.name == "setfield" and Atlas.TaskManager.context then
                Atlas.TaskManager.context.cancelled = true
              end
            end
            if Atlas.Net.MainSocket == sock then
              Atlas.Net.MainSocket = nil
            end
            closed = true
            if myGen == _mainGen and isScreenGuiAlive() then
              safeConsoleWarn("Connection to websocket closed")
            end
          end)
        end)
        if okClose and closeConn then
          table.insert(_mainConns, closeConn)
        end

        local followName = Atlas.Config and Atlas.Config.misc and Atlas.Config.misc.follow
        local followUserId = nil
        if type(followName) == "string" and followName ~= "None" and Atlas.Services and Atlas.Services.Players then
          local targetPlr = Atlas.Services.Players:FindFirstChild(followName)
          if targetPlr and targetPlr.UserId then
            followUserId = targetPlr.UserId
          end
        end
        safeWsSend(sock, { type = "follow", data = followUserId })

        while not closed and myGen == _mainGen and isScreenGuiAlive() and Atlas.Net.MainSocket == sock do
          task.wait(1)
        end
        disconnectMainConns()
        if Atlas.Net.MainSocket == sock then
          Atlas.Net.MainSocket = nil
        end
      else
        safeConsoleError("Failed to connect to websocket:", redactSecrets(sock))
      end

      if myGen ~= _mainGen or not isScreenGuiAlive() then
        return
      end
      task.wait(backoff)
      backoff = math.min(backoff * 2, 300)
    end
  end

  -- Compatibility alias for legacy regression harness (proto=10200 WebSocket recovery check)
  if Atlas._R then
    Atlas._R[132] = function()
      return runMainSocketLoop(_mainGen)
    end
  end

  Atlas.Net.ToggleMain = function(enabled)
    closeMainSocket()
    Atlas.ThreadManager:Cancel("websocket")
    if enabled then
      local myGen = _mainGen
      Atlas.ThreadManager:Add("websocket", function()
        runMainSocketLoop(myGen)
      end)
    end
    return
  end

  -- ==========================================================================
  -- Gumtune Dashboard WebSocket Client (backoff, secret redaction, leak-free)
  -- ==========================================================================
  local _dashGen = 0
  local _dashKey = nil
  local _dashCanStart = true
  local _dashConns = {}

  local function disconnectDashConns()
    for i = #_dashConns, 1, -1 do
      local c = _dashConns[i]
      _dashConns[i] = nil
      pcall(function() c:Disconnect() end)
    end
  end

  local function closeDashboardSocket()
    _dashGen = _dashGen + 1
    _dashCanStart = true
    _dashKey = nil
    disconnectDashConns()
    local sock = Atlas.Net.DashboardSocket
    Atlas.Net.DashboardSocket = nil
    if sock then
      pcall(function() sock:Close() end)
    end
  end

  local function runDashboardSocketLoop(myGen, apiKey)
    if type(WebSocket) ~= "table" or type(WebSocket.connect) ~= "function" then
      _dashCanStart = nil
      safeConsoleWarn("WebSocket API unavailable; skipping dashboard websocket connection")
      return
    end
    local lp = Atlas.Player and Atlas.Player.LocalPlayer
    if not lp then
      _dashKey = nil
      return
    end
    local uidStr = tostring(lp.UserId)
    local headers = { ["X-API-Key"] = apiKey }
    if not Atlas.Utils.HttpRequest({
      Method = "GET",
      Url = "https://api.gumtune.net/accounts/" .. uidStr,
      Headers = headers,
    }) then
      if not safeHttpPost("https://api.gumtune.net/accounts", {
        ["Content-Type"] = "application/json",
        ["X-API-Key"] = apiKey,
      }, {
        roblox_account_id = uidStr,
        roblox_account_name = lp.Name,
      }, "Failed to create account in dashboard:", false) then
        _dashKey = nil
        return
      end
    end

    local tierRaw = Atlas.Utils.HttpRequest({
      Method = "GET",
      Url = "https://api.gumtune.net/auth/api_key/me/tier",
      Headers = headers,
    }, "Failed to get account tier for dashboard:")
    if not tierRaw then
      _dashKey = nil
      return
    end
    local tierData = safeJsonDecode(tierRaw)
    if type(tierData) ~= "table" then
      _dashKey = nil
      return
    end
    if not tierData.remote_control then
      _dashCanStart = nil
      return
    end

    local backoff = 15
    while myGen == _dashGen and isScreenGuiAlive() do
      local startClock = os.clock()
      local wsUrl = "wss://api.gumtune.net/websocket/" .. uidStr .. "?api_key=" .. apiKey
      local okConn, sock = pcall(WebSocket.connect, wsUrl)
      if myGen ~= _dashGen or not isScreenGuiAlive() then
        if okConn and sock then
          pcall(function() sock:Close() end)
        end
        return
      end
      if okConn and sock then
        backoff = 15
        safeConsoleLog("Connected to dashboard in", math.floor((os.clock() - startClock) * 100) / 100, "seconds")
        Atlas.Net.DashboardSocket = sock
        local closed = false

        local okMsg, msgConn = pcall(function()
          return sock.OnMessage:Connect(function(rawMsg)
            if myGen ~= _dashGen or not isScreenGuiAlive() or type(rawMsg) ~= "string" then
              return
            end
            local decoded = safeJsonDecode(rawMsg)
            if type(decoded) ~= "table" or not decoded.type then
              return
            end
            local function replyDash(payload)
              if Atlas.Services and Atlas.Services.HttpService and sock then
                local okE, enc = pcall(Atlas.Services.HttpService.JSONEncode, Atlas.Services.HttpService, payload)
                if okE and type(enc) == "string" then
                  pcall(function() sock:Send(enc) end)
                end
              end
            end
            local cmd = string.lower(tostring(decoded.command or decoded.type or ""))
            if cmd == "ping" then
              replyDash({ type = "pong", ts = os.time() })
            elseif cmd == "stop" or cmd == "pause" then
              local stopTgl = Atlas.UI and Atlas.UI.Elements and Atlas.UI.Elements.home and Atlas.UI.Elements.home.stop_everything
              if stopTgl and Atlas.UI and Atlas.UI.Controls and Atlas.UI.Controls.ToggleSwitch then
                pcall(Atlas.UI.Controls.ToggleSwitch, stopTgl, true)
              else
                if Atlas.State then Atlas.State.IsRunning = nil end
                if Atlas.TaskManager and Atlas.TaskManager.context then Atlas.TaskManager.context.cancelled = true end
              end
              replyDash({ type = "ack", command = cmd, ok = true, running = false })
            elseif cmd == "resume" or cmd == "start" then
              local stopTgl = Atlas.UI and Atlas.UI.Elements and Atlas.UI.Elements.home and Atlas.UI.Elements.home.stop_everything
              if stopTgl and Atlas.UI and Atlas.UI.Controls and Atlas.UI.Controls.ToggleSwitch then
                pcall(Atlas.UI.Controls.ToggleSwitch, stopTgl, false)
              else
                if Atlas.State then Atlas.State.IsRunning = true end
              end
              replyDash({ type = "ack", command = cmd, ok = true, running = true })
            elseif cmd == "status" or cmd == "stats" then
              local lpNow = Atlas.Player and Atlas.Player.LocalPlayer
              local cs = lpNow and lpNow:FindFirstChild("CoreStats")
              local hObj = cs and cs:FindFirstChild("Honey")
              replyDash({
                type = "status",
                running = Atlas.State and Atlas.State.IsRunning == true or false,
                field = Atlas.State and Atlas.State.CurrentField or nil,
                task = Atlas.TaskManager and Atlas.TaskManager.task1 and Atlas.TaskManager.task1.name or nil,
                honey = hObj and tonumber(hObj.Value) or 0,
                ts = os.time(),
              })
            elseif cmd == "graph" then
              if Atlas.Webhooks and type(Atlas.Webhooks.sendgraph) == "function" then
                task.spawn(function() pcall(Atlas.Webhooks.sendgraph, Atlas.Webhooks) end)
              end
              replyDash({ type = "ack", command = cmd, ok = true })
            elseif cmd == "rejoin" then
              replyDash({ type = "ack", command = cmd, ok = true })
              local ts = Atlas.Services and Atlas.Services.TeleportService
              local lpNow = Atlas.Player and Atlas.Player.LocalPlayer
              if ts and lpNow then
                task.spawn(function()
                  if game and game.JobId and game.JobId ~= "" then
                    pcall(ts.TeleportToPlaceInstance, ts, game.PlaceId, game.JobId, lpNow)
                  else
                    pcall(ts.Teleport, ts, game.PlaceId, lpNow)
                  end
                end)
              end
            end
          end)
        end)
        if okMsg and msgConn then
          table.insert(_dashConns, msgConn)
        end

        local okClose, closeConn = pcall(function()
          return sock.OnClose:Connect(function()
            if Atlas.Net.DashboardSocket == sock then
              Atlas.Net.DashboardSocket = nil
            end
            closed = true
            if myGen == _dashGen and isScreenGuiAlive() then
              safeConsoleWarn("Connection to dashboard closed")
            end
          end)
        end)
        if okClose and closeConn then
          table.insert(_dashConns, closeConn)
        end

        while not closed and myGen == _dashGen and isScreenGuiAlive() and Atlas.Net.DashboardSocket == sock do
          task.wait(1)
        end
        disconnectDashConns()
        if Atlas.Net.DashboardSocket == sock then
          Atlas.Net.DashboardSocket = nil
        end
      else
        safeConsoleError("Failed to connect to dashboard:", redactSecrets(sock))
      end

      if myGen ~= _dashGen or not isScreenGuiAlive() then
        return
      end
      task.wait(backoff)
      backoff = math.min(backoff * 2, 300)
    end
  end

  Atlas.Net.ToggleDashboard = function(enabled)
    local cfg = Atlas.Config and Atlas.Config.webhook
    if enabled and cfg and cfg.dashboard then
      local okKey, validKey = validateApiKey(cfg.key)
      if not okKey then
        Atlas.ThreadManager:Cancel("websocketrose")
        closeDashboardSocket()
        return
      end
      if validKey ~= _dashKey then
        _dashCanStart = true
      end
      if validKey ~= _dashKey and _dashCanStart then
        closeDashboardSocket()
        _dashKey = validKey
        local myGen = _dashGen
        Atlas.ThreadManager:Cancel("websocketrose")
        Atlas.ThreadManager:Add("websocketrose", function()
          runDashboardSocketLoop(myGen, validKey)
        end)
      end
    else
      Atlas.ThreadManager:Cancel("websocketrose")
      closeDashboardSocket()
    end
    return
  end

  Atlas.State.Timers.dashboard = function(enabled)
    if enabled then
      if Atlas.ThreadManager:Get("dashboard") then
        return
      end
      Atlas.ThreadManager:Add("dashboard", function()
        while isScreenGuiAlive() do
          if Atlas.Webhooks and type(Atlas.Webhooks.dashboard) == "function" then
            Atlas.Webhooks:dashboard()
          end
          task.wait(240)
        end
      end)
      return
    end
    Atlas.ThreadManager:Cancel("dashboard")
    return
  end

  Atlas.Webhooks.getmodifier = function(p1, p2, p3)
    local desc = type(p1) == "string" and p1 or ""
    local val = getFiniteNumber(p2, 0)
    if string.find(desc, "%", 1, true) then
      if string.find(desc, "%-%d") then
        if val < 1 then
          val = 1 - val
        end
        return "-%", val * 100
      else
        if val > 1 then
          val = val - 1
        end
        return "+%", val * 100
      end
    end
    if p3 == "Mul" then
      return "x", val
    end
    return "+", val
  end

  Atlas.Webhooks.dashboard = function(p1)
    if Atlas.State and Atlas.State.Gates and Atlas.State.Gates.disconnect then
      return
    end
    local rawKey = Atlas.Config and Atlas.Config.webhook and Atlas.Config.webhook.key
    local okKey, apiKey = validateApiKey(rawKey)
    if not okKey then
      return
    end
    if _sendingDashboard then
      return
    end
    _sendingDashboard = true
    local okRun, runErr = pcall(function()
      local lp = Atlas.Player and Atlas.Player.LocalPlayer
      if not lp then
        return
      end
      local uidStr = tostring(lp.UserId)
      local authHeaders = { ["X-API-Key"] = apiKey }
      local jsonHeaders = { ["Content-Type"] = "application/json", ["X-API-Key"] = apiKey }

      if not Atlas.Utils.HttpRequest({
        Method = "GET",
        Url = "https://api.gumtune.net/accounts/" .. uidStr,
        Headers = authHeaders,
      }) then
        if not safeHttpPost("https://api.gumtune.net/accounts", jsonHeaders, {
          roblox_account_id = uidStr,
          roblox_account_name = lp.Name,
        }, "Failed to create account in dashboard:", false) then
          return
        end
      end

      local csc = Atlas.GameModules and Atlas.GameModules.ClientStatCache
      local okStats, statsCache = safeCallStat(csc and csc.Get)
      if not okStats or type(statsCache) ~= "table" then
        return
      end

      Atlas.State.Gates.dashboard = true
      local startTime = (Atlas.State and type(Atlas.State.SessionStartTime) == "number") and Atlas.State.SessionStartTime or os.clock()
      local uptime = os.clock() - startTime
      if uptime <= 0 then
        uptime = 1
      end
      local curHoney = getCoreStatValue("Honey")
      local startHoney = (Atlas.State and type(Atlas.State.SessionStartHoney) == "number") and Atlas.State.SessionStartHoney or curHoney

      local macroPayload = {
        roblox_account_id = uidStr,
        honey = curHoney,
        honey_per_hour = math.floor((curHoney - startHoney) / uptime * 3600),
        macro_uptime_seconds = math.floor(uptime),
        planter_states = {},
        badges = {},
      }

      for _, nectarName in ipairs(NECTAR_NAMES) do
        local scale = getNectarScale(nectarName)
        macroPayload["nectar_" .. string.lower(nectarName) .. "_seconds"] = scale and math.floor(math.max(0, scale * 24 * 60 * 60)) or 0
      end

      local rawHelper = Atlas.Movement and Atlas.Movement.RawHelper
      local planterTimer = Atlas.State and Atlas.State.PlanterData and Atlas.State.PlanterData.timer
      for _, pl in ipairs(getActivePlantersSafe()) do
        if type(pl) == "table" and pl.IsMine and pl.Pos and pl.PotModel and rawHelper then
          table.insert(macroPayload.planter_states, {
            field = rawHelper(pl.Pos),
            name = pl.PotModel.Name,
            time_left_seconds = type(planterTimer) == "function" and planterTimer(pl, nil, true) or 0,
          })
        end
      end

      -- Amulets
      if type(statsCache.Amulets) == "table" and Atlas.Modules and type(Atlas.Modules.Amulets) == "function" then
        local amuletsOut = {}
        for k, v in pairs(statsCache.Amulets) do
          if type(v) == "table" then
            local okDesc, descText = safeCallStat(Atlas.Modules.Amulets, v)
            local passives = {}
            local amuletStats = {}
            local modIdx = 1
            if okDesc and type(descText) == "string" then
              for line in string.gmatch(descText, "[^\r\n]+") do
                if string.find(line, "Passive:", 1, true) then
                  local pName = string.match(line, "Passive:%s(.+)")
                  if pName then
                    table.insert(passives, pName)
                  end
                elseif type(v.Mods) == "table" and type(v.Mods[modIdx]) == "table" then
                  local mObj = v.Mods[modIdx]
                  local mSym, mVal = p1.getmodifier(line, mObj.Value, mObj.Op)
                  modIdx = modIdx + 1
                  table.insert(amuletStats, {
                    name = string.match(line, "%s(.+)") or line,
                    value = math.round(getFiniteNumber(mVal, 0) * 1000) / 1000,
                    modifier = mSym,
                  })
                end
              end
            end
            local aType = tostring(v.Type or "")
            local tier = "Bronze"
            if string.find(aType, "Silver", 1, true) then
              tier = "Silver"
            elseif string.find(aType, "Gold", 1, true) then
              tier = "Gold"
            elseif string.find(aType, "Diamond", 1, true) then
              tier = "Diamond"
            elseif string.find(aType, "Supreme", 1, true) then
              tier = "Supreme"
            end
            local slug = string.gsub(string.lower(tostring(k)), " ", "_")
            amuletsOut[slug] = { tier = tier, passives = passives, stats = amuletStats }
          end
        end
        if next(amuletsOut) then
          macroPayload.amulets = amuletsOut
        end
      end

      -- Badges
      if Atlas.Modules and Atlas.Modules.Badges and type(Atlas.Modules.Badges.GetSets) == "function" then
        local okSets, badgeSets = safeCallStat(Atlas.Modules.Badges.GetSets)
        if okSets and type(badgeSets) == "table" then
          for bName in pairs(badgeSets) do
            local okData, bData = safeCallStat(Atlas.Modules.Badges.GetSetData, bName, statsCache)
            if okData and type(bData) == "table" then
              local tierName = (bData.LastTier and BADGE_TIERS[bData.LastTier]) or "Junior"
              table.insert(macroPayload.badges, {
                name = bName,
                tier = tierName,
                value = math.floor(getFiniteNumber(bData.CurrentAmount, 0)),
                goal = bData.GoalAmount,
              })
            end
          end
        end
      end

      -- Beequips
      if type(statsCache.Beequips) == "table" then
        local bqBuckets = { case = {}, storage = {}, inbox = {} }
        local hasAnyBq = false
        for _, cat in ipairs({ "Case", "Storage", "Inbox" }) do
          local srcList = statsCache.Beequips[cat]
          if type(srcList) == "table" then
            local dstList = bqBuckets[string.lower(cat)]
            for _, item in ipairs(srcList) do
              local formatted = formatBeequipData(item, statsCache, p1.getmodifier)
              if formatted then
                table.insert(dstList, formatted)
                hasAnyBq = true
              end
            end
          end
        end
        if hasAnyBq then
          macroPayload.beequips = bqBuckets
        end
      end

      -- Blender
      if type(statsCache.BlenderState) == "table" then
        local bs = statsCache.BlenderState
        local recipe = Atlas.Modules and Atlas.Modules.BlenderRecipes and bs.Recipe ~= nil and Atlas.Modules.BlenderRecipes[bs.Recipe]
        local count = getFiniteNumber(bs.Count, 0)
        local rTime = type(recipe) == "table" and getFiniteNumber(recipe.Time, 0) or 0
        local denom = count * rTime
        if denom > 0 then
          local elapsedBlend = getFiniteNumber(statsCache.PlaytimeAtLoad, 0)
            + getFiniteNumber(statsCache.OfflineProgressTime, 0)
            + (os.time() - getFiniteNumber(statsCache.LoadTime, os.time()))
            - getFiniteNumber(bs.StartTime, 0)
          macroPayload.blender_data = {
            amount = count,
            item = bs.Recipe,
            ready = math.floor(math.clamp(elapsedBlend / denom, 0, 1) * count),
          }
        end
      end

      -- Dapper Bear Shop
      if Atlas.Modules and Atlas.Modules.CyclingShopTools and type(Atlas.Modules.CyclingShopTools.GetCache) == "function" then
        local okCache, shopCache = safeCallStat(Atlas.Modules.CyclingShopTools.GetCache)
        if okCache and type(shopCache) == "table" then
          local shopItems = {}
          for k6, v7 in pairs(shopCache) do
            if type(v7) == "table" and type(v7.Packs) == "table" and type(v7.Packs[1]) == "table" then
              local reqAmt = (type(v7.Requirements) == "table" and type(v7.Requirements[1]) == "table" and v7.Requirements[1].Amount) or 0
              table.insert(shopItems, {
                index = tonumber(string.match(tostring(k6), "%d+")),
                name = v7.DisplayName,
                potential = math.round(getFiniteNumber(v7.Packs[1].Quality, 0) * 5 * 100) / 100,
                quest_requirement = reqAmt,
                resets_at = v7.NextUpdate,
              })
            end
          end
          if #shopItems > 0 then
            macroPayload.dapper_bear_shop = { items = shopItems }
          end
        end
      end

      -- Stickers (O(1) stack ID lookup)
      if type(statsCache.Stickers) == "table" then
        local stackIds = {}
        if type(statsCache.Stickers.Stack) == "table" and type(statsCache.Stickers.Stack.IDs) == "table" then
          for _, sid in ipairs(statsCache.Stickers.Stack.IDs) do
            stackIds[sid] = true
          end
        end
        local stickerOut = { book = {}, inbox = {} }
        for _, bucketName in ipairs({ "Book", "Inbox" }) do
          local list = statsCache.Stickers[bucketName]
          if type(list) == "table" then
            local dst = stickerOut[string.lower(bucketName)]
            for _, st in ipairs(list) do
              if type(st) == "table" and type(st.GetTypeDef) == "function" then
                local okDef, stDef = safeCallStat(st.GetTypeDef, st)
                if okDef and type(stDef) == "table" then
                  table.insert(dst, {
                    name = stDef.Name,
                    stacked = stackIds[stDef.ID] == true,
                  })
                end
              end
            end
          end
        end
        if #stickerOut.book > 0 or #stickerOut.inbox > 0 then
          macroPayload.stickers = stickerOut
        end
      end

      -- Quests completed
      if type(statsCache.Totals) == "table" then
        local qCounts = {}
        if type(statsCache.Totals.QuestPoolCounts) == "table" then
          for qName, qVal in pairs(statsCache.Totals.QuestPoolCounts) do
            if qName ~= "Sticker-Seeker" and type(qVal) == "number" then
              local normName = string.gsub(tostring(qName), " 2", " ")
              qCounts[normName] = qVal + (qName == "Polar Bear" and 1 or 0)
            end
          end
        end
        if statsCache.Totals.DBQuests then
          qCounts["Dapper Bear"] = statsCache.Totals.DBQuests
        end
        if next(qCounts) then
          macroPayload.quests_completed = qCounts
        end
      end

      -- Next ticket price
      if Atlas.Modules and Atlas.Modules.ItemPackages and type(Atlas.Modules.ItemPackages.GetCost) == "function" then
        local okCost, costObj = safeCallStat(Atlas.Modules.ItemPackages.GetCost, { Category = "Eggs", Type = "Ticket", Amount = 1 }, statsCache)
        local cEntry = (okCost and type(costObj) == "table") and (costObj[1] or costObj) or nil
        if type(cEntry) == "table" and cEntry.Amount ~= nil then
          macroPayload.next_ticket_price = cEntry.Amount
        end
      end

      safeHttpPost("https://api.gumtune.net/macro-stats", jsonHeaders, macroPayload, "Failed to send macro stats to dashboard:", false)

      -- Inventory
      local curInv = p1.getinventory(statsCache.Eggs)
      local oldInv = (Atlas.State and Atlas.State.Gates and type(Atlas.State.Gates.inventory) == "table")
        and Atlas.State.Gates.inventory
        or {}
      local invMap = {}
      local invChanges = {}
      local allInvKeys = {}
      for k in pairs(curInv) do allInvKeys[k] = true end
      for k in pairs(oldInv) do allInvKeys[k] = true end
      for k in pairs(allInvKeys) do
        local cVal = type(curInv[k]) == "number" and curInv[k] or 0
        local oVal = type(oldInv[k]) == "number" and oldInv[k] or 0
        invMap[k] = cVal
        local delta = cVal - oVal
        if delta ~= 0 then
          invChanges[k] = delta
        end
      end
      local invPayload = {
        roblox_account_id = uidStr,
        inventory = invMap,
      }
      if next(invChanges) then
        invPayload.changes = invChanges
      end
      safeHttpPost("https://api.gumtune.net/inventory", jsonHeaders, invPayload, "Failed to send inventory to dashboard:", false)

      -- Hive state
      if type(statsCache.Honeycomb) == "table" then
        local hivePayload = { roblox_account_id = uidStr, slots = {} }
        local okDr, driveCounts = safeCallStat(csc and csc.Get, nil, { "MiscInfo", "DBDrives", "Counts" })
        local mutTypes = Atlas.Modules and Atlas.Modules.BeeMutationTypes
        for colKey, colTbl in pairs(statsCache.Honeycomb) do
          if type(colTbl) == "table" then
            local xCoord = tonumber(string.sub(tostring(colKey), 2))
            for rowKey, bee in pairs(colTbl) do
              if type(bee) == "table" and bee.Type then
                local yCoord = tonumber(string.sub(tostring(rowKey), 2))
                local equippedBq = nil
                if type(bee.Equips) == "table" then
                  for _, eq in ipairs(bee.Equips) do
                    local fBq = formatBeequipData(eq, statsCache, p1.getmodifier)
                    if fBq then
                      equippedBq = fBq
                    end
                  end
                end
                local mutation = nil
                if type(bee.Mutas) == "table" and Atlas.Modules and type(Atlas.Modules.BeeMutations) == "function" then
                  for mKey, mVal in pairs(bee.Mutas) do
                    local okM, mDesc = safeCallStat(Atlas.Modules.BeeMutations, mKey, mVal)
                    local mTypeDef = mutTypes and mutTypes[mKey]
                    if okM and type(mDesc) == "string" then
                      local mSym, mNum = p1.getmodifier(mDesc, mVal, type(mTypeDef) == "table" and mTypeDef.Op or nil)
                      mutation = {
                        stat_name = string.match(mDesc, "%s(.+)") or mDesc,
                        value = math.round(getFiniteNumber(mNum, 0) * 1000) / 1000,
                        modifier = mSym,
                      }
                    end
                  end
                end
                local drives = nil
                if bee.Type == "Digital" and okDr and type(driveCounts) == "table" then
                  drives = {}
                  for dIdx, dCount in ipairs(driveCounts) do
                    if type(dCount) == "number" then
                      drives[dIdx] = {
                        name = DRIVE_NAMES[dIdx] or ("Drive " .. tostring(dIdx)),
                        count = dCount > 500 and 500 or dCount,
                      }
                    end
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
                table.insert(hivePayload.slots, {
                  bee_type = tostring(bee.Type) .. " Bee",
                  is_gifted = isGifted,
                  mutation = mutation,
                  beequip = equippedBq,
                  drives = drives,
                  level = bee.Lvl,
                  x = xCoord,
                  y = yCoord,
                })
              end
            end
          end
        end
        if #hivePayload.slots > 0 then
          safeHttpPost("https://api.gumtune.net/hive-state", jsonHeaders, hivePayload, "Failed to send hive state to dashboard:", false)
        end
      end

      -- Sticker Index
      if Atlas.Modules and type(Atlas.Modules.StickerTypes) == "table" and Atlas.Modules.StickerStack then
        local okSM, stackMap = safeCallStat(Atlas.Modules.StickerStack.GetStickerStackMap, statsCache)
        if not okSM or type(stackMap) ~= "table" then
          stackMap = {}
        end
        local indexPayload = { roblox_account_id = uidStr, stickers = {} }
        for stName, stDef in pairs(Atlas.Modules.StickerTypes) do
          if type(stDef) == "table" then
            local category = stDef.CosmeticType == "Sticker"
              and "Hive Stickers"
              or (tostring(stDef.CosmeticType or "Other") .. "s")
            table.insert(indexPayload.stickers, {
              name = stName,
              stacked = stackMap[stName] and true or false,
              category = category,
            })
          end
        end
        safeHttpPost("https://api.gumtune.net/sticker-index", jsonHeaders, indexPayload, "Failed to send sticker index to dashboard:", false)
      end
    end)
    _sendingDashboard = false
    if not okRun then
      safeConsoleError("Dashboard sync error:", redactSecrets(runErr))
    end
    return
  end

  Atlas.Webhooks.sendgraph = function(p1, p2)
    if type(p1) ~= "table" then
      return
    end
    if Atlas.State and Atlas.State.Gates and Atlas.State.Gates.disconnect then
      return
    end
    local cfg = Atlas.Config and Atlas.Config.webhook
    if not cfg then
      return
    end
    local okGraphUrl, validGraphUrl = validateWebhookUrl(cfg.graphurl)
    local wantGraph = cfg.graph and okGraphUrl
    local okKey, validKey = validateApiKey(cfg.key)
    local wantDash = cfg.dashboard and okKey
    if not wantGraph and not wantDash then
      return
    end
    if type(p1.graph) ~= "table" then
      if type(p1.default_graph) == "table" then
        p1.graph = Atlas.Utils.DeepCopy(p1.default_graph)
      else
        return
      end
    end
    if _sendingGraph then
      return
    end
    _sendingGraph = true
    local okRun, runErr = pcall(function()
      local g = p1.graph
      if type(g.honey_values) ~= "table" then
        g.honey_values = {}
      end
      if type(g.status_changes) ~= "table" then
        g.status_changes = {}
      end
      local curHoney = getCoreStatValue("Honey")
      if not g.honey_values["0"] then
        g.honey_values["0"] = curHoney
      end
      if not g.status_changes["0"] then
        g.status_changes["0"] = 3
      end
      local nowSec = os.time()
      local startSec = type(p1.start) == "number" and p1.start or nowSec
      local sessionTime = math.max(1, nowSec - startSec)
      local startHoney = (Atlas.State and type(Atlas.State.SessionStartHoney) == "number") and Atlas.State.SessionStartHoney or curHoney
      local sessionTotal = curHoney - startHoney
      local honeyEarned = curHoney - getFiniteNumber(g.honey_values["0"], curHoney)
      local prevEarned = getFiniteNumber(Atlas.State.Gates.honey_earned, 0)
      local hourIncrease = honeyEarned > prevEarned
      local curAvg = sessionTotal / sessionTime * 3600
      local prevAvg = Atlas.State.Gates.honey_average
      local pctStr = "(+0%)"
      if type(prevAvg) == "number" and prevAvg ~= 0 then
        local deltaAvg = curAvg - prevAvg
        if deltaAvg ~= 0 then
          local pct = math.floor(deltaAvg * 100 / math.abs(prevAvg))
          pctStr = (deltaAvg > 0 and "(+" or "(") .. tostring(pct) .. "%)"
        end
      end
      if p2 then
        Atlas.State.Gates.honey_earned = honeyEarned
        Atlas.State.Gates.honey_average = curAvg
      end

      local plantersOut = {}
      local rawHelper = Atlas.Movement and Atlas.Movement.RawHelper
      local planterData = Atlas.State and Atlas.State.PlanterData
      for _, pl in ipairs(getActivePlantersSafe()) do
        if type(pl) == "table" and pl.IsMine and pl.Pos and pl.PotModel and rawHelper then
          local fieldName = rawHelper(pl.Pos)
          if fieldName then
            local nectarLabel = "Unknown"
            if type(planterData) == "table" then
              for _, nName in ipairs(NECTAR_NAMES) do
                local nFields = planterData[string.lower(nName)]
                if type(nFields) == "table" and table.find(nFields, fieldName) then
                  nectarLabel = nName
                  break
                end
              end
            end
            local tStr = (type(planterData) == "table" and type(planterData.timer) == "function")
              and string.gsub(tostring(planterData.timer(pl) or ""), " left", "")
              or ""
            table.insert(plantersOut, {
              name = pl.PotModel.Name,
              field = fieldName,
              nectar = nectarLabel,
              time = tStr,
            })
          end
        end
      end

      -- DeepCopy buff_values so filtering passive keys NEVER mutates live p1.graph.buff_values
      local copiedBuffs = Atlas.Utils.DeepCopy(g.buff_values)
      local copiedStatic = Atlas.Utils.DeepCopy(g.static_buff_values)
      local graphPayload = {
        time = nowSec,
        status_changes = Atlas.Utils.DeepCopy(g.status_changes),
        honey_12h = Atlas.Utils.DeepCopy(g.honey_12h),
        honey_values = Atlas.Utils.DeepCopy(g.honey_values),
        backpack_values = Atlas.Utils.DeepCopy(g.backpack_values),
        static_buff_values = copiedStatic,
        buff_values = copiedBuffs,
        gatherTime = g.gatherTime,
        convertTime = g.convertTime,
        otherTime = g.otherTime,
        hourGatherTime = g.hourGatherTime,
        hourConvertTime = g.hourConvertTime,
        hourOtherTime = g.hourOtherTime,
        session_total = sessionTotal,
        session_time = sessionTime,
        hour_increase = hourIncrease,
        honey_change = pctStr,
        honey_earned = honeyEarned,
        honey_average = curAvg,
        planters = plantersOut,
        statsold = p1.statsold and Atlas.Utils.DeepCopy(p1.statsold) or nil,
        stats = Atlas.Utils.DeepCopy(p1.stats),
      }

      local passive = "popstar"
      for _, cand in ipairs({ "scorchingstar", "gummystar" }) do
        local series = graphPayload.buff_values[cand]
        if type(series) == "table" then
          for _, val in pairs(series) do
            if type(val) == "number" and val > 0 then
              passive = cand
              break
            end
          end
        end
        if passive ~= "popstar" then
          break
        end
      end
      if passive == "scorchingstar" then
        graphPayload.buff_values.popstar = nil
        graphPayload.buff_values.gummystar = nil
      elseif passive == "gummystar" then
        graphPayload.buff_values.popstar = nil
        graphPayload.buff_values.scorchingstar = nil
      else
        graphPayload.buff_values.scorchingstar = nil
        graphPayload.buff_values.gummystar = nil
      end
      graphPayload.passive = passive

      local statusKeys = {}
      for k3 in pairs(graphPayload.status_changes) do
        local numK = tonumber(k3)
        if numK then
          table.insert(statusKeys, numK)
        end
      end
      table.sort(statusKeys)
      local maxSpan = p2 and 3600 or math.max(1, nowSec - (p1.hourstart or nowSec))
      for idx, tCur in ipairs(statusKeys) do
        local statusVal = graphPayload.status_changes[tostring(tCur)]
        local tNext = statusKeys[idx + 1] or maxSpan
        local dt = math.max(0, tNext - tCur)
        if statusVal == 1 then
          graphPayload.hourGatherTime = graphPayload.hourGatherTime + dt
          graphPayload.gatherTime = graphPayload.gatherTime + dt
        elseif statusVal == 2 then
          graphPayload.hourConvertTime = graphPayload.hourConvertTime + dt
          graphPayload.convertTime = graphPayload.convertTime + dt
        else
          graphPayload.hourOtherTime = graphPayload.hourOtherTime + dt
          graphPayload.otherTime = graphPayload.otherTime + dt
        end
      end

      if p2 then
        g.hourGatherTime = graphPayload.hourGatherTime
        g.hourConvertTime = graphPayload.hourConvertTime
        g.hourOtherTime = graphPayload.hourOtherTime
        g.gatherTime = graphPayload.gatherTime
        g.convertTime = graphPayload.convertTime
        g.otherTime = graphPayload.otherTime
      end

      if wantGraph then
        if Atlas.Net.MainSocket then
          local wsSnapshot = Atlas.Utils.DeepCopy(graphPayload)
          Atlas.ThreadManager:Add("graphsend", function()
            safeWsSend(Atlas.Net.MainSocket, { type = "graph_image", test = not p2, data = wsSnapshot })
          end)
        else
          safeConsoleError("Failed to get graph image: Not connected to websocket")
        end
      end

      if wantDash and Atlas.State.Gates.dashboard then
        local dashSnapshot = Atlas.Utils.DeepCopy(graphPayload)
        local fieldCopy = Atlas.Utils.DeepCopy(g.field)
        local buffs2Copy = Atlas.Utils.DeepCopy(g.buff_values2)
        Atlas.ThreadManager:Add("graphsend2", function()
          local lp = Atlas.Player and Atlas.Player.LocalPlayer
          if not lp then
            return
          end
          if not dashSnapshot.statsold then
            dashSnapshot.statsold = dashSnapshot.stats
          end
          dashSnapshot.roblox_account_id = tostring(lp.UserId)
          dashSnapshot.honey_12h = {}
          if next(fieldCopy) then
            dashSnapshot.field = fieldCopy
          end
          if not next(dashSnapshot.static_buff_values) then
            for _, nName in ipairs(NECTAR_NAMES) do
              dashSnapshot.static_buff_values[string.lower(nName)] = 0
            end
          end
          for k, v in pairs(buffs2Copy) do
            dashSnapshot.buff_values[k] = v
          end
          for k, v in pairs(dashSnapshot.buff_values) do
            if type(v) ~= "table" or not next(v) then
              dashSnapshot.buff_values[k] = nil
            end
          end
          safeHttpPost("https://api.gumtune.net/graph", {
            ["Content-Type"] = "application/json",
            ["X-API-Key"] = validKey,
          }, dashSnapshot, "Failed to send graph to dashboard:", false)
        end)
      end
    end)
    _sendingGraph = false
    if not okRun then
      safeConsoleError("Graph send error:", redactSecrets(runErr))
    end
    return
  end

  Atlas.Webhooks.graphtask = function(p1, p2)
    if p2 then
      if Atlas.ThreadManager:Get("graph") then
        return
      end
      Atlas.TaskManager.tasks.graphstatus1 = true
      Atlas.TaskManager.tasks.graphstatus2 = true
      p1.graph = Atlas.Utils.DeepCopy(p1.default_graph)
      for k in pairs(p1.stats) do
        p1.stats[k] = 0
      end
      Atlas.ThreadManager:Add("graph", function()
        p1.hourstart = os.time()
        p1.start = os.time()
        local lastBucket = -1
        local lastSampleKey = nil
        while isScreenGuiAlive() do
          local elapsedSec = math.max(0, os.time() - p1.hourstart)
          local minuteIdx = math.floor(elapsedSec / 60)
          local g = p1.graph
          local curHoney = getCoreStatValue("Honey")
          local curPollen = getCoreStatValue("Pollen")
          local curCap = getCoreStatValue("Capacity")
          local pct = curCap > 0 and math.floor(curPollen / curCap * 100) or 0
          if pct > 100 then
            pct = 100
          elseif pct < 0 then
            pct = 0
          end

          g.honey_values[tostring(minuteIdx)] = curHoney
          g.backpack_values[tostring(elapsedSec)] = pct

          if math.floor(lastBucket / 4) < math.floor(minuteIdx / 4) then
            for step = 1, 180 do
              g.honey_12h[tostring(step - 1)] = g.honey_12h[tostring(step)]
            end
            lastBucket = minuteIdx
          end
          g.honey_12h["180"] = curHoney

          local sampleKey = tostring(math.floor(elapsedSec / 6))
          if sampleKey ~= lastSampleKey then
            lastSampleKey = sampleKey
            local buffTile = Atlas.GameModules and Atlas.GameModules.BuffTile
            local getBuffInfo = buffTile and buffTile.GetBuffInfo
            local getBuffTile = buffTile and buffTile.GetBuffTile

            for bKey, bSeries in pairs(g.buff_values) do
              if bKey == "guiding" then
                local ok1, _, val = safeCallStat(getBuffInfo, "Guiding Star Aura")
                if not (ok1 and val) then
                  local ok2, _, val2 = safeCallStat(getBuffInfo, "Guiding Star Aura+")
                  val = ok2 and val2 or nil
                end
                bSeries[sampleKey] = val
              elseif bKey == "bear" then
                local morphVal = nil
                local morphs = Atlas.State and Atlas.State.WorldObjects and Atlas.State.WorldObjects.morphs
                if type(morphs) == "table" then
                  for _, morphName in ipairs(morphs) do
                    local okM, _, val = safeCallStat(getBuffInfo, morphName)
                    if okM and val then
                      morphVal = val
                      break
                    end
                  end
                end
                bSeries[sampleKey] = morphVal
              else
                local dispName = p1.buff_map[bKey] or string.gsub(bKey, "^%l", string.upper)
                local okB, _, val = safeCallStat(getBuffInfo, dispName)
                bSeries[sampleKey] = (okB and val) or nil
              end
            end

            for bKey, bSeries in pairs(g.buff_values2) do
              if bKey == "balloonpollen" then
                bSeries[sampleKey] = getOwnHiveBalloonPollen()
              elseif bKey == "flameheat" then
                local heatVal = nil
                local okT, tile = safeCallStat(getBuffTile, "Flame Heat")
                if okT and tile and tile.ScalingMod and Atlas.Modules and Atlas.Modules.StatModifiers then
                  local okR, resolved = safeCallStat(Atlas.Modules.StatModifiers.ResolveModValue, tile.ScalingMod)
                  if okR and resolved then
                    heatVal = resolved
                  end
                end
                bSeries[sampleKey] = heatVal
              else
                local dispName = p1.buff_map[bKey] or string.gsub(bKey, "^%l", string.upper)
                local okB, _, val = safeCallStat(getBuffInfo, dispName)
                bSeries[sampleKey] = (okB and val) or nil
              end
            end

            for _, sKey in ipairs(STATIC_BUFF_KEYS) do
              local okS, _, val = safeCallStat(getBuffInfo, p1.buff_map[sKey])
              g.static_buff_values[sKey] = (okS and val) or nil
            end

            for _, nName in ipairs(NECTAR_NAMES) do
              local scale = getNectarScale(nName)
              g.static_buff_values[string.lower(nName)] = scale and math.floor(scale * 100) or nil
            end
          end

          if minuteIdx > 59 then
            local csc = Atlas.GameModules and Atlas.GameModules.ClientStatCache
            local okTkt, curTickets = safeCallStat(csc and csc.Get, nil, { "Eggs", "Ticket" })
            local curTktNum = (okTkt and type(curTickets) == "number") and curTickets or 0
            local baseTktNum = (Atlas.State and Atlas.State.Gates and type(Atlas.State.Gates.inventory) == "table" and type(Atlas.State.Gates.inventory.Ticket) == "number")
              and Atlas.State.Gates.inventory.Ticket
              or 0
            p1.stats["Collected Tickets"] = curTktNum - baseTktNum
            p1:sendgraph(true)
            p1.hourstart = os.time()
            p1.statsold = {}
            for k5, v8 in pairs(p1.stats) do
              p1.statsold[k5] = v8
            end
            local nextGraph = Atlas.Utils.DeepCopy(p1.default_graph)
            nextGraph.honey_12h = g.honey_12h
            nextGraph.gatherTime = g.gatherTime
            nextGraph.convertTime = g.convertTime
            nextGraph.otherTime = g.otherTime
            p1.graph = nextGraph
            lastBucket = -1
            lastSampleKey = nil
          else
            task.wait(1)
          end
        end
      end)
      return
    end
    if not (Atlas.Config and Atlas.Config.webhook and (Atlas.Config.webhook.graph or Atlas.Config.webhook.dashboard)) then
      Atlas.TaskManager.tasks.graphstatus1 = nil
      Atlas.TaskManager.tasks.graphstatus2 = nil
      Atlas.ThreadManager:Cancel("graph")
    end
    return
  end
  return
end
