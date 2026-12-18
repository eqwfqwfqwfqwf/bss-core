-- ============================================================================
-- Atlas BSS :: ui/tabs/toys.lua
-- UI Tab 7: Toys & Hive — Atlas Glass UI v4 (Sub-Tabs: Core & Boosters, Dispensers & MM, Shrine & Shop, Amulets & Hive)
-- ============================================================================

return function(Atlas)
  local _RT = Atlas.Runtime
  local hookfunction = _RT.hookFunction
  local newcclosure = _RT.newCClosure
  local function isfunctionhooked(fn)
    return _RT.isFunctionHooked(Atlas, fn)
  end

  local toysUI = {}
  Atlas.UI.Elements.toys = toysUI

  local Icons = Atlas.UI.Icons
  local _, tabRec = Atlas.UI.AddTab("Toys", 7, Icons.Ids.toys, true)
  local coreCol1, coreCol2 = tabRec.AddSubTab("Core & Boosters", "flame", true)
  local dispCol1, dispCol2 = tabRec.AddSubTab("Dispensers & MM", "coins", false)
  local shopCol1, shopCol2 = tabRec.AddSubTab("Shrine & Shop", "crown", false)
  local hiveCol1, hiveCol2 = tabRec.AddSubTab("Amulets & Hive", "hexagon", false)

  local dispensersCfg = Atlas.Config.dispensers
  local memorymatchCfg = Atlas.Config.memorymatch
  local boostersCfg = Atlas.Config.boosters
  local beesmasCfg = Atlas.Config.beesmas
  local amuletCfg = Atlas.Config.amulet
  local miscCfg = Atlas.Config.misc
  local toysCfg = Atlas.Config.toys
  local hiveCfg = Atlas.Config.hive

  local function openModalButton(btnText, modalTitle, sec, cfgTbl, cfgKey)
    local addModal = (Atlas.UI and Atlas.UI.AddModal) or (Atlas._R and Atlas._R[65])
    if type(addModal) == "function" then
      return addModal(btnText, modalTitle, sec, cfgTbl, cfgKey)
    end
    return nil
  end

  local function callTimer(name, ...)
    local fn = Atlas.State and Atlas.State.Timers and Atlas.State.Timers[name]
    if type(fn) == "function" then
      return fn(...)
    end
  end

  local function enableAutoToysIfNeeded(enabled)
    if enabled and not toysCfg.enabled and toysUI.enabled then
      Atlas.UI.Controls.ToggleSwitch(toysUI.enabled, true)
    end
  end

  -- === Sub-Tab 1 (Core & Boosters, Col 1): Toys ===
  local toysSec = Atlas.UI.AddSection("Toys", coreCol1, nil, { Icon = "toys" })
  toysUI.enabled = Atlas.UI.AddToggle("Auto Toys", toysSec, function(enabled)
    callTimer("toys", "toggle", enabled)
  end, toysCfg, "enabled")

  toysUI.interrupt = Atlas.UI.AddToggle("Allow Gather Interrupt", toysSec, function(enabled)
    if toysUI.intwhitelist and toysUI.intwhitelist.Instance then
      toysUI.intwhitelist.Instance.Visible = not enabled
    end
    Atlas.UI.Controls.RefreshFolder(toysSec)
  end, toysCfg, "interrupt", { Tooltip = "If to stop farming when planters\nor other things are ready" })

  toysUI.intwhitelist = Atlas.UI.AddDropdown("Gather Interrupt Whitelist", toysSec, { "Combat", "Planters", "Quests", "Toys" }, nil, nil, toysCfg, "intwhitelist", { Multiple = true })

  -- === Sub-Tab 1 (Core & Boosters, Col 2): Miscellaneous ===
  local miscSec = Atlas.UI.AddSection("Miscellaneous", coreCol1, coreCol2, { Icon = "sparkles" })
  local MISC_TOYS = {
    { "Auto Honeystorm", "honeystorm", nil, nil },
    { "Auto Wealth Clock", "wealthclock", nil, nil },
    { "Auto Sprout Summoner", "sproutsummoner", nil, nil },
    { "Auto Meteor Shower", "meteor", "Mythic Meteor Shower", { Cannon = true } },
  }
  for _, entry in ipairs(MISC_TOYS) do
    local label, key, toyName, opts = entry[1], entry[2], entry[3], entry[4]
    local resolvedToyName = toyName or string.sub(label, 6)
    toysUI[key] = Atlas.UI.AddToggle(label, miscSec, function(enabled)
      callTimer("toys", resolvedToyName, enabled)
      enableAutoToysIfNeeded(enabled)
    end, toysCfg, key, opts)
  end
  -- === Sub-Tab 1 (Core & Boosters, Col 1): Boosters ===
  local boostersSec = Atlas.UI.AddSection("Boosters", coreCol1, nil, { Icon = "flame" })
  local function onBoostersChanged()
    callTimer("boosters")
  end

  toysUI.boosters = Atlas.UI.AddToggle("Auto Boosters", boostersSec, function(enabled)
    callTimer("boosters", enabled)
    enableAutoToysIfNeeded(enabled)
  end, boostersCfg, "enabled")
  toysUI.required = Atlas.UI.AddToggle("Require Field Booster", boostersSec, onBoostersChanged, boostersCfg, "required", { Tooltip = "Requires a field booster before using\nany other boosters" })
  toysUI.fieldsbl = Atlas.UI.AddDropdown("Allowed Fields", boostersSec, Atlas.State.FieldTokens, true, onBoostersChanged, boostersCfg, "fieldsbl", { Field = true, Multiple = true, Blacklist = true })
  toysUI.allowed = Atlas.UI.AddDropdown("Allowed Boosters", boostersSec, {
    "Field Booster",
    "Blue Field Booster",
    "Red Field Booster",
    "Loaded Dice",
    "Smooth Dice",
    "Field Dice",
    "Glitter",
  }, nil, onBoostersChanged, boostersCfg, "allowed", { Multiple = true })
  toysUI.min = Atlas.UI.AddSlider("Minimum Field Boost To Farm", boostersSec, onBoostersChanged, 1, 4, boostersCfg, "min", { Left = true })
  toysUI.wanted = Atlas.UI.AddSlider("Wanted Field Boost", boostersSec, onBoostersChanged, 1, 4, boostersCfg, "wanted", { Left = true })
  toysUI.dicetime = Atlas.UI.AddSlider("Min Time Left To Roll Dice", boostersSec, onBoostersChanged, 0, 120, boostersCfg, "dicetime", { Left = true })

  -- === Sub-Tab 1 (Core & Boosters, Col 2): Beesmas & Gummy Beacon ===
  if Atlas.State.IsBeesmas then
    local beesmasSec = Atlas.UI.AddSection("Beesmas", coreCol1, coreCol2, { Icon = "gift" })
    local BEESMAS_TOYS = {
      { "Auto Beesmas Feast", "beesmasfeast", nil },
      { "Auto Candles", "candles", "Honeyday Candles" },
      { "Auto Gingerbread House", "gingerbreadhouse", nil },
      { "Auto Onett's Lid Art", "onettlidart", nil },
      { "Auto Samovar", "samovar", nil },
      { "Auto Stockings", "stockings", nil },
      { "Auto Snow Machine", "snowmachine", nil },
    }
    for _, entry in ipairs(BEESMAS_TOYS) do
      local label, key, toyName = entry[1], entry[2], entry[3]
      local resolvedToyName = toyName or string.sub(label, 6)
      toysUI[key] = Atlas.UI.AddToggle(label, beesmasSec, function(enabled)
        callTimer("toys", resolvedToyName, enabled)
        enableAutoToysIfNeeded(enabled)
      end, beesmasCfg, key)
    end

    Atlas.UI.AddButton("Check Gingerbread House", beesmasSec, function()
      local toysFolder = workspace:FindFirstChild("Toys")
      local gbHouse = toysFolder and toysFolder:FindFirstChild("Gingerbread House")
      local cdObj = gbHouse and gbHouse:FindFirstChild("PlaytimeCooldown")
      if not gbHouse or not cdObj or type(cdObj.Value) ~= "number" or cdObj.Value <= 0 then
        Atlas.UI.Notify("Gingerbread House", "0")
        return
      end
      local okT, btnTxt, btnCol = pcall(Atlas.ClientStatCache, Atlas.GameModules.ToyButtonText, Atlas.Player.LocalPlayer, gbHouse)
      if okT and btnTxt and btnCol ~= "Red" then
        local okS, stats = pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.Get)
        if okS and type(stats) == "table" then
          local okP, totalPlay = pcall(Atlas.ClientStatCache, Atlas.Modules.StatTools.GetTotalPlaytime, stats, true)
          totalPlay = (okP and type(totalPlay) == "number") and totalPlay or 0
          local gbPlay = (type(stats.SystemTimes) == "table" and tonumber(stats.SystemTimes.GingerbreadPlaytime)) or totalPlay
          local gbcRem = (type(stats.Totals) == "table" and tonumber(stats.Totals.GBCRem)) or 0
          local totalAmt = (totalPlay - gbPlay + 10) / cdObj.Value + gbcRem
          local count = math.floor(totalAmt)
          local nextMins = math.max(0, math.floor((1 - (totalAmt - count)) * cdObj.Value / 60))
          Atlas.UI.Notify("Gingerbread House", "Amount: " .. tostring(math.max(count, 1)) .. "\nTime For Next: " .. tostring(nextMins) .. "mins")
          return
        end
      end
      Atlas.UI.Notify("Gingerbread House", "0")
    end, { Variant = "ghost", Icon = "gift" })

    local function onGummyBeaconChanged()
      local active = (beesmasCfg.gummybeacon and Atlas.State.Trackers and Atlas.State.Trackers.gummybeacon) or nil
      if Atlas.TaskManager and Atlas.TaskManager.Cancel then
        Atlas.TaskManager:Cancel("gummybeacon", active, Atlas.TaskManager.task1, "cancelled", true)
      end
    end

    local gummySec = Atlas.UI.AddSection("Gummy Beacon", coreCol1, coreCol2, { Icon = "droplet" })
    toysUI.gummybeacon = Atlas.UI.AddToggle("Auto Gummy Beacon", gummySec, onGummyBeaconChanged, beesmasCfg, "gummybeacon")
    toysUI.gummybeacon2 = Atlas.UI.AddToggle("Auto Activate", gummySec, function(enabled)
      callTimer("toys", "Gummy Beacon", enabled)
    end, beesmasCfg, "gummybeacon2")
    toysUI.gummybeacon3 = Atlas.UI.AddDropdown("Allowed Fields", gummySec, Atlas.State.FieldTokens, true, onGummyBeaconChanged, beesmasCfg, "gummybeacon3", { Field = true, Multiple = true, Blacklist = true })
  end

  -- === Sub-Tab 2 (Dispensers & MM, Col 1): Dispensers ===
  local dispensersSec = Atlas.UI.AddSection("Dispensers", dispCol1, nil, { Icon = "coins" })
  local DISPENSERS = {
    { "Auto Blueberry Dispenser", "blueberry", { Group = true } },
    { "Auto Honey Dispenser", "honey", { Group = true } },
    { "Auto Strawberry Dispenser", "strawberry", { Group = true } },
    { "Auto Treat Dispenser", "treat", { Group = true } },
    { "Auto Coconut Dispenser", "coconut", nil },
    { "Auto Ant Pass Dispenser", "antpass", nil },
    { "Auto Robo Pass Dispenser", "robopass", nil },
    { "Auto Royal Jelly Dispenser", "royaljelly", { Cannon = true } },
    { "Auto Glue Dispenser", "glue", nil },
  }
  for _, entry in ipairs(DISPENSERS) do
    local label, key, opts = entry[1], entry[2], entry[3]
    local baseName = string.sub(label, 6)
    local toyName = (string.find(key, "pass", 1, true) or key == "royaljelly") and ("Free " .. baseName) or baseName
    toysUI[key] = Atlas.UI.AddToggle(label, dispensersSec, function(enabled)
      callTimer("toys", toyName, enabled)
      enableAutoToysIfNeeded(enabled)
    end, dispensersCfg, key, opts)
  end

  -- === Sub-Tab 2 (Dispensers & MM, Col 2): Memory Match ===
  local mmSec = Atlas.UI.AddSection("Memory Match", dispCol1, dispCol2, { Icon = "award" })
  local MM_ITEMS = {
    Treat = "2028574353",
    ["Sunflower Seed"] = "1952682401",
    Strawberry = "1952740625",
    Pineapple = "1952796032",
    Blueberry = "2028453802",
    Coconut = "3012679515",
    Gumdrops = "1838129169",
    ["Field Dice"] = "2863468407",
    ["Jelly Beans"] = "3080740120",
    ["Moon Charm"] = "2306224708",
    ["Royal Jelly"] = "1471882621",
  }

  toysUI.blacklist = Atlas.UI.AddDropdown("Blacklisted Items", mmSec, MM_ITEMS, true, function(selected)
    local mm = Atlas.Features and Atlas.Features.MemoryMatch
    if type(mm) ~= "table" or type(mm.blacklist) ~= "table" then
      return
    end
    local tbl = type(selected) == "table" and selected or nil
    for itemName, assetId in pairs(MM_ITEMS) do
      mm.blacklist[assetId] = (tbl and tbl[itemName]) and true or nil
    end
  end, memorymatchCfg, "blacklist", { Multiple = true })

  local MM_GAMES = {
    { "Auto Memory Match", "basic" },
    { "Auto Mega Memory Match", "mega" },
    { "Auto Night Memory Match", "night" },
    { "Auto Extreme Memory Match", "extreme" },
  }
  for _, entry in ipairs(MM_GAMES) do
    local label, key = entry[1], entry[2]
    local toyName = string.sub(label, 6)
    toysUI[key] = Atlas.UI.AddToggle(label, mmSec, function(enabled)
      callTimer("toys", toyName, enabled)
      enableAutoToysIfNeeded(enabled)
    end, memorymatchCfg, key)
  end

  if Atlas.State.IsBeesmas then
    toysUI.wintermm = Atlas.UI.AddToggle("Auto Winter Memory Match", mmSec, function(enabled)
      callTimer("toys", "Winter Memory Match", enabled)
      enableAutoToysIfNeeded(enabled)
    end, beesmasCfg, "wintermm")
  end

  -- === Sub-Tab 3 (Shrine & Shop, Col 1): Wind Shrine ===
  local shrineSec = Atlas.UI.AddSection("Wind Shrine", shopCol1, nil, { Icon = "wind" })
  toysUI.windshrine = Atlas.UI.AddToggle("Auto Wind Shrine", shrineSec, function(enabled)
    callTimer("windshrine")
    enableAutoToysIfNeeded(enabled)
  end, toysCfg, "windshrine")

  local function onFarmWindsChanged()
    if Atlas.TaskManager and Atlas.TaskManager.Cancel then
      Atlas.TaskManager:Cancel("fieldwinds", toysCfg.farmwinds, Atlas.TaskManager.task1, "cancelled", true)
    end
  end
  toysUI.farmwinds = Atlas.UI.AddToggle("Farm Winds", shrineSec, onFarmWindsChanged, toysCfg, "farmwinds")
  toysUI.windsfieldsbl = Atlas.UI.AddDropdown("Allowed Fields", shrineSec, Atlas.State.FieldTokens, true, onFarmWindsChanged, toysCfg, "windsfieldsbl", { Field = true, Multiple = true, Blacklist = true })

  toysUI.shrineitem = Atlas.UI.AddTextBox("Item Name", 0, shrineSec, function(rawInput)
    local eggTypes = Atlas.Modules and Atlas.Modules.EggTypes
    if type(eggTypes) ~= "table" or type(rawInput) ~= "string" or rawInput == "" then
      return
    end
    local exact = eggTypes[rawInput]
    if type(exact) == "table" and exact.DonatableToWindShrine then
      callTimer("windshrine")
      return
    end
    local query = string.lower(rawInput)
    local bestScore = -1
    local bestKey = nil
    for k, v in pairs(eggTypes) do
      if type(v) == "table" and v.DonatableToWindShrine then
        local kLower = string.lower(tostring(k))
        local dStr = tostring(v.DisplayName or k)
        local dLower = string.lower(dStr)
        local score = 0
        if kLower == query or dLower == query then
          score = 100
        elseif string.sub(kLower, 1, #query) == query or string.sub(dLower, 1, #query) == query then
          score = 50
        elseif string.find(kLower, query, 1, true) or string.find(dLower, query, 1, true) then
          score = 10
        end
        if score > 0 then
          score = score - math.min(#tostring(k), #dStr) / 100
          if score > bestScore then
            bestScore = score
            bestKey = k
          end
        end
      end
    end
    if bestKey then
      toysCfg.shrineitem = bestKey
      if Atlas.Utils and Atlas.Utils.SaveConfig then
        Atlas.Utils.SaveConfig()
      end
      if toysUI.shrineitem and toysUI.shrineitem.Instance then
        toysUI.shrineitem.Instance.Text = bestKey
      end
      callTimer("windshrine")
    end
  end, toysCfg, "shrineitem", { Size = 200 })

  toysUI.shrineamount = Atlas.UI.AddTextBox("Amount", 0, shrineSec, function(rawVal)
    local n = tonumber(rawVal)
    local clamped
    if not n or n ~= n or math.abs(n) == math.huge or n < 1 then
      clamped = 1
    elseif n > 500 then
      clamped = 500
    else
      clamped = math.floor(n)
    end
    if clamped ~= rawVal then
      toysCfg.shrineamount = clamped
      if Atlas.Utils and Atlas.Utils.SaveConfig then
        Atlas.Utils.SaveConfig()
      end
      Atlas.UI.Controls.SetTextBox(toysUI.shrineamount, clamped)
      return
    end
    if toysCfg.shrineamount ~= clamped then
      toysCfg.shrineamount = clamped
    end
    callTimer("windshrine")
  end, toysCfg, "shrineamount", { Size = 200, Number = true })

  Atlas.UI.AddButton("Check Favour", shrineSec, function()
    local ok, favor = pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.Get, nil, { "WindShrine", "WindyFavor" })
    local formatted = (ok and type(favor) == "number") and (Atlas.Utils.FormatNumber(favor) or tostring(favor)) or "0"
    Atlas.UI.Notify("Wind Shrine Favour", "Favour: " .. tostring(formatted))
  end, { Variant = "ghost", Icon = "wind" })

  -- === Sub-Tab 3 (Shrine & Shop, Col 1): Materials ===
  local matsSec = Atlas.UI.AddSection("Materials", shopCol1, nil, { Icon = "box" })
  toysUI.materials = Atlas.UI.AddToggle("Auto Materials", matsSec, function(enabled)
    if Atlas.TaskManager and Atlas.TaskManager.tasks then
      Atlas.TaskManager.tasks.materials = enabled and true or nil
    end
    enableAutoToysIfNeeded(enabled)
  end, toysCfg, "materials")
  openModalButton("Configure Materials", "Materials", matsSec, toysCfg, "materials2")

  -- === Sub-Tab 3 (Shrine & Shop, Col 2): Stickers ===
  local stickersSec = Atlas.UI.AddSection("Stickers", shopCol1, shopCol2, { Icon = "star" })
  toysUI.stacker = Atlas.UI.AddToggle("Auto Sticker Stacker", stickersSec, function(enabled)
    callTimer("stacker")
    enableAutoToysIfNeeded(enabled)
  end, toysCfg, "stacker")
  toysUI.tickets = Atlas.UI.AddToggle("Use Tickets If No Sticker", stickersSec, function()
    callTimer("stacker")
  end, toysCfg, "tickets")
  openModalButton("Configure Stickers", "Stacker Stickers", stickersSec, toysCfg, "stickers1")

  toysUI.discard = Atlas.UI.AddToggle("Auto Discard Stickers", stickersSec, function(enabled)
    local discardFn = Atlas._R and Atlas._R[111]
    if type(discardFn) == "function" then
      discardFn(enabled)
    end
  end, toysCfg, "discard")
  openModalButton("Configure Stickers", "Discard Stickers", stickersSec, toysCfg, "stickers2")

  toysUI.printer = Atlas.UI.AddToggle("Auto Sticker Printer", stickersSec, function(enabled)
    callTimer("toys", "Sticker Printer", enabled)
    enableAutoToysIfNeeded(enabled)
  end, toysCfg, "printer")

  local PRINTER_EGGS = {
    "Basic Egg",
    "Silver Egg",
    "Gold Egg",
    "Diamond Egg",
    "Mythic Egg",
    "Star Egg",
    "Gifted Silver Egg",
    "Gifted Gold Egg",
    "Gifted Diamond Egg",
    "Gifted Mythic Egg",
  }
  toysUI.printereggs = Atlas.UI.AddDropdown("Egg Types", stickersSec, PRINTER_EGGS, nil, function()
    if toysCfg.printer then
      callTimer("toys", "Sticker Printer", false)
      callTimer("toys", "Sticker Printer", true)
    end
  end, toysCfg, "printereggs", { Multiple = true })

  local hiddenStickerWarnTs = nil
  toysUI.hiddenstickers = Atlas.UI.AddToggle("Auto Collect Hidden Stickers", stickersSec, function(enabled)
    if enabled and not (hiddenStickerWarnTs and (os.clock() - hiddenStickerWarnTs) <= 4) then
      hiddenStickerWarnTs = os.clock()
      Atlas.UI.Controls.ToggleSwitch(toysUI.hiddenstickers, false, true)
      Atlas.UI.Notify("Hidden Stickers", "This cannot detect how many bees are\nneeded for the zones that stickers are in")
      return
    end
    hiddenStickerWarnTs = nil
    if Atlas.ConnectionManager and Atlas.ConnectionManager.hiddenstickers then
      Atlas.ConnectionManager.hiddenstickers(enabled)
    end
    if Atlas.TaskManager and Atlas.TaskManager.Cancel then
      Atlas.TaskManager:Cancel("hiddenstickers", enabled, Atlas.TaskManager.task1, "cancelled", true)
    end
  end, toysCfg, "hiddenstickers", { Tween = true })

  -- === Sub-Tab 3 (Shrine & Shop, Col 2): Dapper Bear Shop ===
  local dapperSec = Atlas.UI.AddSection("Dapper Bear Shop", shopCol1, shopCol2, { Icon = "crown" })
  toysUI.bqbuy = Atlas.UI.AddToggle("Auto Buy Beequips", dapperSec, function(enabled)
    callTimer("dappershop")
    enableAutoToysIfNeeded(enabled)
  end, miscCfg, "bqbuy")
  toysUI.dapperslots = Atlas.UI.AddSlider("Allowed Slots", dapperSec, function()
    callTimer("dappershop")
  end, 1, 5, miscCfg, "dapperslots", { Left = true })
  openModalButton("Beequips To Buy", "BQs To Buy", dapperSec, miscCfg, "bqbuy2")

  toysUI.bqdel = Atlas.UI.AddToggle("Auto Delete Beequips", dapperSec, function(enabled)
    enableAutoToysIfNeeded(enabled)
    if enabled then
      if Atlas.ThreadManager:Get("beequipsdel") then
        return
      end
      Atlas.ThreadManager:Add("beequipsdel", function()
        while Atlas.State and Atlas.State.SyncCounter ~= nil do
          if toysCfg.enabled and type(miscCfg.bqdel2) == "table" and Atlas.GameModules and Atlas.GameModules.ClientStatCache then
            local okS, stats = pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.UpdateIfOlderThan, nil, 29)
            if okS and type(stats) == "table" and type(stats.Beequips) == "table" then
              local bqTypes = (Atlas.Modules and Atlas.Modules.BeequipTypes) or {}
              for _, cat in ipairs({ "Storage", "Inbox" }) do
                local bucket = stats.Beequips[cat]
                if type(bucket) == "table" then
                  for _, bqItem in ipairs(bucket) do
                    if type(bqItem) == "table" and not bqItem.W and type(bqItem.Q) == "number" then
                      local bqType = bqTypes[bqItem.T]
                      local cfgRow = bqType and miscCfg.bqdel2[bqType.DisplayName]
                      if type(cfgRow) == "table" and cfgRow[1] then
                        local pot = bqItem.Q * 5
                        local minPot = tonumber(cfgRow[2]) or 0
                        if cfgRow[3] or math.floor(pot) < minPot then
                          Atlas.UI.Console.log("Discarding", bqType.DisplayName, "with", math.round(pot * 10) / 10, "potential")
                          if Atlas.Events and Atlas.Events.BeequipEvent then
                            pcall(function() Atlas.Events.BeequipEvent:FireServer("Discard", { BeequipIDs = bqItem.IDs }) end)
                          end
                          task.wait(0.25)
                        end
                      end
                    end
                  end
                end
              end
            end
            task.wait(30)
          else
            task.wait(5)
          end
        end
      end)
      return
    end
    Atlas.ThreadManager:Cancel("beequipsdel")
  end, miscCfg, "bqdel")
  openModalButton("Configure Delete", "BQs To Delete", dapperSec, miscCfg, "bqdel2")

  -- Beequip Real Potential & Wax Predictor Inspector Hooks
  local beequipFromData = nil
  do
    local okBF, bfMod = pcall(function() return require(Atlas.Services.ReplicatedStorage.Beequips.BeequipFile) end)
    if okBF and type(bfMod) == "table" then
      beequipFromData = bfMod.FromData
    end
  end

  local waxStatRows = {}
  local waxVariants = {}
  local lastQualityLabel = nil
  local WAX_IDS = { Soft = 1, Hard = 2, Caustic = 3, Debug = 5 }

  local function deepEqual(a, b)
    if type(a) ~= type(b) then
      return false
    elseif type(a) ~= "table" then
      return a == b
    end
    for k, v in pairs(a) do
      if not deepEqual(v, b[k]) then
        return false
      end
    end
    for k2, v2 in pairs(b) do
      if not deepEqual(v2, a[k2]) then
        return false
      end
    end
    return true
  end

  local function restoreAndDestroyWaxPredictor()
    for _, rowInst in ipairs(waxStatRows) do
      pcall(function() rowInst:Destroy() end)
    end
    table.clear(waxStatRows)
    local savedOpt = Atlas.UI.Templates and Atlas.UI.Templates._waxOptRowRestore
    if type(savedOpt) == "table" and savedOpt.row and savedOpt.parent and savedOpt.parent.Parent then
      pcall(function()
        savedOpt.row.Size = savedOpt.size
        savedOpt.row.Position = savedOpt.pos
        savedOpt.row.Parent = savedOpt.parent
      end)
    end
    if Atlas.UI.Templates then
      Atlas.UI.Templates._waxOptRowRestore = nil
      if Atlas.UI.Templates.waxpredictor then
        pcall(function() Atlas.UI.Templates.waxpredictor:Destroy() end)
        Atlas.UI.Templates.waxpredictor = nil
      end
    end
  end
  Atlas.UI._cleanupWaxPredictor = restoreAndDestroyWaxPredictor

  local function onBeequipInspected(inspector, bqData)
    if type(inspector) ~= "table" or type(bqData) ~= "table" then
      return
    end
    restoreAndDestroyWaxPredictor()
    if miscCfg.realpot and inspector.GeneralInfoGuiBox and inspector.GeneralInfoGuiBox:FindFirstChild("BoxQuality") and type(bqData.Q) == "number" then
      local qLbl = inspector.GeneralInfoGuiBox.BoxQuality
      qLbl.Text = " Potential: " .. tostring(math.round(bqData.Q * 5 * 100) / 100)
      if qLbl:FindFirstChild("TextLabel") then
        qLbl.TextLabel.Text = ""
      end
      lastQualityLabel = qLbl
    end
    if miscCfg.waxpredictor and not (type(bqData.W) == "table" and #bqData.W >= 5) then
      task.spawn(function()
        if type(setthreadidentity) == "function" then
          pcall(setthreadidentity, 8)
        end
        Atlas.Services.RunService.Heartbeat:Wait()
        restoreAndDestroyWaxPredictor()
        local container = inspector.Menu and inspector.Menu:FindFirstChild("Canvas") or inspector.Frame
        if not container then
          return
        end
        if inspector.Menu then
          container.AutomaticCanvasSize = Enum.AutomaticSize.Y
        else
          container.AutomaticSize = Enum.AutomaticSize.Y
        end
        local origWaxRow = container:FindFirstChild("BeequipWaxRow")
        if not origWaxRow then
          return
        end
        local beequipWaxRow = origWaxRow:Clone()
        for _, child in ipairs(beequipWaxRow:GetChildren()) do
          if string.find(child.Name, "Wax", 1, true) then
            child:Destroy()
          end
        end
        local hostFrame = Instance.new("Frame")
        hostFrame.AutomaticSize = Enum.AutomaticSize.Y
        hostFrame.BackgroundTransparency = 1
        hostFrame.Size = UDim2.fromOffset(beequipWaxRow.Size.X.Offset, 0)
        hostFrame.Position = UDim2.fromOffset(beequipWaxRow.Position.X.Offset, beequipWaxRow.Position.Y.Offset + beequipWaxRow.Size.Y.Offset + 4)
        hostFrame.Parent = container
        Atlas.UI.Templates.waxpredictor = hostFrame

        local flay = Instance.new("UIListLayout")
        flay.SortOrder = Enum.SortOrder.LayoutOrder
        flay.Padding = UDim.new(0, 4)
        flay.Parent = hostFrame

        beequipWaxRow.AutomaticSize = Enum.AutomaticSize.Y
        beequipWaxRow.Size = UDim2.fromOffset(beequipWaxRow.Size.X.Offset, 0)
        beequipWaxRow.Position = UDim2.new(0, 0, 0, 0)
        if beequipWaxRow:FindFirstChild("TitleBar") then
          beequipWaxRow.TitleBar.Text = "Wax Predictor"
        end
        beequipWaxRow.Parent = hostFrame

        local pad = Instance.new("UIPadding")
        pad.PaddingLeft = UDim.new(0, 15)
        pad.PaddingRight = UDim.new(0, 15)
        pad.PaddingTop = UDim.new(0, 6)
        pad.PaddingBottom = UDim.new(0, 20)
        pad.Parent = beequipWaxRow

        local rlay = Instance.new("UIListLayout")
        rlay.SortOrder = Enum.SortOrder.LayoutOrder
        rlay.Padding = UDim.new(0, 4)
        rlay.Parent = beequipWaxRow

        if inspector.Menu then
          local optRow = container:FindFirstChild("BeequipOptionsRowCase")
          if optRow then
            Atlas.UI.Templates._waxOptRowRestore = {
              row = optRow,
              parent = optRow.Parent,
              pos = optRow.Position,
              size = optRow.Size,
            }
            hostFrame.Position = UDim2.fromOffset(hostFrame.Position.X.Offset, optRow.Position.Y.Offset)
            optRow.Size = UDim2.new(1, 0, 0, optRow.Size.Y.Offset)
            optRow.Position = UDim2.new(0, 0, 0, 0)
            optRow.Parent = hostFrame
          end
        end

        local rowBox = { Box = beequipWaxRow }
        local varSlider = nil
        local varLbl = nil
        local succLbl = nil
        local onVariantChange = nil

        local function onWaxSelected(waxName)
          local waxId = WAX_IDS[waxName]
          if not waxId then
            return
          end
          local waxDef = Atlas.Modules and Atlas.Modules.WaxTypes and Atlas.Modules.WaxTypes[waxId]
          if succLbl and type(waxDef) == "table" and type(waxDef.SuccessRate) == "number" then
            succLbl.Text = "Wax success chance: " .. tostring(waxDef.SuccessRate * 100) .. "%"
          end
          table.clear(waxVariants)
          if type(beequipFromData) ~= "function" then
            return
          end
          for rollIdx = 1, 16 do
            local sim = Atlas.Utils.DeepCopy(bqData)
            local okF, simRes = pcall(Atlas.ClientStatCache, beequipFromData, sim)
            local simObj = (okF and type(simRes) == "table" and type(simRes.GenerateModifiers) == "function") and simRes or sim
            if okF and type(simObj) == "table" and type(simObj.GenerateModifiers) == "function" then
              if type(simObj.W) ~= "table" then
                simObj.W = {}
              end
              table.insert(simObj.W, { waxId, true, rollIdx })
              local okG, m1, m2, m3 = pcall(Atlas.ClientStatCache, simObj.GenerateModifiers, simObj)
              if okG then
                local matched = false
                for _, existing in ipairs(waxVariants) do
                  if deepEqual(existing.data[1], m1) and deepEqual(existing.data[2], m2) and deepEqual(existing.data[3], m3) then
                    existing.count = existing.count + 1
                    matched = true
                    break
                  end
                end
                if not matched then
                  table.insert(waxVariants, {
                    data = { m1, m2, m3 },
                    waxes = simObj.W,
                    count = 1,
                  })
                end
              end
            end
          end
          if varSlider then
            varSlider.Max = math.max(1, #waxVariants)
            Atlas.UI.Controls.SetSlider(varSlider, 1, true)
          end
          if type(onVariantChange) == "function" then
            onVariantChange(1)
          end
        end

        local waxDd = Atlas.UI.AddDropdown("Wax", rowBox, { "Soft", "Hard", "Caustic", "Debug" }, nil, onWaxSelected, nil, nil, { Width = math.max(80, beequipWaxRow.Size.X.Offset - 30) })

        onVariantChange = function(variantIdx)
          for _, rowInst in ipairs(waxStatRows) do
            pcall(function() rowInst:Destroy() end)
          end
          table.clear(waxStatRows)
          local variant = waxVariants[variantIdx]
          if not variant then
            if varLbl then
              varLbl.Text = "Variant chance: ?"
            end
            return
          end
          if varLbl then
            varLbl.Text = "Variant chance: " .. tostring(math.round(variant.count / 16 * 100 * 100) / 100) .. "%"
          end
          if not inspector.StatsBox then
            return
          end
          local prevW = bqData.W
          bqData.W = variant.waxes
          local okSet = pcall(Atlas.ClientStatCache, inspector.StatsBox.SetBeequipFile, inspector.StatsBox, bqData)
          local okUpd, statsGui = false, nil
          if okSet then
            okUpd, statsGui = pcall(Atlas.ClientStatCache, inspector.StatsBox.UpdateGui, inspector.StatsBox)
          end
          if okUpd and statsGui then
            for _, child in ipairs(statsGui:GetChildren()) do
              if string.find(child.Name, "Row", 1, true) then
                local okClone, cloned = pcall(function() return child:Clone() end)
                if okClone and cloned then
                  table.insert(waxStatRows, cloned)
                  cloned.Size = UDim2.new(1, 0, 0, cloned.Size.Y.Offset)
                  cloned.Parent = beequipWaxRow
                end
              end
            end
          end
          bqData.W = prevW
          pcall(Atlas.ClientStatCache, inspector.StatsBox.SetBeequipFile, inspector.StatsBox, bqData)
          pcall(Atlas.ClientStatCache, inspector.StatsBox.UpdateGui, inspector.StatsBox)
        end

        varSlider = Atlas.UI.AddSlider("Variant", rowBox, onVariantChange, 1, 1, nil, nil, { Left = true, Scale = true, SkipColor = true })
        succLbl = Atlas.UI.AddLabel("Wax success chance: 100%", rowBox)
        varLbl = Atlas.UI.AddLabel("Variant chance: ?", rowBox)

        pcall(function()
          local darkInk = Color3.fromRGB(27, 42, 53)
          if succLbl then succLbl.TextColor3 = darkInk end
          if varLbl then varLbl.TextColor3 = darkInk end
          if waxDd then
            if waxDd.Button then
              waxDd.Button.TextColor3 = Color3.new(1, 1, 1)
              waxDd.Button.BackgroundColor3 = Color3.fromRGB(150, 165, 173)
            end
            if waxDd.Box then
              waxDd.Box.BackgroundColor3 = Color3.fromRGB(150, 165, 173)
            end
            for _, itemEntry in pairs(waxDd.Items or {}) do
              if itemEntry and itemEntry[1] then
                itemEntry[1].TextColor3 = Color3.new(1, 1, 1)
              end
            end
          end
          if varSlider then
            if varSlider.Instance then
              varSlider.Instance.BackgroundColor3 = Color3.fromRGB(150, 165, 173)
              local lbl = varSlider.Instance:FindFirstChild("TextLabel")
              if lbl then lbl.TextColor3 = Color3.new(1, 1, 1) end
            end
            if varSlider.Indicator then
              local indGrad = varSlider.Indicator:FindFirstChildOfClass("UIGradient")
              if indGrad then pcall(function() indGrad:Destroy() end) end
              varSlider.Indicator.BackgroundColor3 = Color3.fromRGB(120, 130, 140)
            end
            if varSlider.Value then
              varSlider.Value.TextColor3 = Color3.new(1, 1, 1)
            end
          end
        end)

        Atlas.UI.Controls.SetDropdown(waxDd, "Soft")
        Atlas.UI.Controls.SetSlider(varSlider, 1, true)
      end)
    end
  end

  local function syncInspectorHooks()
    local fns = {}
    local ok1, m1 = pcall(function() return require(Atlas.Services.ReplicatedStorage.Gui.BeequipMenus.BeequipInspector) end)
    if ok1 and type(m1) == "table" and type(m1.SetBeequipFile) == "function" then
      table.insert(fns, m1.SetBeequipFile)
    end
    local ok2, m2 = pcall(function() return require(Atlas.Services.ReplicatedStorage.Gui.BQInspector) end)
    if ok2 and type(m2) == "table" and type(m2.SetBeequipFile) == "function" then
      table.insert(fns, m2.SetBeequipFile)
    end

    if lastQualityLabel and not miscCfg.realpot then
      pcall(function() lastQualityLabel.Text = " Potential: " end)
      lastQualityLabel = nil
    end
    if Atlas.UI.Templates.waxpredictor and not miscCfg.waxpredictor then
      if Atlas.UI._cleanupWaxPredictor then
        pcall(Atlas.UI._cleanupWaxPredictor)
      else
        pcall(function() Atlas.UI.Templates.waxpredictor:Destroy() end)
        Atlas.UI.Templates.waxpredictor = nil
      end
    end

    if miscCfg.realpot or miscCfg.waxpredictor then
      if Atlas.Runtime and Atlas.Runtime.hasHookFunction and Atlas.Runtime.hasHookFunction() then
        for _, fn in ipairs(fns) do
          if not isfunctionhooked(fn) then
            local origFn = nil
            local okH, orig = pcall(hookfunction, fn, newcclosure(function(a, b)
              if origFn then
                origFn(a, b)
              end
              onBeequipInspected(a, b)
            end))
            if okH and type(orig) == "function" then
              origFn = orig
              Atlas.State.Session[fn] = orig
            end
          end
        end
      end
    else
      for _, fn in ipairs(fns) do
        if isfunctionhooked(fn) and Atlas.Runtime and Atlas.Runtime.restoreFunction then
          Atlas.Runtime.restoreFunction(Atlas, fn)
        end
      end
    end
  end

  toysUI.realpot = Atlas.UI.AddToggle("Show Real Potential", dapperSec, function(enabled)
    syncInspectorHooks()
    local okRow, rowMod = pcall(function() return require(Atlas.Services.ReplicatedStorage.Gui.BeequipMenus.BeequipRow) end)
    local rowFn = (okRow and type(rowMod) == "table" and type(rowMod.UpdateAppearance) == "function") and rowMod.UpdateAppearance or nil
    local okBun, bunMod = pcall(function() return require(Atlas.Services.ReplicatedStorage.ItemPackages.Bundle) end)
    local bunFn = (okBun and type(bunMod) == "table" and type(bunMod.Description) == "function") and bunMod.Description or nil
    if enabled then
      if Atlas.Runtime and Atlas.Runtime.hasHookFunction and Atlas.Runtime.hasHookFunction() then
        if rowFn and not isfunctionhooked(rowFn) then
          local origRow = nil
          local okH, orig = pcall(hookfunction, rowFn, newcclosure(function(self)
            if origRow then
              origRow(self)
            end
            if type(self) == "table" and self.Gui and self.Gui.Parent and type(self.File) == "table" and type(self.File.Q) == "number" then
              local bqType = Atlas.Modules and Atlas.Modules.BeequipTypes and Atlas.Modules.BeequipTypes[self.File.T]
              local typeLbl = self.Gui:FindFirstChild("TypeName")
              if bqType and typeLbl then
                typeLbl.Text = tostring(bqType.DisplayName or self.File.T) .. " [⭐" .. tostring(math.round(self.File.Q * 5 * 100) / 100) .. "]"
              end
            end
          end))
          if okH and type(orig) == "function" then
            origRow = orig
            Atlas.State.Session[rowFn] = orig
          end
        end
        if bunFn and not isfunctionhooked(bunFn) then
          local origBun = nil
          local okH, orig = pcall(hookfunction, bunFn, newcclosure(function(self)
            local okB, bInfo = pcall(Atlas.ClientStatCache, Atlas.Modules.CyclingShopTools.GetBundleInfo, type(self) == "table" and self.Type or nil)
            local baseDesc = origBun and origBun(self) or ""
            if okB and type(bInfo) == "table" and type(bInfo.Packs) == "table" and type(bInfo.Packs[1]) == "table" and type(bInfo.Packs[1].Quality) == "number" and type(baseDesc) == "string" then
              return string.gsub(baseDesc, "Potential:[^\n]*", "Potential: " .. tostring(math.round(bInfo.Packs[1].Quality * 5 * 100) / 100))
            end
            return baseDesc
          end))
          if okH and type(orig) == "function" then
            origBun = orig
            Atlas.State.Session[bunFn] = orig
          end
        end
      end
    else
      if rowFn and isfunctionhooked(rowFn) and Atlas.Runtime and Atlas.Runtime.restoreFunction then
        Atlas.Runtime.restoreFunction(Atlas, rowFn)
      end
      if bunFn and isfunctionhooked(bunFn) and Atlas.Runtime and Atlas.Runtime.restoreFunction then
        Atlas.Runtime.restoreFunction(Atlas, bunFn)
      end
    end
  end, miscCfg, "realpot")

  toysUI.waxpredictor = Atlas.UI.AddToggle("Show Wax Predictor", dapperSec, syncInspectorHooks, miscCfg, "waxpredictor")

  -- === Sub-Tab 2 (Dispensers & MM, Col 2): Nectar Condenser ===
  local condenserSec = Atlas.UI.AddSection("Nectar Condenser", dispCol1, dispCol2, { Icon = "droplet" })
  toysUI.condenser = Atlas.UI.AddToggle("Auto Nectar Condenser", condenserSec, function(enabled)
    callTimer("nectarcondenser")
    enableAutoToysIfNeeded(enabled)
  end, toysCfg, "condenser")
  toysUI.nectars = Atlas.UI.AddDropdown("Nectars", condenserSec, {
    "Comforting",
    "Motivating",
    "Satisfying",
    "Refreshing",
    "Invigorating",
  }, nil, function()
    callTimer("nectarcondenser")
  end, toysCfg, "nectars", { Multiple = true })

  -- === Right Column: Auto Moon Amulet & Auto Star Amulet ===
  local function onAmuletRollChanged()
    if Atlas.State and Atlas.State.Trackers then
      Atlas.State.Trackers.moonamuletnextwake = nil
      Atlas.State.Trackers.staramuletnextwake = nil
    end
    local active = amuletCfg.moonenabled or amuletCfg.starenabled
    if Atlas.TaskManager and Atlas.TaskManager.Cancel then
      Atlas.TaskManager:Cancel("amulet", active, Atlas.TaskManager.task1, "cancelled", true)
    end
  end

  local moonSec = Atlas.UI.AddSection("Auto Moon Amulet", hiveCol1, nil, { Icon = "moon" })
  toysUI.moonamulet = Atlas.UI.AddToggle("Auto Moon Amulet", moonSec, onAmuletRollChanged, amuletCfg, "moonenabled", { Tween = true, Tooltip = "This will stop after finding an amulet\nto replace" })
  openModalButton("Configure Amulet", "Moon Amulet", moonSec, amuletCfg, "moon")

  local starSec = Atlas.UI.AddSection("Auto Star Amulet", hiveCol1, nil, { Icon = "star" })
  toysUI.staramulet = Atlas.UI.AddToggle("Auto Star Amulet", starSec, onAmuletRollChanged, amuletCfg, "starenabled", { Cannon = true, Tooltip = "This will stop after finding an amulet\nto replace" })
  toysUI.rolldouble = Atlas.UI.AddToggle("Roll Double Passive", starSec, nil, amuletCfg, "rolldouble")
  openModalButton("Configure Amulet", "Star Amulet", starSec, amuletCfg, "star")
  Atlas.UI.AddDivider(starSec, 8)
  toysUI.availablerolls = Atlas.UI.AddLabel("Available Rolls: 0", starSec, false, { FontRole = "Mono" })
  Atlas.UI.AddButton("Refresh Available Rolls", starSec, function()
    local starCfg = Atlas.Config and Atlas.Config.amulet and Atlas.Config.amulet.star
    if type(starCfg) == "table" and type(starCfg.Type) == "string" then
      local toysFolder = workspace:FindFirstChild("Toys")
      local gen = toysFolder and toysFolder:FindFirstChild(starCfg.Type .. " Star Amulet Generator")
      local costObj = gen and gen:FindFirstChild("CostAmount")
      local coreStats = Atlas.Player and Atlas.Player.LocalPlayer and Atlas.Player.LocalPlayer:FindFirstChild("CoreStats")
      local honeyObj = coreStats and coreStats:FindFirstChild("Honey")
      if costObj and type(costObj.Value) == "number" and costObj.Value > 0 and honeyObj and type(honeyObj.Value) == "number" then
        toysUI.availablerolls.Text = "Available Rolls: " .. tostring(math.floor(honeyObj.Value / costObj.Value))
      end
    end
  end, { Variant = "ghost", Icon = "refresh" })

  -- === Sub-Tab 4 (Amulets & Hive, Col 2): Hive ===
  local hiveSec = Atlas.UI.AddSection("Hive", hiveCol1, hiveCol2, { Icon = "hexagon" })
  openModalButton("Select Position", "Bee Position", hiveSec, hiveCfg, "bee")

  local nonEventBees = {}
  local beeTypes = (Atlas.Modules and Atlas.Modules.BeeTypes) or {}
  for beeName, beeInfo in pairs(beeTypes) do
    if type(beeInfo) == "table" and beeInfo.Rarity ~= "Event" then
      table.insert(nonEventBees, beeName)
    end
  end
  local RARITY_ORDER = {
    Common = 1,
    Rare = 2,
    Epic = 3,
    Legendary = 4,
    Mythic = 5,
  }
  table.sort(nonEventBees, function(a, b)
    local rA = RARITY_ORDER[beeTypes[a] and beeTypes[a].Rarity] or 99
    local rB = RARITY_ORDER[beeTypes[b] and beeTypes[b].Rarity] or 99
    if rA ~= rB then
      return rA < rB
    end
    return a < b
  end)

  local function onHiveActionChanged()
    if Atlas.State and Atlas.State.Trackers then
      Atlas.State.Trackers.giftedbasicnextwake = nil
      Atlas.State.Trackers.mutationsnextwake = nil
      Atlas.State.Trackers.lvlupnextwake = nil
      Atlas.State.Trackers.rjnextwake = nil
    end
    local active = hiveCfg.giftedbasic or hiveCfg.rj or hiveCfg.mutations or hiveCfg.lvlup
    if Atlas.TaskManager and Atlas.TaskManager.Cancel then
      Atlas.TaskManager:Cancel("hive", active, Atlas.TaskManager.task1, "cancelled", true)
    end
  end

  Atlas.UI.AddDivider(hiveSec, 22, { Title = "Gifted Basic" })
  toysUI.giftedbasic = Atlas.UI.AddToggle("Auto Gifted Basic Bee", hiveSec, onHiveActionChanged, hiveCfg, "giftedbasic", { Bee = true })
  toysUI.buyeggs = Atlas.UI.AddToggle("Purchase Basic Eggs", hiveSec, onHiveActionChanged, hiveCfg, "buyeggs")
  toysUI.eggsamount = Atlas.UI.AddSlider("Basic Eggs Amount", hiveSec, nil, 5, 100, hiveCfg, "eggsamount", { Left = true, Res = 5 })
  toysUI.buyrj = Atlas.UI.AddToggle("Purchase Royal Jelly", hiveSec, onHiveActionChanged, hiveCfg, "buyrj")
  toysUI.rjamount = Atlas.UI.AddSlider("Royal Jelly Amount", hiveSec, nil, 10, 100, hiveCfg, "rjamount", { Left = true, Res = 10 })
  toysUI.buyall = Atlas.UI.AddToggle("Buy All Eggs At Once", hiveSec, nil, hiveCfg, "buyall")
  Atlas.UI.AddLabel("Warning: Buying all at once using custom amounts that aren't possible in the game (basic eggs >1) could be detected, use at your own risk", hiveSec, true, { Muted = true })
  Atlas.UI.AddDivider(hiveSec, 22, { Title = "Royal Jelly" })

  local rjWarnTs = nil
  toysUI.rj = Atlas.UI.AddToggle("Auto Royal Jelly", hiveSec, function(enabled)
    if enabled and Atlas.GameModules and Atlas.GameModules.ClientStatCache then
      local okS, settingsTbl = pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.Get, nil, "Settings")
      if okS and type(settingsTbl) == "table" then
        for _, settingName in ipairs({ "RollToLegendary", "RollToMythic", "RollToMutation", "RollToGifted" }) do
          if settingsTbl[settingName] then
            if not (rjWarnTs and (os.clock() - rjWarnTs) <= 5) then
              rjWarnTs = os.clock()
              Atlas.UI.Controls.ToggleSwitch(toysUI.rj, false, true)
              Atlas.UI.Notify("Auto Royal Jelly", "You have " .. settingName .. " enabled.\nAre you sure you want to continue?")
              return
            end
          end
        end
      end
    end
    onHiveActionChanged()
  end, hiveCfg, "rj", { Bee = true })
  toysUI.rjstopgifted = Atlas.UI.AddToggle("Stop On Any Gifted", hiveSec, onHiveActionChanged, hiveCfg, "rjstopgifted")
  toysUI.rjbeetypes = Atlas.UI.AddDropdown("Bee Types", hiveSec, nonEventBees, nil, onHiveActionChanged, hiveCfg, "rjbeetypes", { Multiple = true })
  toysUI.rjrarity = Atlas.UI.AddDropdown("Stop On Bee Rarity", hiveSec, {
    "Any Common",
    "Any Rare",
    "Any Epic",
    "Any Legendary",
    "Any Mythic",
  }, nil, onHiveActionChanged, hiveCfg, "rjrarity", { Multiple = true })
  Atlas.UI.AddDivider(hiveSec, 22, { Title = "Mutations" })

  local mutWarnTs = nil
  local function warnIfAutoRollSettingsActive()
    if not (Atlas.GameModules and Atlas.GameModules.ClientStatCache) then
      return false
    end
    local okS, settingsTbl = pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.Get, nil, "Settings")
    if okS and type(settingsTbl) == "table" then
      for _, settingName in ipairs({ "RollToLegendary", "RollToMythic", "RollToGifted" }) do
        if settingsTbl[settingName] then
          if not (mutWarnTs and (os.clock() - mutWarnTs) <= 5) then
            mutWarnTs = os.clock()
            Atlas.UI.Controls.ToggleSwitch(toysUI.mutations, false, true)
            Atlas.UI.Notify("Auto Mutations", "You have " .. settingName .. " enabled.\nAre you sure you want to continue?")
            return true
          end
        end
      end
    end
    return false
  end

  local function clearServerRollToMutation()
    local okS, st = pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.Get)
    if okS and type(st) == "table" and type(st.Settings) == "table" and st.Settings.RollToMutation == true then
      st.Settings.RollToMutation = false
      if Atlas.Events and Atlas.Events.PlayerSettingsEvent then
        pcall(Atlas.Events.PlayerSettingsEvent.FireServer, Atlas.Events.PlayerSettingsEvent, "RollToMutation", false)
      end
    end
  end

  toysUI.mutations = Atlas.UI.AddToggle("Auto Mutations", hiveSec, function(enabled)
    if enabled and hiveCfg.feedtype == "Royal Jelly" then
      if warnIfAutoRollSettingsActive() then
        return
      end
    elseif not enabled then
      clearServerRollToMutation()
    end
    onHiveActionChanged()
  end, hiveCfg, "mutations", { Bee = true })
  toysUI.neonberry = Atlas.UI.AddToggle("Use Neonberry", hiveSec, onHiveActionChanged, hiveCfg, "neonberry")

  toysUI.feedtype = Atlas.UI.AddDropdown("Feed Type", hiveSec, { "Bitterberry", "Royal Jelly" }, nil, function(selectedType)
    local isRJ = (selectedType == "Royal Jelly")
    if toysUI.feedamount and toysUI.feedamount.Instance then
      toysUI.feedamount.Instance.Visible = not isRJ
    end
    if toysUI.beetypes and toysUI.beetypes.Instance then
      toysUI.beetypes.Instance.Visible = isRJ
    end
    Atlas.UI.Controls.RefreshFolder(hiveSec)
    if not isRJ then
      clearServerRollToMutation()
    end
    if isRJ and hiveCfg.mutations and warnIfAutoRollSettingsActive() then
      return
    end
    onHiveActionChanged()
  end, hiveCfg, "feedtype")
  toysUI.feedamount = Atlas.UI.AddSlider("Feed Amount", hiveSec, nil, 1, 200, hiveCfg, "feedamount", { Left = true })
  toysUI.beetypes = Atlas.UI.AddDropdown("Mutation Bee Types", hiveSec, nonEventBees, nil, onHiveActionChanged, hiveCfg, "beetypes", { Multiple = true })
  openModalButton("Configure Mutations", "Mutations", hiveSec, hiveCfg, "mutations2")
  Atlas.UI.AddDivider(hiveSec, 22, { Title = "Leveling" })

  toysUI.lvlup = Atlas.UI.AddToggle("Auto Level Up Hive", hiveSec, onHiveActionChanged, hiveCfg, "lvlup")
  toysUI.buytreats = Atlas.UI.AddToggle("Auto Buy Treats", hiveSec, onHiveActionChanged, hiveCfg, "buytreats")
  toysUI.buyall2 = Atlas.UI.AddToggle("Buy All Treats At Once", hiveSec, nil, hiveCfg, "buyall2")
  toysUI.targetlvl = Atlas.UI.AddSlider("Target Level", hiveSec, onHiveActionChanged, 2, 25, hiveCfg, "targetlvl", { Left = true })
  toysUI.honeyneeded = Atlas.UI.AddLabel("Honey Needed: 0", hiveSec, false, { FontRole = "Mono" })
  Atlas.UI.AddButton("Refresh Honey", hiveSec, function()
    local ok, cost = false, 0
    if Atlas.Features and Atlas.Features.LevelUpHive then
      ok, cost = pcall(Atlas.Features.LevelUpHive, nil, true)
    end
    local num = (ok and type(cost) == "number") and cost or 0
    toysUI.honeyneeded.Text = "Honey Needed: " .. tostring(Atlas.Utils.FormatNumber(num) or num)
  end, { Variant = "ghost", Icon = "refresh" })
end
