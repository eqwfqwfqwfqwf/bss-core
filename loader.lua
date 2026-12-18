local OWNER = "eqwfqwfqwfqwf"
local REPO = "bss-core"
local REF = "main"
if type(loadstring) ~= "function" then
  error("[Atlas] Executor missing loadstring")
end

-- Resolve latest commit SHA via GitHub API to bypass raw.githubusercontent.com's 5-min Fastly CDN cache on `main`
do
  local okApi, apiBody = pcall(function()
    return game:HttpGet("https://api.github.com/repos/" .. OWNER .. "/" .. REPO .. "/commits/main")
  end)
  if okApi and type(apiBody) == "string" and #apiBody > 20 then
    local sha = string.match(apiBody, '"sha"%s*:%s*"(%x%x%x%x%x%x%x%x%x%x+)"')
    if type(sha) == "string" and #sha >= 12 and #sha <= 64 then
      REF = sha
    end
  end
end

local BASE = "https://raw.githubusercontent.com/" .. OWNER .. "/" .. REPO .. "/" .. REF .. "/atlas_bss"
local url = BASE .. "/init.lua" .. ((REF == "main") and ("?v=" .. tostring(os.time())) or "")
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
