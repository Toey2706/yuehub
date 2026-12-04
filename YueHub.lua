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
    AA.session = AA.EP.session
    if AA.EP and AA.Units and AA.session then AA.ok = true end
end)
AA.ownedUnits = function()
    return AA.session.collection.collection_profile_data.owned_units
end

local Options = Fluent.Options

local CONFIG = {
    PickedPlayers = {},
    PartyMode = "Join",
}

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

-- ===== PARTY TAB =====
local PartySection1 = Tabs.Party:AddSection("Settings")

local JoinCreateToggle = Tabs.Party:AddToggle("JoinAndCreate", {
    Title = "Join & Create",
    Description = "Create party then accept joins",
    Default = true
})

local ModeDropdown = Tabs.Party:AddDropdown("PartyMode", {
    Title = "Mode",
    Values = {"Host", "Join"},
    Multi = false,
    Default = "Join"
})
ModeDropdown:OnChanged(function(v) CONFIG.PartyMode = v end)

local AcceptFromDropdown = Tabs.Party:AddDropdown("AcceptFrom", {
    Title = "Accept Invite From",
    Values = {"All", "Friends", "Picked"},
    Multi = false,
    Default = "Picked"
})

local RegroupToggle = Tabs.Party:AddToggle("Regroup", {
    Title = "Regroup If Disconnect",
    Default = true
})

local WhenDropdown = Tabs.Party:AddDropdown("When", {
    Title = "When",
    Values = {"Leave Now", "After Match"},
    Multi = false,
    Default = "Leave Now"
})

local AutoInviteToggle = Tabs.Party:AddToggle("AutoInvite", {
    Title = "Auto Invite Picked",
    Description = "Loop invite picked players every 10-15s",
    Default = false
})

Tabs.Party:AddSection("Players In Server")

local playerDropdown = Tabs.Party:AddDropdown("PickedPlayers", {
    Title = "Picked Players",
    Description = "Multi-select players to invite/accept from",
    Values = {},
    Multi = true,
    Default = {}
})

local function refreshPlayerList()
    local names = {}
    for _, p in pairs(Players:GetPlayers()) do
        if p ~= player then table.insert(names, p.Name) end
    end
    playerDropdown:SetValues(names)
end

playerDropdown:OnChanged(function(value)
    CONFIG.PickedPlayers = {}
    for name, enabled in pairs(value) do
        if enabled then table.insert(CONFIG.PickedPlayers, name) end
    end
end)

Players.PlayerAdded:Connect(function() task.wait(0.3) pcall(refreshPlayerList) end)
Players.PlayerRemoving:Connect(function() task.wait(0.3) pcall(refreshPlayerList) end)

Tabs.Party:AddSection("Actions")

local InviteBtn = Tabs.Party:AddButton({
    Title = "Invite Picked Now",
    Description = "Click Invite buttons in Party UI for picked players",
    Callback = function()
        task.spawn(function()
            if #CONFIG.PickedPlayers == 0 then
                Fluent:Notify({ Title = "Yue Hub", Content = "Pick players first", Duration = 3 })
                return
            end
            local count = 0
            for _, name in ipairs(CONFIG.PickedPlayers) do
                humanWait(0.5, 1.2)
                if clickInviteForName and clickInviteForName(name) then
                    count = count + 1
                end
            end
            Fluent:Notify({ Title = "Yue Hub", Content = "Invited " .. count .. " / " .. #CONFIG.PickedPlayers, Duration = 3 })
        end)
    end
})

local StartMatchBtn = Tabs.Party:AddButton({
    Title = "Start Match",
    Callback = function()
        local r
        for _, x in pairs(RS:GetDescendants()) do
            if x:IsA("RemoteEvent") and x.Name:lower():find("start") then r = x break end
        end
        if r and canFire("start", 5) then
            pcall(function() r:FireServer() end)
            Fluent:Notify({ Title = "Yue Hub", Content = "Start fired", Duration = 2 })
        end
    end
})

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

local partyInviteRemote = RS:WaitForChild("endpoints"):WaitForChild("client_to_server"):WaitForChild("party_invite")
local partyRespondRemote = RS:WaitForChild("endpoints"):WaitForChild("client_to_server"):WaitForChild("party_respond_invite")
local partyReceivedSignal = RS:WaitForChild("endpoints"):WaitForChild("server_to_client"):WaitForChild("party_invite_received")

function clickInviteForName(targetName)
    local target = Players:FindFirstChild(targetName)
    if not target then return false end
    local ok = pcall(function() partyInviteRemote:InvokeServer(target) end)
    return ok
end

partyReceivedSignal.OnClientEvent:Connect(function(...)
    local args = {...}
    local fromName
    for _, a in ipairs(args) do
        if typeof(a) == "Instance" and a:IsA("Player") then
            fromName = a.Name break
        elseif type(a) == "string" and Players:FindFirstChild(a) then
            fromName = a break
        elseif type(a) == "table" then
            for _, v in pairs(a) do
                if typeof(v) == "Instance" and v:IsA("Player") then fromName = v.Name break end
                if type(v) == "string" and Players:FindFirstChild(v) then fromName = v break end
            end
        end
    end
    if not fromName then return end
    local mode = Options.AcceptFrom.Value
    local accept = false
    if mode == "All" then accept = true
    elseif mode == "Friends" then
        local p = Players:FindFirstChild(fromName)
        if p then accept = player:IsFriendsWith(p.UserId) end
    elseif mode == "Picked" then
        for _, n in ipairs(CONFIG.PickedPlayers) do
            if n:lower() == fromName:lower() then accept = true break end
        end
    end
    if accept and canFire("accept", 10) then
        humanWait(0.6, 1.4)
        local p = Players:FindFirstChild(fromName)
        pcall(function() partyRespondRemote:InvokeServer(p, true) end)
        Fluent:Notify({ Title = "Yue Hub", Content = "Accepted invite from " .. fromName, Duration = 3 })
    end
end)

player.Idled:Connect(function()
    if not Options.AntiAFK.Value then return end
    pcall(function()
        VirtualUser:CaptureController()
        VirtualUser:ClickButton2(Vector2.new())
    end)
end)

game:GetService("GuiService").ErrorMessageChanged:Connect(function(msg)
    if Options.AutoReconnect.Value and msg and msg ~= "" then
        task.wait(rand(2, 4))
        pcall(function() TeleportService:Teleport(game.PlaceId, player) end)
    end
end)

local function shouldAccept(fromName)
    local mode = Options.AcceptFrom.Value
    if mode == "All" then return true end
    if mode == "Friends" then
        local p = Players:FindFirstChild(fromName)
        if p then return player:IsFriendsWith(p.UserId) end
        return false
    end
    if mode == "Picked" then
        for _, n in ipairs(CONFIG.PickedPlayers) do
            if n:lower() == fromName:lower() then return true end
        end
    end
    return false
end

task.spawn(function()
    while task.wait(rand(10, 18)) do
        if Options.AutoInvite.Value and #CONFIG.PickedPlayers > 0 then
            for _, name in ipairs(CONFIG.PickedPlayers) do
                humanWait(1.0, 2.0)
                clickInviteForName(name)
            end
        end
    end
end)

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
