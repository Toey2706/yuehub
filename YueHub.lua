local RS = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local ok, Fluent = pcall(function()
    return loadstring(game:HttpGet("https://github.com/dawid-scripts/Fluent/releases/latest/download/main.lua"))()
end)
if not ok or not Fluent then return end

local SaveManager = loadstring(game:HttpGet("https://raw.githubusercontent.com/dawid-scripts/Fluent/master/Addons/SaveManager.lua"))()
local InterfaceManager = loadstring(game:HttpGet("https://raw.githubusercontent.com/dawid-scripts/Fluent/master/Addons/InterfaceManager.lua"))()

local Window = Fluent:CreateWindow({
    Title = "YH",
    SubTitle = "E",
    TabWidth = 160,
    Size = UDim2.fromOffset(500, 400),
    Acrylic = true,
    Theme = "Dark",
    MinimizeKey = Enum.KeyCode.LeftControl
})

local Tab = Window:AddTab({ Title = "Main", Icon = "" })
Tab:AddParagraph({ Title = "build", Content = "E - SaveManager + GetDescendants scan" })

SaveManager:SetLibrary(Fluent)
InterfaceManager:SetLibrary(Fluent)
SaveManager:SetFolder("YueHub")
SaveManager:BuildConfigSection(Tab)
InterfaceManager:BuildInterfaceSection(Tab)

local scanCount = 0
for _, r in pairs(RS:GetDescendants()) do
    if r:IsA("RemoteEvent") or r:IsA("RemoteFunction") then
        scanCount = scanCount + 1
    end
end

Tab:AddParagraph({ Title = "scanned", Content = tostring(scanCount) .. " remotes" })

pcall(function() SaveManager:LoadAutoloadConfig() end)

Fluent:Notify({ Title = "YH", Content = "loaded E", Duration = 2 })
