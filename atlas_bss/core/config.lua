-- ============================================================================
-- Atlas BSS :: core/config.lua
-- Default Atlas Config table, preset JSON serialization, loading & migration (atlas1/default.json, Preset 1.json)
-- Source: Atlas BSS (exact decompiled logic from Stage 3 IR, zero invented code)
-- ============================================================================

return function(Atlas)
  local _R, _RT = Atlas._R, Atlas.Runtime
  local _toU32 = _RT._toU32

  local v7, v9, v11, ok, v114
  Atlas.Modules.CanPurchase = function(p1, p2, p3)
    local v2, k, v, v6
    v2 = Atlas.ClientStatCache(p1.ItemPackages.GetCost, p2, p3)
    if v2 then
      v6 = ipairs
      if not v2[1] then
        v2 = { v2 }
      end
      for k, v in v6(v2) do
        v2 = v.Category == "Honey"
        if v2 and Atlas.Player.LocalPlayer.CoreStats.Honey.Value < v.Amount then
          return
        elseif v.Category ~= "Honey" then
          if not Atlas.ClientStatCache(p1.ItemPackages.PlayerHas, v, p3) then
            return
          end
        end
      end
      return true
    else
      return
    end
  end
  Atlas.Config = {
    vars = {
      movement = "Walk",
      cannon = false,
      jumpshortcuts = false,
      tweenspeed = 6,
      wsenabled = false,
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
    first_petal = "Petal Belt",
    after_goal = "Farm",
    movement_mode = "Hybrid",
    walkspeed = 45,
    autorejoin = true,
    antilag = true,
    buy_cheap_tickets = false,
    max_ticket_honey_pct = 5,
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
  Atlas.Utils.MergeConfig = function(p1)
    local k, v, k2, v2, k3, v3, v10, v11, v12
    for k, v in pairs(Atlas.Config) do
      if k == "autoprog" then
        continue
      end
      v11 = p1[k]
      k2 = k ~= "beesmas"
      if k2 then
        if type(v11) == "table" then
          for k2, v2 in pairs(v) do
            v12 = v11[k2]
            if v12 ~= nil then
              k3 = type(v2) ~= "table"
              if k3 or type(v12) ~= "table" then
                v[k2] = v12
              else
                for k3, v3 in pairs(v2) do
                  v10 = v12[k3]
                  if v10 ~= nil then
                    v2[k3] = v10
                  end
                end
              end
            end
          end
        end
      else
        k2 = Atlas.State.IsBeesmas
        if k2 then
          if type(v11) == "table" then
            for k2, v2 in pairs(v) do
              v12 = v11[k2]
              if v12 ~= nil then
                k3 = type(v2) ~= "table"
                if k3 or type(v12) ~= "table" then
                  v[k2] = v12
                else
                  for k3, v3 in pairs(v2) do
                    v10 = v12[k3]
                    if v10 ~= nil then
                      v2[k3] = v10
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
  Atlas.Utils.SaveConfig = function()
    if Atlas.State.SuppressConfigSave or Atlas.State.AutoProgLocked or type(Atlas.State.ConfigName) ~= "string" or Atlas.State.ConfigName == "" or not Atlas.Config then
      return
    end
    pcall(function()
      writefile("atlas1/" .. Atlas.State.ConfigName .. ".json", Atlas.Services.HttpService:JSONEncode(Atlas.Config))
    end)
  end
  Atlas.Utils.SaveAutoProgConfig = function()
    if not (Atlas.Config and Atlas.Config.autoprog) then
      return
    end
    pcall(function()
      writefile("atlas1/autoprog.json", Atlas.Services.HttpService:JSONEncode(Atlas.Config.autoprog))
    end)
  end
  Atlas.Utils.LoadAutoProgConfig = function()
    if not (Atlas.Config and Atlas.Config.autoprog) then
      return
    end
    if type(isfile) == "function" and isfile("atlas1/autoprog.json") and type(readfile) == "function" then
      local raw = readfile("atlas1/autoprog.json")
      local okDec, decoded = pcall(Atlas.Services.HttpService.JSONDecode, Atlas.Services.HttpService, raw)
      if okDec and type(decoded) == "table" then
        for k, v in pairs(Atlas.Config.autoprog) do
          if decoded[k] ~= nil and type(decoded[k]) == type(v) then
            Atlas.Config.autoprog[k] = decoded[k]
          end
        end
      end
    end
  end
  if not isfolder("atlas1") then
    makefolder("atlas1")
  end
  Atlas.State.ConfigName = Atlas.Config
  writefile("atlas1/default.json", Atlas.Services.HttpService:JSONEncode(Atlas.State.ConfigName))
  do
    local _subInit_1 = if isfile("atlas1-" .. Atlas.Player.LocalPlayer.Name .. ".json") then 67024 else 17737
    local _pc_1 = _subInit_1
    while _pc_1 and _pc_1 ~= 67446 do
      if _pc_1 <= 67024 then
        if _pc_1 <= 49918 then
          if _pc_1 <= 49914 then
            if _pc_1 <= 17737 then
              if isfile("atlas1/Preset 1.json") then
                _pc_1 = 73378
              else
                _pc_1 = 73369
              end
            else
              if Atlas.State.ConfigName then
                _pc_1 = 49943
              else
                _pc_1 = 17737
              end
            end
          else
            v114 = readfile("atlas1/" .. v11)
            Atlas.State.ConfigName = Atlas.Services.HttpService.JSONDecode
            ok, Atlas.State.ConfigName = pcall(Atlas.State.ConfigName, Atlas.Services.HttpService, v114)
            if ok then
              _pc_1 = 49914
            else
              _pc_1 = 49934
            end
          end
        else
          if _pc_1 <= 49943 then
            if _pc_1 <= 49934 then
              warn(Atlas.State.ConfigName)
              writefile("atlas1/" .. v11 .. ".bak", v114)
              _pc_1 = 17737
            else
              _R[10] = string.gsub(v11, ".json", "")
              Atlas.Utils.MergeConfig(Atlas.State.ConfigName)
              if _R[10] then
                _pc_1 = 67446
              else
                _pc_1 = 17737
              end
            end
          else
            v11 = readfile("atlas1-" .. Atlas.Player.LocalPlayer.Name .. ".json")
            if isfile("atlas1/" .. v11) then
              _pc_1 = 49918
            else
              _pc_1 = 17737
            end
          end
        end
      else
        if _pc_1 <= 73378 then
          if _pc_1 <= 73369 then
            if _pc_1 <= 73365 then
              Atlas.Utils.MergeConfig(Atlas.State.ConfigName)
              _R[10] = "Preset 1"
              _pc_1 = 67446
            else
              writefile("atlas1/Preset 1.json", Atlas.Services.HttpService:JSONEncode(Atlas.Config))
              _R[10] = "Preset 1"
              _pc_1 = 67446
            end
          else
            v114 = readfile("atlas1/Preset 1.json")
            Atlas.State.ConfigName = Atlas.Services.HttpService.JSONDecode
            ok, Atlas.State.ConfigName = pcall(Atlas.State.ConfigName, Atlas.Services.HttpService, v114)
            if ok then
              _pc_1 = 73388
            else
              _pc_1 = 73390
            end
          end
        else
          if _pc_1 <= 73388 then
            _R[10] = "Preset 1"
            if Atlas.State.ConfigName then
              _pc_1 = 73365
            else
              _pc_1 = 67446
            end
          else
            warn(Atlas.State.ConfigName)
            writefile("atlas1/Preset 1.json.bak", v114)
            _R[10] = "Preset 1"
            _pc_1 = 67446
          end
        end
      end
    end
  end
  _R[74] = not Atlas.State.IsBeesmas
  if _R[74] then
    Atlas.Config.autoquest.beebear = false
    Atlas.Config.autoquest.gummybear = false
    Atlas.Config.autoquest.stickbug = false
    Atlas.Config.autoquest.xmas = false
    writefile("atlas1/" .. _R[10] .. ".json", Atlas.Services.HttpService:JSONEncode(Atlas.Config))
  end
  if _isTouchMobile and Atlas.Config and Atlas.Config.misc then
    Atlas.Config.misc.mobiletoggle = true
  end
  Atlas.Utils.LoadAutoProgConfig()
  return
end
