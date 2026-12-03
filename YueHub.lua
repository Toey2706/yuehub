local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")
local VirtualUser = game:GetService("VirtualUser")
local player = Players.LocalPlayer

if player.PlayerGui:FindFirstChild("YueHub") then player.PlayerGui.YueHub:Destroy() end
if player.PlayerGui:FindFirstChild("YueHubOpen") then player.PlayerGui.YueHubOpen:Destroy() end

local CONFIG = {
    PartyMode = "Join",
    JoinAndCreate = true,
    AcceptInviteFrom = "Picked",
    PickedPlayers = {},
    RegroupOnDisconnect = true,
    RegroupWhen = "Leave Now",
    AutoInviteLoop = false,

    HostInviteFrom = "Picked",
    HostPlayers = 5,
    HostPlay = "Auto Join",
    HostAutoStart = true,
    HostStartAt = 6,

    AutoTakeMissions = false,
    AutoTakeNPCDaily = false,
    AutoClaimQuests = false,
    AutoClaimBattlepass = false,
    AutoClaimDaily = false,
    AutoClaimLevel = false,

    AntiAFK = true,
    AutoReconnect = true,
    AutoLoadAfterTP = false,

    AutoSellRarity = "None",
    KeepShiny = true,
    AutoSellUnits = false,

    WebhookURL = "",
    SendOnMatchEnd = false,
    SendOnDungeonChest = false,
    SendOnDailyQuests = false,
    PingUserID = "",
    PingOnSecret = false,

    SummonBanner = "Featured",
    PerSummon = "x10",
    KeepAtLeast = 0,
    UseTickets = true,
    StopOnMythic = false,
    AutoSummon = false,
    UnitsWanted = "None",
    OnFront = "Off",
    OnlyWithPity = false,

    CodeInput = "",
    AutoRedeem = false,

    GoldShopItems = "None",
    KeepGold = 0,
    AutoBuyGold = false,

    GamblerShopItems = "None",
    GamblerKeepAtLeast = 0,
    AutoBuyGambler = true,

    CapsulesToOpen = "None",
    AutoOpenCapsules = false,
}

