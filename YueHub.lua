local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local TeleportService = game:GetService("TeleportService")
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
    HostInviteFrom = "Picked",
    HostPlayers = 5,
    HostPlay = "Auto Join",
    HostAutoStart = true,
    HostStartAt = 6,
}

local C = {
    bg = Color3.fromRGB(15, 20, 25),
    header = Color3.fromRGB(21, 27, 36),
    sidebar = Color3.fromRGB(11, 15, 21),
    card = Color3.fromRGB(21, 27, 36),
    cardDeep = Color3.fromRGB(15, 20, 28),
    accent = Color3.fromRGB(59, 130, 246),
    accentSoft = Color3.fromRGB(37, 99, 235),
    off = Color3.fromRGB(55, 65, 81),
    text = Color3.fromRGB(229, 231, 235),
    textDim = Color3.fromRGB(107, 114, 128),
    textMid = Color3.fromRGB(156, 163, 175),
    border = Color3.fromRGB(31, 41, 55),
    knobOff = Color3.fromRGB(156, 163, 175),
    red = Color3.fromRGB(239, 68, 68),
    green = Color3.fromRGB(34, 197, 94),
}

local function corner(p, r) local c = Instance.new("UICorner", p) c.CornerRadius = UDim.new(0, r or 6) return c end
local function stroke(p, color, t) local s = Instance.new("UIStroke", p) s.Color = color or C.border s.Thickness = t or 1 return s end
local function pad(p, all) local x = Instance.new("UIPadding", p) x.PaddingTop = UDim.new(0, all) x.PaddingBottom = UDim.new(0, all) x.PaddingLeft = UDim.new(0, all) x.PaddingRight = UDim.new(0, all) return x end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "YueHub"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.IgnoreGuiInset = true
ScreenGui.Parent = player.PlayerGui

local Main = Instance.new("Frame", ScreenGui)
Main.Size = UDim2.new(0, 620, 0, 440)
Main.Position = UDim2.new(0.5, -310, 0.5, -220)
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
Title.Size = UDim2.new(0, 240, 1, 0)
Title.Position = UDim2.new(0, 36, 0, 0)
Title.BackgroundTransparency = 1
Title.Text = "Yue Hub"
Title.TextColor3 = C.text
Title.TextSize = 15
Title.Font = Enum.Font.GothamMedium
Title.TextXAlignment = Enum.TextXAlignment.Left

local SubTitle = Instance.new("TextLabel", Header)
SubTitle.Size = UDim2.new(0, 200, 1, 0)
SubTitle.Position = UDim2.new(0, 110, 0, 0)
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
Body.Size = UDim2.new(1, 0, 1, -50)
Body.Position = UDim2.new(0, 0, 0, 50)
Body.BackgroundTransparency = 1

local Sidebar = Instance.new("Frame", Body)
Sidebar.Size = UDim2.new(0, 140, 1, 0)
Sidebar.BackgroundColor3 = C.sidebar
Sidebar.BorderSizePixel = 0

local SBorder = Instance.new("Frame", Sidebar)
SBorder.Size = UDim2.new(0, 1, 1, 0)
SBorder.Position = UDim2.new(1, -1, 0, 0)
SBorder.BackgroundColor3 = C.border
SBorder.BorderSizePixel = 0

local SPad = Instance.new("UIPadding", Sidebar)
SPad.PaddingTop = UDim.new(0, 12)
SPad.PaddingLeft = UDim.new(0, 8)
SPad.PaddingRight = UDim.new(0, 8)

local SLayout = Instance.new("UIListLayout", Sidebar)
SLayout.Padding = UDim.new(0, 4)
SLayout.SortOrder = Enum.SortOrder.LayoutOrder

local tabs = {}

