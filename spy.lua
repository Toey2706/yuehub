-- super-spy v2 | defensive | run BEFORE target hub

local function toast(title, msg)
    pcall(function()
        game:GetService("StarterGui"):SetCore("SendNotification", {
            Title = title, Text = msg, Duration = 6
        })
    end)
end

toast("SPY", "script started loading...")
print("[SPY] ===== script entered =====")

local genv = getgenv and getgenv() or _G
if genv.__SPY_ARMED then
    toast("SPY", "already armed")
    print("[SPY] already armed")
    return
end
genv.__SPY_ARMED = true

local LOG = {}
local t0 = os.clock()
local function stamp() return string.format("%.2f", os.clock() - t0) end

local function short(v)
    local ok, t = pcall(typeof, v)
    if not ok then return "?" end
    if t == "Instance" then
        local okn, n = pcall(function() return v.ClassName .. "(" .. v.Name .. ")" end)
        return okn and n or "Instance"
    elseif t == "table" then
        local parts, n = {}, 0
        for k, val in pairs(v) do
            n = n + 1
            if n > 6 then table.insert(parts, "...") break end
            local okv, vs = pcall(function() return typeof(val) == "Instance" and val.Name or tostring(val) end)
            table.insert(parts, tostring(k) .. "=" .. (okv and vs or "?"))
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
    local parts = {}
    for i = 1, select("#", ...) do
        table.insert(parts, short((select(i, ...))))
    end
    return table.concat(parts, ", ")
end

local function rec(tag, msg)
    local line = "[" .. stamp() .. "][" .. tag .. "] " .. msg
    table.insert(LOG, line)
    print(line)
    if #LOG % 15 == 0 then
        pcall(function() if writefile then writefile("spy_log.txt", table.concat(LOG, "\n")) end end)
    end
end

genv.__spyDump = function()
    pcall(function() if writefile then writefile("spy_log.txt", table.concat(LOG, "\n")) end end)
    if setclipboard then pcall(setclipboard, table.concat(LOG, "\n")) end
    toast("SPY", "dumped " .. #LOG .. " lines -> clipboard + spy_log.txt")
    print("[SPY] DUMP " .. #LOG .. " lines")
end

local hooked = {}

-- 1. __namecall
pcall(function()
    if not hookmetamethod then rec("WARN", "no hookmetamethod"); return end
    local old
    old = hookmetamethod(game, "__namecall", function(self, ...)
        local m = getnamecallmethod and getnamecallmethod() or ""
        if m == "InvokeServer" or m == "FireServer" then
            local path = "?"
            pcall(function() path = self:GetFullName() end)
            rec("REMOTE", m .. " -> " .. path .. " | [" .. argline(...) .. "]")
        end
        return old(self, ...)
    end)
    hooked[#hooked+1] = "namecall"
end)

-- 2. HttpGet
pcall(function()
    if not hookfunction then rec("WARN", "no hookfunction"); return end
    local old
    old = hookfunction(game.HttpGet, newcclosure(function(self, url, ...)
        rec("HTTP", "HttpGet " .. tostring(url))
        return old(self, url, ...)
    end))
    hooked[#hooked+1] = "httpget"
end)

-- 3. request family
pcall(function()
    local function wrap(name, fn)
        return newcclosure(function(opt)
            local u = (type(opt) == "table") and (opt.Url or opt.url) or "?"
            local mm = (type(opt) == "table") and (opt.Method or opt.method or "GET") or "?"
            rec("REQUEST", name .. " " .. tostring(mm) .. " " .. tostring(u))
            return fn(opt)
        end)
    end
    if syn and syn.request then syn.request = wrap("syn", syn.request); hooked[#hooked+1]="syn.request" end
    if http_request then genv.http_request = wrap("http_request", http_request); hooked[#hooked+1]="http_request" end
    if request then genv.request = wrap("request", request); hooked[#hooked+1]="request" end
end)

-- 4. Instance.new for overlays
pcall(function()
    if not hookfunction then return end
    local old
    old = hookfunction(Instance.new, newcclosure(function(cls, ...)
        if cls == "ScreenGui" or cls == "BillboardGui" or cls == "SurfaceGui" then
            rec("GUI", "Instance.new(" .. tostring(cls) .. ")")
        end
        return old(cls, ...)
    end))
    hooked[#hooked+1] = "instance.new"
end)

rec("INIT", "ARMED. hooks=[" .. table.concat(hooked, ",") .. "]")
toast("SPY ARMED", "hooks: " .. table.concat(hooked, ",") .. " | load hub now")
print("========== SPY ARMED ==========")
print("hooks: " .. table.concat(hooked, ","))
print("now run ReaperX, then getgenv().__spyDump()")
print("===============================")
