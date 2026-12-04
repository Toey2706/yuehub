-- summon+sell farm | AA core framework (require game modules)
local RS = game:GetService("ReplicatedStorage")
local Loader = require(RS.src.Loader)
local EP = Loader.load_client_service(nil, "EndpointsClient")
local Units = Loader.load_data(nil, "Units")
local Banners = Loader.load_data(nil, "Banners")
local session = EP.session

local function ck(t) local n=0 for _ in pairs(t) do n=n+1 end return n end
local function ownedUnits() return session.collection.collection_profile_data.owned_units end

local Fluent = loadstring(game:HttpGet("https://github.com/dawid-scripts/Fluent/releases/latest/download/main.lua"))()
local Win = Fluent:CreateWindow({ Title="Farm", SubTitle="core", TabWidth=120, Size=UDim2.fromOffset(600,490), Acrylic=false, Theme="Dark", MinimizeKey=Enum.KeyCode.RightShift })
local Tab = Win:AddTab({ Title="Farm" })
local info = Tab:AddParagraph({ Title="out", Content="ready" })
local function setinfo(s) pcall(function() info:SetDesc(s) end) print("[F] "..s) end

local bn = {}
for k in pairs(Banners) do bn[#bn+1]=tostring(k) end
if #bn==0 then bn={"Summer2026"} end

local state = { banner=bn[1], currency="gems10", running=false }
local SELL = { Rare=false,Epic=false,Legendary=false,Mythic=false,Secret=false,Exclusive=false }
local keepShiny = true

Tab:AddDropdown("banner",{Title="Banner",Values=bn,Multi=false,Default=bn[1],Callback=function(v) state.banner=v end})
Tab:AddDropdown("cur",{Title="Per Summon",Values={"gems","gems10","ticket"},Multi=false,Default="gems10",Callback=function(v) state.currency=v end})
Tab:AddSection("Sell after roll")
for r in pairs(SELL) do Tab:AddToggle("s_"..r,{Title="Sell "..r,Default=false,Callback=function(v) SELL[r]=v end}) end
Tab:AddToggle("ks",{Title="Keep Shiny",Default=true,Callback=function(v) keepShiny=v end})

local function snapshotUuids()
    local s = {}
    for uuid in pairs(ownedUnits()) do s[uuid] = true end
    return s
end

-- only=nil: sweep all owned matching. only=set: only uuids NOT in that set (new rolls)
local function collectToSell(onlyNew)
    local out = {}
    for uuid, u in pairs(ownedUnits()) do
        pcall(function()
            if onlyNew and onlyNew[uuid] then return end
            if u._locked then return end                 -- never sell locked
            local m = Units[u.unit_id]
            if m and SELL[m.rarity] then
                if u.shiny and keepShiny then return end  -- keep shiny
                out[#out+1] = uuid
            end
        end)
    end
    return out
end

local function sellMatching(onlyNew)
    local out = collectToSell(onlyNew)
    if #out == 0 then return 0 end
    local sold = 0
    for i=1,#out,40 do
        local b={} for j=i,math.min(i+39,#out) do b[#b+1]=out[j] end
        local ok = pcall(function() EP.invoke_server("sell_units", b) end)
        if ok then sold=sold+#b end
        task.wait(0.3)
    end
    return sold
end

Tab:AddSection("Control")
Tab:AddButton({Title="Sell Now (test)",Callback=function()
    task.spawn(function()
        local before = ck(ownedUnits())
        local sold = sellMatching()
        task.wait(0.6)
        setinfo("matched/sold="..sold.." owned "..before.." -> "..ck(ownedUnits()))
    end)
end})
Tab:AddButton({Title="Inspect Collection Shiny (no gems)",Callback=function()
    local shinyUnits, allKeys, total = {}, nil, 0
    for uuid, u in pairs(ownedUnits()) do
        total = total + 1
        if not allKeys then
            local ks = {}
            for k in pairs(u) do ks[#ks+1] = tostring(k) end
            allKeys = table.concat(ks, ",")
        end
        -- check every field that might mean shiny
        local flags = {}
        for k, v in pairs(u) do
            local lk = tostring(k):lower()
            if lk:find("shiny") then flags[#flags+1] = tostring(k).."="..tostring(v) end
        end
        if #flags > 0 then
            local anyTrue = false
            for k, v in pairs(u) do if tostring(k):lower():find("shiny") and v and v~=0 then anyTrue=true end end
            if anyTrue then
                local m = Units[u.unit_id]
                shinyUnits[#shinyUnits+1] = (m and m.name or u.unit_id)..": "..table.concat(flags,",")
            end
        end
    end
    local head = "total="..total.." | unit fields: "..tostring(allKeys)
    local body = #shinyUnits>0 and ("\nSHINY found ("..#shinyUnits.."):\n"..table.concat(shinyUnits,"\n")) or "\nNO shiny-flagged units in collection"
    setinfo(head..body)
end})
Tab:AddButton({Title="Roll + Inspect New (NO sell)",Callback=function()
    task.spawn(function()
        local before = snapshotUuids()
        pcall(function() EP.invoke_server("buy_from_banner", state.banner, state.currency) end)
        task.wait(1.2)
        local lines = {}
        for uuid, u in pairs(ownedUnits()) do
            if not before[uuid] then
                local m = Units[u.unit_id]
                lines[#lines+1] = tostring(u.unit_id).." | "..(m and tostring(m.rarity) or "?").." | shiny="..tostring(u.shiny)
            end
        end
        setinfo("NEW units ("..#lines.."):\n"..table.concat(lines, "\n"))
    end)
end})
Tab:AddButton({Title="Roll + Sell New (1 cycle)",Callback=function()
    task.spawn(function()
        local before = snapshotUuids()
        local ownBefore = ck(ownedUnits())
        pcall(function() EP.invoke_server("buy_from_banner", state.banner, state.currency) end)
        task.wait(2.0)
        local sold = sellMatching(before)
        task.wait(0.4)
        setinfo("rolled "..state.currency.." | sold new="..sold.." | owned "..ownBefore.." -> "..ck(ownedUnits()))
    end)
end})
Tab:AddToggle("run",{Title="Start Farm (roll + sell loop)",Default=false,Callback=function(v)
    state.running=v
    if v then
        task.spawn(function()
            local rolls,total=0,0
            while state.running do
                local before = snapshotUuids()
                pcall(function() EP.invoke_server("buy_from_banner", state.banner, state.currency) end)
                rolls=rolls+1
                task.wait(2.0)
                total=total+sellMatching(before)  -- only sell newly rolled uuids
                setinfo("rolls="..rolls.." sold(new only)="..total.." owned="..ck(ownedUnits()))
                task.wait(0.5)
            end
            setinfo("stopped rolls="..rolls.." sold="..total)
        end)
    end
end})

setinfo("core OK. banners: "..table.concat(bn,", ").."\nowned="..ck(ownedUnits()))
