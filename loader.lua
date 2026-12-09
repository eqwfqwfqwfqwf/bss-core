local BASE = "https://raw.githubusercontent.com/eqwfqwfqwfqwf/bss-core/main/atlas_bss"
if type(loadstring) ~= "function" then
  error("[Atlas] Executor missing loadstring")
end
local url = BASE .. "/init.lua?v=" .. tostring(os.time())
local delays = { 0.2, 0.5, 1.0 }
local chunk, lastErr
for attempt = 1, 4 do
  local okGet, src = pcall(function()
    return game:HttpGet(url)
  end)
  if okGet and type(src) == "string" and #src > 0 then
    local head = string.match(string.sub(src, 1, 64), "^%s*(.-)$") or ""
    if string.sub(head, 1, 1) == "<" or string.sub(head, 1, 14) == "404: Not Found" then
      lastErr = "HttpGet returned error page for " .. url .. " (attempt " .. attempt .. "/4)"
    else
      local c, cErr = loadstring(src, "@init.lua")
      if c then
        chunk, lastErr = c, nil
        break
      else
        lastErr = "Compile/truncated download for " .. url .. " (attempt " .. attempt .. "/4): " .. tostring(cErr)
      end
    end
  else
    lastErr = "HttpGet failed for " .. url .. " (attempt " .. attempt .. "/4): " .. tostring(src)
  end
  if attempt < 4 and type(task) == "table" and type(task.wait) == "function" then
    task.wait(delays[attempt] or 0.8)
  end
end
if not chunk then
  error("[Atlas] Failed to load init.lua: " .. tostring(lastErr))
end
return chunk(BASE)
