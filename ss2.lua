-- summon+sell farm DEBUG | AA
local RS = game:GetService("ReplicatedStorage")
local c2s = RS:WaitForChild("endpoints"):WaitForChild("client_to_server")
local summonRemote = c2s:WaitForChild("buy_from_banner")
local sellRemote = c2s:WaitForChild("sell_units")

local Fluent = loadstring(game:HttpGet("https://github.com/dawid-scripts/Fluent/releases/latest/download/main.lua"))()
local Win = Fluent:CreateWindow({ Title="SummonFarm", SubTitle="dbg", TabWidth=130, Size=UDim2.fromOffset(600,480), Acrylic=false, Theme="Dark", MinimizeKey=Enum.KeyCode.RightShift })
local Tab = Win:AddTab({ Title="Farm" })
local info = Tab:AddParagraph({ Title="out", Content="ready" })
local function setinfo(s) pcall(function() info:SetDesc(s) end) print("[SF] "..s) end
local function ck(t) local n=0 for _ in pairs(t) do n=n+1 end return n end

local function getBanners()
    for _, o in pairs(getgc(true)) do
        if type(o)=="table" then
            for _, vv in pairs(o) do
                if type(vv)=="table" and pcall(function() return rawget(vv,"_summon_button_colors") end) and (rawget(vv,"_summon_button_colors") or rawget(vv,"_no_summon_ticket")) then
                    return o
                end
                break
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
                if ok and type(e)=="table" and pcall(function() return e.rarity and e.name end) and e.rarity and e.name then hit=true break end
            end
            if hit then local n=ck(o) if n>bestN then best,bestN=o,n end end
        end
    end
    return best
end

local bannerNames={}
local B=getBanners()
if B then for k in pairs(B) do bannerNames[#bannerNames+1]=tostring(k) end end
if #bannerNames==0 then bannerNames={"Summer2026"} end

local state={ banner=bannerNames[1], currency="gems10" }
local SELL={ Rare=false,Epic=false,Legendary=false,Mythic=false,Secret=false,Exclusive=false }
local keepShiny=true

Tab:AddDropdown("banner",{Title="Banner",Values=bannerNames,Multi=false,Default=bannerNames[1],Callback=function(v) state.banner=v end})
Tab:AddDropdown("cur",{Title="Per Summon",Values={"gems","gems10","ticket"},Multi=false,Default="gems10",Callback=function(v) state.currency=v end})
for r in pairs(SELL) do Tab:AddToggle("s_"..r,{Title="Sell "..r,Default=false,Callback=function(v) SELL[r]=v end}) end
Tab:AddToggle("ks",{Title="Keep Shiny",Default=true,Callback=function(v) keepShiny=v end})

Tab:AddButton({Title="DEBUG SELL (scan+sell 1 batch)",Callback=function()
    local units=getOwnedUnits()
    if not units then setinfo("owned NOT found") return end
    local ids={} for _,u in pairs(units) do if u.unit_id then ids[#ids+1]=u.unit_id if #ids>=10 then break end end end
    local meta=getUnitsMeta(ids)
    if not meta then setinfo("meta NOT found") return end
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
    if #out==0 then setinfo("owned="..ck(units).." matched=0 (tick a rarity u own)") return end
    -- try sell first batch, capture return
    local b={} for j=1,math.min(40,#out) do b[#b+1]=out[j] end
    local ok,ret=pcall(function() return sellRemote:InvokeServer(b) end)
    task.wait(0.8)
    local after=getOwnedUnits()
    setinfo("matched="..#out.." sent="..#b.."\ninvoke ok="..tostring(ok).." ret="..tostring(ret).."\nowned before="..ck(units).." after="..ck(after or {}))
end})

Tab:AddButton({Title="Roll Once",Callback=function()
    local ok,ret=pcall(function() return summonRemote:InvokeServer(state.banner, state.currency) end)
    setinfo("roll "..state.banner.." "..state.currency.." ok="..tostring(ok).." ret="..tostring(ret))
end})

setinfo("banners="..#bannerNames..": "..table.concat(bannerNames,", "))
