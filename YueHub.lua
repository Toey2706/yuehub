local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")
local VirtualUser = game:GetService("VirtualUser")
local player = Players.LocalPlayer

local C2S = RS:WaitForChild("endpoints"):WaitForChild("client_to_server")
local S2C = RS:WaitForChild("endpoints"):WaitForChild("server_to_client")

local function ep(name) return C2S:FindFirstChild(name) end
local function invoke(name, ...)
    local r = ep(name)
    if not r then return false, "no endpoint "..name end
    local args = {...}
    local ok, res = pcall(function() return r:InvokeServer(table.unpack(args)) end)
    return ok, res
end

print("[Yue Hub] loading Fluent...")
local ok, Fluent = pcall(function()
    return loadstring(game:HttpGet("https://raw.githubusercontent.com/dawid-scripts/Fluent/master/Main.lua"))()
end)
if not ok then
    ok, Fluent = pcall(function()
        return loadstring(game:HttpGet("https://github.com/dawid-scripts/Fluent/releases/latest/download/main.lua"))()
    end)
end
if not ok or not Fluent then
    warn("[Yue Hub] Fluent FAILED:", tostring(Fluent))
    return
end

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
    Misc = Window:AddTab({ Title = "Misc", Icon = "zap" }),
    Perf = Window:AddTab({ Title = "Performance", Icon = "gauge" }),
    Server = Window:AddTab({ Title = "Server", Icon = "server" }),
    Settings = Window:AddTab({ Title = "Settings", Icon = "settings" }),
}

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
Tabs.Party:AddSection("Settings")

