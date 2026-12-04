local RS = game:GetService("ReplicatedStorage")

local ok, Fluent = pcall(function()
    return loadstring(game:HttpGet("https://github.com/dawid-scripts/Fluent/releases/latest/download/main.lua"))()
end)
if not ok or not Fluent then return end

local Window = Fluent:CreateWindow({
    Title = "YH",
    SubTitle = "D",
    TabWidth = 160,
    Size = UDim2.fromOffset(500, 400),
    Acrylic = true,
    Theme = "Dark",
    MinimizeKey = Enum.KeyCode.LeftControl
})

local Tab = Window:AddTab({ Title = "Main", Icon = "" })
Tab:AddParagraph({ Title = "build", Content = "D - OnClientEvent connect" })

local c2s = RS:WaitForChild("endpoints"):WaitForChild("client_to_server")
local s2c = RS:WaitForChild("endpoints"):WaitForChild("server_to_client")

local partyInviteRemote = c2s:WaitForChild("party_invite")
local partyRespondRemote = c2s:WaitForChild("party_respond_invite")
local partyReceivedSignal = s2c:WaitForChild("party_invite_received")

partyReceivedSignal.OnClientEvent:Connect(function(...)
end)

Fluent:Notify({ Title = "YH", Content = "loaded D", Duration = 2 })
