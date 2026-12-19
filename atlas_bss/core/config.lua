-- ============================================================================
-- Atlas BSS :: core/config.lua
-- Default Atlas Config table, preset JSON serialization, loading & migration (atlas1/default.json, Preset 1.json)
-- Source: Atlas BSS (exact decompiled logic from Stage 3 IR, zero invented code)
-- ============================================================================

return function(Atlas)
  local _R, _RT = Atlas._R, Atlas.Runtime
  local _toU32 = _RT._toU32

  local v7, v9
  Atlas.Modules.CanPurchase = function(p1, p2, p3)
    if not (p1 and p1.ItemPackages and type(p1.ItemPackages.GetCost) == "function") then
      return nil
    end
    local okCost, cost = pcall(Atlas.ClientStatCache, p1.ItemPackages.GetCost, p2, p3)
    if not okCost or type(cost) ~= "table" then
      return nil
    end
    local list = cost[1] and cost or { cost }
    local lp = Atlas.Player and Atlas.Player.LocalPlayer
    local cs = lp and (lp:FindFirstChild("CoreStats") or (type(lp) == "table" and lp.CoreStats or nil))
    local honeyObj = cs and (cs:FindFirstChild("Honey") or (type(cs) == "table" and cs.Honey or nil))
    local curHoney = (honeyObj and type(honeyObj.Value) == "number") and honeyObj.Value or 0
    for _, item in ipairs(list) do
      if type(item) == "table" then
        if item.Category == "Honey" then
          local amt = tonumber(item.Amount) or 0
          if curHoney < amt then
            return nil
          end
        elseif type(p1.ItemPackages.PlayerHas) == "function" then
          local okHas, hasItem = pcall(Atlas.ClientStatCache, p1.ItemPackages.PlayerHas, item, p3)
          if not (okHas and hasItem) then
            return nil
          end
        else
          return nil
        end
      end
    end
    return true
  end
  Atlas.Config = {
    vars = {
      movement = "Walk",
      cannon = false,
      jumpshortcuts = false,
      tweenspeed = 6,
      wsenabled = false,
      antiglide = false,
      walkspeed = 45,
      smartws = false,
      walkspeed2 = 90,
      outsidefield = false,
      smartcombo = true,
      smartcoconut = true,
      smartshower = true,
      title = false,
      background = false,
      scale = false,
      color = false,
      theme = "Honey Carbon",
      font = "Heavy Sans",
      menukey = "RightControl",
    },
  }
  v7 = {
    field1 = "Dandelion Field",
    field2 = "None",
    field3 = "None",
    fieldinterval = 10,
    multiplefields = false,
    enabled = false,
    sprinklers = false,
    autodig = false,
    scorching = true,
    scorchingscore = 0,
    xflame = false,
    xflametokens = 25,
    pop = true,
    gummy = true,
    blooms = false,
    petals = true,
    bubbles = false,
    coconuts = true,
    combococonuts = true,
    combofield = false,
    comboamount = 100,
    dupedtokens = true,
    smileyboosts = false,
    smileyboosts2 = false,
    flames = false,
    fuzzbombs = false,
    leaves = false,
    sparklesany = true,
    marks = false,
    precise = true,
    precisemark = true,
    precisemarkstand = false,
    showers = true,
    clouds = true,
    balloons = false,
    ignorehoney = true,
    farmposenabled = false,
    farmposition = false,
    sprinklerpos = "Center",
    priority = false,
    dupedtokens2 = false,
    guiding = false,
    guidingfieldsbl = false,
    badges = false,
    badgesbl = false,
    badgesp = "Lowest Pollen Needed",
    badgesclaim = false,
  }
  Atlas.Config.autofarm = v7
  v7 = {
    enabled = false,
    claim = false,
    bestbluefield = false,
    bestredfield = false,
    bestwhitefield = false,
    goomethod = "Gumdrops",
    xmas = false,
    xmasprio = false,
    pollen = true,
    goo = true,
    mobs = true,
    ants = false,
    ragetokens = true,
    puffshrooms = true,
    petals = false,
    nearblooms = false,
    dupedtokens = false,
    windshrine = false,
    memorymatch = true,
    sharebeans = false,
    craft = false,
    items = false,
    toys = false,
    tools = false,
    planters = false,
    allowedplanters = false,
    bearpriority = false,
    bearpriority2 = false,
    feedbees = false,
    levelbees = false,
    treats = false,
    rj = false,
    rjbl = false,
    beebear = false,
    gummybear = false,
    stickbug = false,
    blackbear = false,
    motherbear = false,
    pandabear = false,
    sciencebear = false,
    dapperbear = false,
    onett = false,
    spiritbear = false,
    blackbear2 = false,
    brownbear = false,
    buckobee = false,
    rileybee = false,
    honeybee = false,
    polarbear = false,
  }
  Atlas.Config.autoquest = v7
  Atlas.Config.antilag = {
    tokens = false,
    honeytokens = false,
    particles = false,
    particlesbl = false,
    dupedtokens = false,
    blooms = false,
    marks = false,
    bees = false,
    flowers = false,
    balloons = false,
    textures = false,
    decorations = false,
    norender = false,
    players = false,
    bssui = false,
    main = false,
  }
  Atlas.Config.amulet = {
    ant = false,
    ant2 = false,
    antold = false,
    cog = false,
    cog2 = false,
    cogold = false,
    kb = false,
    kb2 = false,
    kbold = false,
    snail = false,
    snail2 = false,
    snailold = false,
    moon = false,
    star = false,
    rolldouble = false,
  }
  Atlas.Config.assist = { enabled = false, combococonuts = false, showers = false }
  Atlas.Config.beesmas = {
    beesmasfeast = false,
    candles = false,
    gingerbreadhouse = false,
    onettlidart = false,
    samovar = false,
    stockings = false,
    snowmachine = false,
    wintermm = false,
    gummybeacon = false,
    gummybeacon2 = false,
    gummybeacon3 = false,
    snowbear = false,
    roboparty = false,
    partyspawn = false,
    partymobsbl2 = false,
    coolbreeze = false,
    honeymaskwreath = false,
    snowflake = false,
    snowflakeat = 95,
  }
  Atlas.Config.boosters = {
    enabled = false,
    allowed = false,
    fieldsbl = false,
    required = false,
    wanted = 1,
    min = 1,
    dicetime = 90,
  }
  Atlas.Config.convert = {
    honey = true,
    honeyat = 100,
    balloon = false,
    balloonat = 30,
    wait = false,
    waittime = 15,
    precisestand = true,
    precisestandat = 75,
    coconut = false,
    coconutat = 85,
    instant = false,
    instants = false,
    honeymask = false,
    defaultmask = "Diamond Mask",
    balloonbag = false,
    balloonbloat = false,
    festivegift = false,
    convertfield = false,
    enzymes = false,
    resetconvert = false,
  }
  v7 = {
    demonmask = false,
    dmwhitelist = false,
    stingers = false,
    stingers2 = false,
    starsaw = false,
    starsaw2 = false,
    babylove = false,
    babylovefarm = false,
    tunnelbear = false,
    kingbeetle = false,
    avoidmobs = true,
    aphid = true,
    ladybug = false,
    beetle = false,
    spider = false,
    mantis = false,
    scorpion = false,
    werewolf = false,
    vicious = false,
    viciousdaily = false,
    viciousgifted = false,
    viciousignore = false,
    viciousmax = 12,
    viciousmin = 1,
    windy = false,
    windymin = 1,
    windymax = 25,
    windydegrade = false,
    windymaxkills = 5,
    vialsdonate = false,
    vialsmin = 5,
    crab = false,
    crabmethod = "Walk",
    craboil = false,
    mondo = false,
    lootmondo = false,
    mondotime = 15,
    mondoprep = false,
    mondopreptime = 20,
    ant = false,
    antpass = false,
    snail = false,
  }
  Atlas.Config.combat = v7
  Atlas.Config.detected = {
    fastshower = false,
    fastcoconut = false,
    fastcombococonut = false,
    tprare = false,
    rares = false,
  }
  Atlas.Config.dispensers = {
    blueberry = false,
    honey = false,
    strawberry = false,
    treat = false,
    coconut = false,
    antpass = false,
    robopass = false,
    royaljelly = false,
    glue = false,
  }
  Atlas.Config.face = {
    balloons = false,
    gballoons = false,
    bubbles = false,
    gbubbles = false,
    blooms = false,
    center = false,
    fires = false,
    refresh = false,
    shiftlock = false,
    direction = "South",
    method = "BodyGyro",
  }
  Atlas.Config.hive = {
    bee = false,
    buyeggs = true,
    eggsamount = 10,
    buyrj = true,
    rjamount = 100,
    buyall = false,
    rjstopgifted = false,
    rjbeetypes = false,
    rjrarity = false,
    neonberry = true,
    feedtype = "Bitterberry",
    feedamount = 50,
    beetypes = false,
    mutations2 = false,
    lvlup = false,
    buytreats = false,
    buyall2 = false,
    targetlvl = 10,
  }
  Atlas.Config.memorymatch = {
    blacklist = false,
    basic = false,
    mega = false,
    night = false,
    extreme = false,
  }
  local _isTouchMobile = false
  pcall(function()
    local uis = Atlas.Services.UserInputService
    _isTouchMobile = (uis ~= nil and uis.TouchEnabled == true and uis.KeyboardEnabled == false)
  end)
  Atlas.Config.misc = {
    anonymous = false,
    mobiletoggle = _isTouchMobile,
    console = true,
    autorejoin = false,
    follow = false,
    followfieldsbl = false,
    sprinkleronly = false,
    bqbuy = false,
    dapperslots = 5,
    bqbuy2 = false,
    bqdel = false,
    bqdel2 = false,
    realpot = false,
    waxpredictor = false,
  }
  v7 = {
    enabled = false,
    method = "Manual",
    manual = {
      farmfield = false,
      planter1 = {
        harvest = false,
        plant = false,
        ignoresmoking = false,
        planter = "Plastic Planter",
        field1 = "Dandelion Field",
        field2 = "None",
        field3 = "None",
        field4 = "None",
        lastfield = false,
        harvestatpercentage = true,
        harvestat = 100,
        harvestaftertime = false,
        timetoharvest = 4,
      },
      planter2 = {
        harvest = false,
        plant = false,
        ignoresmoking = false,
        planter = "Plastic Planter",
        field1 = "Dandelion Field",
        field2 = "None",
        field3 = "None",
        field4 = "None",
        lastfield = false,
        harvestatpercentage = true,
        harvestat = 100,
        harvestaftertime = false,
        timetoharvest = 4,
      },
      planter3 = {
        harvest = false,
        plant = false,
        ignoresmoking = false,
        planter = "Plastic Planter",
        field1 = "Dandelion Field",
        field2 = "None",
        field3 = "None",
        field4 = "None",
        lastfield = false,
        harvestatpercentage = true,
        harvestat = 100,
        harvestaftertime = false,
        timetoharvest = 4,
      },
    },
  }
  v9 = {
    farmfield = false,
    ignoresmoking = false,
    ignorefielddeg = true,
    preset = "Red",
    allowedplanters = false,
    blacklistedfields = false,
    harvestatpercentage = false,
    harvestat = 100,
    harvestaftertime = true,
    timetoharvest = 2,
    comforting = false,
    motivating = false,
    satisfying = false,
    refreshing = false,
    invigorating = false,
    comfortingp = 1,
    motivatingp = 2,
    satisfyingp = 3,
    refreshingp = 4,
    invigoratingp = 5,
    comfortingmin = 16,
    motivatingmin = 16,
    satisfyingmin = 16,
    refreshingmin = 16,
    invigoratingmin = 16,
    comfortinglastfield = "",
    motivatinglastfield = "",
    satisfyinglastfield = "",
    refreshinglastfield = "",
    invigoratinglastfield = "",
  }
  v7.nectar = v9
  v7.cycles = {
    lastcycle = false,
    started = false,
    cycle1 = {
      planter1 = { planter = "None", field = "Dandelion Field" },
      planter2 = { planter = "None", field = "Dandelion Field" },
      planter3 = { planter = "None", field = "Dandelion Field" },
      ignoresmoking = false,
      harvestatpercentage = true,
      harvestat = 100,
      harvestaftertime = false,
      timetoharvest = 2,
    },
    cycle2 = {
      planter1 = { planter = "None", field = "Dandelion Field" },
      planter2 = { planter = "None", field = "Dandelion Field" },
      planter3 = { planter = "None", field = "Dandelion Field" },
      ignoresmoking = false,
      harvestatpercentage = true,
      harvestat = 100,
      harvestaftertime = false,
      timetoharvest = 2,
    },
    cycle3 = {
      planter1 = { planter = "None", field = "Dandelion Field" },
      planter2 = { planter = "None", field = "Dandelion Field" },
      planter3 = { planter = "None", field = "Dandelion Field" },
      ignoresmoking = false,
      harvestatpercentage = true,
      harvestat = 100,
      harvestaftertime = false,
      timetoharvest = 2,
    },
    cycle4 = {
      planter1 = { planter = "None", field = "Dandelion Field" },
      planter2 = { planter = "None", field = "Dandelion Field" },
      planter3 = { planter = "None", field = "Dandelion Field" },
      ignoresmoking = false,
      harvestatpercentage = true,
      harvestat = 100,
      harvestaftertime = false,
      timetoharvest = 2,
    },
    cycle5 = {
      planter1 = { planter = "None", field = "Dandelion Field" },
      planter2 = { planter = "None", field = "Dandelion Field" },
      planter3 = { planter = "None", field = "Dandelion Field" },
      ignoresmoking = false,
      harvestatpercentage = true,
      harvestat = 100,
      harvestaftertime = false,
      timetoharvest = 2,
    },
  }
  v7.rewards = {
    enabled = false,
    rewards = false,
    swirled = false,
    swirledp = false,
    caustic = false,
    causticp = false,
  }
  Atlas.Config.planters = v7
  Atlas.Config.puffshrooms = {
    enabled = false,
    highlvlpriority = false,
    maintain = false,
    min = 1,
    max = 15,
    mintime = 30,
    rarity = "Common",
    fieldsbl = false,
    priorityfields = false,
  }
  v7 = {
    enabled = false,
    preset = "Red",
    buydrives = false,
    quitround = false,
    disableround = false,
    minround = 15,
    buypass = false,
    passcooldown = 0,
    precise = false,
    precisemin = 5,
    rerollbees = false,
    rerollbeesmax = 2,
    goldcog = true,
    goldcogmax = 6,
    materials = false,
    materials2 = false,
    beepriority = false,
    boosters = false,
    boostersrbc = false,
    boostersround = 20,
    stacker = false,
    stackerrbc = false,
    stackerround = 20,
    bestbluefield = false,
    bestredfield = false,
    bestwhitefield = false,
    goomethod = "Gumdrops",
    homepage = false,
    homepagemin = 1,
    highestcog = false,
    cogconvert = false,
    highestcogmax = 9,
    rerollquests = false,
    rerollquestsmin = 10,
    cogupgrades = true,
    rerollupgrades = false,
    rerollupgradesmax = 2,
    upgrades = false,
    upgrades2 = false,
    mask = false,
    maskmin = 5,
    bluemask = "Diamond Mask",
    redmask = "Demon Mask",
    whitemask = "Gummy Mask",
    tool = false,
    toolmin = 4,
  }
  _R[1] = _toU32(_R[177] + _toU32(_R[72]))
  v7.bluetool = "Tide Popper"
  v7.redtool = "Dark Scythe"
  v7.whitetool = "Gummyballer"
  Atlas.Config.rbc = v7
  Atlas.Config.sprouts = {
    enabled = false,
    fieldsbl = false,
    raritybl = false,
    plant = false,
    plantday = false,
    plantnight = false,
    collect = true,
    amount = false,
    left = 0,
  }
  v7 = {
    enabled = false,
    interrupt = true,
    intwhitelist = false,
    honeystorm = false,
    wealthclock = false,
    sproutsummoner = false,
    meteor = false,
    windshrine = false,
    farmwinds = false,
    windsfieldsbl = false,
    shrineitem = "Gumdrops",
    shrineamount = 1,
    materials = false,
    materials2 = false,
    stacker = false,
    tickets = true,
    stickers1 = false,
    discard = false,
    stickers2 = false,
    printer = false,
    printereggs = false,
    hiddenstickers = false,
    prog = false,
    route = false,
    condenser = false,
    nectars = false,
  }
  Atlas.Config.toys = v7
  Atlas.Config.webhook = {
    enabled = false,
    url = "",
    interval = 5,
    balloon = true,
    nectars = true,
    planters = true,
    items = true,
    console = false,
    questdone = false,
    stickers = false,
    beequips = false,
    drives = true,
    dappershop = true,
    disconnect = false,
    disconnectid = false,
    graph = false,
    graphurl = "",
    dashboard = false,
    key = "",
  }
  Atlas.Config.autoprog = {
    enabled = false,
    hive_color = "Blue",
    target_bees = 50,
    target_level = 12,
    first_petal = "Both (Belt -> Wand)",
    after_goal = "Farm",
    movement_mode = "Hybrid",
    walkspeed = 45,
    antiglide = false,
    autorejoin = true,
    antilag = true,
    buy_ticket_shop_items = true,
    use_star_treats = true,
    auto_star_egg = false,
    roll_gifted_basic = true,
    craft_gear_mats = true,
    auto_amulets = true,
    auto_beequips = true,
    farm_crab = true,
    farm_snail = false,
    do_beesmas = false,
  }
  Atlas.Config.autohop = {
    enabled = false,
    mode = "Solo",
    room = "atlas1",
    min_rarity = "Any",
    turbo = true,
    auto_scout_others = true,
    hop_delay = 1,
    auto_convert = true,
    tg_enabled = false,
    tg_interval = "5 min",
  }
  local DEFAULT_CONFIG_SCHEMA = (Atlas.Utils and Atlas.Utils.DeepCopy) and Atlas.Utils.DeepCopy(Atlas.Config) or nil

  local RESERVED_CONFIG_NAMES = {
    default = true,
    autoprog = true,
    manual_backup = true,
    session = true,
  }
  local WIN_RESERVED_DEVICE_NAMES = {
    con = true, prn = true, aux = true, nul = true,
    com1 = true, com2 = true, com3 = true, com4 = true, com5 = true, com6 = true, com7 = true, com8 = true, com9 = true,
    lpt1 = true, lpt2 = true, lpt3 = true, lpt4 = true, lpt5 = true, lpt6 = true, lpt7 = true, lpt8 = true, lpt9 = true,
  }
  local function sanitizeConfigName(name, allowReserved)
    if type(name) ~= "string" then
      return nil
    end
    local trimmed = string.match(name, "^%s*(.-)%s*$") or ""
    if #trimmed == 0 or #trimmed > 80 then
      return nil
    end
    if string.find(trimmed, "[%c/\\:%*%?\"<>|]") or string.find(trimmed, "..", 1, true) then
      return nil
    end
    if string.sub(trimmed, 1, 1) == "." or string.sub(trimmed, -1) == "." then
      return nil
    end
    local lowerTrimmed = string.lower(trimmed)
    local baseStem = string.match(lowerTrimmed, "^([^%.]+)") or lowerTrimmed
    if WIN_RESERVED_DEVICE_NAMES[baseStem] then
      return nil
    end
    if not allowReserved and RESERVED_CONFIG_NAMES[lowerTrimmed] then
      return nil
    end
    return trimmed
  end
  Atlas.Utils.SanitizeConfigName = sanitizeConfigName

  local function safeIsFolder(path)
    if type(isfolder) ~= "function" then
      return false
    end
    local ok, res = pcall(isfolder, path)
    return ok and res == true
  end
  local function safeMakeFolder(path)
    if type(makefolder) == "function" then
      pcall(makefolder, path)
    end
  end
  local function ensureConfigDir()
    if not safeIsFolder("atlas1") then
      safeMakeFolder("atlas1")
    end
  end
  local function safeIsFile(path)
    if type(isfile) ~= "function" then
      return false
    end
    local ok, res = pcall(isfile, path)
    return ok and res == true
  end
  local function safeReadFile(path)
    if type(readfile) ~= "function" then
      return nil
    end
    local ok, res = pcall(readfile, path)
    if ok and type(res) == "string" then
      return res
    end
    return nil
  end
  local function safeWriteFile(path, content)
    if type(writefile) ~= "function" then
      return false
    end
    ensureConfigDir()
    local ok = pcall(writefile, path, content)
    return ok == true
  end
  local function isFiniteNumber(n)
    return type(n) == "number" and n == n and n ~= math.huge and n ~= -math.huge
  end
  local function mergeSection(dst, src, schema, depth)
    if depth > 6 then
      return
    end
    local refTbl = type(schema) == "table" and schema or dst
    for k, schemaVal in pairs(refTbl) do
      local srcVal = src[k]
      if srcVal ~= nil then
        local schemaType = type(schemaVal)
        local srcType = type(srcVal)
        if schemaType == "table" then
          if srcType == "table" then
            if type(dst[k]) ~= "table" then
              dst[k] = (Atlas.Utils and Atlas.Utils.DeepCopy) and Atlas.Utils.DeepCopy(schemaVal) or {}
            end
            mergeSection(dst[k], srcVal, schemaVal, depth + 1)
          end
        elseif schemaType == "number" then
          if isFiniteNumber(srcVal) then
            dst[k] = srcVal
          elseif srcType == "string" then
            local parsed = tonumber(srcVal)
            if isFiniteNumber(parsed) then
              dst[k] = parsed
            end
          end
        elseif schemaType == "string" then
          if srcType == "string" then
            dst[k] = srcVal
          end
        elseif schemaVal == true then
          if srcType == "boolean" then
            dst[k] = srcVal
          end
        else
          -- Schema default is `false` (toggle or unset table/string/number sentinel):
          -- always replace cleanly so switching presets resets/swaps maps & values.
          if srcType == "table" then
            dst[k] = (Atlas.Utils and Atlas.Utils.DeepCopy) and Atlas.Utils.DeepCopy(srcVal) or srcVal
          elseif srcType == "boolean" or srcType == "string" or isFiniteNumber(srcVal) then
            dst[k] = srcVal
          end
        end
      end
    end
  end
  Atlas.Utils.MergeConfig = function(p1)
    if type(p1) ~= "table" or type(Atlas.Config) ~= "table" then
      return
    end
    for k, v in pairs(Atlas.Config) do
      if k == "autoprog" or (k == "beesmas" and not Atlas.State.IsBeesmas) then
        continue
      end
      local incoming = p1[k]
      if type(v) == "table" and type(incoming) == "table" then
        mergeSection(v, incoming, DEFAULT_CONFIG_SCHEMA and DEFAULT_CONFIG_SCHEMA[k], 1)
      end
    end
    -- Never let legacy hidden toys.prog from old presets silently arm Auto Progression when AutoProg is OFF
    if type(Atlas.Config.toys) == "table" and not (Atlas.Config.autoprog and Atlas.Config.autoprog.enabled == true) then
      Atlas.Config.toys.prog = false
    end
  end
  Atlas.Utils.SaveConfig = function()
    if Atlas.State.SuppressConfigSave or Atlas.State.AutoProgLocked or not Atlas.Config then
      return
    end
    local safeName = sanitizeConfigName(Atlas.State.ConfigName, false)
    if not safeName then
      return
    end
    if type(Atlas.Config.toys) == "table" and not (Atlas.Config.autoprog and Atlas.Config.autoprog.enabled == true) then
      Atlas.Config.toys.prog = false
    end
    local okEnc, encoded = pcall(Atlas.Services.HttpService.JSONEncode, Atlas.Services.HttpService, Atlas.Config)
    if okEnc and type(encoded) == "string" then
      safeWriteFile("atlas1/" .. safeName .. ".json", encoded)
    end
  end
  Atlas.Utils.SaveAutoProgConfig = function()
    if not (Atlas.Config and Atlas.Config.autoprog) then
      return
    end
    local okEnc, encoded = pcall(Atlas.Services.HttpService.JSONEncode, Atlas.Services.HttpService, Atlas.Config.autoprog)
    if okEnc and type(encoded) == "string" then
      safeWriteFile("atlas1/autoprog.json", encoded)
    end
  end
  Atlas.Utils.LoadAutoProgConfig = function()
    if not (Atlas.Config and Atlas.Config.autoprog) then
      return
    end
    if safeIsFile("atlas1/autoprog.json") then
      local raw = safeReadFile("atlas1/autoprog.json")
      if raw and #raw > 0 then
        local okDec, decoded = pcall(Atlas.Services.HttpService.JSONDecode, Atlas.Services.HttpService, raw)
        if okDec and type(decoded) == "table" then
          for k, v in pairs(Atlas.Config.autoprog) do
            local nv = decoded[k]
            if nv ~= nil and type(nv) == type(v) then
              if type(v) ~= "number" or isFiniteNumber(nv) then
                Atlas.Config.autoprog[k] = nv
              end
            end
          end
        end
      end
    end
  end
  ensureConfigDir()
  do
    local okDef, encodedDef = pcall(Atlas.Services.HttpService.JSONEncode, Atlas.Services.HttpService, Atlas.Config)
    if okDef and type(encodedDef) == "string" then
      safeWriteFile("atlas1/default.json", encodedDef)
    end
  end
  do
    local activePreset = nil
    local playerName = Atlas.Player and Atlas.Player.LocalPlayer and tostring(Atlas.Player.LocalPlayer.Name or "") or ""
    local safePlayer = (playerName:gsub("[^%w_%-]", ""))
    local ptrPath = (#safePlayer > 0) and ("atlas1-" .. safePlayer .. ".json") or nil
    if ptrPath and safeIsFile(ptrPath) then
      local rawPtr = safeReadFile(ptrPath)
      if rawPtr then
        local cleanPtr = string.match(rawPtr, "^%s*(.-)%s*$") or ""
        local basePtr = (cleanPtr:gsub("%.json$", ""))
        local safePreset = sanitizeConfigName(basePtr, false)
        if safePreset then
          local presetPath = "atlas1/" .. safePreset .. ".json"
          if safeIsFile(presetPath) then
            local rawCfg = safeReadFile(presetPath)
            if rawCfg then
              local okDec, decoded = pcall(Atlas.Services.HttpService.JSONDecode, Atlas.Services.HttpService, rawCfg)
              if okDec and type(decoded) == "table" then
                Atlas.Utils.MergeConfig(decoded)
                activePreset = safePreset
              else
                warn("[Atlas.Config] Corrupted config " .. presetPath .. ": " .. tostring(decoded))
                safeWriteFile(presetPath .. ".bak", rawCfg)
              end
            end
          end
        end
      end
    end
    if not activePreset then
      activePreset = "Preset 1"
      local p1Path = "atlas1/Preset 1.json"
      if safeIsFile(p1Path) then
        local rawP1 = safeReadFile(p1Path)
        if rawP1 then
          local okDec, decoded = pcall(Atlas.Services.HttpService.JSONDecode, Atlas.Services.HttpService, rawP1)
          if okDec and type(decoded) == "table" then
            Atlas.Utils.MergeConfig(decoded)
          else
            warn("[Atlas.Config] Corrupted Preset 1.json: " .. tostring(decoded))
            safeWriteFile(p1Path .. ".bak", rawP1)
          end
        end
      else
        local okEnc, encoded = pcall(Atlas.Services.HttpService.JSONEncode, Atlas.Services.HttpService, Atlas.Config)
        if okEnc and type(encoded) == "string" then
          safeWriteFile(p1Path, encoded)
        end
      end
    end
    _R[10] = activePreset
    Atlas.State.ConfigName = activePreset
  end
  _R[74] = not Atlas.State.IsBeesmas
  if _R[74] then
    Atlas.Config.autoquest.beebear = false
    Atlas.Config.autoquest.gummybear = false
    Atlas.Config.autoquest.stickbug = false
    Atlas.Config.autoquest.xmas = false
    local safeActive = sanitizeConfigName(_R[10], false) or "Preset 1"
    local okEnc, encoded = pcall(Atlas.Services.HttpService.JSONEncode, Atlas.Services.HttpService, Atlas.Config)
    if okEnc and type(encoded) == "string" then
      safeWriteFile("atlas1/" .. safeActive .. ".json", encoded)
    end
  end
  if _isTouchMobile and Atlas.Config and Atlas.Config.misc then
    Atlas.Config.misc.mobiletoggle = true
  end
  Atlas.Utils.LoadAutoProgConfig()
  return
end
