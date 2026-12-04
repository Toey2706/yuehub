-- summon+sell farm | AA | buy_from_banner -> wait -> sell_units
local RS = game:GetService("ReplicatedStorage")
local c2s = RS:WaitForChild("endpoints"):WaitForChild("client_to_server")
local summonRemote = c2s:WaitForChild("buy_from_banner")
local sellRemote = c2s:WaitForChild("sell_units")

local Fluent = loadstring(game:HttpGet("https://github.com/dawid-scripts/Fluent/releases/latest/download/main.lua"))()
local Win = Fluent:CreateWindow({ Title="SummonFarm", SubTitle="roll+sell", TabWidth=130, Size=UDim2.fromOffset(600,480), Acrylic=false, Theme="Dark", MinimizeKey=Enum.KeyCode.RightShift })
local Tab = Win:AddTab({ Title="Farm" })
local info = Tab:AddParagraph({ Title="out", Content="pick banner + rarities" })
local function setinfo(s) pcall(function() info:SetDesc(s) end) print("[SF] "..s) end
local function ck(t) local n=0 for _ in pairs(t) do n=n+1 end return n end

-- grab Banners registry (value has _summon_button_colors)
local function getBanners()
    for _, o in pairs(getgc(true)) do
        if type(o)=="table" then
            local k,v = next(o)
            if type(k)=="string" and type(v)=="table" then
                local ok = pcall(function() return rawget(v,"_summon_button_colors") ~= nil or rawget(v,"_no_summon_ticket") ~= nil end)
                if ok then
                    for _, vv in pairs(o) do
                        if type(vv)=="table" and (rawget(vv,"_summon_button_colors") or rawget(vv,"_no_summon_ticket")) then
                            return o
                        end
                        break
                    end
                end
            end
        end
    end
end
local function getOwnedUnits()
    for _, o in pairs(getgc(true)) do
        if type(o)=="table" then
            local ok, cpd = pcall(function() return rawget(o,"collection_profile_data") end)
            if ok and type(cpd)=="table" then
                local ou = rawget(cpd,"owned_units")
                if type(ou)=="table" then return ou end
            end
        end
    end
end
local function getUnitsMeta(sampleIds)
    local best,bestN=nil,0
    for _, o in pairs(getgc(true)) do
        if type(o)=="table" then
            local hit=false
            for _,sid in ipairs(sampleIds) do
                local ok,e=pcall(function() return rawget(o,sid) end)
                if ok and type(e)=="table" then
                    local okr=pcall(function() return e.rarity and e.name end)
                    if okr and e.rarity and e.name then hit=true break end
                end
            end
            if hit then local n=ck(o) if n>bestN then best,bestN=o,n end end
        end
    end
    return best
end

local bannerNames = {}
local B = getBanners()
if B then for k in pairs(B) do bannerNames[#bannerNames+1]=tostring(k) end end
if #bannerNames==0 then bannerNames={"Summer2026"} end

local state = { banner=bannerNames[1], currency="gems10", running=false }
local SELL = { Rare=false, Epic=false, Legendary=false, Mythic=false, Secret=false, Exclusive=false }
local keepShiny = true

Tab:AddDropdown("banner", { Title="Banner", Values=bannerNames, Multi=false, Default=bannerNames[1], Callback=function(v) state.banner=v end })
Tab:AddDropdown("cur", { Title="Per Summon", Values={"gems","gems10","ticket"}, Multi=false, Default="gems10", Callback=function(v) state.currency=v end })
Tab:AddSection("Sell after roll")
for r in pairs(SELL) do Tab:AddToggle("s_"..r,{Title="Sell "..r,Default=false,Callback=function(v) SELL[r]=v end}) end
Tab:AddToggle("ks",{Title="Keep Shiny",Default=true,Callback=function(v) keepShiny=v end})

local function sellMatching()
    local units=getOwnedUnits()
    if not units then return 0,"no units" end
    local ids={} for _,u in pairs(units) do if u.unit_id then ids[#ids+1]=u.unit_id if #ids>=10 then break end end end
    local meta=getUnitsMeta(ids)
    if not meta then return 0,"no meta" end
    local out={}
    for uuid,u in pairs(units) do
        pcall(function()
            local m=meta[u.unit_id]
            if m and SELL[m.rarity] then
                if u.shiny and keepShiny then return end
                out[#out+1]=uuid
            end
        end)
    end
    local sold=0
    for i=1,#out,40 do
        local b={} for j=i,math.min(i+39,#out) do b[#b+1]=out[j] end
        if pcall(function() sellRemote:InvokeServer(b) end) then sold=sold+#b end
        task.wait(0.3)
    end
    return sold
end

Tab:AddSection("Control")
Tab:AddToggle("run",{Title="Start Farm (roll + sell loop)",Default=false,Callback=function(v)
    state.running=v
    if v then
        task.spawn(function()
            local rolls,totalSold=0,0
            while state.running do
                pcall(function() summonRemote:InvokeServer(state.banner, state.currency) end)
                rolls=rolls+1
                task.wait(1.2)
                local sold=sellMatching()
                totalSold=totalSold+(sold or 0)
                setinfo("banner="..state.banner.." rolls="..rolls.." sold="..totalSold)
                task.wait(0.6)
            end
            setinfo("stopped. rolls="..rolls.." sold="..totalSold)
        end)
    end
end})
Tab:AddButton({Title="Roll Once",Callback=function()
    pcall(function() summonRemote:InvokeServer(state.banner, state.currency) end)
    setinfo("rolled "..state.banner.." "..state.currency)
end})

setinfo("banners found: "..#bannerNames.."\n"..table.concat(bannerNames,", "))
