-- ============================================================================
-- Atlas BSS :: ui/tabs/webhook.lua
-- UI Tab 9: Webhook — Atlas Glass UI v4 (Sub-Tabs: Discord & Alerts, Graph & Dashboard)
-- ============================================================================

return function(Atlas)
  local ALLOWED_WEBHOOK_HOSTS = {
    ["discord.com"] = true,
    ["discordapp.com"] = true,
    ["ptb.discord.com"] = true,
    ["canary.discord.com"] = true,
  }

  local function isValidDiscordWebhook(url)
    if Atlas.Webhooks and type(Atlas.Webhooks.ValidateWebhookUrl) == "function" then
      local ok = Atlas.Webhooks.ValidateWebhookUrl(url)
      return ok == true
    end
    if type(url) ~= "string" or url == "" or #url > 2048 then
      return false
    end
    if string.find(url, "[%s%z\1-\31\127]") then
      return false
    end
    local host, rest = string.match(url, "^https://([%w%.%-]+)(/.*)$")
    if not host or not rest or host == "" then
      return false
    end
    local lowerHost = string.lower(host)
    if lowerHost == "localhost" or string.match(lowerHost, "^127%.") or string.match(lowerHost, "^10%.") or string.match(lowerHost, "^192%.168%.") then
      return false
    end
    if string.find(rest, "://", 1, true) then
      return false
    end
    if ALLOWED_WEBHOOK_HOSTS[lowerHost] then
      local id, token = string.match(rest, "^/api/webhooks/(%d+)/([%w_%-]+)")
      if not id or not token then
        return false
      end
    end
    return true
  end

  local webhookUI = {}
  Atlas.UI.Elements.webhook = webhookUI

  local Icons = Atlas.UI.Icons
  local _, tabRec = Atlas.UI.AddTab("Webhook", 9, Icons.Ids.webhook, true)
  local discCol1, discCol2 = tabRec.AddSubTab("Discord & Alerts", "bell", true)
  local gdCol1, gdCol2 = tabRec.AddSubTab("Graph & Dashboard", "activity", false)
  local webhookCfg = Atlas.Config.webhook

  local function syncMainSocketNeeded()
    if not (Atlas.Net and type(Atlas.Net.ToggleMain) == "function") then
      return
    end
    local miscFollow = Atlas.Config and Atlas.Config.misc and Atlas.Config.misc.follow
    local hasFollow = (type(miscFollow) == "string" and miscFollow ~= "" and miscFollow ~= "None")
    local wantMain = (webhookCfg.graph == true) or (webhookCfg.enabled == true) or hasFollow
    if wantMain and not Atlas.Net.MainSocket and not (Atlas.ThreadManager and Atlas.ThreadManager:Get("websocket")) then
      pcall(Atlas.Net.ToggleMain, true)
    elseif not wantMain and (Atlas.Net.MainSocket or (Atlas.ThreadManager and Atlas.ThreadManager:Get("websocket"))) then
      pcall(Atlas.Net.ToggleMain, false)
    end
  end

  local function restartWebhookThread(sendInitial)
    Atlas.ThreadManager:Cancel("webhook")
    if not webhookCfg.enabled then
      return
    end
    Atlas.ThreadManager:Add("webhook", function()
      if sendInitial then
        if not (Atlas.State and Atlas.State.SyncCounter ~= nil and task.wait(4)) then
          return
        end
        if Atlas.Webhooks and Atlas.Webhooks.honey then
          pcall(Atlas.Webhooks.honey, Atlas.Webhooks, true)
        end
      end
      while Atlas.State and Atlas.State.SyncCounter ~= nil do
        local mins = math.clamp(math.floor(tonumber(webhookCfg.interval) or 5), 1, 60)
        if not task.wait(mins * 60) then
          break
        end
        if not (Atlas.State and Atlas.State.SyncCounter ~= nil and webhookCfg.enabled) then
          break
        end
        if Atlas.Webhooks and Atlas.Webhooks.honey then
          pcall(Atlas.Webhooks.honey, Atlas.Webhooks, true)
        end
      end
    end)
  end

  -- === Sub-Tab 1 (Discord & Alerts, Col 1): Webhook ===
  local webhookSec = Atlas.UI.AddSection("Webhook", discCol1, nil, { Icon = "webhook" })
  webhookUI.enabled = Atlas.UI.AddToggle("Enable Webhook", webhookSec, function(enabled)
    syncMainSocketNeeded()
    if enabled then
      if Atlas.ThreadManager:Get("webhook") then
        return
      end
      restartWebhookThread(true)
      return
    end
    Atlas.ThreadManager:Cancel("webhook")
  end, webhookCfg, "enabled")

  webhookUI.url = Atlas.UI.AddTextBox("Main Webhook URL", 0, webhookSec, function(rawUrl)
    local url = type(rawUrl) == "string" and string.match(rawUrl, "^%s*(.-)%s*$") or ""
    if url == "" then
      webhookCfg.url = ""
      return
    end
    if isValidDiscordWebhook(url) then
      webhookCfg.url = url
      if url ~= rawUrl then
        if webhookUI.url and webhookUI.url.Instance then
          webhookUI.url.Instance.Text = url
        end
        if Atlas.Utils and Atlas.Utils.SaveConfig then
          Atlas.Utils.SaveConfig()
        end
      end
      return
    end
    webhookCfg.url = ""
    if Atlas.Utils and Atlas.Utils.SaveConfig then
      Atlas.Utils.SaveConfig()
    end
    if webhookUI.url and webhookUI.url.Instance then
      webhookUI.url.Instance.Text = ""
    end
    Atlas.UI.Notify("Webhook", "Invalid webhook URL")
  end, webhookCfg, "url", { Caption = "URL" })

  webhookUI.interval = Atlas.UI.AddSlider("Webhook Interval (minutes)", webhookSec, function()
    if webhookCfg.enabled and Atlas.ThreadManager:Get("webhook") then
      restartWebhookThread(false)
    end
  end, 1, 60, webhookCfg, "interval", { Left = true })

  Atlas.UI.AddButton("Send Test Webhook", webhookSec, function()
    if Atlas.Webhooks and Atlas.Webhooks.honey then
      pcall(Atlas.Webhooks.honey, Atlas.Webhooks)
    end
  end, { Variant = "primary", Icon = "send" })
  -- === Sub-Tab 2 (Graph & Dashboard, Col 1): Graph Settings ===
  local graphSec = Atlas.UI.AddSection("Graph Settings", gdCol1, nil, { Icon = "activity" })
  webhookUI.graphenabled = Atlas.UI.AddToggle("Enable Graph", graphSec, function(enabled)
    syncMainSocketNeeded()
    if Atlas.Webhooks and Atlas.Webhooks.graphtask then
      Atlas.Webhooks:graphtask(enabled)
    end
  end, webhookCfg, "graph")

  webhookUI.graphurl = Atlas.UI.AddTextBox("Graph Webhook URL", 0, graphSec, function(rawUrl)
    local url = type(rawUrl) == "string" and string.match(rawUrl, "^%s*(.-)%s*$") or ""
    if url == "" then
      webhookCfg.graphurl = ""
      return
    end
    if isValidDiscordWebhook(url) then
      webhookCfg.graphurl = url
      if url ~= rawUrl then
        if webhookUI.graphurl and webhookUI.graphurl.Instance then
          webhookUI.graphurl.Instance.Text = url
        end
        if Atlas.Utils and Atlas.Utils.SaveConfig then
          Atlas.Utils.SaveConfig()
        end
      end
      return
    end
    webhookCfg.graphurl = ""
    if Atlas.Utils and Atlas.Utils.SaveConfig then
      Atlas.Utils.SaveConfig()
    end
    if webhookUI.graphurl and webhookUI.graphurl.Instance then
      webhookUI.graphurl.Instance.Text = ""
    end
    Atlas.UI.Notify("Graph", "Invalid webhook URL")
  end, webhookCfg, "graphurl", { Caption = "Graph" })

  Atlas.UI.AddButton("Send Test Graph", graphSec, function()
    if Atlas.Webhooks and Atlas.Webhooks.sendgraph then
      pcall(Atlas.Webhooks.sendgraph, Atlas.Webhooks)
    end
  end, { Variant = "primary", Icon = "send" })
  -- === Sub-Tab 2 (Graph & Dashboard, Col 2): Dashboard ===
  local dashSec = Atlas.UI.AddSection("Dashboard", gdCol1, gdCol2, { Icon = "radio" })
  webhookUI.dashboard = Atlas.UI.AddToggle("Enable Dashboard", dashSec, function(enabled)
    if Atlas.Webhooks and Atlas.Webhooks.graphtask then
      Atlas.Webhooks:graphtask(enabled)
    end
    if Atlas.State and Atlas.State.Timers and Atlas.State.Timers.dashboard then
      Atlas.State.Timers.dashboard(enabled)
    end
    if Atlas.Net and Atlas.Net.ToggleDashboard then
      Atlas.Net.ToggleDashboard(enabled == true)
    end
  end, webhookCfg, "dashboard")

  webhookUI.key = Atlas.UI.AddTextBox("API Key", 0, dashSec, function(rawKey)
    local newKey = type(rawKey) == "string" and rawKey or ""
    local prevKey = webhookCfg.key
    webhookCfg.key = newKey
    if Atlas.Utils and Atlas.Utils.SaveConfig then
      Atlas.Utils.SaveConfig()
    end
    if webhookCfg.dashboard and newKey ~= "" and prevKey ~= newKey then
      if Atlas.State and Atlas.State.Timers and Atlas.State.Timers.dashboard then
        Atlas.State.Timers.dashboard(false)
        Atlas.State.Timers.dashboard(true)
      end
    end
    if Atlas.Net and Atlas.Net.ToggleDashboard then
      Atlas.Net.ToggleDashboard(webhookCfg.dashboard == true and newKey ~= "")
    end
  end, nil, nil, { Caption = "Key" })

  Atlas.UI.AddButton("Copy Link", dashSec, function()
    if type(setclipboard) == "function" then
      pcall(setclipboard, "https://gumtune.net")
    end
    Atlas.UI.Notify("Dashboard", "Copied dashboard link to clipboard")
  end, { Variant = "ghost", Icon = "link" })

  -- === Sub-Tab 1 (Discord & Alerts, Col 2): Webhook Settings ===
  local settingsSec = Atlas.UI.AddSection("Webhook Settings", discCol1, discCol2, { Icon = "bell" })
  webhookUI.balloon = Atlas.UI.AddToggle("Send Balloon Pollen", settingsSec, nil, webhookCfg, "balloon")
  webhookUI.nectars = Atlas.UI.AddToggle("Send Nectars", settingsSec, nil, webhookCfg, "nectars")
  webhookUI.planters = Atlas.UI.AddToggle("Send Planters", settingsSec, nil, webhookCfg, "planters")
  webhookUI.items = Atlas.UI.AddToggle("Send Items", settingsSec, nil, webhookCfg, "items")
  webhookUI.console = Atlas.UI.AddToggle("Send Console", settingsSec, nil, webhookCfg, "console")
  webhookUI.questdone = Atlas.UI.AddToggle("Send Quest Done", settingsSec, nil, webhookCfg, "questdone")
  webhookUI.stickers = Atlas.UI.AddToggle("Send Stickers", settingsSec, nil, webhookCfg, "stickers")

  local function resolveBeequipDetails(bq, cat, stats)
    if type(bq) ~= "table" then
      return bq
    end
    if cat == "Case" and type(bq.FetchBeequip) == "function" then
      local okF, fetched = pcall(Atlas.ClientStatCache, bq.FetchBeequip, bq, stats)
      if okF and type(fetched) == "table" then
        return fetched
      end
    end
    return bq
  end

  local function collectBeequips(stats)
    local out = {}
    if type(stats) ~= "table" or type(stats.Beequips) ~= "table" then
      return out
    end
    for _, cat in ipairs({ "Case", "Storage", "Inbox" }) do
      local bucket = stats.Beequips[cat]
      if type(bucket) == "table" then
        for _, item in ipairs(bucket) do
          if type(item) == "table" and type(item.IDs) == "table" then
            local resolved = resolveBeequipDetails(item, cat, stats)
            if type(resolved) == "table" and (resolved.Q ~= nil or item.Q ~= nil) then
              table.insert(out, { item, cat, resolved })
            end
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

  webhookUI.beequips = Atlas.UI.AddToggle("Send Beequips", settingsSec, function(enabled)
    if enabled then
      if Atlas.ThreadManager:Get("beequips") then
        return
      end
      Atlas.ThreadManager:Add("beequips", function()
        local ok0, initStats = pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.Get)
        local prevList = ok0 and collectBeequips(initStats) or {}
        while Atlas.State and Atlas.State.SyncCounter ~= nil and task.wait(30) do
          local disconnected = Atlas.State.Gates and Atlas.State.Gates.disconnect
          local hasUrl = type(webhookCfg.url) == "string" and webhookCfg.url ~= ""
          if not disconnected and webhookCfg.enabled and hasUrl and Atlas.GameModules and Atlas.GameModules.ClientStatCache then
            local okU, stats = pcall(Atlas.ClientStatCache, Atlas.GameModules.ClientStatCache.UpdateIfOlderThan, nil, 29)
            if okU and type(stats) == "table" then
              local curList = collectBeequips(stats)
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
                  local details = entry[3] or resolveBeequipDetails(bq, cat, stats)
                  local bqTypes = Atlas.Modules and Atlas.Modules.BeequipTypes
                  local bqType = (type(bqTypes) == "table" and details and details.T ~= nil) and bqTypes[details.T] or nil
                  local dispName = (type(bqType) == "table" and bqType.DisplayName) or tostring(details and details.T or "Beequip")
                  local qual = tonumber(details and details.Q) or tonumber(bq.Q) or 0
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
  end, webhookCfg, "beequips")

  webhookUI.drives = Atlas.UI.AddToggle("Send Digital Bee Drives", settingsSec, nil, webhookCfg, "drives")
  webhookUI.dappershop = Atlas.UI.AddToggle("Send Dapper Bear Shop", settingsSec, nil, webhookCfg, "dappershop")
  webhookUI.disconnect = Atlas.UI.AddToggle("Send Disconnect", settingsSec, nil, webhookCfg, "disconnect")

  webhookUI.disconnectid = Atlas.UI.AddTextBox("Disconnect Ping ID", 0, settingsSec, function(rawId)
    local idStr = type(rawId) == "string" and string.match(rawId, "^%s*(.-)%s*$") or ""
    if idStr ~= "" and string.match(idStr, "^%d+$") and #idStr <= 24 then
      webhookCfg.disconnectid = idStr
      if Atlas.Utils and Atlas.Utils.SaveConfig then
        Atlas.Utils.SaveConfig()
      end
      return
    end
    webhookCfg.disconnectid = false
    if Atlas.Utils and Atlas.Utils.SaveConfig then
      Atlas.Utils.SaveConfig()
    end
    if idStr ~= "" then
      if webhookUI.disconnectid and webhookUI.disconnectid.Instance then
        webhookUI.disconnectid.Instance.Text = ""
      end
      Atlas.UI.Notify("Webhook", "Invalid ID")
    end
  end, webhookCfg, "disconnectid")
end
