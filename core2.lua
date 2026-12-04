-- AA core test | prove require-based framework
local RS = game:GetService("ReplicatedStorage")
local Fluent = loadstring(game:HttpGet("https://github.com/dawid-scripts/Fluent/releases/latest/download/main.lua"))()
local Win = Fluent:CreateWindow({ Title="AAcore", SubTitle="test", TabWidth=120, Size=UDim2.fromOffset(600,440), Acrylic=false, Theme="Dark", MinimizeKey=Enum.KeyCode.RightShift })
local Tab = Win:AddTab({ Title="Core" })
local info = Tab:AddParagraph({ Title="out", Content="press TEST" })
local function setinfo(s) pcall(function() info:SetDesc(s) end) print("[CORE] "..s) end
local function ck(t) local n=0 for _ in pairs(t) do n=n+1 end return n end

Tab:AddButton({ Title="TEST require framework", Callback=function()
    local L = {}
    local okLoader, Loader = pcall(function() return require(RS.src.Loader) end)
    L[#L+1] = "Loader require: "..tostring(okLoader)
    if not okLoader then setinfo(table.concat(L,"\n")) return end

    local okU, Units = pcall(function() return Loader.load_data(nil, "Units") end)
    L[#L+1] = "Units: "..tostring(okU).." count="..(okU and ck(Units) or "-")

    local okB, Banners = pcall(function() return Loader.load_data(nil, "Banners") end)
    local bn = {}
    if okB then for k in pairs(Banners) do bn[#bn+1]=tostring(k) end end
    L[#L+1] = "Banners: "..tostring(okB).." count="..(okB and #bn or "-")
    if okB then L[#L+1] = "  "..table.concat(bn, ", ") end

    local okEP, EP = pcall(function() return Loader.load_client_service(nil, "EndpointsClient") end)
    L[#L+1] = "EndpointsClient: "..tostring(okEP).." "..(okEP and type(EP) or "")
    if okEP and type(EP)=="table" then
        L[#L+1] = "  invoke_server fn: "..tostring(type(EP.invoke_server))
        local sess = EP.session
        L[#L+1] = "  session: "..tostring(sess ~= nil)
        if sess then
            local okOU, n = pcall(function() return ck(sess.collection.collection_profile_data.owned_units) end)
            L[#L+1] = "  owned_units: "..(okOU and tostring(n) or "nil")
        end
    end

    local okS, SS = pcall(function() return Loader.load_client_service(nil, "SummonServiceClient") end)
    L[#L+1] = "SummonServiceClient: "..tostring(okS).." "..(okS and type(SS) or "")
    local okUC, UC = pcall(function() return Loader.load_client_service(nil, "UnitCollectionServiceClient") end)
    L[#L+1] = "UnitCollectionServiceClient: "..tostring(okUC).." "..(okUC and type(UC) or "")
    setinfo(table.concat(L, "\n"))
end})
setinfo("ready")
