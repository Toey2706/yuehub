-- autosell REAL | standalone test | AA | Real/Windows
-- grabs live inventory + Units meta from memory, filters, batch delete_unique_items

local RS = game:GetService("ReplicatedStorage")
local sellRemote = RS.endpoints.client_to_server:WaitForChild("delete_unique_items")

local Fluent = loadstring(game:HttpGet("https://github.com/dawid-scripts/Fluent/releases/latest/download/main.lua"))()
local Win = Fluent:CreateWindow({ Title="AutoSell", SubTitle="real", TabWidth=130, Size=UDim2.fromOffset(560,440), Acrylic=false, Theme="Dark", MinimizeKey=Enum.KeyCode.RightShift })
local Tab = Win:AddTab({ Title="Sell" })
local info = Tab:AddParagraph({ Title="scan", Content="idle" })
local function setinfo(s) pcall(function() info:SetDesc(s) end) print("[AS] "..s) end

-- find live inventory unique_items table from memory
local function getUniqueItems()
    for _, o in pairs(getgc(true)) do
        if type(o) == "table" then
            local ok, ipd = pcall(function() return rawget(o, "inventory_profile_data") end)
            if ok and type(ipd) == "table" then
                local ui = rawget(ipd, "unique_items")
                if type(ui) == "table" then return ui end
            end
        end
    end
end

-- find Units meta table (unit_id -> {name=, rarity=})
local function getUnitsMeta()
    for _, o in pairs(getgc(true)) do
        if type(o) == "table" then
            local k, v = next(o)
            if type(v) == "table" then
                local okr = pcall(function() return v.rarity and v.name end)
                if okr and v.rarity and v.name and type(v.rarity) == "string" then
                    -- sanity: another entry also shaped same
                    return o
                end
            end
        end
    end
end

local SELL = { Common=false, Rare=false, Epic=false, Legendary=false, Mythic=false, Secret=false }
local keepShiny = true

for rarity in pairs(SELL) do
    Tab:AddToggle("sell_"..rarity, { Title="Sell "..rarity, Default=false,
        Callback=function(v) SELL[rarity]=v end })
end
Tab:AddToggle("keep_shiny", { Title="Keep Shiny", Default=true, Callback=function(v) keepShiny=v end })

local function collectUuids()
    local items = getUniqueItems()
    local meta = getUnitsMeta()
    if not items then setinfo("inventory NOT found in memory"); return nil end
    if not meta then setinfo("Units meta NOT found"); return nil end
    local out = {}
    local counts = {}
    for _, u in pairs(items) do
        local ok = pcall(function()
            local id = u.unit_id
            if not id then return end
            local m = meta[id]
            if not m then return end
            local rar = m.rarity
            if SELL[rar] then
                if u.shiny and keepShiny then return end
                out[#out+1] = u.uuid
                counts[rar] = (counts[rar] or 0) + 1
            end
        end)
    end
    local parts = {}
    for r, c in pairs(counts) do parts[#parts+1] = r.."="..c end
    setinfo("found "..#out.." to sell | "..table.concat(parts, " "))
    return out
end

Tab:AddButton({ Title="SCAN (dry run, no sell)", Callback=function()
    collectUuids()
end })

Tab:AddButton({ Title="SELL NOW (batches of 50)", Callback=function()
    local uuids = collectUuids()
    if not uuids or #uuids == 0 then setinfo("nothing to sell"); return end
    task.spawn(function()
        local sold = 0
        for i = 1, #uuids, 50 do
            local batch = {}
            for j = i, math.min(i+49, #uuids) do batch[#batch+1] = uuids[j] end
            local ok = pcall(function() return sellRemote:InvokeServer(batch) end)
            if ok then sold = sold + #batch end
            setinfo("sold "..sold.."/"..#uuids)
            task.wait(0.5)
        end
        setinfo("DONE sold "..sold)
    end)
end })

setinfo("ready. SCAN first to verify memory-grab works")
