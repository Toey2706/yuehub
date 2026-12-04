local RS = game:GetService("ReplicatedStorage")

local ok, Fluent = pcall(function()
    return loadstring(game:HttpGet("https://github.com/dawid-scripts/Fluent/releases/latest/download/main.lua"))()
end)
if not ok or not Fluent then return end

local c2s = RS:WaitForChild("endpoints"):WaitForChild("client_to_server")
local count = #c2s:GetChildren()

local Window = Fluent:CreateWindow({
    Title = "YH",
    SubTitle = "B",
    TabWidth = 160,
    Size = UDim2.fromOffset(500, 400),
    Acrylic = true,
    Theme = "Dark",
    MinimizeKey = Enum.KeyCode.LeftControl
})

local Tab = Window:AddTab({ Title = "Main", Icon = "" })
Tab:AddParagraph({ Title = "endpoints found", Content = tostring(count) })

Fluent:Notify({ Title = "YH", Content = "loaded B", Duration = 2 })
