-- super-spy v3 | visible Fluent log window | run BEFORE target hub

local genv = getgenv and getgenv() or _G
if genv.__SPY_ARMED then return end
genv.__SPY_ARMED = true

local Fluent = loadstring(game:HttpGet("https://github.com/dawid-scripts/Fluent/releases/latest/download/main.lua"))()
local Window = Fluent:CreateWindow({
    Title = "SPY",
    SubTitle = "runtime hook log",
    TabWidth = 120,
    Size = UDim2.fromOffset(620, 460),
    Acrylic = false,
    Theme = "Dark",
    MinimizeKey = Enum.KeyCode.RightControl
})
local Tab = Window:AddTab({ Title = "Log", Icon = "" })

local LOG = {}
local t0 = os.clock()
local para = Tab:AddParagraph({ Title = "live log (last 25)", Content = "arming..." })

local function render()
    local n = #LOG
    local from = math.max(1, n - 24)
    local view = {}
    for i = from, n do view[#view+1] = LOG[i] end
    pcall(function()
        para:SetDesc(table.concat(view, "\n"))
    end)
end

local function rec(tag, msg)
    local line = string.format("[%.1f][%s] %s", os.clock() - t0, tag, msg)
    LOG[#LOG+1] = line
    print(line)
    render()
    if #LOG % 10 == 0 then
        pcall(function() if writefile then writefile("spy_log.txt", table.concat(LOG, "\n")) end end)
    end
end

local function short(v)
    local ok, t = pcall(typeof, v)
    if not ok then return "?" end
    if t == "Instance" then
        local okn, n = pcall(function() return v.ClassName.."("..v.Name..")" end)
        return okn and n or "Instance"
    elseif t == "table" then
        local parts, c = {}, 0
        for k, val in pairs(v) do
            c = c + 1
            if c > 6 then parts[#parts+1] = "..."; break end
            local okv, vs = pcall(function() return typeof(val)=="Instance" and val.Name or tostring(val) end)
            parts[#parts+1] = tostring(k).."="..(okv and vs or "?")
        end
        return "{"..table.concat(parts, ",").."}"
    elseif t == "string" then
        if #v > 60 then return '"'..v:sub(1,60)..'..."' end
        return '"'..v..'"'
    else return tostring(v) end
end

local function argline(...)
    local parts = {}
    for i = 1, select("#", ...) do parts[#parts+1] = short((select(i, ...))) end
    return table.concat(parts, ", ")
end

Tab:AddButton({
    Title = "DUMP log -> clipboard + file",
    Callback = function()
        pcall(function() if writefile then writefile("spy_log.txt", table.concat(LOG, "\n")) end end)
        if setclipboard then pcall(setclipboard, table.concat(LOG, "\n")) end
        Fluent:Notify({ Title = "SPY", Content = "dumped "..#LOG.." lines", Duration = 4 })
    end
})
Tab:AddButton({
    Title = "CLEAR log",
    Callback = function() LOG = {}; render() end
})

genv.__spyDump = function()
    pcall(function() if writefile then writefile("spy_log.txt", table.concat(LOG, "\n")) end end)
    if setclipboard then pcall(setclipboard, table.concat(LOG, "\n")) end
end

local hooked = {}

pcall(function()
    if not hookmetamethod then rec("WARN","no hookmetamethod"); return end
    local old
    old = hookmetamethod(game, "__namecall", function(self, ...)
        local m = getnamecallmethod and getnamecallmethod() or ""
        if m == "InvokeServer" or m == "FireServer" then
            local path = "?"
            pcall(function() path = self:GetFullName() end)
            rec("REMOTE", m.." -> "..path.." | ["..argline(...).."]")
        end
        return old(self, ...)
    end)
    hooked[#hooked+1] = "namecall"
end)

pcall(function()
    if not hookfunction then rec("WARN","no hookfunction"); return end
    local old
    old = hookfunction(game.HttpGet, newcclosure(function(self, url, ...)
        rec("HTTP", "HttpGet "..tostring(url))
        return old(self, url, ...)
    end))
    hooked[#hooked+1] = "httpget"
end)

pcall(function()
    local function wrap(name, fn)
        return newcclosure(function(opt)
            local u = (type(opt)=="table") and (opt.Url or opt.url) or "?"
            local mm = (type(opt)=="table") and (opt.Method or opt.method or "GET") or "?"
            rec("REQUEST", name.." "..tostring(mm).." "..tostring(u))
            return fn(opt)
        end)
    end
    if syn and syn.request then syn.request = wrap("syn", syn.request); hooked[#hooked+1]="syn.request" end
    if http_request then genv.http_request = wrap("http_request", http_request); hooked[#hooked+1]="http_request" end
    if request then genv.request = wrap("request", request); hooked[#hooked+1]="request" end
end)

pcall(function()
    if not hookfunction then return end
    local old
    old = hookfunction(Instance.new, newcclosure(function(cls, ...)
        if cls=="ScreenGui" or cls=="BillboardGui" or cls=="SurfaceGui" then
            rec("GUI", "Instance.new("..tostring(cls)..")")
        end
        return old(cls, ...)
    end))
    hooked[#hooked+1] = "instance.new"
end)

rec("INIT", "ARMED hooks=["..table.concat(hooked, ",").."] -- load hub now")
Fluent:Notify({ Title = "SPY ARMED", Content = "load target hub now", Duration = 5 })