local function makeTab(name, icon, order)
    local t = Instance.new("Frame", Sidebar)
    t.Size = UDim2.new(1, 0, 0, 34)
    t.BackgroundTransparency = 1
    t.LayoutOrder = order

    local accent = Instance.new("Frame", t)
    accent.Size = UDim2.new(0, 2, 1, -10)
    accent.Position = UDim2.new(0, 0, 0, 5)
    accent.BackgroundColor3 = C.accent
    accent.BorderSizePixel = 0
    accent.Visible = false

    local bg = Instance.new("Frame", t)
    bg.Size = UDim2.new(1, 0, 1, 0)
    bg.BackgroundColor3 = C.accent
    bg.BackgroundTransparency = 1
    bg.BorderSizePixel = 0
    corner(bg, 6)

    local ico = Instance.new("TextLabel", t)
    ico.Size = UDim2.new(0, 20, 0, 20)
    ico.Position = UDim2.new(0, 10, 0.5, -10)
    ico.BackgroundTransparency = 1
    ico.Text = icon
    ico.TextColor3 = C.textDim
    ico.TextSize = 14
    ico.Font = Enum.Font.GothamBold

    local lbl = Instance.new("TextLabel", t)
    lbl.Size = UDim2.new(1, -38, 1, 0)
    lbl.Position = UDim2.new(0, 36, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = name
    lbl.TextColor3 = C.textDim
    lbl.TextSize = 13
    lbl.Font = Enum.Font.Gotham
    lbl.TextXAlignment = Enum.TextXAlignment.Left

    local btn = Instance.new("TextButton", t)
    btn.Size = UDim2.new(1, 0, 1, 0)
    btn.BackgroundTransparency = 1
    btn.Text = ""

    tabs[name] = {tab = t, accent = accent, bg = bg, ico = ico, lbl = lbl, btn = btn}
    return tabs[name]
end

makeTab("Party", "👥", 1)
makeTab("Misc", "✦", 2)
makeTab("Settings", "⚙", 3)

local Content = Instance.new("Frame", Body)
Content.Size = UDim2.new(1, -140, 1, 0)
Content.Position = UDim2.new(0, 140, 0, 0)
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
    b.TextColor3 = C.textDim
    b.TextSize = 13
    b.Font = Enum.Font.GothamMedium
    b.BorderSizePixel = 0
    b.AutoButtonColor = false
    corner(b, 6)
    return b
end

local JoinTab = makeSubTab(PartyTabBar, "Party", 1, 2)
local HostTab = makeSubTab(PartyTabBar, "Join a Player", 2, 2)

JoinTab.BackgroundTransparency = 1
HostTab.BackgroundColor3 = C.card
HostTab.TextColor3 = C.text

local PartyContent = Instance.new("Frame", PartyPage)
PartyContent.Size = UDim2.new(1, -24, 1, -60)
PartyContent.Position = UDim2.new(0, 12, 0, 60)
PartyContent.BackgroundTransparency = 1

local JoinView = Instance.new("Frame", PartyContent)
JoinView.Size = UDim2.new(1, 0, 1, 0)
JoinView.BackgroundTransparency = 1
JoinView.Visible = true

local HostView = Instance.new("Frame", PartyContent)
HostView.Size = UDim2.new(1, 0, 1, 0)
HostView.BackgroundTransparency = 1
HostView.Visible = false

local function makeCard(parent, title, icon, x, y, w, h)
    local card = Instance.new("Frame", parent)
    card.Position = UDim2.new(0, x, 0, y)
    card.Size = UDim2.new(0, w, 0, h)
    card.BackgroundColor3 = C.card
    card.BorderSizePixel = 0
    corner(card, 8)
    stroke(card, C.border, 1)

    local titleLbl = Instance.new("TextLabel", card)
    titleLbl.Size = UDim2.new(1, -24, 0, 24)
    titleLbl.Position = UDim2.new(0, 12, 0, 10)
    titleLbl.BackgroundTransparency = 1
    titleLbl.Text = (icon and icon .. "  " or "") .. title
    titleLbl.TextColor3 = C.text
    titleLbl.TextSize = 13
    titleLbl.Font = Enum.Font.GothamBold
    titleLbl.TextXAlignment = Enum.TextXAlignment.Left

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
    arrow.Text = "▼"
    arrow.TextColor3 = C.textDim
    arrow.TextSize = 9
    arrow.Font = Enum.Font.Gotham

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

-- Join a Player card
local JoinCard = makeCard(JoinView, "Join a Player", "👤", 0, 0, 290, 320)

local r1 = makeRow(JoinCard, "Join & Create", 44)
makeToggleControl(r1, "JoinAndCreate")

local r2 = makeRow(JoinCard, "Mode", 80)
local modeSeg = Instance.new("Frame", r2)
modeSeg.Size = UDim2.new(0, 140, 0, 26)
modeSeg.Position = UDim2.new(1, -144, 0.5, -13)
modeSeg.BackgroundColor3 = C.cardDeep
modeSeg.BorderSizePixel = 0
corner(modeSeg, 6)
stroke(modeSeg, C.border, 1)

local hostB = Instance.new("TextButton", modeSeg)
hostB.Size = UDim2.new(0.5, -3, 1, -4)
hostB.Position = UDim2.new(0, 2, 0, 2)
hostB.BackgroundColor3 = C.card
hostB.Text = "Host"
hostB.TextColor3 = C.textDim
hostB.TextSize = 11
hostB.Font = Enum.Font.GothamMedium
hostB.BorderSizePixel = 0
hostB.AutoButtonColor = false
corner(hostB, 4)

local joinB = Instance.new("TextButton", modeSeg)
joinB.Size = UDim2.new(0.5, -3, 1, -4)
joinB.Position = UDim2.new(0.5, 1, 0, 2)
joinB.BackgroundColor3 = C.accent
joinB.Text = "Join"
joinB.TextColor3 = Color3.new(1,1,1)
joinB.TextSize = 11
joinB.Font = Enum.Font.GothamMedium
joinB.BorderSizePixel = 0
joinB.AutoButtonColor = false
corner(joinB, 4)

hostB.MouseButton1Click:Connect(function()
    CONFIG.PartyMode = "Host"
    joinB.BackgroundColor3 = C.card
    joinB.TextColor3 = C.textDim
    hostB.BackgroundColor3 = C.accent
    hostB.TextColor3 = Color3.new(1,1,1)
    JoinView.Visible = false
    HostView.Visible = true
end)
joinB.MouseButton1Click:Connect(function()
    CONFIG.PartyMode = "Join"
    hostB.BackgroundColor3 = C.card
    hostB.TextColor3 = C.textDim
    joinB.BackgroundColor3 = C.accent
    joinB.TextColor3 = Color3.new(1,1,1)
    HostView.Visible = false
    JoinView.Visible = true
end)

local r3 = makeRow(JoinCard, "Accept Invite From", 116)
makeDropdown(r3, {"All", "Friends", "Picked"}, "AcceptInviteFrom")

local r4 = makeRow(JoinCard, "Players", 152)
local playersBox = Instance.new("TextBox", r4)
playersBox.Size = UDim2.new(0, 140, 0, 26)
playersBox.Position = UDim2.new(1, -144, 0.5, -13)
playersBox.BackgroundColor3 = C.cardDeep
playersBox.Text = ""
playersBox.PlaceholderText = "name1, name2"
playersBox.TextColor3 = C.text
playersBox.PlaceholderColor3 = C.textDim
playersBox.TextSize = 11
playersBox.Font = Enum.Font.Gotham
playersBox.TextXAlignment = Enum.TextXAlignment.Left
playersBox.ClearTextOnFocus = false
playersBox.BorderSizePixel = 0
corner(playersBox, 6)
stroke(playersBox, C.border, 1)
local pbPad = Instance.new("UIPadding", playersBox)
pbPad.PaddingLeft = UDim.new(0, 8)

playersBox.FocusLost:Connect(function()
    CONFIG.PickedPlayers = {}
    for name in string.gmatch(playersBox.Text, "([^,]+)") do
        local n = name:gsub("^%s+", ""):gsub("%s+$", "")
        if n ~= "" then table.insert(CONFIG.PickedPlayers, n) end
    end
end)

local r5 = makeRow(JoinCard, "Regroup If Disconnect", 196)
makeToggleControl(r5, "RegroupOnDisconnect")

local r6 = makeRow(JoinCard, "When", 232)
makeDropdown(r6, {"Leave Now", "After Match"}, "RegroupWhen")

-- Status card (Join view)
local StatusCard = makeCard(JoinView, "Status", "✦", 300, 0, 274, 320)

local statusLbl = Instance.new("TextLabel", StatusCard)
statusLbl.Size = UDim2.new(1, -24, 0, 18)
statusLbl.Position = UDim2.new(0, 12, 0, 40)
statusLbl.BackgroundTransparency = 1
statusLbl.Text = "Not in a room"
statusLbl.TextColor3 = C.textDim
statusLbl.TextSize = 12
statusLbl.Font = Enum.Font.Gotham
statusLbl.TextXAlignment = Enum.TextXAlignment.Left

local inMatchBadge = Instance.new("Frame", StatusCard)
inMatchBadge.Size = UDim2.new(0, 70, 0, 20)
inMatchBadge.Position = UDim2.new(1, -82, 0, 39)
inMatchBadge.BackgroundColor3 = C.cardDeep
inMatchBadge.BorderSizePixel = 0
corner(inMatchBadge, 10)

local badgeDot = Instance.new("Frame", inMatchBadge)
badgeDot.Size = UDim2.new(0, 6, 0, 6)
badgeDot.Position = UDim2.new(0, 8, 0.5, -3)
badgeDot.BackgroundColor3 = C.green
badgeDot.BorderSizePixel = 0
corner(badgeDot, 10)

local badgeLbl = Instance.new("TextLabel", inMatchBadge)
badgeLbl.Size = UDim2.new(1, -20, 1, 0)
badgeLbl.Position = UDim2.new(0, 18, 0, 0)
badgeLbl.BackgroundTransparency = 1
badgeLbl.Text = "Idle"
badgeLbl.TextColor3 = C.textMid
badgeLbl.TextSize = 11
badgeLbl.Font = Enum.Font.Gotham
badgeLbl.TextXAlignment = Enum.TextXAlignment.Left

local picksLbl = Instance.new("TextLabel", StatusCard)
picksLbl.Size = UDim2.new(1, -24, 0, 18)
picksLbl.Position = UDim2.new(0, 12, 0, 72)
picksLbl.BackgroundTransparency = 1
picksLbl.Text = "Picked players (0)"
picksLbl.TextColor3 = C.textDim
picksLbl.TextSize = 11
picksLbl.Font = Enum.Font.GothamBold
picksLbl.TextXAlignment = Enum.TextXAlignment.Left

local picksFrame = Instance.new("ScrollingFrame", StatusCard)
picksFrame.Size = UDim2.new(1, -24, 1, -110)
picksFrame.Position = UDim2.new(0, 12, 0, 96)
picksFrame.BackgroundTransparency = 1
picksFrame.BorderSizePixel = 0
picksFrame.ScrollBarThickness = 2
picksFrame.ScrollBarImageColor3 = C.accent
picksFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
picksFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y

local picksLayout = Instance.new("UIListLayout", picksFrame)
picksLayout.Padding = UDim.new(0, 6)

local function refreshPicks()
    picksFrame:ClearAllChildren()
    picksLayout.Parent = picksFrame
    picksLbl.Text = "Picked players (" .. #CONFIG.PickedPlayers .. ")"
    for _, name in ipairs(CONFIG.PickedPlayers) do
        local row = Instance.new("Frame", picksFrame)
        row.Size = UDim2.new(1, -4, 0, 28)
        row.BackgroundColor3 = C.cardDeep
        row.BorderSizePixel = 0
        corner(row, 6)

        local av = Instance.new("Frame", row)
        av.Size = UDim2.new(0, 20, 0, 20)
        av.Position = UDim2.new(0, 6, 0.5, -10)
        av.BackgroundColor3 = C.accent
        av.BorderSizePixel = 0
        corner(av, 10)

        local initial = Instance.new("TextLabel", av)
        initial.Size = UDim2.new(1, 0, 1, 0)
        initial.BackgroundTransparency = 1
        initial.Text = string.upper(string.sub(name, 1, 1))
        initial.TextColor3 = Color3.new(1,1,1)
        initial.TextSize = 11
        initial.Font = Enum.Font.GothamBold

        local nmLbl = Instance.new("TextLabel", row)
        nmLbl.Size = UDim2.new(1, -40, 1, 0)
        nmLbl.Position = UDim2.new(0, 32, 0, 0)
        nmLbl.BackgroundTransparency = 1
        nmLbl.Text = name
        nmLbl.TextColor3 = C.text
        nmLbl.TextSize = 12
        nmLbl.Font = Enum.Font.Gotham
        nmLbl.TextXAlignment = Enum.TextXAlignment.Left

        local online = Players:FindFirstChild(name)
        local dot = Instance.new("Frame", row)
        dot.Size = UDim2.new(0, 6, 0, 6)
        dot.Position = UDim2.new(0, 22, 0, 6)
        dot.BackgroundColor3 = online and C.green or C.textDim
        dot.BorderSizePixel = 0
        corner(dot, 10)
    end
end

playersBox.FocusLost:Connect(refreshPicks)

-- Host view
local HostCard = makeCard(HostView, "Host a Party", "👑", 0, 0, 290, 320)

local h1 = makeRow(HostCard, "Join & Create", 44)
makeToggleControl(h1, "JoinAndCreate")

local h2 = makeRow(HostCard, "Mode", 80)
local hModeSeg = Instance.new("Frame", h2)
hModeSeg.Size = UDim2.new(0, 140, 0, 26)
hModeSeg.Position = UDim2.new(1, -144, 0.5, -13)
hModeSeg.BackgroundColor3 = C.cardDeep
hModeSeg.BorderSizePixel = 0
corner(hModeSeg, 6)
stroke(hModeSeg, C.border, 1)

local h_hostB = Instance.new("TextButton", hModeSeg)
h_hostB.Size = UDim2.new(0.5, -3, 1, -4)
h_hostB.Position = UDim2.new(0, 2, 0, 2)
h_hostB.BackgroundColor3 = C.accent
h_hostB.Text = "Host"
h_hostB.TextColor3 = Color3.new(1,1,1)
h_hostB.TextSize = 11
h_hostB.Font = Enum.Font.GothamMedium
h_hostB.BorderSizePixel = 0
h_hostB.AutoButtonColor = false
corner(h_hostB, 4)

local h_joinB = Instance.new("TextButton", hModeSeg)
h_joinB.Size = UDim2.new(0.5, -3, 1, -4)
h_joinB.Position = UDim2.new(0.5, 1, 0, 2)
h_joinB.BackgroundColor3 = C.card
h_joinB.Text = "Join"
h_joinB.TextColor3 = C.textDim
h_joinB.TextSize = 11
h_joinB.Font = Enum.Font.GothamMedium
h_joinB.BorderSizePixel = 0
h_joinB.AutoButtonColor = false
corner(h_joinB, 4)

h_hostB.MouseButton1Click:Connect(function()
    CONFIG.PartyMode = "Host"
    h_joinB.BackgroundColor3 = C.card
    h_joinB.TextColor3 = C.textDim
    h_hostB.BackgroundColor3 = C.accent
    h_hostB.TextColor3 = Color3.new(1,1,1)
end)
h_joinB.MouseButton1Click:Connect(function()
    CONFIG.PartyMode = "Join"
    hostB.BackgroundColor3 = C.card
    hostB.TextColor3 = C.textDim
    joinB.BackgroundColor3 = C.accent
    joinB.TextColor3 = Color3.new(1,1,1)
    HostView.Visible = false
    JoinView.Visible = true
end)

local h3 = makeRow(HostCard, "Invite", 116)
makeDropdown(h3, {"All", "Friends", "Picked"}, "HostInviteFrom")

local h4 = makeRow(HostCard, "Players", 152)
makeDropdown(h4, {1, 2, 3, 4, 5, 6}, "HostPlayers")

local h5 = makeRow(HostCard, "Play", 188)
makeDropdown(h5, {"Auto Join", "Manual"}, "HostPlay")

local h6 = makeRow(HostCard, "Auto Start", 224)
makeToggleControl(h6, "HostAutoStart")

local h7 = makeRow(HostCard, "Start At", 260)
makeDropdown(h7, {2, 3, 4, 5, 6}, "HostStartAt")

-- Host status card
local HostStatusCard = makeCard(HostView, "Status", "✦", 300, 0, 274, 320)

local hostStartBtn = Instance.new("TextButton", HostStatusCard)
hostStartBtn.Size = UDim2.new(1, -24, 0, 36)
hostStartBtn.Position = UDim2.new(0, 12, 0, 44)
hostStartBtn.BackgroundColor3 = C.accent
hostStartBtn.Text = "Start Match"
hostStartBtn.TextColor3 = Color3.new(1,1,1)
hostStartBtn.TextSize = 13
hostStartBtn.Font = Enum.Font.GothamMedium
hostStartBtn.BorderSizePixel = 0
hostStartBtn.AutoButtonColor = false
corner(hostStartBtn, 6)

local hostStopBtn = Instance.new("TextButton", HostStatusCard)
hostStopBtn.Size = UDim2.new(1, -24, 0, 36)
hostStopBtn.Position = UDim2.new(0, 12, 0, 88)
hostStopBtn.BackgroundColor3 = C.red
hostStopBtn.Text = "Stop"
hostStopBtn.TextColor3 = Color3.new(1,1,1)
hostStopBtn.TextSize = 13
hostStopBtn.Font = Enum.Font.GothamMedium
hostStopBtn.BorderSizePixel = 0
hostStopBtn.AutoButtonColor = false
corner(hostStopBtn, 6)

local hostStatusLbl = Instance.new("TextLabel", HostStatusCard)
hostStatusLbl.Size = UDim2.new(1, -24, 0, 18)
hostStatusLbl.Position = UDim2.new(0, 12, 0, 140)
hostStatusLbl.BackgroundTransparency = 1
hostStatusLbl.Text = "Status: Lobby"
hostStatusLbl.TextColor3 = C.textDim
hostStatusLbl.TextSize = 11
hostStatusLbl.Font = Enum.Font.Gotham
hostStatusLbl.TextXAlignment = Enum.TextXAlignment.Left

-- Status footer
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
keyLbl.Text = "RightShift to hide"
keyLbl.TextColor3 = C.textDim
keyLbl.TextSize = 11
keyLbl.Font = Enum.Font.Gotham
keyLbl.TextXAlignment = Enum.TextXAlignment.Right

-- Page switching
local function setPage(name)
    for pName, p in pairs(pages) do
        p.Visible = (pName == name)
    end
    for tName, t in pairs(tabs) do
        if tName == name then
            t.accent.Visible = true
            TweenService:Create(t.bg, TweenInfo.new(0.15), {BackgroundTransparency = 0.85}):Play()
            t.ico.TextColor3 = C.accent
            t.lbl.TextColor3 = C.text
            t.lbl.Font = Enum.Font.GothamMedium
        else
            t.accent.Visible = false
            TweenService:Create(t.bg, TweenInfo.new(0.15), {BackgroundTransparency = 1}):Play()
            t.ico.TextColor3 = C.textDim
            t.lbl.TextColor3 = C.textDim
            t.lbl.Font = Enum.Font.Gotham
        end
    end
    SubTitle.Text = "/ " .. name
end

for name, t in pairs(tabs) do
    t.btn.MouseButton1Click:Connect(function()
        if name == "Party" then setPage(name) end
    end)
end
setPage("Party")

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

-- Minimize
local minimized = false
MinBtn.MouseButton1Click:Connect(function()
    minimized = not minimized
    local goal = minimized and UDim2.new(0, 620, 0, 50) or UDim2.new(0, 620, 0, 440)
    TweenService:Create(Main, TweenInfo.new(0.22, Enum.EasingStyle.Quad), {Size = goal}):Play()
    MinBtn.Text = minimized and "+" or "—"
end)

-- Open button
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

keyLbl.Text = "LeftControl to hide"

-- Party logic
local function isPicked(name)
    for _, n in ipairs(CONFIG.PickedPlayers) do
        if string.lower(n) == string.lower(name) then return true end
    end
    return false
end

local function clickButton(btn)
    pcall(function()
        for _, conn in pairs(getconnections(btn.MouseButton1Click)) do conn:Fire() end
    end)
    pcall(function()
        for _, conn in pairs(getconnections(btn.Activated)) do conn:Fire() end
    end)
end

local function shouldAccept(fromName)
    if CONFIG.AcceptInviteFrom == "All" then return true end
    if CONFIG.AcceptInviteFrom == "Friends" then
        local p = Players:FindFirstChild(fromName)
        if p then return player:IsFriendsWith(p.UserId) end
        return false
    end
    if CONFIG.AcceptInviteFrom == "Picked" then
        return isPicked(fromName)
    end
    return false
end

local function scanInvites()
    for _, gui in pairs(player.PlayerGui:GetChildren()) do
        if gui == ScreenGui or gui == openGui then continue end
        if not gui.Name:lower():find("party") and not gui.Name:lower():find("invite") then continue end
        for _, desc in pairs(gui:GetDescendants()) do
            if not (desc:IsA("TextButton") or desc:IsA("ImageButton")) then continue end
            local txt = ""
            pcall(function()
                local tl = desc:FindFirstChildOfClass("TextLabel")
                txt = (tl and tl.Text or desc.Text or ""):lower()
            end)
            if txt:find("accept") or txt:find("join invite") then
                local parent = desc.Parent
                local fromName = ""
                pcall(function()
                    for _, lbl in pairs(parent:GetDescendants()) do
                        if lbl:IsA("TextLabel") and not lbl.Text:lower():find("accept") then
                            if Players:FindFirstChild(lbl.Text) then
                                fromName = lbl.Text
                                break
                            end
                        end
                    end
                end)
                if fromName == "" or shouldAccept(fromName) then
                    task.wait(0.2)
                    clickButton(desc)
                end
            end
        end
    end
end

local lastJobIds = {}
for _, n in ipairs(CONFIG.PickedPlayers) do lastJobIds[n] = nil end

local function followHost()
    if not CONFIG.RegroupOnDisconnect then return end
    if CONFIG.AcceptInviteFrom ~= "Picked" then return end
    if #CONFIG.PickedPlayers == 0 then return end

    for _, name in ipairs(CONFIG.PickedPlayers) do
        local p = Players:FindFirstChild(name)
        if not p then
            pcall(function()
                local success, errorMsg, placeId, jobId = pcall(function()
                    return TeleportService:GetPlayerPlaceInstanceAsync(p and p.UserId or 0)
                end)
            end)
        end
    end
end

task.spawn(function()
    while task.wait(2) do
        if not Main.Parent then break end
        pcall(scanInvites)
        pcall(refreshPicks)
    end
end)

player.PlayerGui.ChildAdded:Connect(function(child)
    if child.Name:lower():find("party") or child.Name:lower():find("invite") then
        task.wait(0.5)
        pcall(scanInvites)
    end
end)

refreshPicks()
print("[Yue Hub] loaded")
