-- ============================================================================
-- Atlas BSS :: ui/tabs/home.lua
-- UI Tab 1: Home (Uptime, Server Uptime, Session Honey, Honey Per Hour, Stop Everything)
-- Source: Atlas BSS (exact decompiled logic from Stage 3 IR, zero invented code)
-- ============================================================================

return function(Atlas)
  local _R = Atlas._R

  local section, tab, tabBtn, onStopEverything, homeUI
  homeUI = {}
  Atlas.UI.Elements.home = homeUI
  tab, tabBtn = Atlas.UI.AddTab("Home", bit32.bxor(0 --[[vm_key_Dp]], 738949815), "rbxassetid://10723415903", nil, true)
  _R[5] = tabBtn

  -- Section: Home
  section = Atlas.UI.AddSection("Home", tab)
  homeUI.uptime = Atlas.UI.AddLabel("Uptime: 00:00:00", section)
  homeUI.server_uptime = Atlas.UI.AddLabel("Server Uptime: 00:00:00", section)
  Atlas.UI.AddDivider(section)
  homeUI.session_honey = Atlas.UI.AddLabel("Session Honey: 0?", section)
  homeUI.honey_per_hour = Atlas.UI.AddLabel("Honey Per Hour: 0?", section)
  homeUI.pollen_per_sec = Atlas.UI.AddLabel("Pollen/s: 0/s", section)
  homeUI.farm_efficiency = Atlas.UI.AddLabel("Field 0% | Travel 0% | Conv 0% | Stuck 0", section)
  onStopEverything = function(p1)
    local v1
    v1 = not p1
    if p1 then
      v1 = nil
    end
    Atlas.State.IsRunning = v1
    if p1 then
      Atlas.TaskManager.context.cancelled = true
    end
    return
  end
  homeUI.stop_everything = Atlas.UI.AddToggle("Stop Everything", section, onStopEverything)
  Atlas.UI.Controls.ToggleFolder(section, true)
  return
end