Tabs.Party:AddToggle("JoinAndCreate", {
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

Tabs.Party:AddDropdown("AcceptFrom", {
    Title = "Accept Invite From",
    Values = {"All", "Friends", "Picked"},
    Multi = false,
    Default = "Picked"
})

Tabs.Party:AddToggle("Regroup", { Title = "Regroup If Disconnect", Default = true })

Tabs.Party:AddDropdown("When", {
    Title = "When",
    Values = {"Leave Now", "After Match"},
    Multi = false,
    Default = "Leave Now"
})

Tabs.Party:AddToggle("AutoInvite", {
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

local function clickInviteForName(targetName)
    local target = Players:FindFirstChild(targetName)
    if not target then return false end
    local ok = invoke("party_invite", target)
    return ok
end

Tabs.Party:AddButton({
    Title = "Invite Picked Now",
    Description = "Invite every picked player",
    Callback = function()
        task.spawn(function()
            if #CONFIG.PickedPlayers == 0 then
                Fluent:Notify({ Title = "Yue Hub", Content = "Pick players first", Duration = 3 })
                return
            end
            local count = 0
            for _, name in ipairs(CONFIG.PickedPlayers) do
                humanWait(0.5, 1.2)
                if clickInviteForName(name) then count = count + 1 end
            end
            Fluent:Notify({ Title = "Yue Hub", Content = "Invited " .. count .. " / " .. #CONFIG.PickedPlayers, Duration = 3 })
        end)
    end
})

Tabs.Party:AddButton({
    Title = "Start Match",
    Callback = function()
        if not canFire("start", 5) then return end
        local ok, err = invoke("request_start_game")
        Fluent:Notify({ Title = "Yue Hub", Content = ok and "Start fired" or ("Fail: "..tostring(err)), Duration = 2 })
    end
})

Tabs.Party:AddButton({
    Title = "Leave Party",
    Callback = function()
        invoke("party_leave")
        Fluent:Notify({ Title = "Yue Hub", Content = "Left party", Duration = 2 })
    end
})

-- ===== MISC TAB =====
Tabs.Misc:AddSection("Quests")
local AutoTakeMissions = Tabs.Misc:AddToggle("AutoTakeMissions", { Title = "Auto Take Missions", Default = false })
local AutoClaimQuests = Tabs.Misc:AddToggle("AutoClaimQuests", { Title = "Auto Claim Quests", Default = false })
local AutoClaimBattlepass = Tabs.Misc:AddToggle("AutoClaimBattlepass", { Title = "Auto Claim Battlepass", Default = false })
local AutoClaimDaily = Tabs.Misc:AddToggle("AutoClaimDaily", { Title = "Auto Claim Daily Reward", Default = false })
local AutoClaimLevel = Tabs.Misc:AddToggle("AutoClaimLevel", { Title = "Auto Claim Level Rewards", Default = false })

Tabs.Misc:AddButton({
    Title = "Claim All Now",
    Description = "One-shot: daily + BP + level + dailymissions",
    Callback = function()
        task.spawn(function()
            local results = {}
            local ok = invoke("claim_daily_reward")
            table.insert(results, "daily:"..tostring(ok))
            humanWait(0.5, 1.2)
            ok = invoke("claim_battlepass_rewards")
            table.insert(results, "bp:"..tostring(ok))
            humanWait(0.5, 1.2)
            ok = invoke("claim_player_level_rewards")
            table.insert(results, "lvl:"..tostring(ok))
            humanWait(0.5, 1.2)
            ok = invoke("request_claim_dailymission")
            table.insert(results, "dm:"..tostring(ok))
            Fluent:Notify({ Title = "Yue Hub", Content = table.concat(results, " "), Duration = 4 })
        end)
    end
})

Tabs.Misc:AddSection("Utility")
Tabs.Misc:AddToggle("AntiAFK", { Title = "Anti AFK", Default = true })
Tabs.Misc:AddToggle("AutoReconnect", { Title = "Auto Reconnect On Disconnect", Default = true })
Tabs.Misc:AddToggle("AutoWaveSkip", { Title = "Auto Wave Skip", Default = false })
Tabs.Misc:AddToggle("AutoVoteStart", { Title = "Auto Vote Start", Default = false })
Tabs.Misc:AddToggle("AutoReady", { Title = "Auto Ready (set_game_finished_vote)", Default = false })
Tabs.Misc:AddToggle("AutoReturnLobby", { Title = "Auto Return To Lobby After Match", Default = false })

task.spawn(function()
    while task.wait(rand(1.5, 3.0)) do
        if Options.AutoWaveSkip.Value then invoke("vote_wave_skip") end
        if Options.AutoVoteStart.Value then invoke("vote_start") end
        if Options.AutoReady.Value then invoke("set_game_finished_vote", true) end
    end
end)

-- hook game finished for webhook + auto return
local gameFinishedEv = S2C:FindFirstChild("game_finished")
if gameFinishedEv then
    gameFinishedEv.OnClientEvent:Connect(function(...)
        local args = {...}
        local win = false
        for _, v in ipairs(args) do
            if type(v) == "boolean" then win = v break end
            if type(v) == "table" and v.win ~= nil then win = v.win break end
        end
        if Options.SendOnMatchEnd.Value then
            sendWebhook({
                title = win and "Victory" or "Defeat",
                description = win and "Match won." or "Match lost.",
                color = win and 5763719 or 15548997,
                ping = not win,
            })
        end
        if Options.AutoReturnLobby.Value then
            task.wait(rand(3, 6))
            invoke("teleport_back_to_lobby")
        end
    end)
end

-- hook hatch for secret webhook
local hatchEv = S2C:FindFirstChild("units_hatched_through_banner")
if hatchEv then
    hatchEv.OnClientEvent:Connect(function(...)
        if not Options.SendOnHatchSecret.Value then return end
        local json = HttpService:JSONEncode({...})
        local isSecret = json:lower():find("mythic") or json:lower():find("secret") or json:lower():find("exclusive")
        if isSecret then
            sendWebhook({
                title = "Secret Hatch!",
                description = "```json\n"..json:sub(1, 1800).."\n```",
                color = 16766720,
                ping = Options.PingOnSecret.Value,
            })
        end
    end)
end

Tabs.Misc:AddSection("Auto Sell (native)")

local AUTOSELL_KEYS = {
    {id="autosell_rare",            title="Rare"},
    {id="autosell_epic",            title="Epic"},
    {id="autosell_legendary",       title="Legendary"},
    {id="autosell_rare_shiny",      title="Rare Shiny"},
    {id="autosell_epic_shiny",      title="Epic Shiny"},
    {id="autosell_legendary_shiny", title="Legendary Shiny"},
    {id="autosell_traits",          title="Units with Traits"},
    {id="autosell_rare_skins",      title="Rare Skins"},
    {id="autosell_epic_skins",      title="Epic Skins"},
    {id="autosell_legendary_skins", title="Legendary Skins"},
}

for _, entry in ipairs(AUTOSELL_KEYS) do
    local t = Tabs.Misc:AddToggle("yh_"..entry.id, {
        Title = "Auto Sell "..entry.title,
        Default = false
    })
    t:OnChanged(function(v)
        invoke("toggle_setting", entry.id, v)
    end)
end

Tabs.Misc:AddButton({
    Title = "Apply All (sync UI → server)",
    Description = "Push current toggle state to server",
    Callback = function()
        task.spawn(function()
            for _, entry in ipairs(AUTOSELL_KEYS) do
                local v = Options["yh_"..entry.id].Value
                invoke("toggle_setting", entry.id, v)
                humanWait(0.1, 0.3)
            end
            Fluent:Notify({ Title = "Yue Hub", Content = "Autosell synced", Duration = 2 })
        end)
    end
})

Tabs.Misc:AddSection("Webhook")
Tabs.Misc:AddInput("WebhookURL", {
    Title = "Discord Webhook URL",
    Placeholder = "https://discord.com/api/webhooks/...",
    Default = "", Numeric = false, Finished = true
})
Tabs.Misc:AddInput("WebhookBotName", {
    Title = "Bot Name",
    Placeholder = "Yue Hub", Default = "Yue Hub", Numeric = false, Finished = true
})
Tabs.Misc:AddInput("WebhookAvatar", {
    Title = "Avatar URL",
    Placeholder = "https://...", Default = "", Numeric = false, Finished = true
})
Tabs.Misc:AddInput("WebhookTitle", {
    Title = "Embed Title",
    Default = "Yue Hub Notice", Numeric = false, Finished = true
})
Tabs.Misc:AddInput("WebhookFooter", {
    Title = "Embed Footer",
    Default = "Yue Hub", Numeric = false, Finished = true
})
Tabs.Misc:AddInput("WebhookThumbnail", {
    Title = "Thumbnail URL",
    Default = "", Numeric = false, Finished = true
})
Tabs.Misc:AddInput("PingUserID", {
    Title = "Ping User ID",
    Placeholder = "Discord user ID",
    Default = "", Numeric = false, Finished = true
})
Tabs.Misc:AddToggle("SendOnMatchEnd", { Title = "Send On Match End", Default = false })
Tabs.Misc:AddToggle("SendOnHatchSecret", { Title = "Send On Secret/Mythic Hatch", Default = false })
Tabs.Misc:AddToggle("PingOnSecret", { Title = "Ping On Secret Drops", Default = false })

local function sendWebhook(opts)
    local url = Options.WebhookURL.Value
    if url == "" then return end
    local req = (syn and syn.request) or http_request or request
    if not req then return end
    local ping = Options.PingUserID.Value
    local embed = {
        title = opts.title or Options.WebhookTitle.Value,
        description = opts.description or "",
        color = opts.color or 5763719,
        footer = { text = Options.WebhookFooter.Value },
        timestamp = DateTime.now():ToIsoDate(),
    }
    if Options.WebhookThumbnail.Value ~= "" then
        embed.thumbnail = { url = Options.WebhookThumbnail.Value }
    end
    if opts.image then embed.image = { url = opts.image } end
    if opts.fields then embed.fields = opts.fields end
    local body = {
        username = Options.WebhookBotName.Value,
        content = (opts.ping and ping ~= "") and ("<@"..ping..">") or "",
        embeds = { embed }
    }
    if Options.WebhookAvatar.Value ~= "" then body.avatar_url = Options.WebhookAvatar.Value end
    pcall(function()
        req({ Url = url, Method = "POST", Headers = {["Content-Type"]="application/json"}, Body = HttpService:JSONEncode(body) })
    end)
end

Tabs.Misc:AddButton({
    Title = "Test Webhook",
    Callback = function()
        sendWebhook({ description = "Yue Hub webhook test. All systems go.", ping = false })
        Fluent:Notify({ Title = "Yue Hub", Content = "Webhook sent", Duration = 2 })
    end
})

Tabs.Misc:AddSection("Summon Status")
local pityLabel = Tabs.Misc:AddParagraph({ Title = "Pity Tracker", Content = "Waiting for data..." })
local hatchCountLabel = Tabs.Misc:AddParagraph({ Title = "Hatches Counter", Content = "This session: 0" })

local PITY = { normal = 0, mythic = 0 }
local HATCH_COUNT = 0

local function setParagraph(p, content)
    pcall(function() p:SetDesc(content) end)
    pcall(function() p:SetContent(content) end)
    pcall(function() p.Content = content end)
end

local pityEv = S2C:FindFirstChild("pity_data_changed")
if pityEv then
    pityEv.OnClientEvent:Connect(function(data)
        if type(data) ~= "table" then return end
        local lines = {}
        for k, v in pairs(data) do
            if type(v) == "table" then
                for k2, v2 in pairs(v) do
                    table.insert(lines, tostring(k).."."..tostring(k2)..": "..tostring(v2))
                end
            else
                table.insert(lines, tostring(k)..": "..tostring(v))
            end
        end
        table.sort(lines)
        setParagraph(pityLabel, table.concat(lines, "\n"))
    end)
end

local hatchedEv = S2C:FindFirstChild("unit_hatch_recorded")
if hatchedEv then
    hatchedEv.OnClientEvent:Connect(function()
        HATCH_COUNT = HATCH_COUNT + 1
        setParagraph(hatchCountLabel, "This session: "..HATCH_COUNT)
    end)
end

Tabs.Misc:AddSection("Auto Summon")
Tabs.Misc:AddDropdown("SummonBannerPick", {
    Title = "Banner",
    Values = {"Summer2026", "MistyVillage", "EventClover", "Legacy", "Custom"},
    Multi = false, Default = "Summer2026"
})
Tabs.Misc:AddInput("SummonBanner", {
    Title = "Custom Banner ID",
    Placeholder = "used when Banner = Custom",
    Default = "", Numeric = false, Finished = true
})
Tabs.Misc:AddDropdown("PerSummon", {
    Title = "Per Summon",
    Values = {"x1", "x10"},
    Multi = false, Default = "x10"
})
Tabs.Misc:AddDropdown("SummonCurrency", {
    Title = "Currency",
    Values = {"gems", "tickets"},
    Multi = false, Default = "gems"
})
Tabs.Misc:AddInput("KeepAtLeast", {
    Title = "Keep Gems At Least",
    Placeholder = "0", Default = "0", Numeric = true, Finished = true
})
Tabs.Misc:AddToggle("AutoSummon", { Title = "Enable Auto Summon", Default = false })

local function resolveBanner()
    local pick = Options.SummonBannerPick.Value
    if pick == "Custom" then return Options.SummonBanner.Value end
    return pick
end

Tabs.Misc:AddButton({
    Title = "Summon Once",
    Callback = function()
        local banner = resolveBanner()
        if banner == "" then
            Fluent:Notify({ Title = "Yue Hub", Content = "Empty banner id", Duration = 2 }); return
        end
        local count = Options.PerSummon.Value == "x10" and "10" or "1"
        local pack = Options.SummonCurrency.Value .. count
        local ok, err = invoke("buy_from_banner", banner, pack)
        Fluent:Notify({ Title = "Yue Hub", Content = ok and ("Summon "..banner.." "..pack) or ("Fail: "..tostring(err)), Duration = 3 })
    end
})

task.spawn(function()
    while task.wait(rand(5, 10)) do
        if Options.AutoSummon.Value and canFire("summon", 12) then
            local banner = resolveBanner()
            if banner ~= "" then
                local count = Options.PerSummon.Value == "x10" and "10" or "1"
                local pack = Options.SummonCurrency.Value .. count
                invoke("buy_from_banner", banner, pack)
            end
        end
    end
end)

Tabs.Misc:AddSection("Codes")
Tabs.Misc:AddInput("CodeInput", {
    Title = "Code",
    Placeholder = "code or comma separated",
    Default = "", Numeric = false, Finished = true
})

Tabs.Misc:AddButton({
    Title = "Redeem",
    Callback = function()
        local code = Options.CodeInput.Value
        if code == "" then return end
        local ok = invoke("redeem_code", code)
        Fluent:Notify({ Title = "Yue Hub", Content = ok and ("Code sent: "..code) or "Failed", Duration = 2 })
    end
})

Tabs.Misc:AddButton({
    Title = "Redeem All (comma separated)",
    Callback = function()
        task.spawn(function()
            for c in string.gmatch(Options.CodeInput.Value, "([^,%s]+)") do
                invoke("redeem_code", c)
                humanWait(1.2, 2.5)
            end
            Fluent:Notify({ Title = "Yue Hub", Content = "All codes sent", Duration = 2 })
        end)
    end
})

Tabs.Misc:AddToggle("AutoRedeem", { Title = "Auto Redeem (loop)", Default = false })

Tabs.Misc:AddSection("Gold Shop")
Tabs.Misc:AddInput("GoldShopItems", {
    Title = "Items (id:qty, comma)",
    Placeholder = "StarFruitBlue:1, overlord_potion:10",
    Default = "", Numeric = false, Finished = true
})

local function parseShopList(s)
    local out = {}
    for pair in string.gmatch(s, "([^,]+)") do
        local id, qty = pair:match("^%s*([%w_]+)%s*:%s*(%d+)%s*$")
        if id then table.insert(out, {id=id, qty=qty}) end
    end
    return out
end

Tabs.Misc:AddButton({
    Title = "Buy Gold List Now",
    Callback = function()
        task.spawn(function()
            local list = parseShopList(Options.GoldShopItems.Value)
            if #list == 0 then
                Fluent:Notify({ Title = "Yue Hub", Content = "List empty or bad format", Duration = 2 }); return
            end
            local okCount = 0
            for _, it in ipairs(list) do
                humanWait(0.4, 1.0)
                local ok = invoke("buy_gold_shop_item", it.id, it.qty)
                if ok then okCount = okCount + 1 end
            end
            Fluent:Notify({ Title = "Yue Hub", Content = "Bought "..okCount.."/"..#list, Duration = 3 })
        end)
    end
})

Tabs.Misc:AddButton({
    Title = "Dump Gold Shop",
    Description = "Copy current shop contents to clipboard",
    Callback = function()
        local r = ep("request_current_gold_shop")
        if not r then return end
        local ok, res = pcall(function() return r:InvokeServer() end)
        if not ok then
            Fluent:Notify({ Title = "Yue Hub", Content = "invoke failed", Duration = 2 }); return
        end
        local s = HttpService:JSONEncode(res)
        if setclipboard then setclipboard(s) end
        print("[Yue Hub] gold shop =", s)
        Fluent:Notify({ Title = "Yue Hub", Content = "Shop copied to clipboard", Duration = 3 })
    end
})

Tabs.Misc:AddToggle("AutoBuyGold", { Title = "Auto Buy Gold (loop)", Default = false })

task.spawn(function()
    while task.wait(rand(45, 90)) do
        if Options.AutoBuyGold.Value and canFire("buygold", 6) then
            local list = parseShopList(Options.GoldShopItems.Value)
            for _, it in ipairs(list) do
                humanWait(0.5, 1.3)
                invoke("buy_gold_shop_item", it.id, it.qty)
            end
        end
    end
end)

Tabs.Misc:AddSection("Gambler Shop (Madoka)")
Tabs.Misc:AddInput("MadokaShopItems", {
    Title = "Items (id:qty, comma)",
    Placeholder = "dungeon_key:1, StarFruitCapsule_1:1",
    Default = "", Numeric = false, Finished = true
})

Tabs.Misc:AddButton({
    Title = "Buy Gambler List Now",
    Callback = function()
        task.spawn(function()
            local list = parseShopList(Options.MadokaShopItems.Value)
            if #list == 0 then
                Fluent:Notify({ Title = "Yue Hub", Content = "List empty", Duration = 2 }); return
            end
            local okCount = 0
            for _, it in ipairs(list) do
                humanWait(0.4, 1.0)
                local ok = invoke("buy_madoka_shop_item", it.id, it.qty)
                if ok then okCount = okCount + 1 end
            end
            Fluent:Notify({ Title = "Yue Hub", Content = "Bought "..okCount.."/"..#list, Duration = 3 })
        end)
    end
})

Tabs.Misc:AddButton({
    Title = "Dump Gambler Shop",
    Callback = function()
        local r = ep("request_current_madoka_shop")
        if not r then return end
        local ok, res = pcall(function() return r:InvokeServer() end)
        if not ok then return end
        local s = HttpService:JSONEncode(res)
        if setclipboard then setclipboard(s) end
        print("[Yue Hub] madoka shop =", s)
        Fluent:Notify({ Title = "Yue Hub", Content = "Copied", Duration = 2 })
    end
})

Tabs.Misc:AddToggle("AutoBuyMadoka", { Title = "Auto Buy Gambler (loop)", Default = false })

task.spawn(function()
    while task.wait(rand(45, 90)) do
        if Options.AutoBuyMadoka.Value and canFire("buymadoka", 6) then
            local list = parseShopList(Options.MadokaShopItems.Value)
            for _, it in ipairs(list) do
                humanWait(0.5, 1.3)
                invoke("buy_madoka_shop_item", it.id, it.qty)
            end
        end
    end
end)

Tabs.Misc:AddSection("Capsules")
Tabs.Misc:AddInput("CapsuleId", {
    Title = "Capsule Item ID",
    Placeholder = "e.g. capsule_summer2",
    Default = "capsule_summer2", Numeric = false, Finished = true
})
Tabs.Misc:AddDropdown("CapsuleOpenCount", {
    Title = "Open Per Click",
    Values = {"1", "10"},
    Multi = false, Default = "10"
})

Tabs.Misc:AddButton({
    Title = "Open Capsules Now",
    Callback = function()
        local id = Options.CapsuleId.Value
        if id == "" then return end
        local flag = Options.CapsuleOpenCount.Value == "10" and {use10=true} or {use1=true}
        local ok, err = invoke("use_item", id, flag)
        Fluent:Notify({ Title = "Yue Hub", Content = ok and "Opened" or ("Fail: "..tostring(err)), Duration = 2 })
    end
})

Tabs.Misc:AddToggle("AutoOpenCapsules", { Title = "Auto Open (loop)", Default = false })

Tabs.Misc:AddInput("CapsuleBuyQty", {
    Title = "Buy Qty",
    Placeholder = "10", Default = "10", Numeric = true, Finished = true
})
Tabs.Misc:AddButton({
    Title = "Buy Capsules From Event Shop",
    Callback = function()
        local id = Options.CapsuleId.Value
        local qty = Options.CapsuleBuyQty.Value
        if id == "" or qty == "" then return end
        local ok = invoke("buy_item_generic", id, "event", "event_shop", qty)
        Fluent:Notify({ Title = "Yue Hub", Content = ok and ("Bought "..qty) or "Fail", Duration = 2 })
    end
})

task.spawn(function()
    while task.wait(rand(8, 15)) do
        if Options.AutoOpenCapsules.Value and canFire("capsule", 10) then
            local id = Options.CapsuleId.Value
            if id ~= "" then
                local flag = Options.CapsuleOpenCount.Value == "10" and {use10=true} or {use1=true}
                invoke("use_item", id, flag)
            end
        end
    end
end)

-- ===== PERFORMANCE TAB =====
Tabs.Perf:AddSection("Display")

local blackScreen
Tabs.Perf:AddToggle("BlackScreen", {
    Title = "Black Screen (reduce lag)",
    Default = false
}):OnChanged(function(v)
    if v then
        if not blackScreen then
            blackScreen = Instance.new("ScreenGui")
            blackScreen.Name = "YueBlackScreen"
            blackScreen.IgnoreGuiInset = true
            blackScreen.DisplayOrder = 999999
            blackScreen.ResetOnSpawn = false
            local f = Instance.new("Frame", blackScreen)
            f.Size = UDim2.fromScale(1, 1)
            f.BackgroundColor3 = Color3.new(0, 0, 0)
            f.BorderSizePixel = 0
            pcall(function() blackScreen.Parent = game:GetService("CoreGui") end)
            if not blackScreen.Parent then blackScreen.Parent = player.PlayerGui end
        end
        blackScreen.Enabled = true
    elseif blackScreen then
        blackScreen.Enabled = false
    end
end)

Tabs.Perf:AddToggle("Hide3D", {
    Title = "Hide 3D World",
    Default = false
}):OnChanged(function(v)
    pcall(function() game:GetService("RunService"):Set3dRenderingEnabled(not v) end)
end)

Tabs.Perf:AddToggle("HideUI", {
    Title = "Hide Game UI",
    Default = false
}):OnChanged(function(v)
    for _, g in pairs(player.PlayerGui:GetChildren()) do
        if g.Name ~= "YueBlackScreen" and g:IsA("ScreenGui") then
            pcall(function() g.Enabled = not v end)
        end
    end
end)

Tabs.Perf:AddSection("FPS")
local FPSSlider = Tabs.Perf:AddSlider("MaxFPS", {
    Title = "Max FPS",
    Default = 60, Min = 30, Max = 240, Rounding = 0,
})
Tabs.Perf:AddToggle("LockFPS", { Title = "Lock FPS", Default = false })

task.spawn(function()
    while true do
        if Options.LockFPS.Value then
            pcall(function()
                if setfpscap then setfpscap(Options.MaxFPS.Value)
                else game:GetService("RunService"):Set3dRenderingEnabled(Options.MaxFPS.Value > 0) end
            end)
        else
            pcall(function() if setfpscap then setfpscap(240) end end)
        end
        task.wait(1)
    end
end)

Tabs.Perf:AddSection("Graphics")
Tabs.Perf:AddButton({
    Title = "Kill Textures / Low Quality",
    Callback = function()
        pcall(function()
            for _, v in pairs(workspace:GetDescendants()) do
                if v:IsA("Texture") or v:IsA("Decal") then v.Transparency = 1 end
                if v:IsA("ParticleEmitter") or v:IsA("Trail") or v:IsA("Beam") or v:IsA("Smoke") or v:IsA("Fire") then v.Enabled = false end
                if v:IsA("MeshPart") or v:IsA("BasePart") then
                    v.Material = Enum.Material.SmoothPlastic
                    v.Reflectance = 0
                end
            end
            for _, v in pairs(game:GetService("Lighting"):GetChildren()) do
                if v:IsA("BlurEffect") or v:IsA("BloomEffect") or v:IsA("DepthOfFieldEffect") or v:IsA("SunRaysEffect") or v:IsA("Atmosphere") then
                    pcall(function() v.Enabled = false end)
                end
            end
            game:GetService("Lighting").GlobalShadows = false
            game:GetService("Lighting").FogEnd = 1e10
            settings().Rendering.QualityLevel = 1
        end)
        Fluent:Notify({ Title = "Yue Hub", Content = "Textures killed", Duration = 2 })
    end
})

-- ===== SERVER TAB =====
Tabs.Server:AddSection("Server")

local serverJobLabel = Tabs.Server:AddParagraph({
    Title = "Current Server",
    Content = "Job ID: "..tostring(game.JobId)
})

Tabs.Server:AddButton({
    Title = "Copy Current Job-ID",
    Callback = function()
        pcall(function() setclipboard(game.JobId) end)
        Fluent:Notify({ Title = "Yue Hub", Content = "Copied "..game.JobId:sub(1, 8).."...", Duration = 2 })
    end
})

Tabs.Server:AddInput("JoinJobId", {
    Title = "Join by Job-ID",
    Placeholder = "paste a Job-ID", Default = "", Numeric = false, Finished = true
})

Tabs.Server:AddButton({
    Title = "Join Server",
    Callback = function()
        local id = Options.JoinJobId.Value
        if id == "" then return end
        pcall(function() TeleportService:TeleportToPlaceInstance(game.PlaceId, id, player) end)
    end
})

Tabs.Server:AddButton({
    Title = "Hop to New Public Server",
    Callback = function()
        local HttpGet = game.HttpGet
        task.spawn(function()
            local url = "https://games.roblox.com/v1/games/"..game.PlaceId.."/servers/Public?sortOrder=Asc&limit=100"
            local ok, data = pcall(function() return HttpService:JSONDecode(game:HttpGet(url)) end)
            if not ok or not data or not data.data then
                Fluent:Notify({ Title = "Yue Hub", Content = "Failed to fetch servers", Duration = 3 }); return
            end
            local candidates = {}
            for _, s in ipairs(data.data) do
                if s.playing and s.maxPlayers and s.playing < s.maxPlayers - 1 and s.id ~= game.JobId then
                    table.insert(candidates, s.id)
                end
            end
            if #candidates == 0 then
                Fluent:Notify({ Title = "Yue Hub", Content = "No candidate server", Duration = 3 }); return
            end
            local pick = candidates[math.random(1, #candidates)]
            pcall(function() TeleportService:TeleportToPlaceInstance(game.PlaceId, pick, player) end)
        end)
    end
})

Tabs.Server:AddButton({
    Title = "Rejoin Current Server",
    Callback = function()
        pcall(function() TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, player) end)
    end
})

Tabs.Server:AddSection("One Click Farms")
Tabs.Server:AddInput("GemsCap", {
    Title = "Keep At Least Gems",
    Default = "1000", Numeric = true, Finished = true
})
Tabs.Server:AddToggle("OneClickGemsFarm", {
    Title = "One Click Gems Farm",
    Description = "Spam summon on selected banner until gems hit cap",
    Default = false
})

task.spawn(function()
    while task.wait(rand(2, 4)) do
        if Options.OneClickGemsFarm.Value and canFire("ocgf", 15) then
            local banner = resolveBanner and resolveBanner() or "EventClover"
            if banner ~= "" then
                invoke("buy_from_banner", banner, (Options.SummonCurrency and Options.SummonCurrency.Value or "gems").."10")
            end
        end
    end
end)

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

Fluent:Notify({ Title = "Yue Hub", Content = "Loaded. LeftControl to toggle.", Duration = 4 })

-- ===== LOGIC =====

local partyReceivedSignal = S2C:WaitForChild("party_invite_received")

partyReceivedSignal.OnClientEvent:Connect(function(...)
    local args = {...}
    local fromPlayer, fromName
    for _, a in ipairs(args) do
        if typeof(a) == "Instance" and a:IsA("Player") then
            fromPlayer, fromName = a, a.Name break
        elseif type(a) == "string" and Players:FindFirstChild(a) then
            fromPlayer, fromName = Players:FindFirstChild(a), a break
        elseif type(a) == "table" then
            for _, v in pairs(a) do
                if typeof(v) == "Instance" and v:IsA("Player") then fromPlayer, fromName = v, v.Name break end
                if type(v) == "string" and Players:FindFirstChild(v) then fromPlayer, fromName = Players:FindFirstChild(v), v break end
            end
        end
    end
    if not fromName then return end
    local mode = Options.AcceptFrom.Value
    local accept = false
    if mode == "All" then accept = true
    elseif mode == "Friends" then
        if fromPlayer then accept = player:IsFriendsWith(fromPlayer.UserId) end
    elseif mode == "Picked" then
        for _, n in ipairs(CONFIG.PickedPlayers) do
            if n:lower() == fromName:lower() then accept = true break end
        end
    end
    if accept and canFire("accept", 10) then
        humanWait(0.6, 1.4)
        invoke("party_respond_invite", fromPlayer, true)
        Fluent:Notify({ Title = "Yue Hub", Content = "Accepted "..fromName, Duration = 3 })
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
    while task.wait(rand(30, 60)) do
        if Options.AutoClaimDaily.Value and canFire("claim_daily", 4) then
            invoke("claim_daily_reward")
        end
        if Options.AutoClaimBattlepass.Value and canFire("claim_bp", 4) then
            invoke("claim_battlepass_rewards")
        end
        if Options.AutoClaimLevel.Value and canFire("claim_lvl", 4) then
            invoke("claim_player_level_rewards")
        end
        if Options.AutoClaimQuests.Value and canFire("claim_q", 6) then
            invoke("request_claim_dailymission")
            invoke("request_claim_mission")
        end
    end
end)

task.spawn(function()
    while task.wait(rand(60, 120)) do
        if Options.AutoRedeem.Value and Options.CodeInput.Value ~= "" then
            for c in string.gmatch(Options.CodeInput.Value, "([^,%s]+)") do
                invoke("redeem_code", c)
                humanWait(1.2, 2.5)
            end
        end
    end
end)

pcall(function() SaveManager:LoadAutoloadConfig() end)
refreshPlayerList()
print("[Yue Hub] loaded")
