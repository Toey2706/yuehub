local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")
local VirtualUser = game:GetService("VirtualUser")
local player = Players.LocalPlayer

print("[Yue Hub] loading Fluent...")
local ok, Fluent = pcall(function()
    return loadstring(game:HttpGet("https://raw.githubusercontent.com/dawid-scripts/Fluent/master/Main.lua"))()
end)
if not ok then
    warn("[Yue Hub] Fluent raw failed, trying releases...")
    ok, Fluent = pcall(function()
        return loadstring(game:HttpGet("https://github.com/dawid-scripts/Fluent/releases/latest/download/main.lua"))()
    end)
end
if not ok or not Fluent then
    warn("[Yue Hub] Fluent FAILED to load:", tostring(Fluent))
    return
end
print("[Yue Hub] Fluent loaded OK")

local SaveManager, InterfaceManager
pcall(function()
    SaveManager = loadstring(game:HttpGet("https://raw.githubusercontent.com/dawid-scripts/Fluent/master/Addons/SaveManager.lua"))()
    InterfaceManager = loadstring(game:HttpGet("https://raw.githubusercontent.com/dawid-scripts/Fluent/master/Addons/InterfaceManager.lua"))()
end)

local Window = Fluent:CreateWindow({
    Title = "Yue Hub",
    SubTitle = "by Toey",
    TabWidth = 160,
    Size = UDim2.fromOffset(580, 460),
    Acrylic = true,
    Theme = "Dark",
    MinimizeKey = Enum.KeyCode.LeftControl
})

local Tabs = {
    Party = Window:AddTab({ Title = "Party", Icon = "users" }),
    Farm = Window:AddTab({ Title = "Summon Farm", Icon = "star" }),
    Portal = Window:AddTab({ Title = "Auto Portal", Icon = "git-branch" }),
    Misc = Window:AddTab({ Title = "Misc", Icon = "zap" }),
    Settings = Window:AddTab({ Title = "Settings", Icon = "settings" }),
}

