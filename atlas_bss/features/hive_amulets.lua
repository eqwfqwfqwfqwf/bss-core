-- ============================================================================
-- Atlas BSS :: features/hive_amulets.lua
-- Hive automation (Gifted Basic, Royal Jelly, Mutations, Level Up) & Moon/Star Amulet roller
-- ============================================================================

return function(Atlas)
  local PRIORITY_BEES = { Digital = 1, Tabby = 2, Crimson = 3 }
  local PRIORITY_RARITIES = {
    Event = 4,
    Mythic = 5,
    Legendary = 6,
    Epic = 7,
    Rare = 8,
    Common = 9,
  }
  local TREAT_PACK_STEPS = {
    10000000000,
    1000000000,
    100000000,
    10000000,
    1000000,
    100000,
    10000,
    1000,
    100,
    10,
  }
  local AUTO_JELLY_FLAGS = {
    "RollToLegendary",
    "RollToMythic",
    "RollToMutation",
    "RollToGifted",
  }

  local function getHoneyValue()
    local lp = Atlas.Player and Atlas.Player.LocalPlayer
    local cs = lp and lp:FindFirstChild("CoreStats")
    local hv = cs and cs:FindFirstChild("Honey")
    if hv and type(hv.Value) == "number" then
      return hv.Value
    end
    local ok, val = pcall(function()
      return lp and lp.CoreStats and lp.CoreStats.Honey and lp.CoreStats.Honey.Value
    end)
    return (ok and type(val) == "number") and val or 0
  end

  local function getHivePos()
    local lp = Atlas.Player and Atlas.Player.LocalPlayer
    local sp = lp and lp:FindFirstChild("SpawnPos")
    local ok, pos = pcall(function()
      local v = sp and sp.Value or (lp and lp.SpawnPos and lp.SpawnPos.Value)
      return v and v.Position
    end)
    return ok and pos or nil
  end

  local function getRewardsPopUp()
    local lp = Atlas.Player and Atlas.Player.LocalPlayer
    local pg = lp and lp:FindFirstChild("PlayerGui")
    local sg = pg and pg:FindFirstChild("ScreenGui")
    return sg and sg:FindFirstChild("RewardsPopUp") or nil
  end

  local function safeToggle(tabKey, elemKey, val)
    if Atlas.UI and Atlas.UI.Controls and Atlas.UI.Elements and Atlas.UI.Elements[tabKey] and Atlas.UI.Elements[tabKey][elemKey] then
      pcall(Atlas.UI.Controls.ToggleSwitch, Atlas.UI.Elements[tabKey][elemKey], val)
    end
  end

  local function isCellGifted(cell)
    if type(cell) ~= "table" or type(cell.Traits) ~= "table" then
      return false
    end
    if cell.Traits.Gifted == true then
      return true
    end
    for _, tr in ipairs(cell.Traits) do
      if tr == "Gifted" then
        return true
      end
    end
    return false
  end

  local function getBeeRarity(beeType)
    if type(beeType) ~= "string" then
      return nil
    end
    local bt = Atlas.Modules and Atlas.Modules.BeeTypes and Atlas.Modules.BeeTypes[beeType]
    if type(bt) == "table" and type(bt.Rarity) == "string" then
      return bt.Rarity
    end
    if (Atlas.Data and Atlas.Data.ShopItems and Atlas.Data.ShopItems.event and Atlas.Data.ShopItems.event[beeType])
      or beeType == "Bear" or beeType == "Windy" or beeType == "Digital" then
      return "Event"
    end
    return nil
  end

  local function isProtectedEventBee(beeType)
    return getBeeRarity(beeType) == "Event"
  end

  local function isCellLocked(x, y, cell)
    if type(cell) == "table" and cell.Locked == true then
      return true
    end
    local h = Atlas.Features and Atlas.Features.ProgHelpers
    if h and type(h.isHiveCellLocked) == "function" then
      local ok, locked = pcall(h.isHiveCellLocked, x, y)
      if ok and locked == true then
        return true
      end
    end
    return false
  end

  local function hasAnyTruthyKey(tbl)
    if type(tbl) ~= "table" then
      return false
    end
    for _, v in pairs(tbl) do
      if v then
        return true
      end
    end
    return false
  end

  -- === Auto Gifted Basic Bee ===
  local function doGiftedBasic(ctx)
    local hiveCfg = Atlas.Config and Atlas.Config.hive
    if not (type(hiveCfg) == "table" and hasAnyTruthyKey(hiveCfg.bee)) then
      Atlas.UI.Notify("Auto Gifted Basic Bee", "No bee selected")
      safeToggle("toys", "giftedbasic", false)
      return
    end
    local okSt, stats = pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.Get)
    if not okSt or type(stats) ~= "table" or type(stats.Honeycomb) ~= "table" then
      Atlas.State.Trackers.giftedbasicnextwake = os.clock() + 30
      return
    end
    if type(stats.Settings) ~= "table" then
      stats.Settings = {}
    end
    for _, flag in ipairs(AUTO_JELLY_FLAGS) do
      if stats.Settings[flag] ~= false then
        pcall(Atlas.Events.PlayerSettingsEvent.FireServer, Atlas.Events.PlayerSettingsEvent, flag, false)
        stats.Settings[flag] = false
      end
    end

    local eggs = type(stats.Eggs) == "table" and stats.Eggs or {}
    for k, selected in pairs(hiveCfg.bee) do
      if not selected then
        continue
      end
      if ctx and ctx.cancelled then
        return true
      end
      local xs, ys = string.match(tostring(k), "(%d+),(%d+)")
      local x, y = tonumber(xs), tonumber(ys)
      if x and y then
        local col = stats.Honeycomb["x" .. xs]
        local cell = type(col) == "table" and col["y" .. ys] or nil
        if type(cell) == "table" and (cell.Type ~= "Basic" or not isCellGifted(cell)) then
          -- Never overwrite protected Event bees or locked cells with Basic Egg / Royal Jelly
          if isProtectedEventBee(cell.Type) then
            Atlas.UI.Console.warn("Auto Gifted Basic Bee: Skipped protected Event bee", tostring(cell.Type), "at x" .. xs .. " y" .. ys)
            continue
          end
          if isCellLocked(x, y, cell) then
            continue
          end

          local ownedRJ = tonumber(eggs.RoyalJelly) or 0
          local ownedBasic = tonumber(eggs.Basic) or 0
          local useBasic = (cell.Type ~= "Basic")
          if ownedRJ > 0 then
            if (not useBasic) or ownedBasic > 0 then
              local itemLabel = useBasic and "basic egg" or "royal jelly"
              local eggKey = useBasic and "Basic" or "RoyalJelly"
              Atlas.UI.Console.status(nil, "Using", itemLabel, "on cell x" .. xs .. " y" .. ys)
              local hivePos = getHivePos()
              if not hivePos then
                Atlas.State.Trackers.giftedbasicnextwake = os.clock() + 60
                return
              end
              if Atlas.Movement.WalkTo(ctx, hivePos, "Hive") then
                local okCall, remCount, okUse, newHc, newDisc, newUses =
                  pcall(Atlas.Events.ConstructHiveCellFromEgg.InvokeServer, Atlas.Events.ConstructHiveCellFromEgg, x, y, eggKey, 1, false)
                if okCall and okUse then
                  if type(stats.Eggs) == "table" and remCount ~= nil then
                    stats.Eggs[eggKey] = remCount
                  end
                  if type(newHc) == "table" then stats.Honeycomb = newHc end
                  if newDisc then stats.DiscoveredBees = newDisc end
                  if type(stats.Totals) == "table" and newUses ~= nil then stats.Totals.EggUses = newUses end
                  pcall(Atlas.ClientStatCache, Atlas.Modules.GateManager)
                  if Atlas.Features and type(Atlas.Features.SyncBeeCountAndFields) == "function" then
                    pcall(Atlas.Features.SyncBeeCountAndFields, stats)
                  end
                  task.wait(0.3)
                  if Atlas.Features and type(Atlas.Features.DismissBeePopUp) == "function" then
                    pcall(Atlas.Features.DismissBeePopUp, 0.25)
                  end
                  return true
                else
                  Atlas.UI.Console.error("Failed to use " .. itemLabel .. " on cell x" .. xs .. " y" .. ys)
                  Atlas.State.Trackers.giftedbasicnextwake = os.clock() + 300
                  return
                end
              elseif ctx and ctx.cancelled then
                return true
              else
                Atlas.State.Trackers.giftedbasicnextwake = os.clock() + 30
                return
              end
            else
              if hiveCfg.buyeggs then
                local targetAmt = tonumber(hiveCfg.eggsamount) or 0
                if targetAmt > 0 then
                  local batchAmt = (hiveCfg.buyall and targetAmt) or 1
                  local pkg = { Category = "Eggs", Type = "Basic", Amount = batchAmt }
                  local okC, costTbl = pcall(Atlas.ClientStatCache, Atlas.Modules.ItemPackages.GetCost, pkg, stats)
                  local cEntry = (okC and type(costTbl) == "table") and (costTbl[1] or costTbl) or nil
                  local unitCost = (type(cEntry) == "table") and tonumber(cEntry.Amount) or nil
                  if unitCost and unitCost <= getHoneyValue() then
                    Atlas.UI.Console.status(nil, "Purchasing", targetAmt .. "x basic eggs")
                    local bought = 0
                    while bought < targetAmt do
                      if ctx and ctx.cancelled then
                        return true
                      end
                      if Atlas.Movement.WalkTo(ctx, Atlas.Data.Shops.BasicEggShop, "Basic Egg Shop") then
                        local okC2, curCostTbl = pcall(Atlas.ClientStatCache, Atlas.Modules.ItemPackages.GetCost, pkg, stats)
                        local cEntry2 = (okC2 and type(curCostTbl) == "table") and (curCostTbl[1] or curCostTbl) or nil
                        local curCost = (type(cEntry2) == "table") and tonumber(cEntry2.Amount) or nil
                        if not curCost or getHoneyValue() < curCost then
                          if bought > 0 then
                            return true
                          end
                          Atlas.State.Trackers.giftedbasicnextwake = os.clock() + 300
                          return
                        end
                        local okBuy, buyRes = pcall(Atlas.Events.ItemPackageEvent.InvokeServer, Atlas.Events.ItemPackageEvent, "Purchase", pkg)
                        if okBuy and buyRes then
                          bought = bought + batchAmt
                          task.wait(0.25)
                          local okUp, fresh = pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.Update)
                          if okUp and type(fresh) == "table" then
                            stats = fresh
                          end
                        else
                          Atlas.UI.Console.error("Failed to buy basic eggs")
                          if bought > 0 then
                            return true
                          end
                          Atlas.State.Trackers.giftedbasicnextwake = os.clock() + 300
                          return
                        end
                      elseif ctx and ctx.cancelled then
                        return true
                      else
                        Atlas.State.Trackers.giftedbasicnextwake = os.clock() + 30
                        return
                      end
                    end
                    if bought >= targetAmt then
                      return true
                    end
                  end
                end
              end
              Atlas.State.Trackers.giftedbasicnextwake = os.clock() + 300
              return
            end
          else
            local targetAmt = tonumber(hiveCfg.rjamount) or 0
            local estCost = targetAmt * 1000000
            if hiveCfg.buyrj and targetAmt > 0 and estCost <= getHoneyValue() then
              Atlas.UI.Console.status(nil, "Purchasing", targetAmt .. "x royal jellies (" .. Atlas.Utils.FormatNumber(estCost) .. " honey)")
              local bought = 0
              while bought < targetAmt do
                if ctx and ctx.cancelled then
                  return true
                end
                local rem = targetAmt - bought
                local batchAmt
                if hiveCfg.buyall then
                  batchAmt = rem
                elseif rem >= 100 then
                  batchAmt = 100
                elseif rem >= 10 then
                  batchAmt = 10
                else
                  batchAmt = 1
                end
                local pkg = { Category = "Eggs", Type = "RoyalJelly", Amount = batchAmt }
                if Atlas.Movement.WalkTo(ctx, Atlas.Data.Shops.RoyalJellyShop, "Royal Jelly Shop") then
                  local okBuy, buyRes = pcall(Atlas.Events.ItemPackageEvent.InvokeServer, Atlas.Events.ItemPackageEvent, "Purchase", pkg)
                  if okBuy and buyRes then
                    bought = bought + batchAmt
                    task.wait(0.25)
                    local okUp, fresh = pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.Update)
                    if okUp and type(fresh) == "table" then
                      stats = fresh
                    end
                  else
                    Atlas.UI.Console.error("Failed to buy royal jellies")
                    if bought > 0 then
                      Atlas.State.Trackers.rjnextwake = nil
                      return true
                    end
                    Atlas.State.Trackers.giftedbasicnextwake = os.clock() + 300
                    return
                  end
                elseif ctx and ctx.cancelled then
                  return true
                else
                  Atlas.State.Trackers.giftedbasicnextwake = os.clock() + 30
                  return
                end
              end
              if bought >= targetAmt then
                Atlas.State.Trackers.rjnextwake = nil
                return true
              end
            end
            Atlas.State.Trackers.giftedbasicnextwake = os.clock() + 300
            return
          end
        end
      end
    end
    Atlas.State.Trackers.giftedbasicnextwake = os.clock() + 30
  end

  -- === Auto Royal Jelly ===
  local function doRoyalJelly(ctx)
    local hiveCfg = Atlas.Config and Atlas.Config.hive
    if not (type(hiveCfg) == "table" and hasAnyTruthyKey(hiveCfg.bee)) then
      Atlas.UI.Notify("Auto Royal Jelly", "No bee selected")
      safeToggle("toys", "rj", false)
      return
    end
    if not (hasAnyTruthyKey(hiveCfg.rjbeetypes) or hasAnyTruthyKey(hiveCfg.rjrarity) or hiveCfg.rjstopgifted) then
      Atlas.UI.Notify("Auto Royal Jelly", "No bees, rarities, or gifted stop selected")
      safeToggle("toys", "rj", false)
      return
    end

    local okSt, stats = pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.Get)
    if not okSt or type(stats) ~= "table" or type(stats.Honeycomb) ~= "table" then
      Atlas.State.Trackers.rjnextwake = os.clock() + 30
      return
    end

    local eggs = type(stats.Eggs) == "table" and stats.Eggs or {}
    for k, selected in pairs(hiveCfg.bee) do
      if not selected then
        continue
      end
      if ctx and ctx.cancelled then
        return true
      end
      local xs, ys = string.match(tostring(k), "(%d+),(%d+)")
      local x, y = tonumber(xs), tonumber(ys)
      if x and y then
        local col = stats.Honeycomb["x" .. xs]
        local cell = type(col) == "table" and col["y" .. ys] or nil
        if type(cell) == "table" and type(cell.Type) == "string" then
          -- Never overwrite protected Event bees or locked cells
          if isProtectedEventBee(cell.Type) then
            Atlas.UI.Console.warn("Auto Royal Jelly: Skipped protected Event bee", cell.Type, "at x" .. xs .. " y" .. ys)
            continue
          end
          if isCellLocked(x, y, cell) then
            continue
          end

          -- Stop conditions: gifted, target bee type, or target rarity
          if hiveCfg.rjstopgifted and isCellGifted(cell) then
            continue
          end
          if type(hiveCfg.rjbeetypes) == "table" and hiveCfg.rjbeetypes[cell.Type] then
            continue
          end
          if type(hiveCfg.rjrarity) == "table" then
            local rarity = getBeeRarity(cell.Type)
            if rarity and hiveCfg.rjrarity["Any " .. rarity] then
              continue
            end
          end

          local ownedRJ = tonumber(eggs.RoyalJelly) or 0
          if ownedRJ <= 0 then
            Atlas.State.Trackers.rjnextwake = os.clock() + 300
            return
          end

          Atlas.UI.Console.status(nil, "Using royal jelly on cell x" .. xs .. " y" .. ys)
          local hivePos = getHivePos()
          if not hivePos then
            Atlas.State.Trackers.rjnextwake = os.clock() + 60
            return
          end
          if Atlas.Movement.WalkTo(ctx, hivePos, "Hive") then
            local okCall, remCount, okUse, newHc, newDisc, newUses =
              pcall(Atlas.Events.ConstructHiveCellFromEgg.InvokeServer, Atlas.Events.ConstructHiveCellFromEgg, x, y, "RoyalJelly", 1, false)
            if okCall and (okUse == true or (okUse == nil and type(remCount) == "number")) then
              if type(stats.Eggs) == "table" and type(remCount) == "number" then
                stats.Eggs.RoyalJelly = remCount
              end
              if type(newHc) == "table" then
                stats.Honeycomb = newHc
              else
                pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.Update)
              end
              if newDisc then stats.DiscoveredBees = newDisc end
              if type(stats.Totals) == "table" and newUses ~= nil then stats.Totals.EggUses = newUses end
              pcall(Atlas.ClientStatCache, Atlas.Modules.GateManager)
              task.wait(0.3)
              if Atlas.Features and type(Atlas.Features.DismissBeePopUp) == "function" then
                pcall(Atlas.Features.DismissBeePopUp, 0.25)
              end
              return true
            else
              Atlas.UI.Console.error("Failed to use royal jelly on cell x" .. xs .. " y" .. ys)
              Atlas.State.Trackers.rjnextwake = os.clock() + 300
              return
            end
          elseif ctx and ctx.cancelled then
            return true
          else
            Atlas.State.Trackers.rjnextwake = os.clock() + 30
            return
          end
        end
      end
    end
    Atlas.State.Trackers.rjnextwake = os.clock() + 30
  end

  -- === Auto Mutations ===
  local function doMutations(ctx)
    local hiveCfg = Atlas.Config and Atlas.Config.hive
    if not (type(hiveCfg) == "table" and hasAnyTruthyKey(hiveCfg.bee)) then
      Atlas.UI.Notify("Auto Mutations", "No bee selected")
      safeToggle("toys", "mutations", false)
      return
    end

    local mutCount = 0
    if type(hiveCfg.mutations2) == "table" then
      for _, cfgEntry in pairs(hiveCfg.mutations2) do
        if type(cfgEntry) == "table" and cfgEntry[1] then
          mutCount = mutCount + 1
        end
      end
    end
    if mutCount == 0 then
      Atlas.UI.Notify("Auto Mutations", "No mutations selected")
      safeToggle("toys", "mutations", false)
      return
    end

    local feedType = hiveCfg.feedtype or "Bitterberry"
    if feedType == "Royal Jelly" and not hasAnyTruthyKey(hiveCfg.beetypes) then
      Atlas.UI.Notify("Auto Mutations", "No bee types selected")
      safeToggle("toys", "mutations", false)
      return
    end

    local okSt, stats = pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.Get)
    if not okSt or type(stats) ~= "table" or type(stats.Honeycomb) ~= "table" then
      Atlas.State.Trackers.mutationsnextwake = os.clock() + 30
      return
    end
    if type(stats.Settings) ~= "table" then
      stats.Settings = {}
    end
    local function clearRollToMutation(st)
      if type(st) == "table" and type(st.Settings) == "table" and st.Settings.RollToMutation == true then
        st.Settings.RollToMutation = false
        if Atlas.Events and Atlas.Events.PlayerSettingsEvent then
          pcall(Atlas.Events.PlayerSettingsEvent.FireServer, Atlas.Events.PlayerSettingsEvent, "RollToMutation", false)
        end
      end
    end

    if feedType == "Royal Jelly" and stats.Settings.RollToMutation ~= true then
      stats.Settings.RollToMutation = true
      pcall(Atlas.Events.PlayerSettingsEvent.FireServer, Atlas.Events.PlayerSettingsEvent, "RollToMutation", true)
    elseif feedType ~= "Royal Jelly" and stats.Settings.RollToMutation == true then
      clearRollToMutation(stats)
    end

    local eggs = type(stats.Eggs) == "table" and stats.Eggs or {}
    local feedAmt = tonumber(hiveCfg.feedamount) or 1
    for k, selected in pairs(hiveCfg.bee) do
      if not selected then
        continue
      end
      if ctx and ctx.cancelled then
        clearRollToMutation(stats)
        return true
      end
      local xs, ys = string.match(tostring(k), "(%d+),(%d+)")
      local x, y = tonumber(xs), tonumber(ys)
      if x and y then
        local col = stats.Honeycomb["x" .. xs]
        local cell = type(col) == "table" and col["y" .. ys] or nil
        if type(cell) == "table" and type(cell.Type) == "string" then
          -- Never overwrite protected Event bees when using Royal Jelly for mutations
          if feedType == "Royal Jelly" and isProtectedEventBee(cell.Type) then
            Atlas.UI.Console.warn("Auto Mutations: Skipped protected Event bee", cell.Type, "at x" .. xs .. " y" .. ys)
            continue
          end
          if isCellLocked(x, y, cell) then
            continue
          end

          -- Check if cell already satisfies desired mutation & bee type
          local hasGoodMut = false
          if type(cell.Mutas) == "table" and (feedType == "Bitterberry" or (type(hiveCfg.beetypes) == "table" and hiveCfg.beetypes[cell.Type])) then
            for mutKey, mutVal in pairs(cell.Mutas) do
              local wantSpec = hiveCfg.mutations2[mutKey]
              if type(wantSpec) == "table" and wantSpec[1] and type(mutVal) == "number" and type(wantSpec[2]) == "number" and mutVal >= wantSpec[2] then
                hasGoodMut = true
                break
              end
            end
          end
          if hasGoodMut then
            continue
          end

          if feedType == "Bitterberry" then
            if (tonumber(eggs.Bitterberry) or 0) < feedAmt then
              clearRollToMutation(stats)
              Atlas.State.Trackers.mutationsnextwake = os.clock() + 300
              return
            end
          elseif feedType == "Royal Jelly" then
            if (tonumber(eggs.RoyalJelly) or 0) < 1000 then
              clearRollToMutation(stats)
              Atlas.State.Trackers.mutationsnextwake = os.clock() + 300
              return
            end
          end

          local hivePos = getHivePos()
          if not hivePos then
            clearRollToMutation(stats)
            Atlas.State.Trackers.mutationsnextwake = os.clock() + 60
            return
          end

          if not cell.Radiation and hiveCfg.neonberry then
            if (tonumber(eggs.Neonberry) or 0) <= 0 then
              clearRollToMutation(stats)
              Atlas.State.Trackers.mutationsnextwake = os.clock() + 300
              return
            end
            Atlas.UI.Console.status(nil, "Using neonberry on cell x" .. xs .. " y" .. ys)
            if Atlas.Movement.WalkTo(ctx, hivePos, "Hive") then
              local okCall, remCount, okUse, newHc, newDisc, newUses =
                pcall(Atlas.Events.ConstructHiveCellFromEgg.InvokeServer, Atlas.Events.ConstructHiveCellFromEgg, x, y, "Neonberry", 1, false)
              if okCall and (okUse == true or (okUse == nil and type(remCount) == "number")) then
                if type(stats.Eggs) == "table" and type(remCount) == "number" then stats.Eggs.Neonberry = remCount end
                if type(newHc) == "table" then
                  stats.Honeycomb = newHc
                else
                  pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.Update)
                end
                if newDisc then stats.DiscoveredBees = newDisc end
                if type(stats.Totals) == "table" and newUses ~= nil then stats.Totals.EggUses = newUses end
                pcall(Atlas.ClientStatCache, Atlas.Modules.GateManager)
                task.wait(0.3)
                clearRollToMutation(stats)
                return true
              else
                Atlas.UI.Console.error("Failed to use neonberry on cell x" .. xs .. " y" .. ys)
                clearRollToMutation(stats)
                Atlas.State.Trackers.mutationsnextwake = os.clock() + 300
                return
              end
            elseif ctx and ctx.cancelled then
              clearRollToMutation(stats)
              return true
            else
              clearRollToMutation(stats)
              Atlas.State.Trackers.mutationsnextwake = os.clock() + 30
              return
            end
          end

          local itemLabel = (feedType == "Bitterberry") and "bitterberries" or "royal jelly"
          Atlas.UI.Console.status(nil, "Using", itemLabel, "on cell x" .. xs .. " y" .. ys)
          if Atlas.Movement.WalkTo(ctx, hivePos, "Hive") then
            local eggKey = string.gsub(feedType, " ", "")
            local amt = (feedType == "Bitterberry") and feedAmt or 1
            local okCall, remCount, okUse, newHc, newDisc, newUses =
              pcall(Atlas.Events.ConstructHiveCellFromEgg.InvokeServer, Atlas.Events.ConstructHiveCellFromEgg, x, y, eggKey, amt, false)
            if okCall and (okUse == true or (okUse == nil and type(remCount) == "number")) then
              if type(stats.Eggs) == "table" and type(remCount) == "number" then stats.Eggs[eggKey] = remCount end
              if type(newHc) == "table" then
                stats.Honeycomb = newHc
              else
                pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.Update)
              end
              if newDisc then stats.DiscoveredBees = newDisc end
              if type(stats.Totals) == "table" and newUses ~= nil then stats.Totals.EggUses = newUses end
              pcall(Atlas.ClientStatCache, Atlas.Modules.GateManager)
              task.wait(0.3)
              if eggKey == "RoyalJelly" and Atlas.Features and type(Atlas.Features.DismissBeePopUp) == "function" then
                pcall(Atlas.Features.DismissBeePopUp, 0.25)
              end
              clearRollToMutation(stats)
              return true
            else
              Atlas.UI.Console.error("Failed to use", itemLabel, "on cell x" .. xs .. " y" .. ys)
              clearRollToMutation(stats)
              Atlas.State.Trackers.mutationsnextwake = os.clock() + 300
              return
            end
          elseif ctx and ctx.cancelled then
            clearRollToMutation(stats)
            return true
          else
            clearRollToMutation(stats)
            Atlas.State.Trackers.mutationsnextwake = os.clock() + 30
            return
          end
        end
      end
    end
    clearRollToMutation(stats)
    Atlas.State.Trackers.mutationsnextwake = os.clock() + 30
  end

  -- === LevelUpHive ===
  Atlas.Features.LevelUpHive = function(ctx, dryRunOrTargetLvl, overrideBuyTreats, filterBeeType, maxBees, filterBeeColor)
    local isDryRun = (dryRunOrTargetLvl == true)
    local overrideTarget = (type(dryRunOrTargetLvl) == "number") and dryRunOrTargetLvl or nil
    local okUp, stats = pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.Update)
    if not okUp or type(stats) ~= "table" or type(stats.Honeycomb) ~= "table" then
      if isDryRun then
        return 0, "invalid"
      end
      Atlas.State.Trackers.lvlupnextwake = os.clock() + 30
      return nil, "invalid"
    end

    local targetLvl = overrideTarget or (Atlas.Config and Atlas.Config.hive and Atlas.Config.hive.targetlvl)
    local lvlMap = Atlas.Modules and Atlas.Modules.LvlToBond
    local targetBond = (type(lvlMap) == "table" and targetLvl ~= nil) and lvlMap[targetLvl] or nil
    if not targetBond then
      if not isDryRun then
        if not overrideTarget then
          Atlas.UI.Notify("Auto Level Up", "Invalid target level")
          safeToggle("toys", "lvlup", false)
        end
        return nil, "invalid"
      end
      return 0, "invalid"
    end

    local normFilter = (type(filterBeeType) == "string" and filterBeeType ~= "")
      and string.gsub(string.gsub(filterBeeType, " Bee$", ""), "Bee$", "")
      or nil
    local normColor = (type(filterBeeColor) == "string" and filterBeeColor ~= "") and string.lower(filterBeeColor) or nil
    if normColor == "white" or normColor == "colorless" then
      normColor = "none"
    end
    local beeTypesMod = Atlas.Modules and Atlas.Modules.BeeTypes
    local cells = {}
    for xKey, col in pairs(stats.Honeycomb) do
      if type(col) == "table" then
        local x = tonumber(string.sub(tostring(xKey), 2))
        for yKey, cell in pairs(col) do
          if type(cell) == "table" and type(cell.Type) == "string" then
            local beeMatches = (not normFilter)
              or (cell.Type == filterBeeType)
              or (cell.Type == normFilter)
              or ((cell.Type .. "Bee") == filterBeeType)
              or ((cell.Type .. " Bee") == filterBeeType)
            if beeMatches and normColor then
              local bDef = type(beeTypesMod) == "table" and beeTypesMod[cell.Type] or nil
              local bCol = type(bDef) == "table" and (bDef.ColorType or bDef.Color) or nil
              local cLow = type(bCol) == "string" and string.lower(bCol) or nil
              if cLow == "white" or cLow == "colorless" then cLow = "none" end
              beeMatches = (cLow == normColor)
            end
            local y = tonumber(string.sub(tostring(yKey), 2))
            if x and y and beeMatches then
              local rarity = getBeeRarity(cell.Type) or "Common"
              local curLvl = tonumber(cell.Lvl) or 1
              local neededBond = nil
              if curLvl < targetLvl then
                local baseBond = tonumber(lvlMap[curLvl]) or 0
                local curBond = math.max(baseBond, tonumber(cell.Bond) or 0)
                local diff = targetBond - curBond
                if diff > 0 then
                  neededBond = diff
                end
              end
              local prio = PRIORITY_BEES[cell.Type] or PRIORITY_RARITIES[rarity] or 99
              table.insert(cells, {
                x = x,
                y = y,
                lvl = curLvl,
                neededbond = neededBond,
                priority = prio,
              })
            end
          end
        end
      end
    end
    if type(maxBees) == "number" and maxBees > 0 then
      local needOnly = {}
      for _, c in ipairs(cells) do
        if c.neededbond then
          table.insert(needOnly, c)
        end
      end
      table.sort(needOnly, function(a, b)
        if a.neededbond ~= b.neededbond then
          return a.neededbond < b.neededbond
        end
        return a.priority < b.priority
      end)
      local capped = {}
      local lim = math.min(#needOnly, math.floor(maxBees))
      for i = 1, lim do
        capped[i] = needOnly[i]
      end
      cells = capped
    else
      table.sort(cells, function(a, b)
        return a.priority < b.priority
      end)
    end

    local multTbl = stats.ModifierCaches and stats.ModifierCaches.Value and stats.ModifierCaches.Value.TreatBondMultiplier
    local bondMult = (type(multTbl) == "table" and tonumber(multTbl._)) or 1
    if bondMult <= 0 then
      bondMult = 1
    end

    local totalBond = 0
    local perBeeTreats = 0
    for _, c in ipairs(cells) do
      if c.neededbond then
        totalBond = totalBond + c.neededbond
        perBeeTreats = perBeeTreats + math.ceil(c.neededbond / (10 * bondMult))
      end
    end

    if totalBond == 0 then
      if not isDryRun then
        if not overrideTarget then
          safeToggle("toys", "lvlup", false)
        end
        return nil, "done"
      end
      return 0
    end

    local ownedTreats = (type(stats.Eggs) == "table" and tonumber(stats.Eggs.Treat)) or 0
    local missingTreats = perBeeTreats - ownedTreats
    local honeyCost = missingTreats * 10000

    if isDryRun then
      if missingTreats > 0 and honeyCost then
        return honeyCost
      end
      return 0
    end

    local allowBuyTreats
    if overrideBuyTreats ~= nil then
      allowBuyTreats = (overrideBuyTreats == true)
    else
      allowBuyTreats = (Atlas.Config.hive and Atlas.Config.hive.buytreats == true)
    end
    if missingTreats > 0 then
      local curHoney = getHoneyValue()
      local canBuyCount = allowBuyTreats and math.min(missingTreats, math.floor(curHoney / 10000)) or 0
      if canBuyCount > 0 then
        local buyGoal = (curHoney >= honeyCost) and missingTreats or canBuyCount
        Atlas.UI.Console.status(nil, "Purchasing", buyGoal .. "x treats (" .. Atlas.Utils.FormatNumber(buyGoal * 10000) .. " honey)")
        local bought = 0
        while bought < buyGoal do
          if ctx and ctx.cancelled then
            return true, "cancelled"
          end
          if Atlas.Movement.WalkTo(ctx, Atlas.Data.Shops.TreatShop, "Treat Shop") then
            local batchAmt
            if Atlas.Config.hive and Atlas.Config.hive.buyall2 then
              batchAmt = buyGoal - bought
            else
              batchAmt = 1
              local remTreats = buyGoal - bought
              for _, step in ipairs(TREAT_PACK_STEPS) do
                if step <= remTreats then
                  batchAmt = step
                  break
                end
              end
            end
            local pkg = { Category = "Eggs", Type = "Treat", Amount = batchAmt }
            local okBuy, buyRes = pcall(Atlas.Events.ItemPackageEvent.InvokeServer, Atlas.Events.ItemPackageEvent, "Purchase", pkg)
            if okBuy and buyRes then
              bought = bought + batchAmt
              task.wait(0.25)
              local okFresh, fresh = pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.Update)
              if okFresh and type(fresh) == "table" then
                stats = fresh
              end
            else
              Atlas.UI.Console.error("Failed to buy treats")
              if ownedTreats <= 0 and bought <= 0 then
                Atlas.State.Trackers.lvlupnextwake = os.clock() + 300
                return nil, "failed"
              end
              break
            end
          elseif ctx and ctx.cancelled then
            return true, "cancelled"
          else
            Atlas.State.Trackers.lvlupnextwake = os.clock() + 30
            return nil, "walk_failed"
          end
        end
        if bought >= missingTreats then
          Atlas.State.Trackers.lvlupnextwake = nil
          if type(stats.Eggs) ~= "table" then
            stats.Eggs = {}
          end
          if (tonumber(stats.Eggs.Treat) or 0) < (ownedTreats + bought) then
            stats.Eggs.Treat = ownedTreats + bought
          end
          -- Fall through directly to feeding at Hive in the same visit (no field bounce!)
          if not getHivePos() then
            return true, "purchased"
          end
        end
      elseif ownedTreats <= 0 then
        Atlas.State.Trackers.lvlupnextwake = os.clock() + 300
        return nil, "failed"
      end
    end

    local fedAny = false
    local hivePos = getHivePos()
    for _, c in ipairs(cells) do
      local curOwned = (type(stats.Eggs) == "table" and tonumber(stats.Eggs.Treat)) or 0
      if ctx and ctx.cancelled then
        return true, "cancelled"
      end
      if c.neededbond and curOwned > 0 then
        local feedAmt = math.min(math.ceil(c.neededbond / (10 * bondMult)), curOwned)
        Atlas.UI.Console.status(nil, "Feeding x" .. feedAmt, "treats to cell x" .. c.x .. " y" .. c.y)
        if not hivePos then
          Atlas.State.Trackers.lvlupnextwake = os.clock() + 30
          return nil, "walk_failed"
        end
        if Atlas.Movement.WalkTo(ctx, hivePos, "Hive") then
          local okCall, remTreats, okFeed, newHc, newDisc, newUses =
            pcall(Atlas.Events.ConstructHiveCellFromEgg.InvokeServer, Atlas.Events.ConstructHiveCellFromEgg, c.x, c.y, "Treat", feedAmt, false)
          if okCall and okFeed then
            fedAny = true
            if type(stats.Eggs) == "table" and remTreats ~= nil then stats.Eggs.Treat = remTreats end
            if type(newHc) == "table" then stats.Honeycomb = newHc end
            if newDisc then stats.DiscoveredBees = newDisc end
            if type(stats.Totals) == "table" and newUses ~= nil then stats.Totals.EggUses = newUses end
            pcall(Atlas.ClientStatCache, Atlas.Modules.GateManager)
            task.wait(0.3)
          else
            Atlas.UI.Console.error("Failed to use", "Treat", "on cell x" .. c.x .. " y" .. c.y)
            Atlas.State.Trackers.lvlupnextwake = os.clock() + 300
            return nil, "feed_failed"
          end
        elseif ctx and ctx.cancelled then
          return true, "cancelled"
        else
          Atlas.State.Trackers.lvlupnextwake = os.clock() + 30
          return nil, "walk_failed"
        end
      end
    end
    if fedAny then
      Atlas.State.Trackers.lvlupnextwake = nil
    end
    return nil, fedAny and "fed" or "noop"
  end

  -- === Task: hive ===
  local function task_Hive(ctx)
    local hiveCfg = Atlas.Config and Atlas.Config.hive
    if type(hiveCfg) ~= "table" then
      Atlas.TaskManager.tasks.hive = nil
      return
    end
    local now = os.clock()
    if hiveCfg.giftedbasic then
      if not Atlas.State.Trackers.giftedbasicnextwake or Atlas.State.Trackers.giftedbasicnextwake < now then
        if doGiftedBasic(ctx) then
          return true
        end
      end
    end
    if hiveCfg.rj then
      if not Atlas.State.Trackers.rjnextwake or Atlas.State.Trackers.rjnextwake < now then
        if doRoyalJelly(ctx) then
          return true
        end
      end
    end
    if hiveCfg.mutations then
      if not Atlas.State.Trackers.mutationsnextwake or Atlas.State.Trackers.mutationsnextwake < now then
        if doMutations(ctx) then
          return true
        end
      end
    end
    if hiveCfg.lvlup then
      if not Atlas.State.Trackers.lvlupnextwake or Atlas.State.Trackers.lvlupnextwake < now then
        if Atlas.Features.LevelUpHive(ctx) then
          return true
        end
      end
    end
    if not (hiveCfg.giftedbasic or hiveCfg.rj or hiveCfg.mutations or hiveCfg.lvlup) then
      Atlas.TaskManager.tasks.hive = nil
    end
  end
  Atlas.TaskManager:Add("hive", task_Hive, nil, "hive")

  -- === Auto Moon Amulet ===
  local function handleQuestionBoxFallback(wantDoublePassive)
    local lp = Atlas.Player and Atlas.Player.LocalPlayer
    local pg = lp and lp:FindFirstChild("PlayerGui")
    local sg = pg and pg:FindFirstChild("ScreenGui")
    local qb = sg and sg:FindFirstChild("QuestionBox")
    if not (qb and qb.Visible) then
      return false
    end
    local wantYes = nil
    local okDesc, descs = pcall(qb.GetDescendants, qb)
    if okDesc and type(descs) == "table" then
      for _, desc in ipairs(descs) do
        local isTextObj = desc and ((type(desc.IsA) == "function" and (desc:IsA("TextLabel") or desc:IsA("TextButton"))) or desc.ClassName == "TextLabel" or desc.ClassName == "TextButton")
        if isTextObj and type(desc.Text) == "string" then
          local txt = desc.Text
          if string.find(txt, "500 billion", 1, true) or string.find(txt, "2 passive", 1, true) then
            wantYes = (wantDoublePassive == true)
            break
          elseif string.find(txt, "Equip the new amulet", 1, true) then
            wantYes = true
            break
          end
        end
      end
    end
    if wantYes == nil then
      local lbl = qb:FindFirstChild("TextLabel", true) or qb:FindFirstChild("QuestionLabel", true) or qb:FindFirstChild("Prompt", true)
      local txt = (lbl and type(lbl.Text) == "string") and lbl.Text or ""
      if string.find(txt, "500 billion", 1, true) or string.find(txt, "2 passive", 1, true) then
        wantYes = (wantDoublePassive == true)
      elseif string.find(txt, "Equip the new amulet", 1, true) then
        wantYes = true
      end
    end
    if wantYes == nil then
      return false
    end
    local btnName = wantYes and "YesButton" or "NoButton"
    local btn = qb:FindFirstChild(btnName, true)
    if btn then
      if Atlas.Runtime and type(Atlas.Runtime.clickButton) == "function" then
        pcall(Atlas.Runtime.clickButton, btn, qb, 0.15)
      elseif Atlas.Runtime and type(Atlas.Runtime.fireSignal) == "function" and btn.MouseButton1Click then
        pcall(Atlas.Runtime.fireSignal, btn.MouseButton1Click)
      end
      return true
    end
    return false
  end

  local function waitForTrackerUpdate(ctx, trackerKey, maxSec, wantDoublePassive, prevAt)
    local t0 = os.clock()
    local visSince = nil
    while not (ctx and ctx.cancelled) and (os.clock() - t0) < maxSec do
      local lastAt = Atlas.State.Trackers[trackerKey]
      if lastAt and lastAt ~= prevAt and (os.clock() - lastAt) <= maxSec then
        return true
      end
      if wantDoublePassive ~= nil then
        handleQuestionBoxFallback(wantDoublePassive)
      end
      local pop = getRewardsPopUp()
      if pop and pop.Visible then
        visSince = visSince or os.clock()
        if (os.clock() - visSince) >= 1.2 then
          return false, "popup_visible"
        end
      else
        visSince = nil
      end
      Atlas.Services.RunService.Heartbeat:Wait()
    end
    local lastAt = Atlas.State.Trackers[trackerKey]
    return (lastAt ~= nil and lastAt ~= prevAt and (os.clock() - lastAt) <= maxSec)
  end

  local function checkAmuletPopup(ctx, filterCfg, titleMatch, amuletTypeName, toggleElemKey)
    local popup = getRewardsPopUp()
    local amuletUtils = Atlas.Features and Atlas.Features.AmuletUtils
    if not (popup and popup.Visible and amuletUtils and type(amuletUtils.ShouldReplace) == "function") then
      return false
    end
    local frame = popup:FindFirstChild("AmuletFrame")
    local titleObj = (frame and frame:FindFirstChild("Title")) or popup:FindFirstChild("Title", true)
    if not (titleObj and type(titleObj.Text) == "string" and string.find(string.lower(titleObj.Text), string.lower(titleMatch), 1, true)) then
      return "other_popup"
    end
    local okS, decision = pcall(amuletUtils.ShouldReplace, filterCfg, amuletTypeName)
    if not okS then
      return false
    end
    if decision == "disable" then
      safeToggle("toys", toggleElemKey, false)
      return "disable"
    elseif decision then
      safeToggle("toys", toggleElemKey, false)
      while popup.Visible do
        task.wait(1)
        if ctx and ctx.cancelled then
          return "cancelled"
        end
      end
      return "done"
    else
      if amuletUtils.ResolvePopupChoice then
        local okRes, closed = pcall(amuletUtils.ResolvePopupChoice, false, nil, popup)
        if not okRes or (closed ~= true and popup.Visible) then
          return "stuck"
        end
      end
    end
    return false
  end

  local function doMoonAmulet(ctx)
    if Atlas.Config.vars.movement ~= "Tween" then
      safeToggle("toys", "moonamulet", false)
      return
    end
    local moonCfg = Atlas.Config and Atlas.Config.amulet and Atlas.Config.amulet.moon
    if not (type(moonCfg) == "table" and moonCfg.P1) then
      Atlas.UI.Notify("Auto Moon Amulet", "No amulet config set")
      safeToggle("toys", "moonamulet", false)
      return
    end
    local toysFolder = workspace and workspace:FindFirstChild("Toys")
    local gen = toysFolder and toysFolder:FindFirstChild("Moon Amulet Generator")
    local plat = gen and gen:FindFirstChild("Platform")
    if not plat then
      Atlas.State.Trackers.moonamuletnextwake = os.clock() + 300
      return
    end

    local rollFails = 0
    while true do
      if ctx and ctx.cancelled then
        return true
      end
      local okM, moonCharms = pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.Get, nil, { "Eggs", "MoonCharm" })
      if not okM or (tonumber(moonCharms) or 0) < 100 then
        Atlas.State.Trackers.moonamuletnextwake = os.clock() + 300
        return
      end
      Atlas.UI.Console.status(nil, "Doing", "Moon Amulet", "Generator")
      local popRes = checkAmuletPopup(ctx, moonCfg, "Moon Amulet", "Moon Amulet", "moonamulet")
      if popRes == "disable" or popRes == "done" or popRes == "other_popup" then
        return
      elseif popRes == "stuck" then
        Atlas.State.Trackers.moonamuletnextwake = os.clock() + 15
        return
      elseif popRes == "cancelled" then
        return true
      end
      if Atlas.Movement.WalkTo(ctx, plat.Position, "Moon Amulet Generator") then
        local prevAt = Atlas.State.Trackers["Moon Amulet"]
        pcall(Atlas.ClientStatCache, Atlas.Modules.Toys, Atlas.Player.LocalPlayer, gen)
        local gotUpd, why = waitForTrackerUpdate(ctx, "Moon Amulet", 3, nil, prevAt)
        if ctx and ctx.cancelled then
          return true
        end
        if not gotUpd and why ~= "popup_visible" then
          local toyEv = Atlas.Events and ((Atlas.Events.FindFirstChild and Atlas.Events:FindFirstChild("ToyEvent")) or (not Atlas.Events.FindFirstChild and Atlas.Events.ToyEvent))
          if toyEv and type(toyEv.FireServer) == "function" then
            pcall(toyEv.FireServer, toyEv, "Moon Amulet Generator")
            gotUpd, why = waitForTrackerUpdate(ctx, "Moon Amulet", 2.5, nil, prevAt)
            if ctx and ctx.cancelled then
              return true
            end
          end
        end
        local lastAt = Atlas.State.Trackers["Moon Amulet"]
        if (lastAt and lastAt ~= prevAt) or why == "popup_visible" then
          rollFails = 0
        else
          rollFails = rollFails + 1
          if rollFails >= 3 then
            Atlas.State.Trackers.moonamuletnextwake = os.clock() + 120
            return
          end
        end
      elseif ctx and ctx.cancelled then
        return true
      else
        Atlas.State.Trackers.moonamuletnextwake = os.clock() + 30
        return
      end
    end
  end

  -- === Auto Star Amulet ===
  local function doStarAmulet(ctx)
    local canRedCannon = Atlas.Config.vars.cannon and (not Atlas.Movement or not Atlas.Movement.CanUseCannon or Atlas.Movement.CanUseCannon("Red Cannon"))
    if Atlas.Config.vars.movement ~= "Tween" and not canRedCannon then
      safeToggle("toys", "staramulet", false)
      return
    end
    local starCfg = Atlas.Config and Atlas.Config.amulet and Atlas.Config.amulet.star
    if not (type(starCfg) == "table" and starCfg.P1 and starCfg.Type) then
      Atlas.UI.Notify("Auto Star Amulet", "No amulet config set")
      safeToggle("toys", "staramulet", false)
      return
    end

    local amuletName = tostring(starCfg.Type) .. " Star Amulet"
    local genName = amuletName .. " Generator"
    local toysFolder = workspace and workspace:FindFirstChild("Toys")
    local gen = toysFolder and toysFolder:FindFirstChild(genName)
    local plat = gen and gen:FindFirstChild("Platform")
    if not plat then
      Atlas.State.Trackers.staramuletnextwake = os.clock() + 300
      return
    end
    local cdObj = gen:FindFirstChild("Cooldown")
    local cdVal = (cdObj and tonumber(cdObj.Value)) or 0
    local costObj = gen:FindFirstChild("CostAmount")
    local rollFails = 0

    while true do
      if ctx and ctx.cancelled then
        return true
      end
      local okT, lastToyTime = pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.Get, nil, { "ToyTimes", genName })
      if okT and type(lastToyTime) == "number" and (os.time() - lastToyTime) < cdVal then
        local t0 = os.clock()
        while not (ctx and ctx.cancelled) and (os.time() - lastToyTime) < cdVal and (os.clock() - t0) <= 1 do
          Atlas.Services.RunService.Heartbeat:Wait()
        end
      end
      local okBtn, btnTxt, btnCol = pcall(Atlas.ClientStatCache, Atlas.GameModules.ToyButtonText, Atlas.Player.LocalPlayer, gen)
      if okBtn and btnTxt and btnCol ~= "Red" then
        local costVal = costObj and tonumber(costObj.Value) or 0
        if costVal > 0 and Atlas.UI and Atlas.UI.Elements and Atlas.UI.Elements.toys and Atlas.UI.Elements.toys.availablerolls then
          Atlas.UI.Elements.toys.availablerolls.Text = "Available Rolls: " .. math.floor(getHoneyValue() / costVal)
        end
        Atlas.UI.Console.status(nil, "Doing", amuletName, "Generator")
        local popRes = checkAmuletPopup(ctx, starCfg, amuletName, amuletName, "staramulet")
        if popRes == "disable" or popRes == "done" or popRes == "other_popup" then
          return
        elseif popRes == "stuck" then
          Atlas.State.Trackers.staramuletnextwake = os.clock() + 15
          return
        elseif popRes == "cancelled" then
          return true
        end
        if Atlas.Movement.WalkTo(ctx, plat.Position, genName) then
          local prevAt = Atlas.State.Trackers[amuletName]
          local wantDouble = (Atlas.Config and Atlas.Config.amulet and Atlas.Config.amulet.rolldouble) == true
          local hasHook = (Atlas.Runtime and Atlas.Runtime.hasHookFunction and Atlas.Runtime.hasHookFunction()) == true
          local toysFn = Atlas.Modules and Atlas.Modules.Toys
          if type(toysFn) == "function" then
            if hasHook then
              pcall(Atlas.ClientStatCache, toysFn, Atlas.Player.LocalPlayer, gen)
            else
              -- Mobile / no-hookfunction: spawn Toys asynchronously so waitForTrackerUpdate can click QuestionBox concurrently
              task.spawn(pcall, Atlas.ClientStatCache, toysFn, Atlas.Player.LocalPlayer, gen)
            end
          else
            local toyEv = Atlas.Events and ((Atlas.Events.FindFirstChild and Atlas.Events:FindFirstChild("ToyEvent")) or (not Atlas.Events.FindFirstChild and Atlas.Events.ToyEvent))
            if toyEv and type(toyEv.FireServer) == "function" then
              pcall(toyEv.FireServer, toyEv, genName)
            end
          end
          local gotUpd, why = waitForTrackerUpdate(ctx, amuletName, hasHook and 4 or 6, wantDouble, prevAt)
          if ctx and ctx.cancelled then
            return true
          end
          if not gotUpd and why ~= "popup_visible" then
            local toyEv = Atlas.Events and ((Atlas.Events.FindFirstChild and Atlas.Events:FindFirstChild("ToyEvent")) or (not Atlas.Events.FindFirstChild and Atlas.Events.ToyEvent))
            if toyEv and type(toyEv.FireServer) == "function" then
              pcall(toyEv.FireServer, toyEv, genName)
              gotUpd, why = waitForTrackerUpdate(ctx, amuletName, 2.5, wantDouble, prevAt)
              if ctx and ctx.cancelled then
                return true
              end
            end
          end
          local lastAt = Atlas.State.Trackers[amuletName]
          if (lastAt and lastAt ~= prevAt) or why == "popup_visible" then
            rollFails = 0
          else
            rollFails = rollFails + 1
            if rollFails >= 3 then
              Atlas.State.Trackers.staramuletnextwake = os.clock() + 120
              return
            end
          end
        elseif ctx and ctx.cancelled then
          return true
        else
          Atlas.State.Trackers.staramuletnextwake = os.clock() + 30
          return
        end
      else
        Atlas.State.Trackers.staramuletnextwake = os.clock() + 300
        return
      end
    end
  end

  -- === Task: amulet ===
  local function task_Amulet(ctx)
    local amCfg = Atlas.Config and Atlas.Config.amulet
    if type(amCfg) ~= "table" then
      return
    end
    local now = os.clock()
    if amCfg.moonenabled then
      if not Atlas.State.Trackers.moonamuletnextwake or Atlas.State.Trackers.moonamuletnextwake < now then
        if doMoonAmulet(ctx) then
          return true
        end
      end
    end
    if amCfg.starenabled then
      if not Atlas.State.Trackers.staramuletnextwake or Atlas.State.Trackers.staramuletnextwake < now then
        return doStarAmulet(ctx)
      end
    end
  end
  Atlas.TaskManager:Add("amulet", task_Amulet, nil, "amulet")
end
