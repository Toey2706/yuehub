-- autosell REAL v4 | UNITS | AA
local RS = game:GetService("ReplicatedStorage")
local sellRemote = RS.endpoints.client_to_server:WaitForChild("sell_units")

local Fluent = loadstring(game:HttpGet("https://github.com/dawid-scripts/Fluent/releases/latest/download/main.lua"))()
local Win = Fluent:CreateWindow({ Title="AutoSell", SubTitle="v4 units", TabWidth=130, Size=UDim2.fromOffset(600,470), Acrylic=false, Theme="Dark", MinimizeKey=Enum.KeyCode.RightShift })
local Tab = Win:AddTab({ Title="Sell" })
local info = Tab:AddParagraph({ Title="out", Content="SCAN first" })
local function setinfo(s) pcall(function() info:SetDesc(s) end) print("[AS] "..s) end
local function ck(t) local n=0 for _ in pairs(t) do n=n+1 end return n end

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

-- LARGEST table where meta[sampleId] has .rarity+.name
local function getUnitsMeta(sampleIds)
    local best, bestN = nil, 0
    for _, o in pairs(getgc(true)) do
        if type(o)=="table" then
            local hit=false
            for _, sid in ipairs(sampleIds) do
                local ok, e = pcall(function() return rawget(o, sid) end)
                if ok and type(e)=="table" then
                    local okr = pcall(function() return e.rarity and e.name end)
                    if okr and e.rarity and e.name then hit=true break end
                end
            end
            if hit then
                local n=ck(o)
                if n>bestN then best,bestN=o,n end
            end
        end
    end
    return best, bestN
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
    local sampleIds={}
    for _, u in pairs(units) do if u.unit_id then sampleIds[#sampleIds+1]=u.unit_id if #sampleIds>=10 then break end end end
    local meta, metaN = getUnitsMeta(sampleIds)
    if not meta then setinfo("Units meta NOT found samples="..table.concat(sampleIds,",")); return end
    local out, counts, seen = {}, {}, {}
    local unresolved={}
    for uuid, u in pairs(units) do
        pcall(function()
            local m = meta[u.unit_id]
            if not m then unresolved[#unresolved+1]=tostring(u.unit_id) return end
            local rar = m.rarity
            seen[rar] = (seen[rar] or 0) + 1
            if SELL[rar] then
                if u.shiny and keepShiny then return end
                out[#out+1] = uuid
                counts[rar] = (counts[rar] or 0) + 1
            end
        end)
    end
    local resolved=0 for _,c in pairs(seen) do resolved=resolved+c end
    local sp, sv = {}, {}
    for r,c in pairs(counts) do sp[#sp+1]=r.."="..c end
    for r,c in pairs(seen) do sv[#sv+1]=r.."="..c end
    local ur = ""
    if #unresolved>0 then ur = "\nunresolved("..#unresolved.."): "..table.concat({unresolved[1],unresolved[2],unresolved[3]}, ",") end
    setinfo("owned="..ck(units).." resolved="..resolved.." metaN="..tostring(metaN).."\nSELL: "..(#sp>0 and table.concat(sp," ") or "0").."\nowned: "..table.concat(sv," ")..ur)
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
