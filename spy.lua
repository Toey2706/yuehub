-- super-spy | hook all layers | run BEFORE loading target hub
-- Real/Windows | logs console + writefile spy_log.txt

local genv = getgenv()
if genv.__SPY_ARMED then
    warn("[SPY] already armed, skipping")
    return
end
genv.__SPY_ARMED = true

local LOG = {}
local startClock = os.clock()

local function stamp()
    return string.format("%.2f", os.clock() - startClock)
end

local function short(v)
    local t = typeof(v)
    if t == "Instance" then
        return v.ClassName .. "(" .. v.Name .. ")"
    elseif t == "table" then
        local parts = {}
        local n = 0
        for k, val in pairs(v) do
            n = n + 1
            if n > 6 then table.insert(parts, "...") break end
            table.insert(parts, tostring(k) .. "=" .. (typeof(val) == "Instance" and val.Name or tostring(val)))
        end
        return "{" .. table.concat(parts, ",") .. "}"
    elseif t == "string" then
        if #v > 80 then return '"' .. v:sub(1, 80) .. '..."' end
        return '"' .. v .. '"'
    else
        return tostring(v)
    end
end

local function argline(...)
    local args = {...}
    local parts = {}
    for i = 1, select("#", ...) do
        table.insert(parts, short(args[i]))
    end
    return table.concat(parts, ", ")
end

local function rec(tag, msg)
    local line = "[" .. stamp() .. "][" .. tag .. "] " .. msg
    table.insert(LOG, line)
    print(line)
    if #LOG % 20 == 0 then
        pcall(function()
            if writefile then writefile("spy_log.txt", table.concat(LOG, "\n")) end
        end)
    end
end

genv.__spyDump = function()
    pcall(function()
        if writefile then writefile("spy_log.txt", table.concat(LOG, "\n")) end
    end)
    if setclipboard then pcall(setclipboard, table.concat(LOG, "\n")) end
    rec("DUMP", "written " .. #LOG .. " lines to spy_log.txt + clipboard")
end

-- ===== 1. __namecall hook (InvokeServer / FireServer / etc) =====
local mt = getrawmetatable(game)
local oldReadonly = pcall(function() return setreadonly end) and setreadonly or function() end
pcall(function() setreadonly(mt, false) end)

local oldNamecall
oldNamecall = hookmetamethod(game, "__namecall", function(self, ...)
    local method = getnamecallmethod()
    if method == "InvokeServer" or method == "FireServer" then
        local okName = pcall(function() return self.Name end)
        local nm = okName and self.Name or "?"
        local path = ""
        pcall(function() path = self:GetFullName() end)
        rec("REMOTE", method .. " -> " .. nm .. " | path=" .. path .. " | args=[" .. argline(...) .. "]")
    end
    return oldNamecall(self, ...)
end)

-- ===== 2. HttpGet hook (what URLs they fetch) =====
pcall(function()
    local oldHttpGet
    oldHttpGet = hookfunction(game.HttpGet, newcclosure(function(self, url, ...)
        rec("HTTP", "HttpGet " .. tostring(url))
        return oldHttpGet(self, url, ...)
    end))
end)

pcall(function()
    local oldHttpGetAsync
    oldHttpGetAsync = hookfunction(game.HttpGetAsync, newcclosure(function(self, url, ...)
        rec("HTTP", "HttpGetAsync " .. tostring(url))
        return oldHttpGetAsync(self, url, ...)
    end))
end)

-- ===== 3. request/http_request hook (webhooks, external POST) =====
local function wrapReq(name, fn)
    return newcclosure(function(opt)
        local u = (type(opt) == "table") and (opt.Url or opt.url) or "?"
        local m = (type(opt) == "table") and (opt.Method or opt.method or "GET") or "?"
        rec("REQUEST", name .. " " .. tostring(m) .. " " .. tostring(u))
        return fn(opt)
    end)
end
pcall(function() if syn and syn.request then syn.request = wrapReq("syn.request", syn.request) end end)
pcall(function() if http_request then genv.http_request = wrapReq("http_request", http_request) end end)
pcall(function() if request then genv.request = wrapReq("request", request) end end)

-- ===== 4. Instance.new hook (what GUI/overlay they build) =====
pcall(function()
    local oldNew
    oldNew = hookfunction(Instance.new, newcclosure(function(cls, parent, ...)
        if cls == "ScreenGui" or cls == "BillboardGui" or cls == "SurfaceGui" then
            rec("GUI", "Instance.new(" .. tostring(cls) .. ")" .. (parent and (" parent=" .. tostring(parent)) or ""))
        end
        return oldNew(cls, parent, ...)
    end))
end)

-- ===== 5. FireServer via direct call on RemoteEvent (fallback) =====
-- covered by __namecall above

pcall(function() setreadonly(mt, true) end)

rec("INIT", "SPY ARMED. load target hub now. call getgenv().__spyDump() to save+copy log.")
print("========================================")
print("  SPY ARMED - now run ReaperX loader")
print("  when done: getgenv().__spyDump()")
print("========================================")
