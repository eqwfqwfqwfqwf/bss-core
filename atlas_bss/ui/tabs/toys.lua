-- ============================================================================
-- Atlas BSS :: ui/tabs/toys.lua
-- Hub "World": Toys, Shrine, Hive — Atlas Deck UI v5 (Compact Bento Tiles)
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
  local toysCol1, toysCol2 = tabRec.AddSubTab("Toys", "toys", false)
  local shrineCol1, shrineCol2 = tabRec.AddSubTab("Shrine", "wind", false)
  local hiveCol1, hiveCol2 = tabRec.AddSubTab("Hive", "hexagon", false)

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

  -- === Sub-Tab "Toys", Col 1: Core Toys & World Events ===
  local toysSec = Atlas.UI.AddSection("Auto Toys & Events", toysCol1, nil, { Icon = "toys", ToggleGrid = true })
  toysUI.enabled = Atlas.UI.AddToggle("Auto Toys", toysSec, function(enabled)
    callTimer("toys", "toggle", enabled)
  end, toysCfg, "enabled", { FullWidth = true })

  toysUI.interrupt = Atlas.UI.AddToggle("Gather Interrupt", toysSec, function(enabled)
    if toysUI.intwhitelist and toysUI.intwhitelist.Instance then
      toysUI.intwhitelist.Instance.Visible = not enabled
    end
    Atlas.UI.Controls.RefreshFolder(toysSec)
  end, toysCfg, "interrupt", { FullWidth = true, Desc = "Pause farming when toys or planters are ready" })

  toysUI.intwhitelist = Atlas.UI.AddDropdown("Interrupt Whitelist", toysSec, { "Combat", "Planters", "Quests", "Toys" }, nil, nil, toysCfg, "intwhitelist", { Multiple = true })

  local MISC_TOYS = {
    { "Honeystorm", "honeystorm", "Honeystorm", nil },
    { "Wealth Clock", "wealthclock", "Wealth Clock", nil },
    { "Sprout Summoner", "sproutsummoner", "Sprout Summoner", nil },
    { "Meteor Shower", "meteor", "Mythic Meteor Shower", { Cannon = true } },
  }
  for _, entry in ipairs(MISC_TOYS) do
    local label, key, toyName, opts = entry[1], entry[2], entry[3], entry[4]
    toysUI[key] = Atlas.UI.AddToggle(label, toysSec, function(enabled)
      callTimer("toys", toyName, enabled)
      enableAutoToysIfNeeded(enabled)
    end, toysCfg, key, opts)
  end

  -- === Sub-Tab "Toys", Col 1: Dispensers ===
  local dispensersSec = Atlas.UI.AddSection("Dispensers", toysCol1, nil, { Icon = "coins", ToggleGrid = true })
  local DISPENSERS = {
    { "Blueberry", "blueberry", "Blueberry Dispenser", { Group = true } },
    { "Honey", "honey", "Honey Dispenser", { Group = true } },
    { "Strawberry", "strawberry", "Strawberry Dispenser", { Group = true } },
    { "Treat", "treat", "Treat Dispenser", { Group = true } },
    { "Coconut", "coconut", "Coconut Dispenser", nil },
    { "Ant Pass", "antpass", "Free Ant Pass Dispenser", nil },
    { "Robo Pass", "robopass", "Free Robo Pass Dispenser", nil },
    { "Royal Jelly", "royaljelly", "Free Royal Jelly Dispenser", { Cannon = true } },
    { "Glue", "glue", "Glue Dispenser", nil },
  }
  for _, entry in ipairs(DISPENSERS) do
    local label, key, toyName, opts = entry[1], entry[2], entry[3], entry[4]
    toysUI[key] = Atlas.UI.AddToggle(label, dispensersSec, function(enabled)
      callTimer("toys", toyName, enabled)
      enableAutoToysIfNeeded(enabled)
    end, dispensersCfg, key, opts)
  end

  -- === Sub-Tab "Toys", Col 2: Field Boosters ===
  local boostersSec = Atlas.UI.AddSection("Boosters", toysCol1, toysCol2, { Icon = "flame", ToggleGrid = true })
  local function onBoostersChanged()
    callTimer("boosters")
  end

  toysUI.boosters = Atlas.UI.AddToggle("Auto Boosters", boostersSec, function(enabled)
    callTimer("boosters", enabled)
    enableAutoToysIfNeeded(enabled)
  end, boostersCfg, "enabled")
  toysUI.required = Atlas.UI.AddToggle("Require Booster", boostersSec, onBoostersChanged, boostersCfg, "required", { Tooltip = "Requires a field booster before using other boosters" })
  toysUI.fieldsbl = Atlas.UI.AddDropdown("Allowed Fields", boostersSec, Atlas.State.FieldTokens, true, onBoostersChanged, boostersCfg, "fieldsbl", { Field = true, Multiple = true, Blacklist = true })
  toysUI.allowed = Atlas.UI.AddDropdown("Allowed Boosters", boostersSec, {
    "Field Booster", "Blue Field Booster", "Red Field Booster",
    "Loaded Dice", "Smooth Dice", "Field Dice", "Glitter",
  }, nil, onBoostersChanged, boostersCfg, "allowed", { Multiple = true })
  toysUI.min = Atlas.UI.AddSlider("Min Boost To Farm", boostersSec, onBoostersChanged, 1, 4, boostersCfg, "min", { Left = true })
  toysUI.wanted = Atlas.UI.AddSlider("Wanted Field Boost", boostersSec, onBoostersChanged, 1, 4, boostersCfg, "wanted", { Left = true })
  toysUI.dicetime = Atlas.UI.AddSlider("Min Dice Time Left", boostersSec, onBoostersChanged, 0, 120, boostersCfg, "dicetime", { Left = true })

  -- === Sub-Tab "Toys", Col 2: Memory Match & Nectar Condenser ===
  local mmSec = Atlas.UI.AddSection("Memory Match & Condenser", toysCol1, toysCol2, { Icon = "award", ToggleGrid = true })
  toysUI.condenser = Atlas.UI.AddToggle("Nectar Condenser", mmSec, function(enabled)
    callTimer("nectarcondenser")
    enableAutoToysIfNeeded(enabled)
  end, toysCfg, "condenser", { FullWidth = true })
  toysUI.nectars = Atlas.UI.AddDropdown("Condenser Nectars", mmSec, {
    "Comforting", "Motivating", "Satisfying", "Refreshing", "Invigorating",
  }, nil, function() callTimer("nectarcondenser") end, toysCfg, "nectars", { Multiple = true })

  local MM_GAMES = {
    { "Basic MM", "basic", "Memory Match" },
    { "Mega MM", "mega", "Mega Memory Match" },
    { "Night MM", "night", "Night Memory Match" },
    { "Extreme MM", "extreme", "Extreme Memory Match" },
  }
  for _, entry in ipairs(MM_GAMES) do
    local label, key, toyName = entry[1], entry[2], entry[3]
    toysUI[key] = Atlas.UI.AddToggle(label, mmSec, function(enabled)
      callTimer("toys", toyName, enabled)
      enableAutoToysIfNeeded(enabled)
    end, memorymatchCfg, key)
  end

  if Atlas.State.IsBeesmas then
    toysUI.wintermm = Atlas.UI.AddToggle("Winter MM", mmSec, function(enabled)
      callTimer("toys", "Winter Memory Match", enabled)
      enableAutoToysIfNeeded(enabled)
    end, beesmasCfg, "wintermm")
  end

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
  toysUI.blacklist = Atlas.UI.AddDropdown("MM Blacklist", mmSec, MM_ITEMS, true, function(selected)
    local mm = Atlas.Features and Atlas.Features.MemoryMatch
    if type(mm) ~= "table" or type(mm.blacklist) ~= "table" then return end
    local tbl = type(selected) == "table" and selected or nil
    for itemName, assetId in pairs(MM_ITEMS) do
      mm.blacklist[assetId] = (tbl and tbl[itemName]) and true or nil
    end
  end, memorymatchCfg, "blacklist", { Multiple = true })

  -- Optional Beesmas Section when active
  if Atlas.State.IsBeesmas then
    local beesmasSec = Atlas.UI.AddSection("Beesmas & Beacon", toysCol1, toysCol2, { Icon = "gift", ToggleGrid = true })
    local BEESMAS_TOYS = {
      { "Beesmas Feast", "beesmasfeast", "Beesmas Feast" },
      { "Candles", "candles", "Honeyday Candles" },
      { "Gingerbread", "gingerbreadhouse", "Gingerbread House" },
      { "Onett's Lid", "onettlidart", "Onett's Lid Art" },
      { "Samovar", "samovar", "Samovar" },
      { "Stockings", "stockings", "Stockings" },
      { "Snow Machine", "snowmachine", "Snow Machine" },
    }
    for _, entry in ipairs(BEESMAS_TOYS) do
      local label, key, toyName = entry[1], entry[2], entry[3]
      toysUI[key] = Atlas.UI.AddToggle(label, beesmasSec, function(enabled)
        callTimer("toys", toyName, enabled)
        enableAutoToysIfNeeded(enabled)
      end, beesmasCfg, key)
    end

    local function onGummyBeaconChanged()
      local active = (beesmasCfg.gummybeacon and Atlas.State.Trackers and Atlas.State.Trackers.gummybeacon) or nil
      if Atlas.TaskManager and Atlas.TaskManager.Cancel then
        Atlas.TaskManager:Cancel("gummybeacon", active, Atlas.TaskManager.task1, "cancelled", true)
      end
    end
    toysUI.gummybeacon = Atlas.UI.AddToggle("Gummy Beacon", beesmasSec, onGummyBeaconChanged, beesmasCfg, "gummybeacon")
    toysUI.gummybeacon2 = Atlas.UI.AddToggle("Auto Activate", beesmasSec, function(enabled)
      callTimer("toys", "Gummy Beacon", enabled)
    end, beesmasCfg, "gummybeacon2")
    toysUI.gummybeacon3 = Atlas.UI.AddDropdown("Beacon Fields", beesmasSec, Atlas.State.FieldTokens, true, onGummyBeaconChanged, beesmasCfg, "gummybeacon3", { Field = true, Multiple = true, Blacklist = true })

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
          Atlas.UI.Notify("Gingerbread House", "Amount: " .. tostring(math.max(count, 1)) .. " • Next: " .. tostring(nextMins) .. "m")
          return
        end
      end
      Atlas.UI.Notify("Gingerbread House", "0")
    end, { Variant = "secondary", Icon = "gift" })
  end

  -- === Sub-Tab "Shrine", Col 1: Wind Shrine & Materials ===
  local shrineSec = Atlas.UI.AddSection("Wind Shrine", shrineCol1, nil, { Icon = "wind", ToggleGrid = true })
  toysUI.windshrine = Atlas.UI.AddToggle("Auto Shrine", shrineSec, function(enabled)
    callTimer("windshrine")
    enableAutoToysIfNeeded(enabled)
  end, toysCfg, "windshrine")

  local function onFarmWindsChanged()
    if Atlas.TaskManager and Atlas.TaskManager.Cancel then
      Atlas.TaskManager:Cancel("fieldwinds", toysCfg.farmwinds, Atlas.TaskManager.task1, "cancelled", true)
    end
  end
  toysUI.farmwinds = Atlas.UI.AddToggle("Farm Winds", shrineSec, onFarmWindsChanged, toysCfg, "farmwinds")
  toysUI.windsfieldsbl = Atlas.UI.AddDropdown("Wind Fields", shrineSec, Atlas.State.FieldTokens, true, onFarmWindsChanged, toysCfg, "windsfieldsbl", { Field = true, Multiple = true, Blacklist = true })

  toysUI.shrineitem = Atlas.UI.AddTextBox("Donate Item Name", 0, shrineSec, function(rawInput)
    local eggTypes = Atlas.Modules and Atlas.Modules.EggTypes
    if type(eggTypes) ~= "table" or type(rawInput) ~= "string" or rawInput == "" then return end
    local exact = eggTypes[rawInput]
    if type(exact) == "table" and exact.DonatableToWindShrine then
      callTimer("windshrine")
      return
    end
    local query = string.lower(rawInput)
    local bestScore, bestKey = -1, nil
    for k, v in pairs(eggTypes) do
      if type(v) == "table" and v.DonatableToWindShrine then
        local kLower = string.lower(tostring(k))
        local dStr = tostring(v.DisplayName or k)
        local dLower = string.lower(dStr)
        local score = 0
        if kLower == query or dLower == query then score = 100
        elseif string.sub(kLower, 1, #query) == query or string.sub(dLower, 1, #query) == query then score = 50
        elseif string.find(kLower, query, 1, true) or string.find(dLower, query, 1, true) then score = 10 end
        if score > 0 then
          score = score - math.min(#tostring(k), #dStr) / 100
          if score > bestScore then bestScore = score; bestKey = k end
        end
      end
    end
    if bestKey then
      toysCfg.shrineitem = bestKey
      if Atlas.Utils and Atlas.Utils.SaveConfig then Atlas.Utils.SaveConfig() end
      if toysUI.shrineitem and toysUI.shrineitem.Instance then toysUI.shrineitem.Instance.Text = bestKey end
      callTimer("windshrine")
    end
  end, toysCfg, "shrineitem", { Caption = "ITEM", Size = 200 })

  toysUI.shrineamount = Atlas.UI.AddTextBox("Donate Amount", 0, shrineSec, function(rawVal)
    local n = tonumber(rawVal)
    local clamped
    if not n or n ~= n or math.abs(n) == math.huge or n < 1 then clamped = 1
    elseif n > 500 then clamped = 500
    else clamped = math.floor(n) end
    if clamped ~= rawVal then
      toysCfg.shrineamount = clamped
      if Atlas.Utils and Atlas.Utils.SaveConfig then Atlas.Utils.SaveConfig() end
      Atlas.UI.Controls.SetTextBox(toysUI.shrineamount, clamped)
      return
    end
    if toysCfg.shrineamount ~= clamped then toysCfg.shrineamount = clamped end
    callTimer("windshrine")
  end, toysCfg, "shrineamount", { Caption = "QTY", Size = 200, Number = true })

  Atlas.UI.AddButton("Check Shrine Favour", shrineSec, function()
    local ok, favor = pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.Get, nil, { "WindShrine", "WindyFavor" })
    local formatted = (ok and type(favor) == "number") and (Atlas.Utils.FormatNumber(favor) or tostring(favor)) or "0"
    Atlas.UI.Notify("Wind Shrine Favour", "Favour: " .. tostring(formatted))
  end, { Variant = "secondary", Icon = "wind" })

  local matsSec = Atlas.UI.AddSection("Materials", shrineCol1, nil, { Icon = "box", ToggleGrid = true })
  toysUI.materials = Atlas.UI.AddToggle("Auto Materials", matsSec, function(enabled)
    if Atlas.TaskManager and Atlas.TaskManager.tasks then
      Atlas.TaskManager.tasks.materials = enabled and true or nil
    end
    enableAutoToysIfNeeded(enabled)
  end, toysCfg, "materials", { FullWidth = true })
  openModalButton("Configure Materials", "Materials", matsSec, toysCfg, "materials2")

  -- === Sub-Tab "Shrine", Col 2: Stickers & Dapper Shop ===
  local stickersSec = Atlas.UI.AddSection("Stickers", shrineCol1, shrineCol2, { Icon = "star", ToggleGrid = true })
  toysUI.stacker = Atlas.UI.AddToggle("Sticker Stacker", stickersSec, function(enabled)
    callTimer("stacker")
    enableAutoToysIfNeeded(enabled)
  end, toysCfg, "stacker")
  toysUI.tickets = Atlas.UI.AddToggle("Use Tickets", stickersSec, function() callTimer("stacker") end, toysCfg, "tickets")
  toysUI.discard = Atlas.UI.AddToggle("Auto Discard", stickersSec, function(enabled)
    local discardFn = Atlas._R and Atlas._R[111]
    if type(discardFn) == "function" then discardFn(enabled) end
  end, toysCfg, "discard")
  toysUI.printer = Atlas.UI.AddToggle("Sticker Printer", stickersSec, function(enabled)
    callTimer("toys", "Sticker Printer", enabled)
    enableAutoToysIfNeeded(enabled)
  end, toysCfg, "printer")

  local hiddenStickerWarnTs = nil
  toysUI.hiddenstickers = Atlas.UI.AddToggle("Collect Hidden Stickers", stickersSec, function(enabled)
    if enabled and not (hiddenStickerWarnTs and (os.clock() - hiddenStickerWarnTs) <= 4) then
      hiddenStickerWarnTs = os.clock()
      Atlas.UI.Controls.ToggleSwitch(toysUI.hiddenstickers, false, true)
      Atlas.UI.Notify("Hidden Stickers", "Cannot detect bee-zone locks automatically. Tap again to confirm.")
      return
    end
    hiddenStickerWarnTs = nil
    if Atlas.ConnectionManager and Atlas.ConnectionManager.hiddenstickers then
      Atlas.ConnectionManager.hiddenstickers(enabled)
    end
    if Atlas.TaskManager and Atlas.TaskManager.Cancel then
      Atlas.TaskManager:Cancel("hiddenstickers", enabled, Atlas.TaskManager.task1, "cancelled", true)
    end
  end, toysCfg, "hiddenstickers", { FullWidth = true, Tween = true })

  local PRINTER_EGGS = {
    "Basic Egg", "Silver Egg", "Gold Egg", "Diamond Egg", "Mythic Egg", "Star Egg",
    "Gifted Silver Egg", "Gifted Gold Egg", "Gifted Diamond Egg", "Gifted Mythic Egg",
  }
  toysUI.printereggs = Atlas.UI.AddDropdown("Printer Eggs", stickersSec, PRINTER_EGGS, nil, function()
    if toysCfg.printer then
      callTimer("toys", "Sticker Printer", false)
      callTimer("toys", "Sticker Printer", true)
    end
  end, toysCfg, "printereggs", { Multiple = true })
  openModalButton("Configure Stacker Stickers", "Stacker Stickers", stickersSec, toysCfg, "stickers1")
  openModalButton("Configure Discard Stickers", "Discard Stickers", stickersSec, toysCfg, "stickers2")

  local dapperSec = Atlas.UI.AddSection("Dapper Bear & Beequips", shrineCol1, shrineCol2, { Icon = "crown", ToggleGrid = true })
  toysUI.bqbuy = Atlas.UI.AddToggle("Auto Buy BQs", dapperSec, function(enabled)
    callTimer("dappershop")
    enableAutoToysIfNeeded(enabled)
  end, miscCfg, "bqbuy")
  toysUI.bqdel = Atlas.UI.AddToggle("Auto Delete BQs", dapperSec, function(enabled)
    enableAutoToysIfNeeded(enabled)
    if enabled then
      if Atlas.ThreadManager:Get("beequipsdel") then return end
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

  -- Beequip Real Potential & Wax Predictor Inspector
  local beequipFromData = nil
  do
    local okBF, bfMod = pcall(function() return require(Atlas.Services.ReplicatedStorage.Beequips.BeequipFile) end)
    if okBF and type(bfMod) == "table" then beequipFromData = bfMod.FromData end
  end

  local waxStatRows = {}
  local waxVariants = {}
  local lastQualityLabel = nil
  local WAX_IDS = { Soft = 1, Hard = 2, Caustic = 3, Debug = 5 }

  local function deepEqual(a, b)
    if type(a) ~= type(b) then return false
    elseif type(a) ~= "table" then return a == b end
    for k, v in pairs(a) do if not deepEqual(v, b[k]) then return false end end
    for k2, v2 in pairs(b) do if not deepEqual(v2, a[k2]) then return false end end
    return true
  end

  local function restoreAndDestroyWaxPredictor()
    for _, rowInst in ipairs(waxStatRows) do pcall(function() rowInst:Destroy() end) end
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
    if type(inspector) ~= "table" or type(bqData) ~= "table" then return end
    restoreAndDestroyWaxPredictor()
    if miscCfg.realpot and inspector.GeneralInfoGuiBox and inspector.GeneralInfoGuiBox:FindFirstChild("BoxQuality") and type(bqData.Q) == "number" then
      local qLbl = inspector.GeneralInfoGuiBox.BoxQuality
      qLbl.Text = " Potential: " .. tostring(math.round(bqData.Q * 5 * 100) / 100)
      if qLbl:FindFirstChild("TextLabel") then qLbl.TextLabel.Text = "" end
      lastQualityLabel = qLbl
    end
    if miscCfg.waxpredictor and not (type(bqData.W) == "table" and #bqData.W >= 5) then
      task.spawn(function()
        if type(setthreadidentity) == "function" then pcall(setthreadidentity, 8) end
        Atlas.Services.RunService.Heartbeat:Wait()
        restoreAndDestroyWaxPredictor()
        local container = inspector.Menu and inspector.Menu:FindFirstChild("Canvas") or inspector.Frame
        if not container then return end
        if inspector.Menu then container.AutomaticCanvasSize = Enum.AutomaticSize.Y else container.AutomaticSize = Enum.AutomaticSize.Y end
        local origWaxRow = container:FindFirstChild("BeequipWaxRow")
        if not origWaxRow then return end
        local beequipWaxRow = origWaxRow:Clone()
        for _, child in ipairs(beequipWaxRow:GetChildren()) do
          if string.find(child.Name, "Wax", 1, true) then child:Destroy() end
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
        if beequipWaxRow:FindFirstChild("TitleBar") then beequipWaxRow.TitleBar.Text = "Wax Predictor" end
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
            Atlas.UI.Templates._waxOptRowRestore = { row = optRow, parent = optRow.Parent, pos = optRow.Position, size = optRow.Size }
            hostFrame.Position = UDim2.fromOffset(hostFrame.Position.X.Offset, optRow.Position.Y.Offset)
            optRow.Size = UDim2.new(1, 0, 0, optRow.Size.Y.Offset)
            optRow.Position = UDim2.new(0, 0, 0, 0)
            optRow.Parent = hostFrame
          end
        end

        local rowBox = { Box = beequipWaxRow }
        local varSlider, varLbl, succLbl, onVariantChange = nil, nil, nil, nil

        local function onWaxSelected(waxName)
          local waxId = WAX_IDS[waxName]
          if not waxId then return end
          local waxDef = Atlas.Modules and Atlas.Modules.WaxTypes and Atlas.Modules.WaxTypes[waxId]
          if succLbl and type(waxDef) == "table" and type(waxDef.SuccessRate) == "number" then
            succLbl.Text = "Wax success chance: " .. tostring(waxDef.SuccessRate * 100) .. "%"
          end
          table.clear(waxVariants)
          if type(beequipFromData) ~= "function" then return end
          for rollIdx = 1, 16 do
            local sim = Atlas.Utils.DeepCopy(bqData)
            local okF, simRes = pcall(Atlas.ClientStatCache, beequipFromData, sim)
            local simObj = (okF and type(simRes) == "table" and type(simRes.GenerateModifiers) == "function") and simRes or sim
            if okF and type(simObj) == "table" and type(simObj.GenerateModifiers) == "function" then
              if type(simObj.W) ~= "table" then simObj.W = {} end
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
                  table.insert(waxVariants, { data = { m1, m2, m3 }, waxes = simObj.W, count = 1 })
                end
              end
            end
          end
          if varSlider then
            varSlider.Max = math.max(1, #waxVariants)
            Atlas.UI.Controls.SetSlider(varSlider, 1, true)
          end
          if type(onVariantChange) == "function" then onVariantChange(1) end
        end

        local waxDd = Atlas.UI.AddDropdown("Wax", rowBox, { "Soft", "Hard", "Caustic", "Debug" }, nil, onWaxSelected, nil, nil, { Width = math.max(80, beequipWaxRow.Size.X.Offset - 30) })

        onVariantChange = function(variantIdx)
          for _, rowInst in ipairs(waxStatRows) do pcall(function() rowInst:Destroy() end) end
          table.clear(waxStatRows)
          local variant = waxVariants[variantIdx]
          if not variant then
            if varLbl then varLbl.Text = "Variant chance: ?" end
            return
          end
          if varLbl then varLbl.Text = "Variant chance: " .. tostring(math.round(variant.count / 16 * 100 * 100) / 100) .. "%" end
          if not inspector.StatsBox then return end
          local prevW = bqData.W
          bqData.W = variant.waxes
          local okSet = pcall(Atlas.ClientStatCache, inspector.StatsBox.SetBeequipFile, inspector.StatsBox, bqData)
          local okUpd, statsGui = false, nil
          if okSet then okUpd, statsGui = pcall(Atlas.ClientStatCache, inspector.StatsBox.UpdateGui, inspector.StatsBox) end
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
          if waxDd and waxDd.Button then
            waxDd.Button.TextColor3 = Color3.new(1, 1, 1)
            waxDd.Button.BackgroundColor3 = Color3.fromRGB(150, 165, 173)
          end
          if varSlider and varSlider.Instance then
            varSlider.Instance.BackgroundColor3 = Color3.fromRGB(150, 165, 173)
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
    if ok1 and type(m1) == "table" and type(m1.SetBeequipFile) == "function" then table.insert(fns, m1.SetBeequipFile) end
    local ok2, m2 = pcall(function() return require(Atlas.Services.ReplicatedStorage.Gui.BQInspector) end)
    if ok2 and type(m2) == "table" and type(m2.SetBeequipFile) == "function" then table.insert(fns, m2.SetBeequipFile) end

    if lastQualityLabel and not miscCfg.realpot then
      pcall(function() lastQualityLabel.Text = " Potential: " end)
      lastQualityLabel = nil
    end
    if Atlas.UI.Templates.waxpredictor and not miscCfg.waxpredictor then
      if Atlas.UI._cleanupWaxPredictor then pcall(Atlas.UI._cleanupWaxPredictor)
      else pcall(function() Atlas.UI.Templates.waxpredictor:Destroy() end); Atlas.UI.Templates.waxpredictor = nil end
    end

    if miscCfg.realpot or miscCfg.waxpredictor then
      if Atlas.Runtime and Atlas.Runtime.hasHookFunction and Atlas.Runtime.hasHookFunction() then
        for _, fn in ipairs(fns) do
          if not isfunctionhooked(fn) then
            local origFn = nil
            local okH, orig = pcall(hookfunction, fn, newcclosure(function(a, b)
              if origFn then origFn(a, b) end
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

  toysUI.realpot = Atlas.UI.AddToggle("Real Potential", dapperSec, function(enabled)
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
            if origRow then origRow(self) end
            if type(self) == "table" and self.Gui and self.Gui.Parent and type(self.File) == "table" and type(self.File.Q) == "number" then
              local bqType = Atlas.Modules and Atlas.Modules.BeequipTypes and Atlas.Modules.BeequipTypes[self.File.T]
              local typeLbl = self.Gui:FindFirstChild("TypeName")
              if bqType and typeLbl then
                typeLbl.Text = tostring(bqType.DisplayName or self.File.T) .. " [⭐" .. tostring(math.round(self.File.Q * 5 * 100) / 100) .. "]"
              end
            end
          end))
          if okH and type(orig) == "function" then origRow = orig; Atlas.State.Session[rowFn] = orig end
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
          if okH and type(orig) == "function" then origBun = orig; Atlas.State.Session[bunFn] = orig end
        end
      end
    else
      if rowFn and isfunctionhooked(rowFn) and Atlas.Runtime and Atlas.Runtime.restoreFunction then Atlas.Runtime.restoreFunction(Atlas, rowFn) end
      if bunFn and isfunctionhooked(bunFn) and Atlas.Runtime and Atlas.Runtime.restoreFunction then Atlas.Runtime.restoreFunction(Atlas, bunFn) end
    end
  end, miscCfg, "realpot")

  toysUI.waxpredictor = Atlas.UI.AddToggle("Wax Predictor", dapperSec, syncInspectorHooks, miscCfg, "waxpredictor")
  toysUI.dapperslots = Atlas.UI.AddSlider("Allowed Shop Slots", dapperSec, function() callTimer("dappershop") end, 1, 5, miscCfg, "dapperslots", { Left = true })
  openModalButton("Beequips To Buy", "BQs To Buy", dapperSec, miscCfg, "bqbuy2")
  openModalButton("Configure BQ Delete", "BQs To Delete", dapperSec, miscCfg, "bqdel2")

  -- === Sub-Tab "Hive", Col 1: Moon/Star Amulets & Leveling ===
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

  local amuletSec = Atlas.UI.AddSection("Auto Amulets", hiveCol1, nil, { Icon = "star", ToggleGrid = true })
  toysUI.moonamulet = Atlas.UI.AddToggle("Moon Amulet", amuletSec, onAmuletRollChanged, amuletCfg, "moonenabled", { Tween = true })
  toysUI.staramulet = Atlas.UI.AddToggle("Star Amulet", amuletSec, onAmuletRollChanged, amuletCfg, "starenabled", { Cannon = true })
  toysUI.rolldouble = Atlas.UI.AddToggle("Roll Double Passive", amuletSec, nil, amuletCfg, "rolldouble", { FullWidth = true })
  openModalButton("Configure Moon Amulet", "Moon Amulet", amuletSec, amuletCfg, "moon")
  openModalButton("Configure Star Amulet", "Star Amulet", amuletSec, amuletCfg, "star")
  toysUI.availablerolls = Atlas.UI.AddLabel("Available Rolls: 0", amuletSec, false, { FontRole = "Mono" })
  Atlas.UI.AddButton("Refresh Available Rolls", amuletSec, function()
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
  end, { Variant = "secondary", Icon = "refresh" })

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

  local lvlSec = Atlas.UI.AddSection("Hive Leveling", hiveCol1, nil, { Icon = "trending_up", ToggleGrid = true })
  toysUI.lvlup = Atlas.UI.AddToggle("Auto Level Hive", lvlSec, onHiveActionChanged, hiveCfg, "lvlup", { FullWidth = true })
  toysUI.buytreats = Atlas.UI.AddToggle("Buy Treats", lvlSec, onHiveActionChanged, hiveCfg, "buytreats")
  toysUI.buyall2 = Atlas.UI.AddToggle("Buy All Treats", lvlSec, nil, hiveCfg, "buyall2")
  toysUI.targetlvl = Atlas.UI.AddSlider("Target Level", lvlSec, onHiveActionChanged, 2, 25, hiveCfg, "targetlvl", { Left = true })
  toysUI.honeyneeded = Atlas.UI.AddLabel("Honey Needed: 0", lvlSec, false, { FontRole = "Mono" })
  Atlas.UI.AddButton("Refresh Honey Cost", lvlSec, function()
    local ok, cost = false, 0
    if Atlas.Features and Atlas.Features.LevelUpHive then
      ok, cost = pcall(Atlas.Features.LevelUpHive, nil, true)
    end
    local num = (ok and type(cost) == "number") and cost or 0
    toysUI.honeyneeded.Text = "Honey Needed: " .. tostring(Atlas.Utils.FormatNumber(num) or num)
  end, { Variant = "secondary", Icon = "refresh" })

  -- === Sub-Tab "Hive", Col 2: Hive Rolling & Mutations ===
  local hiveSec = Atlas.UI.AddSection("Hive Rolling", hiveCol1, hiveCol2, { Icon = "hexagon", ToggleGrid = true })
  openModalButton("Select Bee Slots", "Bee Position", hiveSec, hiveCfg, "bee")

  local nonEventBees = {}
  local beeTypes = (Atlas.Modules and Atlas.Modules.BeeTypes) or {}
  for beeName, beeInfo in pairs(beeTypes) do
    if type(beeInfo) == "table" and beeInfo.Rarity ~= "Event" then
      table.insert(nonEventBees, beeName)
    end
  end
  local RARITY_ORDER = { Common = 1, Rare = 2, Epic = 3, Legendary = 4, Mythic = 5 }
  table.sort(nonEventBees, function(a, b)
    local rA = RARITY_ORDER[beeTypes[a] and beeTypes[a].Rarity] or 99
    local rB = RARITY_ORDER[beeTypes[b] and beeTypes[b].Rarity] or 99
    if rA ~= rB then return rA < rB end
    return a < b
  end)

  Atlas.UI.AddDivider(hiveSec, 18, { Title = "Gifted Basic" })
  toysUI.giftedbasic = Atlas.UI.AddToggle("Gifted Basic", hiveSec, onHiveActionChanged, hiveCfg, "giftedbasic", { Bee = true })
  toysUI.buyeggs = Atlas.UI.AddToggle("Buy Eggs", hiveSec, onHiveActionChanged, hiveCfg, "buyeggs")
  toysUI.buyrj = Atlas.UI.AddToggle("Buy Royal Jelly", hiveSec, onHiveActionChanged, hiveCfg, "buyrj")
  toysUI.buyall = Atlas.UI.AddToggle("Buy All Eggs", hiveSec, nil, hiveCfg, "buyall")
  toysUI.eggsamount = Atlas.UI.AddSlider("Basic Eggs Qty", hiveSec, nil, 5, 100, hiveCfg, "eggsamount", { Left = true, Res = 5 })
  toysUI.rjamount = Atlas.UI.AddSlider("Royal Jelly Qty", hiveSec, nil, 10, 100, hiveCfg, "rjamount", { Left = true, Res = 10 })

  Atlas.UI.AddDivider(hiveSec, 18, { Title = "Royal Jelly" })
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
              Atlas.UI.Notify("Auto Royal Jelly", settingName .. " is enabled in game settings. Tap again to continue.")
              return
            end
          end
        end
      end
    end
    onHiveActionChanged()
  end, hiveCfg, "rj", { Bee = true })
  toysUI.rjstopgifted = Atlas.UI.AddToggle("Stop On Gifted", hiveSec, onHiveActionChanged, hiveCfg, "rjstopgifted")
  toysUI.rjbeetypes = Atlas.UI.AddDropdown("Target Bees", hiveSec, nonEventBees, nil, onHiveActionChanged, hiveCfg, "rjbeetypes", { Multiple = true })
  toysUI.rjrarity = Atlas.UI.AddDropdown("Stop On Rarity", hiveSec, {
    "Any Common", "Any Rare", "Any Epic", "Any Legendary", "Any Mythic",
  }, nil, onHiveActionChanged, hiveCfg, "rjrarity", { Multiple = true })

  Atlas.UI.AddDivider(hiveSec, 18, { Title = "Mutations" })
  local mutWarnTs = nil
  local function warnIfAutoRollSettingsActive()
    if not (Atlas.GameModules and Atlas.GameModules.ClientStatCache) then return false end
    local okS, settingsTbl = pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.Get, nil, "Settings")
    if okS and type(settingsTbl) == "table" then
      for _, settingName in ipairs({ "RollToLegendary", "RollToMythic", "RollToGifted" }) do
        if settingsTbl[settingName] then
          if not (mutWarnTs and (os.clock() - mutWarnTs) <= 5) then
            mutWarnTs = os.clock()
            Atlas.UI.Controls.ToggleSwitch(toysUI.mutations, false, true)
            Atlas.UI.Notify("Auto Mutations", settingName .. " is enabled in game settings. Tap again to continue.")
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
      if warnIfAutoRollSettingsActive() then return end
    elseif not enabled then
      clearServerRollToMutation()
    end
    onHiveActionChanged()
  end, hiveCfg, "mutations", { Bee = true })
  toysUI.neonberry = Atlas.UI.AddToggle("Use Neonberry", hiveSec, onHiveActionChanged, hiveCfg, "neonberry")

  toysUI.feedtype = Atlas.UI.AddDropdown("Feed Type", hiveSec, { "Bitterberry", "Royal Jelly" }, nil, function(selectedType)
    local isRJ = (selectedType == "Royal Jelly")
    if toysUI.feedamount and toysUI.feedamount.Instance then toysUI.feedamount.Instance.Visible = not isRJ end
    if toysUI.beetypes and toysUI.beetypes.Instance then toysUI.beetypes.Instance.Visible = isRJ end
    Atlas.UI.Controls.RefreshFolder(hiveSec)
    if not isRJ then clearServerRollToMutation() end
    if isRJ and hiveCfg.mutations and warnIfAutoRollSettingsActive() then return end
    onHiveActionChanged()
  end, hiveCfg, "feedtype")
  toysUI.feedamount = Atlas.UI.AddSlider("Feed Amount", hiveSec, nil, 1, 200, hiveCfg, "feedamount", { Left = true })
  toysUI.beetypes = Atlas.UI.AddDropdown("Mutation Bees", hiveSec, nonEventBees, nil, onHiveActionChanged, hiveCfg, "beetypes", { Multiple = true })
  openModalButton("Configure Mutations", "Mutations", hiveSec, hiveCfg, "mutations2")
end
