-- autosell REAL v3 | UNITS (not items) | AA
local RS = game:GetService("ReplicatedStorage")
local sellRemote = RS.endpoints.client_to_server:WaitForChild("sell_units")

local Fluent = loadstring(game:HttpGet("https://github.com/dawid-scripts/Fluent/releases/latest/download/main.lua"))()
local Win = Fluent:CreateWindow({ Title="AutoSell", SubTitle="v3 units", TabWidth=130, Size=UDim2.fromOffset(600,470), Acrylic=false, Theme="Dark", MinimizeKey=Enum.KeyCode.RightShift })
local Tab = Win:AddTab({ Title="Sell" })
local info = Tab:AddParagraph({ Title="out", Content="SCAN first" })
local function setinfo(s) pcall(function() info:SetDesc(s) end) print("[AS] "..s) end
local function ck(t) local n=0 for _ in pairs(t) do n=n+1 end return n end

-- owned_units: value has .unit_id + .shiny, key = uuid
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

-- Units meta: table where meta[sampleUnitId] has .rarity
local function getUnitsMeta(sampleUnitId)
    if not sampleUnitId then return end
    for _, o in pairs(getgc(true)) do
        if type(o)=="table" then
            local ok, e = pcall(function() return rawget(o, sampleUnitId) end)
            if ok and type(e)=="table" then
                local okr = pcall(function() return e.rarity and e.name end)
                if okr and e.rarity and e.name then return o end
            end
        end
    end
end

local SELL = { Common=false, Uncommon=false, Rare=false, Epic=false, Legendary=false, Mythic=false, Secret=false, Exclusive=false, Godly=false }
local keepShiny = true
for r in pairs(SELL) do
    Tab:AddToggle("s_"..r, { Title="Sell "..r, Default=false, Callback=function(v) SELL[r]=v end })
end
Tab:AddToggle("ks", { Title="Keep Shiny", Default=true, Callback=function(v) keepShiny=v end })

local function collect()
    local units = getOwnedUnits()
    if not units then setinfo("owned_units NOT found"); return end
    local sampleId
    for _, u in pairs(units) do if u.unit_id then sampleId=u.unit_id break end end
    local meta = getUnitsMeta(sampleId)
    if not meta then setinfo("Units meta NOT found (sample="..tostring(sampleId)..")"); return end
    local out, counts, seen = {}, {}, {}
    for uuid, u in pairs(units) do
        pcall(function()
            local m = meta[u.unit_id]
            if not m then return end
            local rar = m.rarity
            seen[rar] = (seen[rar] or 0) + 1
            if SELL[rar] then
                if u.shiny and keepShiny then return end
                out[#out+1] = uuid
                counts[rar] = (counts[rar] or 0) + 1
            end
        end)
    end
    local sp, sv = {}, {}
    for r,c in pairs(counts) do sp[#sp+1]=r.."="..c end
    for r,c in pairs(seen) do sv[#sv+1]=r.."="..c end
    setinfo("owned total="..ck(units).."\nSELL: "..(#sp>0 and table.concat(sp," ") or "0").."\nall owned: "..table.concat(sv," "))
    return out
end

Tab:AddButton({ Title="SCAN (dry run)", Callback=function() collect() end })
Tab:AddButton({ Title="SELL NOW", Callback=function()
    local uuids = collect()
    if not uuids or #uuids==0 then setinfo("nothing matched"); return end
    task.spawn(function()
        local sold=0
        for i=1,#uuids,40 do
            local b={}
            for j=i,math.min(i+39,#uuids) do b[#b+1]=uuids[j] end
            pcall(function() sellRemote:InvokeServer(b) end)
            sold=sold+#b setinfo("sold "..sold.."/"..#uuids) task.wait(0.4)
        end
        setinfo("DONE sold "..sold)
    end)
end })
setinfo("ready")
