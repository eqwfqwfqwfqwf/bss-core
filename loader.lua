local OWNER = "eqwfqwfqwfqwf"
local REPO = "bss-core"
local REF = "main"
if type(loadstring) ~= "function" then
  error("[Atlas] Executor missing loadstring")
end

-- Resolve latest commit SHA with 0-second CDN lag (bypassing Fastly's 5-min cache on raw `main`):
-- 1) GitHub Atom feed (plain HttpGet, no User-Agent 403, no API rate limit)
-- 2) Fallback to executor request() with explicit User-Agent on api.github.com
do
  local resolved = nil
  local okAtom, atomBody = pcall(function()
    return game:HttpGet("https://github.com/" .. OWNER .. "/" .. REPO .. "/commits/main.atom?t=" .. tostring(os.time()))
  end)
  if okAtom and type(atomBody) == "string" and #atomBody > 40 then
    local sha = string.match(atomBody, "Commit/(%x%x%x%x%x%x%x%x%x%x+)")
    if type(sha) == "string" and #sha >= 12 and #sha <= 64 then
      resolved = sha
    end
  end
  if not resolved then
    local reqFn = (type(request) == "function" and request)
      or (type(http_request) == "function" and http_request)
      or (type(syn) == "table" and type(syn.request) == "function" and syn.request)
      or (type(http) == "table" and type(http.request) == "function" and http.request)
      or nil
    if reqFn then
      local okReq, res = pcall(reqFn, {
        Url = "https://api.github.com/repos/" .. OWNER .. "/" .. REPO .. "/commits/main",
        Method = "GET",
        Headers = { ["User-Agent"] = "AtlasBSS-Loader", ["Accept"] = "application/vnd.github+json" },
      })
      local body = (okReq and type(res) == "table" and type(res.Body) == "string") and res.Body or nil
      if body then
        local sha = string.match(body, '"sha"%s*:%s*"(%x%x%x%x%x%x%x%x%x%x+)"')
        if type(sha) == "string" and #sha >= 12 and #sha <= 64 then
          resolved = sha
        end
      end
    end
  end
  if resolved then
    REF = resolved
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
