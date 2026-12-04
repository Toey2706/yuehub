-- game decompiler-dumper | run once | saves to gamedump/

if not decompile then warn("[DUMP] no decompile() in this executor"); return end
pcall(function() if makefolder then makefolder("gamedump") end end)

local Fluent = loadstring(game:HttpGet("https://github.com/dawid-scripts/Fluent/releases/latest/download/main.lua"))()
local Win = Fluent:CreateWindow({ Title="DUMP", SubTitle="decompiler", TabWidth=120, Size=UDim2.fromOffset(560,420), Acrylic=false, Theme="Dark", MinimizeKey=Enum.KeyCode.RightAlt })
local Tab = Win:AddTab({ Title="Status" })
local para = Tab:AddParagraph({ Title="progress", Content="scanning..." })
local function setp(s) pcall(function() para:SetDesc(s) end) print("[DUMP] "..s) end

local targets = {}
for _, s in ipairs(game:GetDescendants()) do
    if s:IsA("ModuleScript") or s:IsA("LocalScript") then
        targets[#targets+1] = s
    end
end
pcall(function()
    if getnilinstances then
        for _, s in ipairs(getnilinstances()) do
            if s:IsA("ModuleScript") or s:IsA("LocalScript") then targets[#targets+1] = s end
        end
    end
end)

setp("found "..#targets.." scripts, decompiling...")

local index = {}
local done, fail = 0, 0
task.spawn(function()
    for i, s in ipairs(targets) do
        local ok, src = pcall(decompile, s)
        if ok and src and #src > 0 then
            local path = "?"
            pcall(function() path = s:GetFullName() end)
            local safe = path:gsub("[^%w]", "_")
            pcall(function() writefile("gamedump/"..safe..".lua", "-- "..path.."\n"..src) end)
            for ep in src:gmatch("client_to_server[%.%[\"']+([%w_]+)") do
                index[ep] = index[ep] or {}
                index[ep][path] = true
            end
            for ep in src:gmatch("server_to_client[%.%[\"']+([%w_]+)") do
                index[ep] = index[ep] or {}
                index[ep][path] = true
            end
            done = done + 1
        else
            fail = fail + 1
        end
        if i % 20 == 0 then setp(("%d/%d done=%d fail=%d"):format(i,#targets,done,fail)) task.wait() end
    end

    local lines = {"=== ENDPOINT INDEX ==="}
    local keys = {}
    for k in pairs(index) do keys[#keys+1]=k end
    table.sort(keys)
    for _, k in ipairs(keys) do
        local files = {}
        for f in pairs(index[k]) do files[#files+1]=f end
        lines[#lines+1] = k.."  ->  "..table.concat(files, " | ")
    end
    local idx = table.concat(lines, "\n")
    pcall(function() writefile("gamedump/_INDEX.txt", idx) end)
    if setclipboard then pcall(setclipboard, idx) end
    setp(("DONE. %d scripts -> gamedump/  | %d endpoints indexed -> _INDEX.txt (clipboard)"):format(done, #keys))
    Fluent:Notify({ Title="DUMP DONE", Content=done.." scripts, "..#keys.." endpoints", Duration=8 })
end)
