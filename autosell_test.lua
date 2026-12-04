-- autosell DEBUG | dump what we actually grab
local RS = game:GetService("ReplicatedStorage")

local Fluent = loadstring(game:HttpGet("https://github.com/dawid-scripts/Fluent/releases/latest/download/main.lua"))()
local Win = Fluent:CreateWindow({ Title="AS-DBG", SubTitle="inspect", TabWidth=130, Size=UDim2.fromOffset(600,460), Acrylic=false, Theme="Dark", MinimizeKey=Enum.KeyCode.RightShift })
local Tab = Win:AddTab({ Title="Debug" })
local info = Tab:AddParagraph({ Title="out", Content="press DUMP" })
local function setinfo(s) pcall(function() info:SetDesc(s) end) print("[DBG] "..s) end

local function countKeys(t) local n=0 for _ in pairs(t) do n=n+1 end return n end
local function sampleKeys(t, max)
    local ks = {} local i=0
    for k in pairs(t) do i=i+1 if i>(max or 8) then break end ks[#ks+1]=tostring(k) end
    return table.concat(ks, ",")
end

-- find ALL candidate inventory tables
local function findInventories()
    local res = {}
    for _, o in pairs(getgc(true)) do
        if type(o) == "table" then
            local ok, ipd = pcall(function() return rawget(o, "inventory_profile_data") end)
            if ok and type(ipd) == "table" then
                local ui = rawget(ipd, "unique_items")
                if type(ui) == "table" then res[#res+1] = ui end
            end
        end
    end
    return res
end

Tab:AddButton({ Title="DUMP inventory", Callback=function()
    local invs = findInventories()
    local lines = {"inventory tables found: "..#invs}
    for idx, ui in ipairs(invs) do
        local n = countKeys(ui)
        lines[#lines+1] = "["..idx.."] unique_items count="..n
        if n > 0 then
            local _, u = next(ui)
            if type(u)=="table" then
                lines[#lines+1] = "  unit keys: "..sampleKeys(u, 12)
                lines[#lines+1] = "  uuid="..tostring(u.uuid).." unit_id="..tostring(u.unit_id).." shiny="..tostring(u.shiny).." rarity="..tostring(u.rarity)
            end
        end
    end
    setinfo(table.concat(lines, "\n"))
end })

Tab:AddButton({ Title="DUMP units meta", Callback=function()
    -- look for big tables keyed by string with values having .rarity+.name
    local best, bestN = nil, 0
    for _, o in pairs(getgc(true)) do
        if type(o)=="table" then
            local k,v = next(o)
            if type(k)=="string" and type(v)=="table" then
                local okr = pcall(function() return v.rarity and v.name end)
                if okr and v.rarity and v.name then
                    local n = countKeys(o)
                    if n > bestN then best, bestN = o, n end
                end
            end
        end
    end
    if not best then setinfo("no units meta found"); return end
    local k, v = next(best)
    setinfo("units meta count="..bestN.."\nsample key="..tostring(k).."\n  name="..tostring(v.name).." rarity="..tostring(v.rarity).."\n  val keys: "..sampleKeys(v,12))
end })

setinfo("ready")
