-- autosell REAL v2 | item_id + meta lookup | AA
local RS = game:GetService("ReplicatedStorage")
local sellRemote = RS.endpoints.client_to_server:WaitForChild("delete_unique_items")

local Fluent = loadstring(game:HttpGet("https://github.com/dawid-scripts/Fluent/releases/latest/download/main.lua"))()
local Win = Fluent:CreateWindow({ Title="AutoSell", SubTitle="v2", TabWidth=130, Size=UDim2.fromOffset(600,460), Acrylic=false, Theme="Dark", MinimizeKey=Enum.KeyCode.RightShift })
local Tab = Win:AddTab({ Title="Sell" })
local info = Tab:AddParagraph({ Title="out", Content="SCAN first" })
local function setinfo(s) pcall(function() info:SetDesc(s) end) print("[AS] "..s) end
local function ck(t) local n=0 for _ in pairs(t) do n=n+1 end return n end

local function getUniqueItems()
    for _, o in pairs(getgc(true)) do
        if type(o)=="table" then
            local ok, ipd = pcall(function() return rawget(o,"inventory_profile_data") end)
            if ok and type(ipd)=="table" then
                local ui = rawget(ipd,"unique_items")
                if type(ui)=="table" then return ui end
            end
        end
    end
end
local function getMeta()
    local best, bestN = nil, 0
    for _, o in pairs(getgc(true)) do
        if type(o)=="table" then
            local k,v = next(o)
            if type(k)=="string" and type(v)=="table" then
                local okr = pcall(function() return v.rarity and v.name end)
                if okr and v.rarity and v.name then
                    local n = ck(o)
                    if n > bestN then best, bestN = o, n end
                end
            end
        end
    end
    return best
end
local function isShiny(u)
    local d = u._unique_item_data
    if type(d) ~= "table" then return false end
    for k, v in pairs(d) do
        local lk = tostring(k):lower()
        if (lk:find("shiny") or lk:find("gold")) and v then return true end
    end
    return false
end

local SELL = { Common=false, Uncommon=false, Rare=false, Epic=false, Legendary=false, Mythic=false, Secret=false, Exclusive=false }
local keepShiny = true
for r in pairs(SELL) do
    Tab:AddToggle("s_"..r, { Title="Sell "..r, Default=false, Callback=function(v) SELL[r]=v end })
end
Tab:AddToggle("ks", { Title="Keep Shiny", Default=true, Callback=function(v) keepShiny=v end })

local function collect()
    local items = getUniqueItems()
    local meta = getMeta()
    if not items then setinfo("inventory NOT found"); return end
    if not meta then setinfo("meta NOT found"); return end
    local out, counts, seen = {}, {}, {}
    for _, u in pairs(items) do
        pcall(function()
            local m = meta[u.item_id]
            if not m then return end
            local rar = m.rarity
            seen[rar] = (seen[rar] or 0) + 1
            if SELL[rar] then
                if isShiny(u) and keepShiny then return end
                out[#out+1] = u.uuid
                counts[rar] = (counts[rar] or 0) + 1
            end
        end)
    end
    local sp, sv = {}, {}
    for r,c in pairs(counts) do sp[#sp+1]=r.."="..c end
    for r,c in pairs(seen) do sv[#sv+1]=r.."="..c end
    setinfo("owned total="..ck(items).."\nSELL: "..(#sp>0 and table.concat(sp," ") or "0").."\nall rarities owned: "..table.concat(sv," "))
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
