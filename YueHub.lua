local Players = game:GetService("Players")
local plr = Players.LocalPlayer
local out = {}
table.insert(out, "=====YUEDEBUG=====")

for _, d in pairs(plr.PlayerGui:GetDescendants()) do
    if d:IsA("ImageButton") or d:IsA("TextButton") then
        local t = ""
        pcall(function()
            local tl = d:FindFirstChildOfClass("TextLabel")
            t = (tl and tl.Text or (d:IsA("TextButton") and d.Text) or "")
        end)
        if t:lower():find("invite") then
            table.insert(out, "YUEDEBUG_BTN: " .. d:GetFullName())
            table.insert(out, "YUEDEBUG_TXT: " .. t)
            local p = d.Parent and d.Parent.Parent
            if p then
                for _, lbl in pairs(p:GetDescendants()) do
                    if lbl:IsA("TextLabel") and lbl.Text ~= "" then
                        table.insert(out, "YUEDEBUG_LBL: " .. lbl.Text)
                    end
                end
            end
            table.insert(out, "YUEDEBUG_SEP: ---")
        end
    end
end

for _, r in pairs(game:GetService("ReplicatedStorage"):GetDescendants()) do
    if (r:IsA("RemoteEvent") or r:IsA("RemoteFunction")) and r.Name:lower():find("invite") then
        table.insert(out, "YUEDEBUG_REMOTE: " .. r:GetFullName())
    end
end

local text = table.concat(out, "\n")
print(text)
if setclipboard then setclipboard(text) end