-- ===== AA core framework (require game's own modules) =====
local AA = { ok = false }
pcall(function()
    local Loader = require(RS.src.Loader)
    AA.EP = Loader.load_client_service(nil, "EndpointsClient")
    AA.Units = Loader.load_data(nil, "Units")
    AA.Banners = Loader.load_data(nil, "Banners")
    AA.Items = Loader.load_data(nil, "Items")
    AA.session = AA.EP.session
    if AA.EP and AA.Units and AA.session then AA.ok = true end
end)
AA.ownedUnits = function()
    return AA.session.collection.collection_profile_data.owned_units
end
AA.inv = function()
    return AA.session.inventory.inventory_profile_data
end
-- portal items: meta.usage.type == "open_portal". returns { {label,arg,count}, ... }
AA.portalItems = function()
    local out, seen = {}, {}
    local ok2, inv = pcall(AA.inv)
    if not ok2 or not inv then return out end
    for _, e in ipairs(inv.unique_items or {}) do
        pcall(function()
            local m = AA.Items[e.item_id]
            if m and m.usage and m.usage.type == "open_portal" then
                out[#out + 1] = { label = (m.name or e.item_id) .. " [" .. tostring(e.uuid):sub(1, 6) .. "]", arg = e.uuid, id = e.item_id, count = 1 }
            end
        end)
    end
    local grouped = {}
    for id, cnt in pairs(inv.normal_items or {}) do
        pcall(function()
            local m = AA.Items[id]
            if m and m.usage and m.usage.type == "open_portal" and cnt > 0 then
                grouped[id] = { label = (m.name or id) .. " x" .. cnt, arg = id, id = id, count = cnt }
            end
        end)
    end
    for _, v in pairs(grouped) do out[#out + 1] = v end
    return out
end

local Options = Fluent.Options

local CONFIG = {
    PickedPlayers = {},
    PartyMode = "Join",
}

-- ===== persistence: survive server hops =====
local CFG_FILE = "yuehub_config.json"
local function cfgRead()
    if isfile and isfile(CFG_FILE) then
        local ok, t = pcall(function() return HttpService:JSONDecode(readfile(CFG_FILE)) end)
        if ok and type(t) == "table" then return t end
    end
    return {}
end
local SAVED = cfgRead()
local function cfgWrite()
    pcall(function() if writefile then writefile(CFG_FILE, HttpService:JSONEncode(SAVED)) end end)
end

-- re-run self on the next server after a teleport (queue clears per hop, so we re-arm every load)
do
    local LOADER = 'loadstring(game:HttpGet("https://raw.githubusercontent.com/Toey2706/yuehub/main/YueHub.lua?x="..math.random(1,9999999)))()'
    local q = (syn and syn.queue_on_teleport) or queue_on_teleport or queueonteleport or (fluxus and fluxus.queue_on_teleport)
    if q then pcall(q, LOADER) end
end

local function rand(min, max) return min + math.random() * (max - min) end
local function humanWait(min, max) task.wait(rand(min or 0.8, max or 2.4)) end

local RateLimit = {}
local function canFire(key, perMin)
    perMin = perMin or 20
    RateLimit[key] = RateLimit[key] or {}
    local now = tick()
    local fresh = {}
    for _, t in ipairs(RateLimit[key]) do
        if now - t < 60 then table.insert(fresh, t) end
    end
    RateLimit[key] = fresh
    if #fresh >= perMin then return false end
    table.insert(fresh, now)
    return true
end

-- ===== PARTY TAB (real endpoints: party_invite / party_respond_invite / party_leave) =====
local function partyId(p) return (p or player):GetAttribute("PartyId") end
local function inParty() return partyId() ~= nil end
local function isOwner()
    return inParty() and player:GetAttribute("PartyOwnerId") == player.UserId
end
local function partyMembers()
    local id = partyId()
    if not id then return { player } end
    local out = {}
    for _, p in ipairs(Players:GetPlayers()) do
        if p:GetAttribute("PartyId") == id then out[#out + 1] = p end
    end
    return out
end
local function isPicked(name)
    for _, n in ipairs(CONFIG.PickedPlayers) do if n == name then return true end end
    return false
end
local function partyInvite(p)
    if not (AA.ok and p and p.Parent) then return false end
    if not canFire("party_invite", 20) then return false end
    local ok2 = false
    pcall(function() ok2 = AA.EP.invoke_server("party_invite", p) == true end)
    return ok2
end
-- true only when p is in the SAME party as me (nil party = not mine)
local function inMyParty(p)
    local my = partyId()
    return my ~= nil and partyId(p) == my
end
-- raw server_to_client remote (connect_endpoint rejects a 2nd callback, so we hook OnClientEvent directly)
local function s2c(name)
    local ok2, remote = pcall(function()
        return RS:WaitForChild("endpoints", 10):WaitForChild("server_to_client", 10):WaitForChild(name, 10)
    end)
    return ok2 and remote or nil
end

Tabs.Party:AddSection("Status")
local PartyStatus = Tabs.Party:AddParagraph({ Title = "Party", Content = "..." })
local function refreshStatus()
    local m = partyMembers()
    local names = {}
    for _, p in ipairs(m) do names[#names + 1] = (p == player and (p.Name .. " (you)")) or p.Name end
    local head = inParty() and ((isOwner() and "HOST" or "member") .. " | " .. #m .. "/6") or "not in a party (invite someone to host)"
    pcall(function() PartyStatus:SetDesc(head .. "\n" .. table.concat(names, ", ")) end)
end

Tabs.Party:AddSection("Host")
Tabs.Party:AddButton({
    Title = "Host Party (invite picked)",
    Description = "Inviting makes you the party owner/host — no separate create step",
    Callback = function()
        task.spawn(function()
            if not AA.ok then Fluent:Notify({ Title = "Yue Hub", Content = "AA core not loaded", Duration = 3 }) return end
            if #CONFIG.PickedPlayers == 0 then Fluent:Notify({ Title = "Yue Hub", Content = "Pick players to host with first", Duration = 3 }) return end
            local sent = 0
            for _, name in ipairs(CONFIG.PickedPlayers) do
                local p = Players:FindFirstChild(name)
                if p then humanWait(0.5, 1.2) if partyInvite(p) then sent = sent + 1 end end
            end
            task.wait(0.5) pcall(refreshStatus)
            Fluent:Notify({ Title = "Yue Hub", Content = "Hosting — invited " .. sent .. " player(s)", Duration = 3 })
        end)
    end
})

Tabs.Party:AddSection("Auto Accept")
local AutoAccept = Tabs.Party:AddToggle("AutoAccept", {
    Title = "Auto Accept Invites",
    Description = "Accept party invites the moment they arrive",
    Default = false
})
local AcceptFrom = Tabs.Party:AddDropdown("AcceptFrom", {
    Title = "Accept From",
    Values = { "Anyone", "Picked Only" },
    Multi = false,
    Default = "Picked Only"
})

Tabs.Party:AddSection("Players In Server")
local playerDropdown = Tabs.Party:AddDropdown("PickedPlayers", {
    Title = "Picked Players",
    Description = "Multi-select players to invite / accept from",
    Values = {},
    Multi = true,
    Default = {}
})
local function refreshPlayerList()
    local names = {}
    for _, p in pairs(Players:GetPlayers()) do
        if p ~= player then names[#names + 1] = p.Name end
    end
    playerDropdown:SetValues(names)
end
playerDropdown:OnChanged(function(value)
    CONFIG.PickedPlayers = {}
    for name, enabled in pairs(value) do
        if enabled then CONFIG.PickedPlayers[#CONFIG.PickedPlayers + 1] = name end
    end
end)
Players.PlayerAdded:Connect(function() task.wait(0.3) pcall(refreshPlayerList) end)
Players.PlayerRemoving:Connect(function() task.wait(0.3) pcall(refreshPlayerList) pcall(refreshStatus) end)

Tabs.Party:AddSection("Actions")
Tabs.Party:AddButton({
    Title = "Invite Picked Now",
    Callback = function()
        task.spawn(function()
            if not AA.ok then Fluent:Notify({ Title = "Yue Hub", Content = "AA core not loaded", Duration = 3 }) return end
            if #CONFIG.PickedPlayers == 0 then Fluent:Notify({ Title = "Yue Hub", Content = "Pick players first", Duration = 3 }) return end
            local sent = 0
            for _, name in ipairs(CONFIG.PickedPlayers) do
                local p = Players:FindFirstChild(name)
                if p then
                    humanWait(0.5, 1.2)
                    if partyInvite(p) then sent = sent + 1 end
                end
            end
            Fluent:Notify({ Title = "Yue Hub", Content = "Invited " .. sent .. " / " .. #CONFIG.PickedPlayers, Duration = 3 })
        end)
    end
})
local AutoInvite = Tabs.Party:AddToggle("AutoInvite", {
    Title = "Auto Invite Picked",
    Description = "Re-invite picked players not in your party every 10-15s",
    Default = false
})
Tabs.Party:AddButton({
    Title = "Leave Party",
    Callback = function()
        if AA.ok then pcall(function() AA.EP.invoke_server("party_leave") end) end
        task.wait(0.4) pcall(refreshStatus)
    end
})

Tabs.Party:AddSection("Party Guard")
local PartyGuard = Tabs.Party:AddToggle("PartyGuard", {
    Title = "Wait For Full Party",
    Description = "If a member drops mid-run, bail to lobby and wait / re-invite",
    Default = false
})
local GuardSize = Tabs.Party:AddSlider("GuardSize", {
    Title = "Expected Party Size",
    Description = "Hold until this many are in the party",
    Default = 2, Min = 2, Max = 6, Rounding = 0,
})
local BailOnDrop = Tabs.Party:AddToggle("BailOnDrop", {
    Title = "Bail To Lobby On Drop",
    Description = "Leave the run the moment the party drops below size",
    Default = true
})
local GuardInfo = Tabs.Party:AddParagraph({ Title = "Guard", Content = "off" })

-- shared flag so Auto Portal holds while the party is incomplete
local genv = (getgenv and getgenv()) or _G
genv.YH_HOLD_PORTAL = genv.YH_HOLD_PORTAL or false

if AA.ok then
    -- hook the raw remote: party_invite_received carries the inviting Player
    local inviteRemote = s2c("party_invite_received")
    if inviteRemote then
        inviteRemote.OnClientEvent:Connect(function(from)
            if not Options.AutoAccept.Value then return end
            if typeof(from) ~= "Instance" or not from:IsA("Player") then return end
            if Options.AcceptFrom.Value == "Picked Only" and not isPicked(from.Name) then return end
            if not canFire("party_accept", 15) then return end
            pcall(function() AA.EP.invoke_server("party_respond_invite", from, true) end)
            task.wait(0.4) pcall(refreshStatus)
        end)
    end

    -- track whether we're inside a run (so we only bail when actually playing)
    local inRun = false
    do
        local r1 = s2c("matchmaking_started"); if r1 then r1.OnClientEvent:Connect(function() inRun = true end) end
        local r2 = s2c("matchmaking_ended");   if r2 then r2.OnClientEvent:Connect(function() inRun = false end) end
        local r3 = s2c("game_finished");        if r3 then r3.OnClientEvent:Connect(function() inRun = false end) end
    end

    local bailing = false
    local function bailToLobby()
        if bailing then return end
        bailing = true
        pcall(function() AA.EP.invoke_server("teleport_back_to_lobby") end)
        task.delay(6, function() bailing = false end)
    end

    task.spawn(function()
        while true do
            if Options.PartyGuard.Value then
                local members = partyMembers()
                local count = #members
                local need = Options.GuardSize.Value or 2
                local full = count >= need

                genv.YH_HOLD_PORTAL = not full

                -- a member is missing: bail out of the run to go collect them
                if not full and inRun and Options.BailOnDrop.Value then
                    bailToLobby()
                end

                -- re-invite picked players who are in the server but not in our party
                if not full and AA.ok then
                    for _, name in ipairs(CONFIG.PickedPlayers) do
                        local p = Players:FindFirstChild(name)
                        if p and not inMyParty(p) then
                            partyInvite(p)
                            humanWait(0.6, 1.2)
                        end
                    end
                end

                pcall(function()
                    GuardInfo:SetDesc(string.format("%d/%d %s%s", count, need,
                        full and "full" or "WAITING",
                        inRun and " | in run" or " | lobby"))
                end)
            else
                genv.YH_HOLD_PORTAL = false
                pcall(function() GuardInfo:SetDesc("off") end)
            end
            task.wait(2)
        end
    end)

    -- a picked member rejoins the server -> pull them back into the party
    Players.PlayerAdded:Connect(function(p)
        task.wait(rand(1.5, 3))
        if Options.PartyGuard.Value and isPicked(p.Name) and not inMyParty(p) then
            partyInvite(p)
        end
    end)
end

task.spawn(function()
    while true do
        pcall(refreshStatus)
        if Options.AutoInvite and Options.AutoInvite.Value and AA.ok then
            for _, name in ipairs(CONFIG.PickedPlayers) do
                local p = Players:FindFirstChild(name)
                if p and not inMyParty(p) then
                    partyInvite(p)
                    humanWait(0.6, 1.2)
                end
            end
            task.wait(rand(10, 15))
        else
            task.wait(2)
        end
    end
end)
pcall(refreshPlayerList)

-- ===== SUMMON FARM TAB =====
if not AA.ok then
    Tabs.Farm:AddParagraph({ Title = "Unavailable", Content = "AA core not loaded (wrong game or update changed paths)." })
else
    local bannerNames = {}
    for k in pairs(AA.Banners) do bannerNames[#bannerNames + 1] = tostring(k) end
    if #bannerNames == 0 then bannerNames = { "Summer2026" } end

    local farmState = { banner = bannerNames[1], currency = "gems10" }
    local FarmSell = { Rare = false, Epic = false, Legendary = false, Mythic = false, Secret = false, Exclusive = false }

    Tabs.Farm:AddDropdown("FarmBanner", { Title = "Banner", Values = bannerNames, Multi = false, Default = bannerNames[1],
        Callback = function(v) farmState.banner = v end })
    Tabs.Farm:AddDropdown("FarmCurrency", { Title = "Per Summon", Values = { "gems", "gems10", "ticket" }, Multi = false, Default = "gems10",
        Callback = function(v) farmState.currency = v end })

    Tabs.Farm:AddSection("Sell After Roll")
    local FarmSellRarity = Tabs.Farm:AddDropdown("FarmSellRarity", {
        Title = "Rarities To Sell",
        Values = { "Rare", "Epic", "Legendary", "Mythic", "Secret", "Exclusive" },
        Multi = true, Default = {}
    })
    FarmSellRarity:OnChanged(function(v)
        for r in pairs(FarmSell) do FarmSell[r] = v[r] == true end
    end)
    local FarmKeepShiny = Tabs.Farm:AddToggle("FarmKeepShiny", { Title = "Keep Shiny", Default = true })

    local function farmSnapshot()
        local s = {}
        for uuid in pairs(AA.ownedUnits()) do s[uuid] = true end
        return s
    end
    local function farmCollect(onlyNew)
        local out = {}
        for uuid, u in pairs(AA.ownedUnits()) do
            pcall(function()
                if onlyNew and onlyNew[uuid] then return end
                if u._locked then return end
                local m = AA.Units[u.unit_id]
                if m and FarmSell[m.rarity] then
                    if u.shiny and Options.FarmKeepShiny.Value then return end
                    out[#out + 1] = uuid
                end
            end)
        end
        return out
    end
    local function farmCountNew(before)
        local n = 0
        for uuid in pairs(AA.ownedUnits()) do if not before[uuid] then n = n + 1 end end
        return n
    end
    local function farmWaitNew(before, expected, timeout)
        local t0 = os.clock()
        local last, stable = -1, 0
        while os.clock() - t0 < (timeout or 8) do
            local n = farmCountNew(before)
            if n == last then stable = stable + 1 else stable, last = 0, n end
            if n >= expected and stable >= 2 then return n end
            if stable >= 4 and n > 0 then return n end
            task.wait(0.1)
        end
        return last
    end
    local function farmSell(onlyNew)
        local out = farmCollect(onlyNew)
        local sold = 0
        for i = 1, #out, 40 do
            local b = {}
            for j = i, math.min(i + 39, #out) do b[#b + 1] = out[j] end
            if pcall(function() AA.EP.invoke_server("sell_units", b) end) then sold = sold + #b end
            task.wait(rand(0.3, 0.5))
        end
        return sold
    end

    Tabs.Farm:AddSection("Control")
    Tabs.Farm:AddButton({ Title = "Roll Once", Callback = function()
        pcall(function() AA.EP.invoke_server("buy_from_banner", farmState.banner, farmState.currency) end)
        Fluent:Notify({ Title = "Yue Hub", Content = "Rolled " .. farmState.banner, Duration = 2 })
    end })
    Tabs.Farm:AddButton({ Title = "Roll + Sell New (1 cycle)", Callback = function()
        task.spawn(function()
            local before = farmSnapshot()
            local expect = farmState.currency == "gems10" and 10 or 1
            pcall(function() AA.EP.invoke_server("buy_from_banner", farmState.banner, farmState.currency) end)
            farmWaitNew(before, expect, 8)
            local sold = farmSell(before)
            Fluent:Notify({ Title = "Yue Hub", Content = "Sold " .. sold .. " new units", Duration = 3 })
        end)
    end })
    local FarmRunning = Tabs.Farm:AddToggle("FarmRunning", { Title = "Start Farm (roll + sell loop)", Default = false })
    FarmRunning:OnChanged(function(on)
        if on then
            task.spawn(function()
                local rolls, total = 0, 0
                while Options.FarmRunning.Value do
                    local before = farmSnapshot()
                    local expect = farmState.currency == "gems10" and 10 or 1
                    pcall(function() AA.EP.invoke_server("buy_from_banner", farmState.banner, farmState.currency) end)
                    rolls = rolls + 1
                    farmWaitNew(before, expect, 8)
                    total = total + farmSell(before)
                    task.wait(rand(0.4, 0.8))
                end
                Fluent:Notify({ Title = "Yue Hub", Content = "Farm stopped. Rolls " .. rolls .. ", sold " .. total, Duration = 4 })
            end)
        end
    end)
end

-- ===== AUTO PORTAL TAB (use_portal on inventory portal items) =====
if not AA.ok then
    Tabs.Portal:AddParagraph({ Title = "Unavailable", Content = "AA core not loaded (wrong game or update changed paths)." })
else
    -- prefs = list of selected portal TYPES (item_id, stable across hops). multiple doors supported.
    -- arg passed to use_portal = uuid (unique) / id (normal) resolved live each open.
    local portalState = { prefs = SAVED.portalPrefs or (SAVED.portalPref and { SAVED.portalPref }) or {}, rot = 0 }
    local portalMap, portalIds = {}, {}       -- label -> arg, label -> id (current inventory)
    local function hasPref(id)
        for _, pid in ipairs(portalState.prefs) do if pid == id then return true end end
        return false
    end

    Tabs.Portal:AddSection("Portal")
    local PortalDrop = Tabs.Portal:AddDropdown("PortalItem", { Title = "Portal Doors", Description = "Pick one or more — auto rotates through them", Values = {}, Multi = true, Default = {} })
    local PortalInfo = Tabs.Portal:AddParagraph({ Title = "Found", Content = "..." })
    local refreshing = false
    local function refreshPortals()
        portalMap, portalIds = {}, {}
        local list = AA.portalItems()
        local labels, reselect = {}, {}
        for _, p in ipairs(list) do
            labels[#labels + 1] = p.label
            portalMap[p.label] = p.arg
            portalIds[p.label] = p.id
            if hasPref(p.id) then reselect[p.label] = true end
        end
        PortalDrop:SetValues(labels)
        pcall(function() PortalInfo:SetDesc(#labels > 0 and (#labels .. " portal item(s) in inventory") or "no portal items — get one first") end)
        -- default: if nothing chosen yet, select everything available
        if #portalState.prefs == 0 and #labels > 0 then
            for _, l in ipairs(labels) do reselect[l] = true; portalState.prefs[#portalState.prefs + 1] = portalIds[l] end
        end
        refreshing = true
        pcall(function() PortalDrop:SetValue(reselect) end)
        refreshing = false
    end
    PortalDrop:OnChanged(function(v)
        if refreshing then return end
        portalState.prefs = {}
        for label, on in pairs(v) do
            if on and portalIds[label] then portalState.prefs[#portalState.prefs + 1] = portalIds[label] end
        end
        SAVED.portalPrefs = portalState.prefs
        SAVED.portalPref = nil
        cfgWrite()
    end)

    local FriendsOnly = Tabs.Portal:AddToggle("PortalFriendsOnly", { Title = "Friends Only", Default = SAVED.portalFriends == true })
    FriendsOnly:OnChanged(function(v) SAVED.portalFriends = v cfgWrite() end)
    local NeedParty = Tabs.Portal:AddToggle("PortalNeedParty", {
        Title = "Only When Party Full",
        Description = "Hold the door until party reaches Expected Party Size",
        Default = SAVED.portalNeedParty == true
    })
    NeedParty:OnChanged(function(v) SAVED.portalNeedParty = v cfgWrite() end)

    local function partyFull()
        local need = (Options.GuardSize and Options.GuardSize.Value) or 2
        return #partyMembers() >= need
    end
    -- round-robin the next available arg among selected doors
    local function pickNextArg()
        local avail = {}
        for label, id in pairs(portalIds) do
            if (#portalState.prefs == 0) or hasPref(id) then avail[#avail + 1] = portalMap[label] end
        end
        if #avail == 0 then return nil end
        portalState.rot = (portalState.rot % #avail) + 1
        return avail[portalState.rot]
    end
    local function openPortal()
        if Options.PortalNeedParty.Value and not partyFull() then return false end
        local arg = pickNextArg()
        if not arg then return false end
        if not canFire("use_portal", 30) then return false end
        local ok2 = false
        if Options.PortalFriendsOnly.Value then
            ok2 = pcall(function() AA.EP.invoke_server("use_portal", arg, { friends_only = true }) end)
        else
            ok2 = pcall(function() AA.EP.invoke_server("use_portal", arg) end)
        end
        return ok2
    end

    Tabs.Portal:AddSection("Control")
    Tabs.Portal:AddButton({ Title = "Refresh Portals", Callback = refreshPortals })
    Tabs.Portal:AddButton({ Title = "Open Portal Once", Callback = function()
        if openPortal() then
            Fluent:Notify({ Title = "Yue Hub", Content = "Portal opened", Duration = 2 })
        elseif Options.PortalNeedParty.Value and not partyFull() then
            Fluent:Notify({ Title = "Yue Hub", Content = "Waiting for full party", Duration = 3 })
        else
            Fluent:Notify({ Title = "Yue Hub", Content = "Pick a portal door first", Duration = 3 })
        end
    end })

    Tabs.Portal:AddSection("Auto")
    local PortalInterval = Tabs.Portal:AddSlider("PortalInterval", {
        Title = "Retry Interval (s)",
        Description = "Safety net; game_finished is the real trigger. Set near your run length",
        Default = tonumber(SAVED.portalInterval) or 25, Min = 5, Max = 120, Rounding = 0,
    })
    PortalInterval:OnChanged(function(v) SAVED.portalInterval = v cfgWrite() end)
    local PortalAuto = Tabs.Portal:AddToggle("PortalAuto", { Title = "Auto Portal (survives server hops)", Default = false })
    local autoOpened = 0
    local genv2 = (getgenv and getgenv()) or _G
    local function autoOpenNext(tag)
        if not Options.PortalAuto.Value then return end
        if genv2.YH_HOLD_PORTAL then return end -- party guard tab: wait until party is full
        refreshPortals()
        if openPortal() then
            autoOpened = autoOpened + 1
            Fluent:Notify({ Title = "Yue Hub", Content = "Auto portal #" .. autoOpened .. " (" .. tag .. ")", Duration = 2 })
        end
    end

    PortalAuto:OnChanged(function(on)
        SAVED.portalAuto = on
        cfgWrite()
        if on then
            autoOpened = 0
            task.spawn(function()
                autoOpenNext("start")
                -- interval acts as safety net; game_finished is the real trigger
                while Options.PortalAuto.Value do
                    local iv = Options.PortalInterval.Value or 25
                    local t0 = os.clock()
                    while Options.PortalAuto.Value and os.clock() - t0 < iv do task.wait(0.5) end
                    if Options.PortalAuto.Value then autoOpenNext("interval") end
                end
            end)
        end
    end)

    -- deterministic: re-open the moment the run ends (results -> teleport back to lobby)
    local finishRemote = s2c("game_finished")
    if finishRemote then
        finishRemote.OnClientEvent:Connect(function()
            if not Options.PortalAuto.Value then return end
            task.spawn(function()
                task.wait(rand(3, 5)) -- let results close + portal item settle in lobby
                autoOpenNext("finished")
            end)
        end)
    end

    refreshPortals()

    -- after a server hop: if Auto Portal was left on, resume it automatically
    if SAVED.portalAuto then
        task.spawn(function()
            task.wait(rand(2, 4))
            pcall(function() PortalAuto:SetValue(true) end)
        end)
    end
end

-- ===== MISC TAB =====
Tabs.Misc:AddSection("Quests")
local AutoTakeMissions = Tabs.Misc:AddToggle("AutoTakeMissions", { Title = "Auto Take Missions", Default = false })
local AutoTakeNPCDaily = Tabs.Misc:AddToggle("AutoTakeNPCDaily", { Title = "Auto Take NPC Daily", Default = false })
local AutoClaimQuests = Tabs.Misc:AddToggle("AutoClaimQuests", { Title = "Auto Claim Quests", Default = false })
local AutoClaimBattlepass = Tabs.Misc:AddToggle("AutoClaimBattlepass", { Title = "Auto Claim Battlepass", Default = false })
local AutoClaimDaily = Tabs.Misc:AddToggle("AutoClaimDaily", { Title = "Auto Claim Daily Reward", Default = false })
local AutoClaimLevel = Tabs.Misc:AddToggle("AutoClaimLevel", { Title = "Auto Claim Level Rewards", Default = false })

Tabs.Misc:AddSection("Utility")
local AntiAFK = Tabs.Misc:AddToggle("AntiAFK", { Title = "Anti AFK", Default = true })
local AutoReconnect = Tabs.Misc:AddToggle("AutoReconnect", { Title = "Auto Reconnect On Disconnect", Default = true })
local AutoLoadAfterTP = Tabs.Misc:AddToggle("AutoLoadAfterTP", { Title = "Auto Load After Teleport", Default = false })

Tabs.Misc:AddSection("Auto Sell Units")
local SellRarity = Tabs.Misc:AddDropdown("SellRarity", {
    Title = "Rarities",
    Values = {"None", "Common", "Rare", "Epic", "Legendary"},
    Multi = false,
    Default = "None"
})
local KeepShiny = Tabs.Misc:AddToggle("KeepShiny", { Title = "Keep Shiny", Default = true })
local AutoSellUnits = Tabs.Misc:AddToggle("AutoSellUnits", { Title = "Enable Auto Sell", Default = false })

Tabs.Misc:AddSection("Webhook")
local WebhookURL = Tabs.Misc:AddInput("WebhookURL", {
    Title = "Discord Webhook URL",
    Placeholder = "https://discord.com/api/webhooks/...",
    Default = "",
    Numeric = false,
    Finished = true
})
local PingUserID = Tabs.Misc:AddInput("PingUserID", {
    Title = "Ping User ID",
    Placeholder = "Discord user ID",
    Default = "",
    Numeric = false,
    Finished = true
})
local SendOnMatchEnd = Tabs.Misc:AddToggle("SendOnMatchEnd", { Title = "Send On Match End", Default = false })
local SendOnDungeonChest = Tabs.Misc:AddToggle("SendOnDungeonChest", { Title = "Send On Dungeon Chest", Default = false })
local SendOnDailyQuests = Tabs.Misc:AddToggle("SendOnDailyQuests", { Title = "Send On Daily Quests", Default = false })
local PingOnSecret = Tabs.Misc:AddToggle("PingOnSecret", { Title = "Ping On Secret Drops", Default = false })

Tabs.Misc:AddButton({
    Title = "Test Webhook",
    Callback = function()
        local url = Options.WebhookURL.Value
        if url == "" then return end
        local req = (syn and syn.request) or http_request or request
        if not req then
            Fluent:Notify({ Title = "Yue Hub", Content = "Executor has no http request", Duration = 3 })
            return
        end
        local ping = Options.PingUserID.Value
        local body = {
            content = ping ~= "" and ("<@" .. ping .. ">") or "",
            embeds = {{ title = "Test", description = "Yue Hub webhook works", color = 5763719, footer = {text = "Yue Hub"}}}
        }
        pcall(function()
            req({ Url = url, Method = "POST", Headers = {["Content-Type"] = "application/json"}, Body = HttpService:JSONEncode(body) })
        end)
        Fluent:Notify({ Title = "Yue Hub", Content = "Webhook sent", Duration = 2 })
    end
})

Tabs.Misc:AddSection("Auto Summon")
local SummonBanner = Tabs.Misc:AddDropdown("SummonBanner", {
    Title = "Banner",
    Values = {"Featured", "Standard", "Shiny"},
    Multi = false,
    Default = "Featured"
})
local PerSummon = Tabs.Misc:AddDropdown("PerSummon", {
    Title = "Per Summon",
    Values = {"x1", "x10"},
    Multi = false,
    Default = "x10"
})
local KeepAtLeast = Tabs.Misc:AddInput("KeepAtLeast", {
    Title = "Keep Gems At Least",
    Placeholder = "0",
    Default = "0",
    Numeric = true,
    Finished = true
})
local UseTickets = Tabs.Misc:AddToggle("UseTickets", { Title = "Use Tickets First", Default = true })
local StopOnMythic = Tabs.Misc:AddToggle("StopOnMythic", { Title = "Stop On Mythic", Default = false })
local AutoSummon = Tabs.Misc:AddToggle("AutoSummon", { Title = "Enable Auto Summon", Default = false })

Tabs.Misc:AddSection("Codes")
local CodeInput = Tabs.Misc:AddInput("CodeInput", {
    Title = "Code",
    Placeholder = "Type code or codes (comma separated)",
    Default = "",
    Numeric = false,
    Finished = true
})

Tabs.Misc:AddButton({
    Title = "Redeem",
    Callback = function()
        local code = Options.CodeInput.Value
        if code == "" then return end
        for _, r in pairs(RS:GetDescendants()) do
            if r:IsA("RemoteEvent") and (r.Name:lower():find("redeem") or r.Name:lower():find("code")) then
                pcall(function() r:FireServer(code) end)
                Fluent:Notify({ Title = "Yue Hub", Content = "Code sent: " .. code, Duration = 2 })
                return
            end
        end
    end
})

Tabs.Misc:AddButton({
    Title = "Redeem All (comma separated)",
    Callback = function()
        task.spawn(function()
            local list = Options.CodeInput.Value
            for c in string.gmatch(list, "([^,%s]+)") do
                for _, r in pairs(RS:GetDescendants()) do
                    if r:IsA("RemoteEvent") and (r.Name:lower():find("redeem") or r.Name:lower():find("code")) then
                        pcall(function() r:FireServer(c) end)
                        break
                    end
                end
                humanWait(1.2, 2.5)
            end
            Fluent:Notify({ Title = "Yue Hub", Content = "All codes sent", Duration = 2 })
        end)
    end
})

local AutoRedeem = Tabs.Misc:AddToggle("AutoRedeem", { Title = "Auto Redeem (loop)", Default = false })

Tabs.Misc:AddSection("Auto Buy")
local GoldShopItems = Tabs.Misc:AddDropdown("GoldShopItems", {
    Title = "Gold Shop Items",
    Values = {"None", "All", "Gems", "Tickets"},
    Multi = false,
    Default = "None"
})
local AutoBuyGold = Tabs.Misc:AddToggle("AutoBuyGold", { Title = "Auto Buy Gold Shop", Default = false })
local GamblerItems = Tabs.Misc:AddDropdown("GamblerItems", {
    Title = "Gambler Shop Items",
    Values = {"None", "All", "Shiny"},
    Multi = false,
    Default = "None"
})
local AutoBuyGambler = Tabs.Misc:AddToggle("AutoBuyGambler", { Title = "Auto Buy Gambler Shop", Default = false })

Tabs.Misc:AddSection("Auto Open Capsules")
local CapsulesToOpen = Tabs.Misc:AddDropdown("CapsulesToOpen", {
    Title = "Capsules",
    Values = {"None", "All", "Basic", "Premium"},
    Multi = false,
    Default = "None"
})
local AutoOpenCapsules = Tabs.Misc:AddToggle("AutoOpenCapsules", { Title = "Enable", Default = false })

if InterfaceManager and SaveManager then
    pcall(function()
        InterfaceManager:SetLibrary(Fluent)
        SaveManager:SetLibrary(Fluent)
        SaveManager:IgnoreThemeSettings()
        SaveManager:SetIgnoreIndexes({})
        InterfaceManager:SetFolder("YueHub")
        SaveManager:SetFolder("YueHub/configs")
        InterfaceManager:BuildInterfaceSection(Tabs.Settings)
        SaveManager:BuildConfigSection(Tabs.Settings)
    end)
end

Window:SelectTab(1)

Fluent:Notify({
    Title = "Yue Hub",
    Content = "Loaded. Press LeftControl to toggle UI.",
    Duration = 4
})

-- ===== LOGIC =====

local function clickButton(btn)
    local signals = {"MouseButton1Click", "Activated", "MouseButton1Down", "MouseButton1Up"}
    for _, sigName in ipairs(signals) do
        pcall(function()
            if getconnections and btn[sigName] then
                for _, conn in pairs(getconnections(btn[sigName])) do
                    pcall(function() conn:Fire() end)
                    pcall(function() conn:Fire(Enum.UserInputType.MouseButton1) end)
                end
            end
        end)
        pcall(function()
            if firesignal and btn[sigName] then firesignal(btn[sigName]) end
        end)
    end
end

local function getAncestorNames(btn)
    local names = {}
    local current = btn.Parent
    for _ = 1, 5 do
        if not current then break end
        for _, lbl in pairs(current:GetDescendants()) do
            if lbl:IsA("TextLabel") then
                local t = lbl.Text or ""
                local tl = t:lower()
                if t:len() >= 3 and not tl:find("invite") and not tl:find("members") and not tl:find("party") then
                    local clean = t:gsub("^@", ""):gsub("%s+", "")
                    table.insert(names, clean)
                end
            end
        end
        if #names > 0 then return names end
        current = current.Parent
    end
    return names
end

player.Idled:Connect(function()
    if not Options.AntiAFK.Value then return end
    pcall(function()
        VirtualUser:CaptureController()
        VirtualUser:ClickButton2(Vector2.new())
    end)
end)

do
    local reconnecting = false
    local function rejoin()
        if reconnecting or not Options.AutoReconnect.Value then return end
        reconnecting = true
        task.wait(rand(2, 4))
        -- same server first; if it's gone, fall back to a fresh server of the same place
        local ok = pcall(function()
            TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, player)
        end)
        if not ok then
            pcall(function() TeleportService:Teleport(game.PlaceId, player) end)
        end
    end
    game:GetService("GuiService").ErrorMessageChanged:Connect(function(msg)
        if msg and msg ~= "" then rejoin() end
    end)
    -- a failed teleport leaves you stranded: retry into a fresh server
    TeleportService.TeleportInitFailed:Connect(function()
        reconnecting = false
        task.wait(rand(2, 4))
        if Options.AutoReconnect.Value then
            pcall(function() TeleportService:Teleport(game.PlaceId, player) end)
        end
    end)
end

task.spawn(function()
    while task.wait(rand(5, 10)) do
        if Options.AutoSummon.Value and canFire("summon", 12) then
            for _, r in pairs(RS:GetDescendants()) do
                if r:IsA("RemoteEvent") and r.Name:lower():find("summon") then
                    local count = Options.PerSummon.Value == "x10" and 10 or 1
                    pcall(function() r:FireServer(Options.SummonBanner.Value, count, Options.UseTickets.Value) end)
                    break
                end
            end
        end

        if Options.AutoSellUnits.Value and Options.SellRarity.Value ~= "None" and canFire("sell", 10) then
            for _, r in pairs(RS:GetDescendants()) do
                if r:IsA("RemoteEvent") and r.Name:lower():find("sell") then
                    pcall(function() r:FireServer(Options.SellRarity.Value, Options.KeepShiny.Value) end)
                    break
                end
            end
        end

        if Options.AutoOpenCapsules.Value and Options.CapsulesToOpen.Value ~= "None" and canFire("capsule", 10) then
            for _, r in pairs(RS:GetDescendants()) do
                if r:IsA("RemoteEvent") and r.Name:lower():find("capsule") then
                    pcall(function() r:FireServer(Options.CapsulesToOpen.Value) end)
                    break
                end
            end
        end
    end
end)

task.spawn(function()
    while task.wait(rand(60, 120)) do
        if Options.AutoRedeem.Value and Options.CodeInput.Value ~= "" then
            for _, r in pairs(RS:GetDescendants()) do
                if r:IsA("RemoteEvent") and (r.Name:lower():find("redeem") or r.Name:lower():find("code")) then
                    pcall(function() r:FireServer(Options.CodeInput.Value) end)
                    break
                end
            end
        end
    end
end)

pcall(function() SaveManager:LoadAutoloadConfig() end)
refreshPlayerList()
print("[Yue Hub] Fluent UI loaded")
