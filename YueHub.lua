local ok, Fluent = pcall(function()
    return loadstring(game:HttpGet("https://github.com/dawid-scripts/Fluent/releases/latest/download/main.lua"))()
end)
if not ok or not Fluent then return end

local Window = Fluent:CreateWindow({
    Title = "YH",
    SubTitle = "t",
    TabWidth = 160,
    Size = UDim2.fromOffset(500, 400),
    Acrylic = true,
    Theme = "Dark",
    MinimizeKey = Enum.KeyCode.LeftControl
})

local Tab = Window:AddTab({ Title = "Main", Icon = "" })
Tab:AddParagraph({ Title = "hello", Content = "test build A" })

Fluent:Notify({ Title = "YH", Content = "loaded", Duration = 2 })