local C = {
    bg = Color3.fromRGB(15, 20, 25),
    header = Color3.fromRGB(21, 27, 36),
    sidebar = Color3.fromRGB(11, 15, 21),
    card = Color3.fromRGB(21, 27, 36),
    cardDeep = Color3.fromRGB(15, 20, 28),
    accent = Color3.fromRGB(59, 130, 246),
    off = Color3.fromRGB(55, 65, 81),
    text = Color3.fromRGB(229, 231, 235),
    textDim = Color3.fromRGB(107, 114, 128),
    textMid = Color3.fromRGB(156, 163, 175),
    border = Color3.fromRGB(31, 41, 55),
    knobOff = Color3.fromRGB(156, 163, 175),
    red = Color3.fromRGB(239, 68, 68),
    green = Color3.fromRGB(34, 197, 94),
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

local function corner(p, r) local c = Instance.new("UICorner", p) c.CornerRadius = UDim.new(0, r or 6) return c end
local function stroke(p, color, t) local s = Instance.new("UIStroke", p) s.Color = color or C.border s.Thickness = t or 1 return s end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "YueHub"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.IgnoreGuiInset = true
ScreenGui.Parent = player.PlayerGui

local Main = Instance.new("Frame", ScreenGui)
Main.Size = UDim2.new(0, 680, 0, 460)
Main.Position = UDim2.new(0.5, -340, 0.5, -230)
Main.BackgroundColor3 = C.bg
Main.BorderSizePixel = 0
Main.ClipsDescendants = true
corner(Main, 12)
stroke(Main, C.border, 1)

local Header = Instance.new("Frame", Main)
Header.Size = UDim2.new(1, 0, 0, 50)
Header.BackgroundColor3 = C.header
Header.BorderSizePixel = 0
corner(Header, 12)
local HFix = Instance.new("Frame", Header)
HFix.Size = UDim2.new(1, 0, 0, 12)
HFix.Position = UDim2.new(0, 0, 1, -12)
HFix.BackgroundColor3 = C.header
HFix.BorderSizePixel = 0
local HBorder = Instance.new("Frame", Header)
HBorder.Size = UDim2.new(1, 0, 0, 1)
HBorder.Position = UDim2.new(0, 0, 1, -1)
HBorder.BackgroundColor3 = C.border
HBorder.BorderSizePixel = 0

local Dot = Instance.new("Frame", Header)
Dot.Size = UDim2.new(0, 8, 0, 8)
Dot.Position = UDim2.new(0, 18, 0.5, -4)
Dot.BackgroundColor3 = C.accent
Dot.BorderSizePixel = 0
corner(Dot, 10)

local Title = Instance.new("TextLabel", Header)
Title.Size = UDim2.new(0, 100, 1, 0)
Title.Position = UDim2.new(0, 36, 0, 0)
Title.BackgroundTransparency = 1
Title.Text = "Yue Hub"
Title.TextColor3 = C.text
Title.TextSize = 15
Title.Font = Enum.Font.GothamMedium
Title.TextXAlignment = Enum.TextXAlignment.Left

local SubTitle = Instance.new("TextLabel", Header)
SubTitle.Size = UDim2.new(0, 200, 1, 0)
SubTitle.Position = UDim2.new(0, 108, 0, 0)
SubTitle.BackgroundTransparency = 1
SubTitle.Text = "/ Party"
SubTitle.TextColor3 = C.textDim
SubTitle.TextSize = 13
SubTitle.Font = Enum.Font.Gotham
SubTitle.TextXAlignment = Enum.TextXAlignment.Left

local function makeHeaderBtn(icon, xOffset)
    local btn = Instance.new("TextButton", Header)
    btn.Size = UDim2.new(0, 22, 0, 22)
    btn.Position = UDim2.new(1, xOffset, 0.5, -11)
    btn.BackgroundColor3 = C.border
    btn.Text = icon
    btn.TextColor3 = C.textDim
    btn.TextSize = 12
    btn.Font = Enum.Font.GothamBold
    btn.BorderSizePixel = 0
    corner(btn, 4)
    return btn
end
local MinBtn = makeHeaderBtn("—", -56)
local CloseBtn = makeHeaderBtn("X", -26)

local Body = Instance.new("Frame", Main)
Body.Size = UDim2.new(1, 0, 1, -74)
Body.Position = UDim2.new(0, 0, 0, 50)
Body.BackgroundTransparency = 1

local Sidebar = Instance.new("Frame", Body)
Sidebar.Size = UDim2.new(0, 150, 1, 0)
Sidebar.Position = UDim2.new(0, 0, 0, 0)
Sidebar.BackgroundColor3 = C.sidebar
Sidebar.BorderSizePixel = 0
Sidebar.ZIndex = 2
local SBorder = Instance.new("Frame", Sidebar)
SBorder.Size = UDim2.new(0, 1, 1, 0)
SBorder.Position = UDim2.new(1, -1, 0, 0)
SBorder.BackgroundColor3 = C.border
SBorder.BorderSizePixel = 0
SBorder.ZIndex = 3

local tabs = {}

local function makeTab(name, order, badge)
    local t = Instance.new("Frame", Sidebar)
    t.Size = UDim2.new(1, -16, 0, 36)
    t.Position = UDim2.new(0, 8, 0, 12 + (order - 1) * 40)
    t.BackgroundTransparency = 1
    t.ZIndex = 3

    local accent = Instance.new("Frame", t)
    accent.Size = UDim2.new(0, 2, 1, -10)
    accent.Position = UDim2.new(0, -2, 0, 5)
    accent.BackgroundColor3 = C.accent
    accent.BorderSizePixel = 0
    accent.Visible = false
    accent.ZIndex = 4

    local bg = Instance.new("Frame", t)
    bg.Size = UDim2.new(1, 0, 1, 0)
    bg.BackgroundColor3 = C.accent
    bg.BackgroundTransparency = 1
    bg.BorderSizePixel = 0
    bg.ZIndex = 3
    corner(bg, 6)

    local lbl = Instance.new("TextLabel", t)
    lbl.Size = UDim2.new(1, -20, 1, 0)
    lbl.Position = UDim2.new(0, 14, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = name
    lbl.TextColor3 = C.text
    lbl.TextSize = 13
    lbl.Font = Enum.Font.GothamMedium
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.ZIndex = 5

    if badge then
        local b = Instance.new("TextLabel", t)
        b.Size = UDim2.new(0, 22, 0, 16)
        b.Position = UDim2.new(1, -28, 0.5, -8)
        b.BackgroundColor3 = C.cardDeep
        b.Text = tostring(badge)
        b.TextColor3 = C.textMid
        b.TextSize = 10
        b.Font = Enum.Font.GothamBold
        b.BorderSizePixel = 0
        b.ZIndex = 5
        corner(b, 8)
    end

    local btn = Instance.new("TextButton", t)
    btn.Size = UDim2.new(1, 0, 1, 0)
    btn.BackgroundTransparency = 1
    btn.Text = ""
    btn.ZIndex = 6

    tabs[name] = {tab = t, accent = accent, bg = bg, lbl = lbl, btn = btn}
    return tabs[name]
end

makeTab("Party", 1)
makeTab("Misc", 2, 14)
makeTab("Settings", 3, 1)

local Content = Instance.new("Frame", Body)
Content.Size = UDim2.new(1, -150, 1, 0)
Content.Position = UDim2.new(0, 150, 0, 0)
Content.BackgroundTransparency = 1

local pages = {}
local function makePage(name)
    local p = Instance.new("Frame", Content)
    p.Name = name
    p.Size = UDim2.new(1, 0, 1, 0)
    p.BackgroundTransparency = 1
    p.Visible = false
    pages[name] = p
    return p
end

local PartyPage = makePage("Party")
PartyPage.Visible = true
local MiscPage = makePage("Misc")
local SettingsPage = makePage("Settings")

local function makeCard(parent, title, x, y, w, h)
    local card = Instance.new("Frame", parent)
    card.Position = UDim2.new(0, x, 0, y)
    card.Size = UDim2.new(0, w, 0, h)
    card.BackgroundColor3 = C.card
    card.BorderSizePixel = 0
    corner(card, 8)
    stroke(card, C.border, 1)
    if title then
        local titleLbl = Instance.new("TextLabel", card)
        titleLbl.Size = UDim2.new(1, -24, 0, 24)
        titleLbl.Position = UDim2.new(0, 12, 0, 10)
        titleLbl.BackgroundTransparency = 1
        titleLbl.Text = title
        titleLbl.TextColor3 = C.text
        titleLbl.TextSize = 13
        titleLbl.Font = Enum.Font.GothamBold
        titleLbl.TextXAlignment = Enum.TextXAlignment.Left
    end
    return card
end

local function makeRow(parent, label, yPos)
    local row = Instance.new("Frame", parent)
    row.Position = UDim2.new(0, 12, 0, yPos)
    row.Size = UDim2.new(1, -24, 0, 30)
    row.BackgroundTransparency = 1
    local lbl = Instance.new("TextLabel", row)
    lbl.Size = UDim2.new(0.5, 0, 1, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = label
    lbl.TextColor3 = C.textMid
    lbl.TextSize = 12
    lbl.Font = Enum.Font.Gotham
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    return row
end

local function makeToggleControl(row, key)
    local toggle = Instance.new("Frame", row)
    toggle.Size = UDim2.new(0, 32, 0, 18)
    toggle.Position = UDim2.new(1, -36, 0.5, -9)
    toggle.BackgroundColor3 = CONFIG[key] and C.accent or C.off
    toggle.BorderSizePixel = 0
    corner(toggle, 10)
    local knob = Instance.new("Frame", toggle)
    knob.Size = UDim2.new(0, 14, 0, 14)
    knob.Position = CONFIG[key] and UDim2.new(1, -16, 0, 2) or UDim2.new(0, 2, 0, 2)
    knob.BackgroundColor3 = CONFIG[key] and Color3.new(1, 1, 1) or C.knobOff
    knob.BorderSizePixel = 0
    corner(knob, 10)
    local btn = Instance.new("TextButton", row)
    btn.Size = UDim2.new(1, 0, 1, 0)
    btn.BackgroundTransparency = 1
    btn.Text = ""
    btn.MouseButton1Click:Connect(function()
        CONFIG[key] = not CONFIG[key]
        local bg = CONFIG[key] and C.accent or C.off
        local pos = CONFIG[key] and UDim2.new(1, -16, 0, 2) or UDim2.new(0, 2, 0, 2)
        local kc = CONFIG[key] and Color3.new(1, 1, 1) or C.knobOff
        TweenService:Create(toggle, TweenInfo.new(0.18), {BackgroundColor3 = bg}):Play()
        TweenService:Create(knob, TweenInfo.new(0.18), {Position = pos, BackgroundColor3 = kc}):Play()
    end)
end

local function makeDropdown(row, options, key)
    local dd = Instance.new("TextButton", row)
    dd.Size = UDim2.new(0, 140, 0, 26)
    dd.Position = UDim2.new(1, -144, 0.5, -13)
    dd.BackgroundColor3 = C.cardDeep
    dd.Text = ""
    dd.BorderSizePixel = 0
    dd.AutoButtonColor = false
    corner(dd, 6)
    stroke(dd, C.border, 1)
    local lbl = Instance.new("TextLabel", dd)
    lbl.Size = UDim2.new(1, -28, 1, 0)
    lbl.Position = UDim2.new(0, 10, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = tostring(CONFIG[key])
    lbl.TextColor3 = C.text
    lbl.TextSize = 12
    lbl.Font = Enum.Font.Gotham
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    local arrow = Instance.new("TextLabel", dd)
    arrow.Size = UDim2.new(0, 20, 1, 0)
    arrow.Position = UDim2.new(1, -24, 0, 0)
    arrow.BackgroundTransparency = 1
    arrow.Text = "v"
    arrow.TextColor3 = C.textDim
    arrow.TextSize = 11
    arrow.Font = Enum.Font.GothamBold
    local list
    dd.MouseButton1Click:Connect(function()
        if list then list:Destroy() list = nil return end
        list = Instance.new("Frame", ScreenGui)
        list.Size = UDim2.new(0, 140, 0, #options * 28)
        local absPos = dd.AbsolutePosition
        list.Position = UDim2.new(0, absPos.X, 0, absPos.Y + 28)
        list.BackgroundColor3 = C.cardDeep
        list.BorderSizePixel = 0
        list.ZIndex = 10
        corner(list, 6)
        stroke(list, C.border, 1)
        for i, opt in ipairs(options) do
            local item = Instance.new("TextButton", list)
            item.Size = UDim2.new(1, 0, 0, 28)
            item.Position = UDim2.new(0, 0, 0, (i-1)*28)
            item.BackgroundTransparency = 1
            item.Text = "  " .. tostring(opt)
            item.TextColor3 = C.text
            item.TextSize = 12
            item.Font = Enum.Font.Gotham
            item.TextXAlignment = Enum.TextXAlignment.Left
            item.ZIndex = 11
            item.MouseEnter:Connect(function() item.BackgroundTransparency = 0.7 item.BackgroundColor3 = C.accent end)
            item.MouseLeave:Connect(function() item.BackgroundTransparency = 1 end)
            item.MouseButton1Click:Connect(function()
                CONFIG[key] = opt
                lbl.Text = tostring(opt)
                list:Destroy() list = nil
            end)
        end
    end)
end

local function makeInputBox(row, placeholder, key)
    local box = Instance.new("TextBox", row)
    box.Size = UDim2.new(0, 140, 0, 26)
    box.Position = UDim2.new(1, -144, 0.5, -13)
    box.BackgroundColor3 = C.cardDeep
    box.Text = tostring(CONFIG[key] or "")
    box.PlaceholderText = placeholder
    box.TextColor3 = C.text
    box.PlaceholderColor3 = C.textDim
    box.TextSize = 11
    box.Font = Enum.Font.Gotham
    box.TextXAlignment = Enum.TextXAlignment.Left
    box.ClearTextOnFocus = false
    box.BorderSizePixel = 0
    corner(box, 6)
    stroke(box, C.border, 1)
    local padL = Instance.new("UIPadding", box)
    padL.PaddingLeft = UDim.new(0, 8)
    box.FocusLost:Connect(function() CONFIG[key] = box.Text end)
    return box
end

local function makeSegment(row, options, key)
    local seg = Instance.new("Frame", row)
    seg.Size = UDim2.new(0, 140, 0, 26)
    seg.Position = UDim2.new(1, -144, 0.5, -13)
    seg.BackgroundColor3 = C.cardDeep
    seg.BorderSizePixel = 0
    corner(seg, 6)
    stroke(seg, C.border, 1)
    local btns = {}
    local w = 1 / #options
    for i, opt in ipairs(options) do
        local b = Instance.new("TextButton", seg)
        b.Size = UDim2.new(w, -3, 1, -4)
        b.Position = UDim2.new((i-1)*w, (i==1 and 2 or 1), 0, 2)
        b.BackgroundColor3 = (CONFIG[key] == opt) and C.accent or C.card
        b.Text = tostring(opt)
        b.TextColor3 = (CONFIG[key] == opt) and Color3.new(1,1,1) or C.textDim
        b.TextSize = 11
        b.Font = Enum.Font.GothamMedium
        b.BorderSizePixel = 0
        b.AutoButtonColor = false
        corner(b, 4)
        btns[opt] = b
    end
    for opt, b in pairs(btns) do
        b.MouseButton1Click:Connect(function()
            CONFIG[key] = opt
            for o, bb in pairs(btns) do
                bb.BackgroundColor3 = (o == opt) and C.accent or C.card
                bb.TextColor3 = (o == opt) and Color3.new(1,1,1) or C.textDim
            end
        end)
    end
end

local function makeActionBtn(parent, text, color, x, y, w, h)
    local b = Instance.new("TextButton", parent)
    b.Position = UDim2.new(0, x, 0, y)
    b.Size = UDim2.new(0, w, 0, h)
    b.BackgroundColor3 = color or C.accent
    b.Text = text
    b.TextColor3 = Color3.new(1,1,1)
    b.TextSize = 12
    b.Font = Enum.Font.GothamMedium
    b.BorderSizePixel = 0
    b.AutoButtonColor = false
    corner(b, 6)
    return b
end

-- ===== PARTY PAGE =====
local PartyTabBar = Instance.new("Frame", PartyPage)
PartyTabBar.Size = UDim2.new(1, -24, 0, 36)
PartyTabBar.Position = UDim2.new(0, 12, 0, 12)
PartyTabBar.BackgroundColor3 = C.cardDeep
PartyTabBar.BorderSizePixel = 0
corner(PartyTabBar, 8)
stroke(PartyTabBar, C.border, 1)

local function makeSubTab(parent, name, order, total)
    local b = Instance.new("TextButton", parent)
    b.Size = UDim2.new(1/total, -4, 1, -6)
    b.Position = UDim2.new((order-1)/total, 2, 0, 3)
    b.BackgroundColor3 = C.card
    b.Text = name
    b.TextColor3 = C.text
    b.TextSize = 13
    b.Font = Enum.Font.GothamMedium
    b.BorderSizePixel = 0
    b.AutoButtonColor = false
    corner(b, 6)
    return b
end

local JoinSubTab = makeSubTab(PartyTabBar, "Join a Player", 1, 2)
local HostSubTab = makeSubTab(PartyTabBar, "Host a Party", 2, 2)
HostSubTab.BackgroundTransparency = 1
HostSubTab.TextColor3 = C.textDim

local PartyContent = Instance.new("Frame", PartyPage)
PartyContent.Size = UDim2.new(1, -24, 1, -60)
PartyContent.Position = UDim2.new(0, 12, 0, 60)
PartyContent.BackgroundTransparency = 1

local JoinView = Instance.new("Frame", PartyContent)
JoinView.Size = UDim2.new(1, 0, 1, 0)
JoinView.BackgroundTransparency = 1

local HostView = Instance.new("Frame", PartyContent)
HostView.Size = UDim2.new(1, 0, 1, 0)
HostView.BackgroundTransparency = 1
HostView.Visible = false

-- Settings card
local SettingsCardJ = makeCard(JoinView, "Settings", 0, 0, 290, 300)
makeToggleControl(makeRow(SettingsCardJ, "Join & Create", 44), "JoinAndCreate")
makeDropdown(makeRow(SettingsCardJ, "Accept From", 80), {"All", "Friends", "Picked"}, "AcceptInviteFrom")
makeToggleControl(makeRow(SettingsCardJ, "Regroup If DC", 116), "RegroupOnDisconnect")
makeDropdown(makeRow(SettingsCardJ, "When", 152), {"Leave Now", "After Match"}, "RegroupWhen")
makeToggleControl(makeRow(SettingsCardJ, "Auto Invite Picked", 188), "AutoInviteLoop")

local statusBox = Instance.new("Frame", SettingsCardJ)
statusBox.Position = UDim2.new(0, 12, 0, 230)
statusBox.Size = UDim2.new(1, -24, 0, 50)
statusBox.BackgroundColor3 = C.cardDeep
statusBox.BorderSizePixel = 0
corner(statusBox, 6)

local statusLbl = Instance.new("TextLabel", statusBox)
statusLbl.Size = UDim2.new(1, -16, 0, 16)
statusLbl.Position = UDim2.new(0, 8, 0, 6)
statusLbl.BackgroundTransparency = 1
statusLbl.Text = "Status"
statusLbl.TextColor3 = C.textDim
statusLbl.TextSize = 10
statusLbl.Font = Enum.Font.GothamBold
statusLbl.TextXAlignment = Enum.TextXAlignment.Left

local statusVal = Instance.new("TextLabel", statusBox)
statusVal.Size = UDim2.new(1, -16, 0, 20)
statusVal.Position = UDim2.new(0, 8, 0, 22)
statusVal.BackgroundTransparency = 1
statusVal.Text = "Idle"
statusVal.TextColor3 = C.text
statusVal.TextSize = 13
statusVal.Font = Enum.Font.GothamMedium
statusVal.TextXAlignment = Enum.TextXAlignment.Left

-- Player list card
local PlayerListCard = makeCard(JoinView, "Players In Server", 300, 0, 194, 300)
local pickedLbl = Instance.new("TextLabel", PlayerListCard)
pickedLbl.Size = UDim2.new(1, -24, 0, 18)
pickedLbl.Position = UDim2.new(0, 12, 0, 36)
pickedLbl.BackgroundTransparency = 1
pickedLbl.Text = "Picked (0) — click to toggle"
pickedLbl.TextColor3 = C.textDim
pickedLbl.TextSize = 10
pickedLbl.Font = Enum.Font.Gotham
pickedLbl.TextXAlignment = Enum.TextXAlignment.Left

local playerListScroll = Instance.new("ScrollingFrame", PlayerListCard)
playerListScroll.Size = UDim2.new(1, -24, 1, -70)
playerListScroll.Position = UDim2.new(0, 12, 0, 58)
playerListScroll.BackgroundTransparency = 1
playerListScroll.BorderSizePixel = 0
playerListScroll.ScrollBarThickness = 2
playerListScroll.ScrollBarImageColor3 = C.accent
playerListScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
playerListScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
local playerLayout = Instance.new("UIListLayout", playerListScroll)
playerLayout.Padding = UDim.new(0, 4)

local function isPicked(name)
    for _, n in ipairs(CONFIG.PickedPlayers) do
        if string.lower(n) == string.lower(name) then return true end
    end
    return false
end

local function togglePick(name)
    for i, n in ipairs(CONFIG.PickedPlayers) do
        if string.lower(n) == string.lower(name) then
            table.remove(CONFIG.PickedPlayers, i)
            return
        end
    end
    table.insert(CONFIG.PickedPlayers, name)
end

local playerRows = {}
local function refreshPlayerList()
    local seen = {}
    for _, p in pairs(Players:GetPlayers()) do
        if p == player then continue end
        seen[p.Name] = true
        if not playerRows[p.Name] then
            local row = Instance.new("Frame", playerListScroll)
            row.Size = UDim2.new(1, -6, 0, 32)
            row.BackgroundColor3 = C.cardDeep
            row.BorderSizePixel = 0
            corner(row, 6)

            local av = Instance.new("Frame", row)
            av.Size = UDim2.new(0, 22, 0, 22)
            av.Position = UDim2.new(0, 6, 0.5, -11)
            av.BackgroundColor3 = C.off
            av.BorderSizePixel = 0
            corner(av, 11)

            local initial = Instance.new("TextLabel", av)
            initial.Size = UDim2.new(1, 0, 1, 0)
            initial.BackgroundTransparency = 1
            initial.Text = string.upper(string.sub(p.Name, 1, 1))
            initial.TextColor3 = Color3.new(1,1,1)
            initial.TextSize = 11
            initial.Font = Enum.Font.GothamBold

            local nmLbl = Instance.new("TextLabel", row)
            nmLbl.Size = UDim2.new(1, -40, 1, 0)
            nmLbl.Position = UDim2.new(0, 34, 0, 0)
            nmLbl.BackgroundTransparency = 1
            nmLbl.Text = p.Name
            nmLbl.TextColor3 = C.text
            nmLbl.TextSize = 12
            nmLbl.Font = Enum.Font.Gotham
            nmLbl.TextXAlignment = Enum.TextXAlignment.Left
            nmLbl.TextTruncate = Enum.TextTruncate.AtEnd

            local btn = Instance.new("TextButton", row)
            btn.Size = UDim2.new(1, 0, 1, 0)
            btn.BackgroundTransparency = 1
            btn.Text = ""
            btn.AutoButtonColor = false

            playerRows[p.Name] = {row = row, av = av, btn = btn}
            btn.MouseButton1Click:Connect(function()
                togglePick(p.Name)
                playerRows[p.Name].av.BackgroundColor3 = isPicked(p.Name) and C.accent or C.off
                pickedLbl.Text = "Picked (" .. #CONFIG.PickedPlayers .. ") — click to toggle"
            end)
        end
        playerRows[p.Name].av.BackgroundColor3 = isPicked(p.Name) and C.accent or C.off
    end
    for name, pr in pairs(playerRows) do
        if not seen[name] then
            pr.row:Destroy()
            playerRows[name] = nil
        end
    end
    pickedLbl.Text = "Picked (" .. #CONFIG.PickedPlayers .. ") — click to toggle"
end

Players.PlayerAdded:Connect(function() task.wait(0.2) pcall(refreshPlayerList) end)
Players.PlayerRemoving:Connect(function() task.wait(0.2) pcall(refreshPlayerList) end)

-- Host view
local HostCard = makeCard(HostView, "Host a Party", 0, 0, 290, 300)
makeToggleControl(makeRow(HostCard, "Join & Create", 44), "JoinAndCreate")
makeDropdown(makeRow(HostCard, "Invite From", 80), {"All", "Friends", "Picked"}, "HostInviteFrom")
makeDropdown(makeRow(HostCard, "Players", 116), {1,2,3,4,5,6}, "HostPlayers")
makeDropdown(makeRow(HostCard, "Play", 152), {"Auto Join", "Manual"}, "HostPlay")
makeToggleControl(makeRow(HostCard, "Auto Start", 188), "HostAutoStart")
makeDropdown(makeRow(HostCard, "Start At", 224), {2,3,4,5,6}, "HostStartAt")

local HostStatusCard = makeCard(HostView, "Controls", 300, 0, 194, 300)
local startBtn = makeActionBtn(HostStatusCard, "Start Match", C.accent, 12, 44, 170, 32)
local stopBtn = makeActionBtn(HostStatusCard, "Stop", C.red, 12, 84, 170, 32)
local inviteAllBtn = makeActionBtn(HostStatusCard, "Invite Picked", C.accent, 12, 136, 170, 32)

-- ===== MISC PAGE =====
local MiscScroll = Instance.new("ScrollingFrame", MiscPage)
MiscScroll.Size = UDim2.new(1, 0, 1, 0)
MiscScroll.BackgroundTransparency = 1
MiscScroll.BorderSizePixel = 0
MiscScroll.ScrollBarThickness = 3
MiscScroll.ScrollBarImageColor3 = C.accent
MiscScroll.CanvasSize = UDim2.new(0, 0, 0, 1200)
local miscPad = Instance.new("UIPadding", MiscScroll)
miscPad.PaddingTop = UDim.new(0, 12)
miscPad.PaddingLeft = UDim.new(0, 12)
miscPad.PaddingRight = UDim.new(0, 12)

local QuestsCard = makeCard(MiscScroll, "Quests", 0, 0, 230, 240)
makeToggleControl(makeRow(QuestsCard, "Auto Take Missions", 44), "AutoTakeMissions")
makeToggleControl(makeRow(QuestsCard, "Auto NPC Daily", 76), "AutoTakeNPCDaily")
makeToggleControl(makeRow(QuestsCard, "Auto Claim Quests", 108), "AutoClaimQuests")
makeToggleControl(makeRow(QuestsCard, "Auto Battlepass", 140), "AutoClaimBattlepass")
makeToggleControl(makeRow(QuestsCard, "Auto Daily Reward", 172), "AutoClaimDaily")
makeToggleControl(makeRow(QuestsCard, "Auto Level Rewards", 204), "AutoClaimLevel")

local UtilityCard = makeCard(MiscScroll, "Utility", 240, 0, 230, 150)
makeToggleControl(makeRow(UtilityCard, "Anti AFK", 44), "AntiAFK")
makeToggleControl(makeRow(UtilityCard, "Auto Reconnect", 76), "AutoReconnect")
makeToggleControl(makeRow(UtilityCard, "Auto Load After TP", 108), "AutoLoadAfterTP")

local SellCard = makeCard(MiscScroll, "Auto Sell Units", 240, 160, 230, 150)
makeDropdown(makeRow(SellCard, "Rarities", 44), {"None", "Common", "Rare", "Epic", "Legendary"}, "AutoSellRarity")
makeToggleControl(makeRow(SellCard, "Keep Shiny", 80), "KeepShiny")
makeToggleControl(makeRow(SellCard, "Enable", 116), "AutoSellUnits")

local WebhookCard = makeCard(MiscScroll, "Webhook", 0, 250, 230, 280)
local whRow = makeRow(WebhookCard, "URL", 44)
makeInputBox(whRow, "discord.com/api/webhooks/...", "WebhookURL")
local testBtn = makeActionBtn(WebhookCard, "Test Webhook", C.accent, 12, 84, 206, 30)
makeToggleControl(makeRow(WebhookCard, "On Match End", 124), "SendOnMatchEnd")
makeToggleControl(makeRow(WebhookCard, "On Dungeon Chest", 156), "SendOnDungeonChest")
makeToggleControl(makeRow(WebhookCard, "On Daily Quests", 188), "SendOnDailyQuests")
local pingRow = makeRow(WebhookCard, "Ping User ID", 220)
makeInputBox(pingRow, "Discord user ID", "PingUserID")
makeToggleControl(makeRow(WebhookCard, "Ping On Secret", 252), "PingOnSecret")

local SummonCard = makeCard(MiscScroll, "Auto Summon", 240, 320, 230, 360)
makeDropdown(makeRow(SummonCard, "Banner", 44), {"Featured", "Standard", "Shiny"}, "SummonBanner")
makeSegment(makeRow(SummonCard, "Per Summon", 80), {"x1", "x10"}, "PerSummon")
makeInputBox(makeRow(SummonCard, "Keep At Least", 116), "0", "KeepAtLeast")
makeToggleControl(makeRow(SummonCard, "Use Tickets First", 152), "UseTickets")
makeToggleControl(makeRow(SummonCard, "Stop On Mythic", 188), "StopOnMythic")
makeToggleControl(makeRow(SummonCard, "Auto Summon", 220), "AutoSummon")
makeDropdown(makeRow(SummonCard, "Units Wanted", 256), {"None", "Mythic", "Secret"}, "UnitsWanted")
makeDropdown(makeRow(SummonCard, "On Front", 292), {"Off", "Stop", "Sell"}, "OnFront")
makeToggleControl(makeRow(SummonCard, "Only With Pity", 324), "OnlyWithPity")

local CodesCard = makeCard(MiscScroll, "Codes", 0, 540, 230, 180)
makeInputBox(makeRow(CodesCard, "Code", 44), "code or codes", "CodeInput")
local redeemBtn = makeActionBtn(CodesCard, "Redeem", C.accent, 12, 84, 97, 30)
local redeemAllBtn = makeActionBtn(CodesCard, "Redeem All", C.accent, 118, 84, 97, 30)
makeToggleControl(makeRow(CodesCard, "Auto Redeem All", 124), "AutoRedeem")

local GoldShopCard = makeCard(MiscScroll, "Auto Buy Gold Shop", 0, 730, 230, 170)
makeDropdown(makeRow(GoldShopCard, "Items", 44), {"None", "All", "Gems", "Tickets"}, "GoldShopItems")
makeInputBox(makeRow(GoldShopCard, "Keep Gold", 80), "0", "KeepGold")
makeToggleControl(makeRow(GoldShopCard, "Enable", 116), "AutoBuyGold")

local GamblerCard = makeCard(MiscScroll, "Auto Buy Gambler Shop", 240, 690, 230, 170)
makeDropdown(makeRow(GamblerCard, "Items", 44), {"None", "All", "Shiny"}, "GamblerShopItems")
makeInputBox(makeRow(GamblerCard, "Keep At Least", 80), "0", "GamblerKeepAtLeast")
makeToggleControl(makeRow(GamblerCard, "Enable", 116), "AutoBuyGambler")

local CapsulesCard = makeCard(MiscScroll, "Auto Open Capsules", 0, 910, 230, 130)
makeDropdown(makeRow(CapsulesCard, "Capsules", 44), {"None", "All", "Basic", "Premium"}, "CapsulesToOpen")
makeToggleControl(makeRow(CapsulesCard, "Enable", 80), "AutoOpenCapsules")

-- ===== SETTINGS PAGE =====
local setLbl = Instance.new("TextLabel", SettingsPage)
setLbl.Size = UDim2.new(1, -24, 0, 30)
setLbl.Position = UDim2.new(0, 12, 0, 12)
setLbl.BackgroundTransparency = 1
setLbl.Text = "Settings — coming in round 3"
setLbl.TextColor3 = C.textDim
setLbl.TextSize = 13
setLbl.Font = Enum.Font.Gotham
setLbl.TextXAlignment = Enum.TextXAlignment.Left

-- ===== FOOTER =====
local Footer = Instance.new("Frame", Main)
Footer.Size = UDim2.new(1, 0, 0, 24)
Footer.Position = UDim2.new(0, 0, 1, -24)
Footer.BackgroundColor3 = C.header
Footer.BorderSizePixel = 0
local footerBorder = Instance.new("Frame", Footer)
footerBorder.Size = UDim2.new(1, 0, 0, 1)
footerBorder.BackgroundColor3 = C.border
footerBorder.BorderSizePixel = 0
local footerLbl = Instance.new("TextLabel", Footer)
footerLbl.Size = UDim2.new(0.5, 0, 1, 0)
footerLbl.Position = UDim2.new(0, 12, 0, 0)
footerLbl.BackgroundTransparency = 1
footerLbl.Text = "Status: Idle"
footerLbl.TextColor3 = C.textDim
footerLbl.TextSize = 11
footerLbl.Font = Enum.Font.Gotham
footerLbl.TextXAlignment = Enum.TextXAlignment.Left
local keyLbl = Instance.new("TextLabel", Footer)
keyLbl.Size = UDim2.new(0.5, -12, 1, 0)
keyLbl.Position = UDim2.new(0.5, 0, 0, 0)
keyLbl.BackgroundTransparency = 1
keyLbl.Text = "LeftControl to hide"
keyLbl.TextColor3 = C.textDim
keyLbl.TextSize = 11
keyLbl.Font = Enum.Font.Gotham
keyLbl.TextXAlignment = Enum.TextXAlignment.Right

local function setStatus(txt)
    footerLbl.Text = "Status: " .. txt
    statusVal.Text = txt
end

-- ===== PAGE SWITCHING =====
local function setPage(name)
    for pName, p in pairs(pages) do p.Visible = (pName == name) end
    for tName, t in pairs(tabs) do
        if tName == name then
            t.accent.Visible = true
            t.bg.BackgroundTransparency = 0.85
            t.lbl.TextColor3 = C.text
            t.lbl.Font = Enum.Font.GothamMedium
        else
            t.accent.Visible = false
            t.bg.BackgroundTransparency = 1
            t.lbl.TextColor3 = C.textMid
            t.lbl.Font = Enum.Font.Gotham
        end
    end
    SubTitle.Text = "/ " .. name
end

for name, t in pairs(tabs) do
    t.btn.MouseButton1Click:Connect(function() setPage(name) end)
end
setPage("Party")

JoinSubTab.MouseButton1Click:Connect(function()
    JoinView.Visible = true
    HostView.Visible = false
    CONFIG.PartyMode = "Join"
    JoinSubTab.BackgroundColor3 = C.card
    JoinSubTab.BackgroundTransparency = 0
    JoinSubTab.TextColor3 = C.text
    HostSubTab.BackgroundTransparency = 1
    HostSubTab.TextColor3 = C.textDim
end)
HostSubTab.MouseButton1Click:Connect(function()
    JoinView.Visible = false
    HostView.Visible = true
    CONFIG.PartyMode = "Host"
    HostSubTab.BackgroundColor3 = C.card
    HostSubTab.BackgroundTransparency = 0
    HostSubTab.TextColor3 = C.text
    JoinSubTab.BackgroundTransparency = 1
    JoinSubTab.TextColor3 = C.textDim
end)

-- Drag
local dragging, dragStart, startPos
Header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = Main.Position
    end
end)
UIS.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        Main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)
UIS.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)

local minimized = false
MinBtn.MouseButton1Click:Connect(function()
    minimized = not minimized
    local goal = minimized and UDim2.new(0, 680, 0, 50) or UDim2.new(0, 680, 0, 460)
    TweenService:Create(Main, TweenInfo.new(0.22), {Size = goal}):Play()
    MinBtn.Text = minimized and "+" or "—"
end)

local openGui = Instance.new("ScreenGui")
openGui.Name = "YueHubOpen"
openGui.ResetOnSpawn = false
openGui.IgnoreGuiInset = true
openGui.Parent = player.PlayerGui
local OpenBtn = Instance.new("TextButton", openGui)
OpenBtn.Size = UDim2.new(0, 44, 0, 44)
OpenBtn.Position = UDim2.new(0, 16, 0, 16)
OpenBtn.BackgroundColor3 = C.accent
OpenBtn.Text = "Y"
OpenBtn.TextColor3 = Color3.new(1, 1, 1)
OpenBtn.TextSize = 18
OpenBtn.Font = Enum.Font.GothamBold
OpenBtn.BorderSizePixel = 0
OpenBtn.Visible = false
corner(OpenBtn, 50)

CloseBtn.MouseButton1Click:Connect(function()
    Main.Visible = false
    OpenBtn.Visible = true
end)
OpenBtn.MouseButton1Click:Connect(function()
    Main.Visible = true
    OpenBtn.Visible = false
end)
UIS.InputBegan:Connect(function(input, gp)
    if gp then return end
    if input.KeyCode == Enum.KeyCode.LeftControl then
        Main.Visible = not Main.Visible
        OpenBtn.Visible = not Main.Visible
    end
end)

-- ===== LOGIC =====

local function clickButton(btn)
    local signals = {"MouseButton1Click", "Activated", "MouseButton1Down", "MouseButton1Up"}
    for _, sigName in ipairs(signals) do
        pcall(function()
            local sig = btn[sigName]
            if sig and getconnections then
                for _, conn in pairs(getconnections(sig)) do
                    pcall(function() conn:Fire() end)
                    pcall(function() conn:Fire(Enum.UserInputType.MouseButton1) end)
                end
            end
        end)
        pcall(function()
            if firesignal and btn[sigName] then
                firesignal(btn[sigName])
            end
        end)
    end
end

local function findRemote(keywords)
    for _, r in pairs(RS:GetDescendants()) do
        if (r:IsA("RemoteEvent") or r:IsA("RemoteFunction")) then
            local nm = r.Name:lower()
            local match = true
            for _, kw in ipairs(keywords) do
                if not nm:find(kw) then match = false break end
            end
            if match then return r end
        end
    end
    return nil
end

local function findAllRemotes(keywords)
    local found = {}
    for _, r in pairs(RS:GetDescendants()) do
        if (r:IsA("RemoteEvent") or r:IsA("RemoteFunction")) then
            local nm = r.Name:lower()
            local match = true
            for _, kw in ipairs(keywords) do
                if not nm:find(kw) then match = false break end
            end
            if match then table.insert(found, r) end
        end
    end
    return found
end

-- Anti AFK
player.Idled:Connect(function()
    if not CONFIG.AntiAFK then return end
    pcall(function()
        VirtualUser:CaptureController()
        VirtualUser:ClickButton2(Vector2.new())
    end)
end)

-- Auto Reconnect
game:GetService("GuiService").ErrorMessageChanged:Connect(function(msg)
    if CONFIG.AutoReconnect and msg and msg ~= "" then
        task.wait(rand(2, 4))
        pcall(function() TeleportService:Teleport(game.PlaceId, player) end)
    end
end)

local function findPartyInviteGui()
    for _, gui in pairs(player.PlayerGui:GetDescendants()) do
        if (gui:IsA("Frame") or gui:IsA("ScrollingFrame")) then
            local txt = ""
            for _, lbl in pairs(gui:GetDescendants()) do
                if lbl:IsA("TextLabel") and lbl.Text and lbl.Text:lower():find("party invite") then
                    return gui.Parent
                end
            end
        end
    end
    return nil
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

local function clickInviteForName(targetName)
    local target = targetName:lower()
    local inviteBtns = {}
    for _, desc in pairs(player.PlayerGui:GetDescendants()) do
        if not (desc:IsA("TextButton") or desc:IsA("ImageButton")) then continue end
        local btnTxt = ""
        pcall(function()
            local tl = desc:FindFirstChildOfClass("TextLabel")
            btnTxt = (tl and tl.Text or (desc:IsA("TextButton") and desc.Text) or ""):lower()
        end)
        local nameMatch = (desc.Name or ""):lower():find("invite")
        if btnTxt:find("invite") or nameMatch then
            table.insert(inviteBtns, desc)
        end
    end
    print("[YueHub] found", #inviteBtns, "invite buttons; looking for", targetName)
    for _, desc in ipairs(inviteBtns) do
        local names = getAncestorNames(desc)
        print("[YueHub] button", desc:GetFullName(), "ancestors have names:", table.concat(names, ", "))
        for _, nm in ipairs(names) do
            local nmLow = nm:lower()
            if nmLow == target or nmLow:find(target, 1, true) or target:find(nmLow, 1, true) then
                print("[YueHub] MATCH! clicking invite for", nm)
                humanWait(0.4, 1.0)
                clickButton(desc)
                return true
            end
        end
    end
    print("[YueHub] no match found for", targetName)
    return false
end

local function inviteTarget(targetPlayer)
    if not canFire("send_invite_" .. targetPlayer.Name, 3) then return false end
    if clickInviteForName(targetPlayer.Name) then return true end
    local candidates = {}
    for _, kw in ipairs({"invite", "sendinvite", "partyinvite", "invitetoparty"}) do
        for _, r in ipairs(findAllRemotes({kw})) do
            table.insert(candidates, r)
        end
    end
    for _, r in ipairs(candidates) do
        pcall(function() r:FireServer(targetPlayer) end)
        pcall(function() r:FireServer(targetPlayer.Name) end)
        pcall(function() r:FireServer(targetPlayer.UserId) end)
    end
    return #candidates > 0
end

local function openPartyMenu()
    for _, gui in pairs(player.PlayerGui:GetDescendants()) do
        if not (gui:IsA("TextButton") or gui:IsA("ImageButton")) then continue end
        local txt = ""
        pcall(function()
            local tl = gui:FindFirstChildOfClass("TextLabel")
            txt = (tl and tl.Text or gui.Text or ""):lower()
        end)
        local nm = (gui.Name or ""):lower()
        if (txt:find("party") or nm:find("party")) and gui.Visible then
            local parent = gui.Parent
            if parent and parent:IsA("Frame") then
                clickButton(gui)
                return true
            end
        end
    end
    return false
end

inviteAllBtn.MouseButton1Click:Connect(function()
    task.spawn(function()
        if not findPartyInviteGui() then
            openPartyMenu()
            humanWait(0.8, 1.5)
        end
        local count = 0
        for _, name in ipairs(CONFIG.PickedPlayers) do
            local p = Players:FindFirstChild(name)
            if p then
                humanWait(0.6, 1.4)
                if inviteTarget(p) then count = count + 1 end
            end
        end
        setStatus("Invited " .. count .. " / " .. #CONFIG.PickedPlayers)
    end)
end)

local function autoInviteLoop()
    if not CONFIG.AutoInviteLoop then return end
    if #CONFIG.PickedPlayers == 0 then return end
    for _, name in ipairs(CONFIG.PickedPlayers) do
        local p = Players:FindFirstChild(name)
        if p then
            humanWait(1.5, 3.0)
            inviteTarget(p)
        end
    end
end

local function shouldAccept(fromName)
    if CONFIG.AcceptInviteFrom == "All" then return true end
    if CONFIG.AcceptInviteFrom == "Friends" then
        local p = Players:FindFirstChild(fromName)
        if p then return player:IsFriendsWith(p.UserId) end
        return false
    end
    if CONFIG.AcceptInviteFrom == "Picked" then return isPicked(fromName) end
    return false
end

local function scanInvites()
    for _, gui in pairs(player.PlayerGui:GetChildren()) do
        if gui == ScreenGui or gui == openGui then continue end
        if not (gui.Name:lower():find("party") or gui.Name:lower():find("invite") or gui.Name:lower():find("notif")) then continue end
        for _, desc in pairs(gui:GetDescendants()) do
            if not (desc:IsA("TextButton") or desc:IsA("ImageButton")) then continue end
            local txt = ""
            pcall(function()
                local tl = desc:FindFirstChildOfClass("TextLabel")
                txt = (tl and tl.Text or desc.Text or ""):lower()
            end)
            if txt:find("accept") or txt:find("join invite") then
                local fromName = ""
                pcall(function()
                    for _, lbl in pairs(desc.Parent:GetDescendants()) do
                        if lbl:IsA("TextLabel") and Players:FindFirstChild(lbl.Text) then
                            fromName = lbl.Text
                            break
                        end
                    end
                end)
                if fromName == "" or shouldAccept(fromName) then
                    if canFire("accept_invite", 10) then
                        humanWait(0.6, 1.4)
                        clickButton(desc)
                        setStatus("Accepted invite from " .. (fromName ~= "" and fromName or "?"))
                    end
                end
            end
        end
    end
end

-- Quests
local function scanUIFor(gui, matchers)
    for _, desc in pairs(gui:GetDescendants()) do
        if (desc:IsA("TextButton") or desc:IsA("ImageButton")) then
            local txt = ""
            pcall(function()
                local tl = desc:FindFirstChildOfClass("TextLabel")
                txt = (tl and tl.Text or desc.Text or ""):lower()
            end)
            for _, m in ipairs(matchers) do
                if txt:find(m) then return desc end
            end
        end
    end
    return nil
end

local function claimScanner()
    local actions = {}
    if CONFIG.AutoClaimQuests then table.insert(actions, {match={"claim"}, gui="quest"}) end
    if CONFIG.AutoClaimBattlepass then table.insert(actions, {match={"claim"}, gui="battle"}) end
    if CONFIG.AutoClaimDaily then table.insert(actions, {match={"claim"}, gui="daily"}) end
    if CONFIG.AutoClaimLevel then table.insert(actions, {match={"claim"}, gui="level"}) end
    if CONFIG.AutoTakeMissions then table.insert(actions, {match={"take","accept"}, gui="mission"}) end
    if CONFIG.AutoTakeNPCDaily then table.insert(actions, {match={"take","accept"}, gui="npc"}) end
    for _, a in ipairs(actions) do
        for _, gui in pairs(player.PlayerGui:GetChildren()) do
            if gui == ScreenGui or gui == openGui then continue end
            if not gui.Name:lower():find(a.gui) then continue end
            local btn = scanUIFor(gui, a.match)
            if btn and canFire(a.gui, 15) then
                humanWait(0.8, 1.8)
                clickButton(btn)
            end
        end
    end
end

-- Redeem
local function redeemCode(code)
    if not code or code == "" then return end
    local r = findRemote({"redeem"}) or findRemote({"code"})
    if r and canFire("redeem", 8) then
        pcall(function() r:FireServer(code) end)
    end
end

redeemBtn.MouseButton1Click:Connect(function()
    redeemCode(CONFIG.CodeInput)
    setStatus("Code sent")
end)
redeemAllBtn.MouseButton1Click:Connect(function()
    for c in string.gmatch(CONFIG.CodeInput, "([^,%s]+)") do
        redeemCode(c)
        humanWait(1.2, 2.5)
    end
    setStatus("All codes sent")
end)

-- Webhook
local function sendWebhook(title, desc, color)
    if CONFIG.WebhookURL == "" then return end
    local req = (syn and syn.request) or (http and http.request) or http_request or request
    if not req then return end
    local content = CONFIG.PingUserID ~= "" and ("<@" .. CONFIG.PingUserID .. ">") or ""
    local body = {
        content = content,
        embeds = {{title = title, description = desc or "", color = color or 3447003, footer = {text = "Yue Hub"}}}
    }
    pcall(function()
        req({Url = CONFIG.WebhookURL, Method = "POST", Headers = {["Content-Type"] = "application/json"}, Body = HttpService:JSONEncode(body)})
    end)
end

testBtn.MouseButton1Click:Connect(function()
    sendWebhook("Test", "Webhook from Yue Hub works", 5763719)
    setStatus("Webhook sent")
end)

-- Summon / Sell / Shop / Capsules
local function tryAutoSummon()
    if not CONFIG.AutoSummon then return end
    if not canFire("summon", 12) then return end
    local r = findRemote({"summon"})
    if not r then return end
    local count = CONFIG.PerSummon == "x10" and 10 or 1
    pcall(function()
        humanWait(1.0, 2.8)
        r:FireServer(CONFIG.SummonBanner, count, CONFIG.UseTickets)
    end)
end

local function tryAutoSell()
    if not CONFIG.AutoSellUnits or CONFIG.AutoSellRarity == "None" then return end
    if not canFire("sell", 10) then return end
    local r = findRemote({"sell"})
    if not r then return end
    pcall(function()
        humanWait(0.8, 2.0)
        r:FireServer(CONFIG.AutoSellRarity, CONFIG.KeepShiny)
    end)
end

local function tryAutoBuyShop(shopType, itemsKey, enableKey)
    if not CONFIG[enableKey] or CONFIG[itemsKey] == "None" then return end
    if not canFire("buy_" .. shopType, 8) then return end
    local r = findRemote({"buy", shopType}) or findRemote({shopType, "purchase"})
    if not r then return end
    pcall(function()
        humanWait(1.0, 2.5)
        r:FireServer(CONFIG[itemsKey])
    end)
end

local function tryOpenCapsules()
    if not CONFIG.AutoOpenCapsules or CONFIG.CapsulesToOpen == "None" then return end
    if not canFire("capsule", 10) then return end
    local r = findRemote({"capsule", "open"})
    if not r then return end
    pcall(function()
        humanWait(0.8, 1.8)
        r:FireServer(CONFIG.CapsulesToOpen)
    end)
end

startBtn.MouseButton1Click:Connect(function()
    local r = findRemote({"start"}) or findRemote({"begin"})
    if r and canFire("host_start", 5) then
        humanWait(0.5, 1.2)
        pcall(function() r:FireServer() end)
        setStatus("Match started")
    end
end)
stopBtn.MouseButton1Click:Connect(function()
    local r = findRemote({"leave"}) or findRemote({"stop"})
    if r and canFire("host_stop", 5) then
        humanWait(0.3, 0.9)
        pcall(function() r:FireServer() end)
        setStatus("Stopped")
    end
end)

-- Loops
task.spawn(function()
    while task.wait(rand(1.5, 3)) do
        if not Main.Parent then break end
        pcall(refreshPlayerList)
        pcall(scanInvites)
    end
end)

task.spawn(function()
    while task.wait(rand(8, 15)) do
        if not Main.Parent then break end
        pcall(autoInviteLoop)
    end
end)

task.spawn(function()
    while task.wait(rand(3, 6)) do
        if not Main.Parent then break end
        pcall(claimScanner)
    end
end)

task.spawn(function()
    while task.wait(rand(5, 10)) do
        if not Main.Parent then break end
        pcall(tryAutoSummon)
        pcall(tryAutoSell)
        pcall(tryOpenCapsules)
        pcall(function() tryAutoBuyShop("gold", "GoldShopItems", "AutoBuyGold") end)
        pcall(function() tryAutoBuyShop("gambler", "GamblerShopItems", "AutoBuyGambler") end)
    end
end)

task.spawn(function()
    while task.wait(rand(60, 120)) do
        if not Main.Parent then break end
        if CONFIG.AutoRedeem and CONFIG.CodeInput ~= "" then
            redeemCode(CONFIG.CodeInput)
        end
    end
end)

refreshPlayerList()
setStatus("Ready")
print("[Yue Hub] loaded")
