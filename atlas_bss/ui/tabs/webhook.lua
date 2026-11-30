-- ============================================================================
-- Atlas BSS :: ui/tabs/webhook.lua
-- UI Tab 8: Webhook & Gumtune Dashboard
-- Source: Atlas BSS (exact decompiled logic from Stage 3 IR, zero invented code)
-- ============================================================================

return function(Atlas)
  local _R, _RT = Atlas._R, Atlas.Runtime
  local _prepGenIter = _RT._prepGenIter

  local section, tab, tabBtn, v14, section2, v16, v18, webhookCfg, onWebhookIntervalMinutes, v24, webhookUI
  webhookUI = {}
  Atlas.UI.Elements.webhook = webhookUI
  tab, tabBtn, v14 = Atlas.UI.AddTab("Webhook", bit32.bxor(_R[1], 2617631727), "rbxassetid://10723426722", true)
  webhookCfg = Atlas.Config.webhook

  -- Section: Webhook
  section = Atlas.UI.AddSection("Webhook", tab)
  v18 = (function(_c1_1)
    return function(p1)
      local v10
      if p1 then
        if Atlas.ThreadManager:Get("webhook") then
          if p1 then
            return
          end
        else
          v10 = function()
            while task.wait(4) do
              Atlas.Webhooks:honey(true)
              task.wait(_c1_1.interval * 60)
            end
            return
          end
          Atlas.ThreadManager:Add("webhook", v10)
          return
        end
      end
      Atlas.ThreadManager:Cancel("webhook")
      return
    end
  end)(webhookCfg)
  webhookUI.enabled = Atlas.UI.AddToggle("Enable Webhook", section, v18, webhookCfg, "enabled")
  v24 = (function(_c1_1, _c1_2)
    return function(p1)
      if p1 ~= "" then
        if string.find(p1, "discord.com/api/webhooks/", 1, true) or string.find(p1, "discordapp.com/api/webhooks/", 1, true) then
          return
        else
          _c1_1.url = false
          Atlas.Utils.SaveConfig()
          _c1_2.url.Instance.Text = ""
          Atlas.UI.Notify("Webhook", "Invalid webhook URL")
          return
        end
      else
        return
      end
    end
  end)(webhookCfg, webhookUI)
  webhookUI.url = Atlas.UI.AddTextBox("Webhook URL", bit32.bxor(_R[5], 30383050), section, v24, webhookCfg, "url")
  onWebhookIntervalMinutes = (function(_c1_1)
    return function(p1)
      local v40
      Atlas.ThreadManager:Cancel("webhook")
      if _c1_1.enabled then
        v40 = function()
          while task.wait(p1 * 60) do
            Atlas.Webhooks:honey(true)
          end
          return
        end
        Atlas.ThreadManager:Add("webhook", v40)
        return
      else
        return
      end
    end
  end)(webhookCfg)
  webhookUI.interval = Atlas.UI.AddSlider("Webhook Interval (minutes)", section, onWebhookIntervalMinutes, 1, 60, webhookCfg, "interval", { Left = true })
  v18 = function()
    Atlas.Webhooks:honey()
    return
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
    local v2, i, item, i2, item2, v12
    v12 = {}
    v2 = {}
    item = v2
    item[1] = "Case"
    item[2] = "Storage"
    item[3] = "Inbox"
    for i, item in ipairs(v2) do
      for i2, item2 in ipairs(p1.Beequips[item]) do
        if item2.IDs and item2.Q then
          table.insert(v12, { item2, item })
        end
      end
    end
    return v12
  end
  v16 = (function(_c1_1, _c1_2)
    return function(p1)
      local v10
      if p1 then
        if Atlas.ThreadManager:Get("beequips") then
          if p1 then
            return
          end
        else
          v10 = function()
            local v2, v3, i, item, k, v, k2, v4, v14, v17, v19, v20
            local v21, v22
            local _forStack = {}
            local _pc = 179
            while _pc do
              if _pc <= 78 then
                if _pc <= 32 then
                  if _pc <= 24 then
                    if _pc <= 10 then
                      if _pc <= 9 then
                        return
                      else
                        if task.wait(30) then
                          _pc = 136
                        else
                          _pc = 9
                        end
                      end
                    else
                      if _pc <= 16 then
                        v2 = Atlas.ClientStatCache(Atlas.GameModules.ClientStatCache.UpdateIfOlderThan, nil, 29)
                        v3 = _c1_1(v2)
                        v19 = {}
                        do local _i, _s, _c = ipairs(v3); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                        _pc = 29
                      else
                        table.remove(_forStack)
                        if 0 < #v19 then
                          _pc = 30
                        else
                          _pc = 32
                        end
                      end
                    end
                  else
                    if _pc <= 30 then
                      if _pc <= 29 then
                        local _lf = _forStack[#_forStack]
                        local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                        if _gv0 ~= nil then
                          _lf.ctrl = _gv0
                          i = _gv0
                          item = _gv1
                          _pc = 112
                        else
                          _pc = 24
                        end
                      else
                        Atlas.Webhooks.Send("Collected Beequip(s)", table.concat(v19, "\n") .. "\nTimestamp: <t:" .. os.time() .. ":R>")
                        v14 = v3
                        _pc = 10
                      end
                    else
                      v14 = v3
                      _pc = 10
                    end
                  end
                else
                  if _pc <= 55 then
                    if _pc <= 50 then
                      if _pc <= 48 then
                        table.remove(_forStack)
                        if v2 then
                          _pc = 50
                        else
                          _pc = 100
                        end
                      else
                        v21 = true
                        _pc = 55
                      end
                    else
                      table.remove(_forStack)
                      if v21 then
                        _pc = 29
                      else
                        _pc = 57
                      end
                    end
                  else
                    if _pc <= 69 then
                      if _pc <= 57 then
                        v2 = item[2] == "Case"
                        if v2 then
                          _pc = 87
                        else
                          _pc = 94
                        end
                      else
                        table.insert(v19, Atlas.Modules.BeequipTypes[v2.T].DisplayName .. " - " .. math.round(v17.Q * 5 * 10) / 10 .. " potential")
                        _pc = 29
                      end
                    else
                      v2 = false
                      _pc = 48
                    end
                  end
                end
              else
                if _pc <= 100 then
                  if _pc <= 94 then
                    if _pc <= 87 then
                      if _pc <= 81 then
                        v22 = v[1]
                        do local _i, _s, _c = ipairs(v17.IDs); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                        _pc = 98
                      else
                        v2 = Atlas.ClientStatCache(v17.FetchBeequip, v17, item)
                        _pc = 180
                      end
                    else
                      v2 = v17
                      _pc = 69
                    end
                  else
                    if _pc <= 99 then
                      if _pc <= 98 then
                        v2 = true
                        _pc = 99
                      else
                        local _lf = _forStack[#_forStack]
                        local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                        if _gv0 ~= nil then
                          _lf.ctrl = _gv0
                          k2 = _gv0
                          v4 = _gv1
                          _pc = 108
                        else
                          _pc = 48
                        end
                      end
                    else
                      v21 = nil
                      _pc = 101
                    end
                  end
                else
                  if _pc <= 112 then
                    if _pc <= 108 then
                      if _pc <= 101 then
                        local _lf = _forStack[#_forStack]
                        local _gv0, _gv1 = _lf.iter(_lf.state, _lf.ctrl)
                        if _gv0 ~= nil then
                          _lf.ctrl = _gv0
                          k = _gv0
                          v = _gv1
                          _pc = 81
                        else
                          _pc = 55
                        end
                      else
                        if v4 ~= v22.IDs[k2] then
                          _pc = 78
                        else
                          _pc = 98
                        end
                      end
                    else
                      v17 = item[1]
                      do local _i, _s, _c = ipairs(v14); table.insert(_forStack, _prepGenIter(_i, _s, _c)) end
                      _pc = 100
                    end
                  else
                    if _pc <= 179 then
                      if _pc <= 136 then
                        if Atlas.State.Gates.disconnect or not _c1_2.enabled or not (_c1_2.url ~= "") then
                          _pc = 10
                        else
                          _pc = 16
                        end
                      else
                        v20 = Atlas.ClientStatCache(Atlas.GameModules.ClientStatCache.Get)
                        v14 = _c1_1(v20)
                        _pc = 10
                      end
                    else
                      if v2 then
                        _pc = 69
                      else
                        _pc = 94
                      end
                    end
                  end
                end
              end
            end
          end
          Atlas.ThreadManager:Add("beequips", v10)
          return
        end
      end
      Atlas.ThreadManager:Cancel("beequips")
      return
    end
  end)(section, webhookCfg)
  webhookUI.beequips = Atlas.UI.AddToggle("Send Beequips", section2, v16, webhookCfg, "beequips")
  webhookUI.drives = Atlas.UI.AddToggle("Send Digital Bee Drives", section2, nil, webhookCfg, "drives")
  webhookUI.dappershop = Atlas.UI.AddToggle("Send Dapper Bear Shop", section2, nil, webhookCfg, "dappershop")
  webhookUI.disconnect = Atlas.UI.AddToggle("Send Disconnect", section2, nil, webhookCfg, "disconnect")
  v24 = (function(_c1_1, _c1_2)
    return function(p1)
      if string.match(p1, "^%d+$") then
        _c1_1.disconnectid = p1
        Atlas.Utils.SaveConfig()
        return
      else
        _c1_1.disconnectid = false
        Atlas.Utils.SaveConfig()
        if p1 ~= "" then
          _c1_2.disconnectid.Instance.Text = ""
          Atlas.UI.Notify("Webhook", "Invalid ID")
          return
        else
          return
        end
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
    Atlas.Webhooks:graphtask(p1)
    return
  end
  webhookUI.graphenabled = Atlas.UI.AddToggle("Enabled", section, v18, webhookCfg, "graph")
  v18 = (function(_c1_1, _c1_2)
    return function(p1)
      if p1 ~= "" then
        if string.find(p1, "discord.com/api/webhooks/", 1, true) or string.find(p1, "discordapp.com/api/webhooks/", 1, true) then
          return
        else
          _c1_1.graphurl = false
          Atlas.Utils.SaveConfig()
          _c1_2.graphurl.Instance.Text = ""
          Atlas.UI.Notify("Graph", "Invalid webhook URL")
          return
        end
      else
        return
      end
    end
  end)(webhookCfg, webhookUI)
  webhookUI.graphurl = Atlas.UI.AddTextBox("Webhook URL", 0 --[[vm_key_Dp]] + 263364969, section, v18, webhookCfg, "graphurl")
  v16 = function()
    Atlas.Webhooks:sendgraph()
    return
  end
  Atlas.UI.AddButton("Send Test", section, v16)
  if _R[82] then
    Atlas.UI.Controls.ToggleFolder(section, true)
  end

  -- Section: Dashboard
  section = Atlas.UI.AddSection("Dashboard", tab)
  v18 = function(p1)
    Atlas.Webhooks:graphtask(p1)
    Atlas.State.Timers.dashboard(p1)
    Atlas.Net.ToggleDashboard(p1)
    return
  end
  webhookUI.dashboard = Atlas.UI.AddToggle("Enable Dashboard", section, v18, webhookCfg, "dashboard")
  v16 = (function(_c1_1)
    return function(p1)
      local v4
      v4 = _c1_1.key
      _c1_1.key = p1
      Atlas.Utils.SaveConfig()
      if _c1_1.dashboard and (p1 ~= "" and v4 ~= p1) then
        Atlas.State.Timers.dashboard(false)
        Atlas.State.Timers.dashboard(true)
      end
      Atlas.Net.ToggleDashboard(p1)
      return
    end
  end)(webhookCfg)
  webhookUI.key = Atlas.UI.AddTextBox("API Key", 0 --[[vm_key_m]] + 263364968, section, v16)
  section2 = function()
    setclipboard("https://gumtune.net")
    Atlas.UI.Notify("Dashboard", "Copied dashboard link to clipboard")
    return
  end
  Atlas.UI.AddButton("Copy Link", section, section2)
  if _R[82] then
    Atlas.UI.Controls.ToggleFolder(section, true)
    return
  else
    return
  end
end
