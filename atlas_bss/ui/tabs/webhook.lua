-- ============================================================================
-- Atlas BSS :: ui/tabs/webhook.lua
-- UI Tab 8: Webhook & Gumtune Dashboard
-- Source: Atlas BSS (exact decompiled logic from Stage 3 IR, zero invented code)
-- ============================================================================

return function(Atlas)
  local _R, _RT = Atlas._R, Atlas.Runtime
  local _prepGenIter = _RT._prepGenIter

  local ALLOWED_WEBHOOK_HOSTS = {
    ["discord.com"] = true,
    ["discordapp.com"] = true,
    ["ptb.discord.com"] = true,
    ["canary.discord.com"] = true,
  }
  local function isValidDiscordWebhook(url)
    if type(url) ~= "string" or url == "" or #url > 512 then
      return false
    end
    if string.find(url, "[%s%z\1-\31\127]") then
      return false
    end
    local host, id, token, query = string.match(url, "^https://([%w%.%-]+)/api/webhooks/(%d+)/([%w_%-]+)(.*)$")
    if not host or not id or not token then
      return false
    end
    if not ALLOWED_WEBHOOK_HOSTS[string.lower(host)] then
      return false
    end
    if query ~= "" and not string.match(query, "^%?thread_id=%d+$") then
      return false
    end
    return true
  end

  local section, tab, tabBtn, v14, section2, v16, v18, webhookCfg, onWebhookIntervalMinutes, v24, webhookUI
  webhookUI = {}
  Atlas.UI.Elements.webhook = webhookUI
  tab, tabBtn, v14 = Atlas.UI.AddTab("Webhook", bit32.bxor(_R[1], 2617631727), "rbxassetid://10723426722", true)
  webhookCfg = Atlas.Config.webhook

  -- Section: Webhook
  section = Atlas.UI.AddSection("Webhook", tab)
  v18 = (function(_c1_1)
    return function(p1)
      if p1 then
        if Atlas.ThreadManager:Get("webhook") then
          return
        end
        Atlas.ThreadManager:Add("webhook", function()
          while Atlas.State and Atlas.State.SyncCounter ~= nil and task.wait(4) do
            if Atlas.Webhooks and Atlas.Webhooks.honey then
              pcall(Atlas.Webhooks.honey, Atlas.Webhooks, true)
            end
            local mins = math.max(1, tonumber(_c1_1.interval) or 5)
            task.wait(mins * 60)
          end
        end)
        return
      end
      Atlas.ThreadManager:Cancel("webhook")
    end
  end)(webhookCfg)
  webhookUI.enabled = Atlas.UI.AddToggle("Enable Webhook", section, v18, webhookCfg, "enabled")
  v24 = (function(_c1_1, _c1_2)
    return function(p1)
      local url = type(p1) == "string" and string.match(p1, "^%s*(.-)%s*$") or ""
      if url == "" then
        _c1_1.url = ""
        return
      end
      if isValidDiscordWebhook(url) then
        _c1_1.url = url
        return
      end
      _c1_1.url = ""
      if Atlas.Utils and Atlas.Utils.SaveConfig then
        Atlas.Utils.SaveConfig()
      end
      if _c1_2.url and _c1_2.url.Instance then
        _c1_2.url.Instance.Text = ""
      end
      Atlas.UI.Notify("Webhook", "Invalid webhook URL")
    end
  end)(webhookCfg, webhookUI)
  webhookUI.url = Atlas.UI.AddTextBox("Webhook URL", bit32.bxor(_R[5], 30383050), section, v24, webhookCfg, "url")
  onWebhookIntervalMinutes = (function(_c1_1)
    return function(p1)
      Atlas.ThreadManager:Cancel("webhook")
      if _c1_1.enabled then
        local mins = math.max(1, tonumber(p1) or tonumber(_c1_1.interval) or 5)
        Atlas.ThreadManager:Add("webhook", function()
          while Atlas.State and Atlas.State.SyncCounter ~= nil and task.wait(mins * 60) do
            if Atlas.Webhooks and Atlas.Webhooks.honey then
              pcall(Atlas.Webhooks.honey, Atlas.Webhooks, true)
            end
          end
        end)
      end
    end
  end)(webhookCfg)
  webhookUI.interval = Atlas.UI.AddSlider("Webhook Interval (minutes)", section, onWebhookIntervalMinutes, 1, 60, webhookCfg, "interval", { Left = true })
  v18 = function()
    if Atlas.Webhooks and Atlas.Webhooks.honey then
      pcall(Atlas.Webhooks.honey, Atlas.Webhooks)
    end
  end
  Atlas.UI.AddButton("Send Test", section, v18)
  Atlas.UI.Controls.ToggleFolder(section, true)

  -- Section: Webhook Settings
  section2 = Atlas.UI.AddSection("Webhook Settings", tab, v14)
  webhookUI.balloon = Atlas.UI.AddToggle("Send Balloon Pollen", section2, nil, webhookCfg, "balloon")
  webhookUI.nectars = Atlas.UI.AddToggle("Send Nectars", section2, nil, webhookCfg, "nectars")
  webhookUI.planters = Atlas.UI.AddToggle("Send Planters", section2, nil, webhookCfg, "planters")
  webhookUI.items = Atlas.UI.AddToggle("Send Items", section2, nil, webhookCfg, "items")
  webhookUI.console = Atlas.UI.AddToggle("Send Console", section2, nil, webhookCfg, "console")
  webhookUI.questdone = Atlas.UI.AddToggle("Send Quest Done", section2, nil, webhookCfg, "questdone")
  webhookUI.stickers = Atlas.UI.AddToggle("Send Stickers", section2, nil, webhookCfg, "stickers")
  section = function(p1)
    local out = {}
    if type(p1) ~= "table" or type(p1.Beequips) ~= "table" then
      return out
    end
    for _, cat in ipairs({ "Case", "Storage", "Inbox" }) do
      local bucket = p1.Beequips[cat]
      if type(bucket) == "table" then
        for _, item2 in ipairs(bucket) do
          if type(item2) == "table" and type(item2.IDs) == "table" and item2.Q ~= nil then
            table.insert(out, { item2, cat })
          end
        end
      end
    end
    return out
  end
  local function idsMatch(a, b)
    if type(a) ~= "table" or type(b) ~= "table" or #a ~= #b then
      return false
    end
    for idx, val in ipairs(a) do
      if b[idx] ~= val then
        return false
      end
    end
    return true
  end
  v16 = (function(_c1_1, _c1_2)
    return function(p1)
      if p1 then
        if Atlas.ThreadManager:Get("beequips") then
          return
        end
        Atlas.ThreadManager:Add("beequips", function()
          local ok0, initStats = pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.Get)
          local prevList = ok0 and _c1_1(initStats) or {}
          while Atlas.State and Atlas.State.SyncCounter ~= nil and task.wait(30) do
            local disconnected = Atlas.State.Gates and Atlas.State.Gates.disconnect
            local hasUrl = type(_c1_2.url) == "string" and _c1_2.url ~= ""
            if not disconnected and _c1_2.enabled and hasUrl then
              local okU, stats = pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.UpdateIfOlderThan, nil, 29)
              if okU and type(stats) == "table" then
                local curList = _c1_1(stats)
                local foundLines = {}
                for _, entry in ipairs(curList) do
                  local bq = entry[1]
                  local cat = entry[2]
                  local existed = false
                  for _, prevEntry in ipairs(prevList) do
                    if idsMatch(bq.IDs, prevEntry[1].IDs) then
                      existed = true
                      break
                    end
                  end
                  if not existed then
                    local details = bq
                    if cat ~= "Case" and type(bq.FetchBeequip) == "function" then
                      local okF, fetched = pcall(Atlas.ClientStatCache, bq.FetchBeequip, bq, entry)
                      if okF and type(fetched) == "table" then
                        details = fetched
                      end
                    end
                    local bqTypes = Atlas.Modules and Atlas.Modules.BeequipTypes
                    local bqType = (type(bqTypes) == "table" and details and details.T ~= nil) and bqTypes[details.T] or nil
                    local dispName = (type(bqType) == "table" and bqType.DisplayName) or tostring(details and details.T or "Beequip")
                    local qual = tonumber(bq.Q) or 0
                    table.insert(foundLines, dispName .. " - " .. tostring(math.round(qual * 5 * 10) / 10) .. " potential")
                  end
                end
                if #foundLines > 0 and Atlas.Webhooks and Atlas.Webhooks.Send then
                  pcall(Atlas.Webhooks.Send, "Collected Beequip(s)", table.concat(foundLines, "\n") .. "\nTimestamp: <t:" .. os.time() .. ":R>")
                end
                prevList = curList
              end
            end
          end
        end)
        return
      end
      Atlas.ThreadManager:Cancel("beequips")
    end
  end)(section, webhookCfg)
  webhookUI.beequips = Atlas.UI.AddToggle("Send Beequips", section2, v16, webhookCfg, "beequips")
  webhookUI.drives = Atlas.UI.AddToggle("Send Digital Bee Drives", section2, nil, webhookCfg, "drives")
  webhookUI.dappershop = Atlas.UI.AddToggle("Send Dapper Bear Shop", section2, nil, webhookCfg, "dappershop")
  webhookUI.disconnect = Atlas.UI.AddToggle("Send Disconnect", section2, nil, webhookCfg, "disconnect")
  v24 = (function(_c1_1, _c1_2)
    return function(p1)
      local idStr = type(p1) == "string" and string.match(p1, "^%s*(.-)%s*$") or ""
      if idStr ~= "" and string.match(idStr, "^%d+$") and #idStr <= 24 then
        _c1_1.disconnectid = idStr
        if Atlas.Utils and Atlas.Utils.SaveConfig then
          Atlas.Utils.SaveConfig()
        end
        return
      end
      _c1_1.disconnectid = false
      if Atlas.Utils and Atlas.Utils.SaveConfig then
        Atlas.Utils.SaveConfig()
      end
      if idStr ~= "" then
        if _c1_2.disconnectid and _c1_2.disconnectid.Instance then
          _c1_2.disconnectid.Instance.Text = ""
        end
        Atlas.UI.Notify("Webhook", "Invalid ID")
      end
    end
  end)(webhookCfg, webhookUI)
  webhookUI.disconnectid = Atlas.UI.AddTextBox("Disconnect Ping ID", bit32.bxor(_R[1], 2350035167), section2, v24, webhookCfg, "disconnectid")
  if _R[82] then
    Atlas.UI.Controls.ToggleFolder(section2, true)
  end

  -- Section: Graph Settings
  section = Atlas.UI.AddSection("Graph Settings", tab)
  v18 = function(p1)
    if Atlas.Webhooks and Atlas.Webhooks.graphtask then
      Atlas.Webhooks:graphtask(p1)
    end
  end
  webhookUI.graphenabled = Atlas.UI.AddToggle("Enabled", section, v18, webhookCfg, "graph")
  v18 = (function(_c1_1, _c1_2)
    return function(p1)
      local url = type(p1) == "string" and string.match(p1, "^%s*(.-)%s*$") or ""
      if url == "" then
        _c1_1.graphurl = ""
        return
      end
      if isValidDiscordWebhook(url) then
        _c1_1.graphurl = url
        return
      end
      _c1_1.graphurl = ""
      if Atlas.Utils and Atlas.Utils.SaveConfig then
        Atlas.Utils.SaveConfig()
      end
      if _c1_2.graphurl and _c1_2.graphurl.Instance then
        _c1_2.graphurl.Instance.Text = ""
      end
      Atlas.UI.Notify("Graph", "Invalid webhook URL")
    end
  end)(webhookCfg, webhookUI)
  webhookUI.graphurl = Atlas.UI.AddTextBox("Webhook URL", 0 --[[vm_key_Dp]] + 263364969, section, v18, webhookCfg, "graphurl")
  v16 = function()
    if Atlas.Webhooks and Atlas.Webhooks.sendgraph then
      pcall(Atlas.Webhooks.sendgraph, Atlas.Webhooks)
    end
  end
  Atlas.UI.AddButton("Send Test", section, v16)
  if _R[82] then
    Atlas.UI.Controls.ToggleFolder(section, true)
  end

  -- Section: Dashboard
  section = Atlas.UI.AddSection("Dashboard", tab)
  v18 = function(p1)
    if Atlas.Webhooks and Atlas.Webhooks.graphtask then
      Atlas.Webhooks:graphtask(p1)
    end
    if Atlas.State and Atlas.State.Timers and Atlas.State.Timers.dashboard then
      Atlas.State.Timers.dashboard(p1)
    end
    if Atlas.Net and Atlas.Net.ToggleDashboard then
      Atlas.Net.ToggleDashboard(p1 == true)
    end
  end
  webhookUI.dashboard = Atlas.UI.AddToggle("Enable Dashboard", section, v18, webhookCfg, "dashboard")
  v16 = (function(_c1_1)
    return function(p1)
      local newKey = type(p1) == "string" and p1 or ""
      local prevKey = _c1_1.key
      _c1_1.key = newKey
      if Atlas.Utils and Atlas.Utils.SaveConfig then
        Atlas.Utils.SaveConfig()
      end
      if _c1_1.dashboard and newKey ~= "" and prevKey ~= newKey then
        if Atlas.State and Atlas.State.Timers and Atlas.State.Timers.dashboard then
          Atlas.State.Timers.dashboard(false)
          Atlas.State.Timers.dashboard(true)
        end
      end
      if Atlas.Net and Atlas.Net.ToggleDashboard then
        Atlas.Net.ToggleDashboard(_c1_1.dashboard == true and newKey ~= "")
      end
    end
  end)(webhookCfg)
  webhookUI.key = Atlas.UI.AddTextBox("API Key", 0 --[[vm_key_m]] + 263364968, section, v16)
  section2 = function()
    if type(setclipboard) == "function" then
      pcall(setclipboard, "https://gumtune.net")
    end
    Atlas.UI.Notify("Dashboard", "Copied dashboard link to clipboard")
  end
  Atlas.UI.AddButton("Copy Link", section, section2)
  if _R[82] then
    Atlas.UI.Controls.ToggleFolder(section, true)
  end
end
