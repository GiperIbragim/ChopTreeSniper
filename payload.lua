-- language: Luau, file: payload.lua
-- Instant Market Sniper - Chop a Tree and Grow an Egg
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

local Config = {Enabled = true, MinPrice = 10, MaxPrice = 15, MinIncomeT = 1000, MaxIncomeT = 1000000, PollInterval = 0.05}
local SUFFIX = {K=1e3,M=1e6,B=1e9,T=1e12,Qa=1e15,Qi=1e18,Sx=1e21,Sp=1e24,Oc=1e27,No=1e30,Dc=1e33}

local function parseIncomeInT(str)
    if not str then return 0 end
    local clean = str:gsub("%s+", "")
    local numStr, suf = clean:match("([%d%.]+)(%a+)/s")
    if not numStr then return 0 end
    local mult = 1e12
    if suf then for k,v in pairs(SUFFIX) do if suf:lower() == k:lower() then mult = v break end end end
    return (tonumber(numStr) or 0) * mult / 1e12
end

local function parsePrice(str) return tonumber((str or ""):match("(%d+)")) or 0 end

local function isActive(btn)
    local t = (btn.Text or ""):lower()
    if t:find("sold") then return false end
    return btn.Active == true and btn.Visible == true
end

local function isBuyButton(obj)
    if not obj:IsA("TextButton") then return false end
    local t = obj.Text or ""
    return t:match("^P%s*%d+") ~= nil or t:lower():find("sold") ~= nil
end

local function getRow(btn)
    local p = btn.Parent
    for _ = 1, 3 do
        if p and p:IsA("GuiObject") and #p:GetChildren() >= 2 then return p end
        p = p and p.Parent
    end
    return btn.Parent
end

local function getIncome(row)
    if not row then return nil end
    for _, d in ipairs(row:GetDescendants()) do
        if d:IsA("TextLabel") and (d.Text or ""):find("/s") then return d.Text end
    end
end

local Logs = {}
local function addLog(msg)
    table.insert(Logs, 1, os.date("%H:%M:%S") .. "  " .. msg)
    if #Logs > 30 then table.remove(Logs) end
end

local function tryBuy(btn)
    if not Config.Enabled or not btn or not btn.Parent or not isActive(btn) then return end
    local price = parsePrice(btn.Text)
    if price < Config.MinPrice or price > Config.MaxPrice then return end
    local incT = parseIncomeInT(getIncome(getRow(btn)))
    if incT < Config.MinIncomeT or incT > Config.MaxIncomeT then return end
    addLog(string.format("BUY price=%d income=%.1fT", price, incT))
    pcall(function() btn:Activate() end)
    pcall(function() btn.MouseButton1Click:Fire() end)
end

PlayerGui.DescendantAdded:Connect(function(obj)
    if isBuyButton(obj) then task.defer(function() task.wait(); tryBuy(obj) end) end
end)

task.spawn(function()
    while true do
        if Config.Enabled then
            for _, obj in ipairs(PlayerGui:GetDescendants()) do
                if isBuyButton(obj) then tryBuy(obj) end
            end
        end
        task.wait(Config.PollInterval)
    end
end)

-- GUI без UICorner
if PlayerGui:FindFirstChild("MarketSniperGUI") then PlayerGui:FindFirstChild("MarketSniperGUI"):Destroy() end
local gui = Instance.new("ScreenGui")
gui.Name = "MarketSniperGUI"
gui.ResetOnSpawn = false
gui.Parent = PlayerGui

local main = Instance.new("Frame")
main.Size = UDim2.new(0, 360, 0, 460)
main.Position = UDim2.new(0.5, -180, 0.5, -230)
main.BackgroundColor3 = Color3.fromRGB(20, 20, 28)
main.Parent = gui

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 44)
title.BackgroundColor3 = Color3.fromRGB(28, 28, 40)
title.Text = "  Market Sniper"
title.TextColor3 = Color3.fromRGB(0, 255, 170)
title.Font = Enum.Font.GothamBold
title.TextSize = 18
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = main

local toggle = Instance.new("TextButton")
toggle.Size = UDim2.new(0, 70, 0, 32)
toggle.Position = UDim2.new(1, -86, 0, 58)
toggle.BackgroundColor3 = Color3.fromRGB(0, 180, 120)
toggle.Text = "ON"
toggle.TextColor3 = Color3.new(1, 1, 1)
toggle.Font = Enum.Font.GothamBold
toggle.Parent = main

toggle.MouseButton1Click:Connect(function()
    Config.Enabled = not Config.Enabled
    toggle.Text = Config.Enabled and "ON" or "OFF"
    toggle.BackgroundColor3 = Config.Enabled and Color3.fromRGB(0, 180, 120) or Color3.fromRGB(80, 80, 80)
end)

local logLabel = Instance.new("TextLabel")
logLabel.Size = UDim2.new(1, -32, 0, 120)
logLabel.Position = UDim2.new(0, 16, 0, 316)
logLabel.BackgroundTransparency = 1
logLabel.Text = ""
logLabel.TextColor3 = Color3.fromRGB(180, 220, 200)
logLabel.Font = Enum.Font.Code
logLabel.TextSize = 12
logLabel.TextWrapped = true
logLabel.Parent = main

task.spawn(function()
    while true do
        logLabel.Text = table.concat(Logs, "\n")
        task.wait(0.5)
    end
end)

addLog("Loaded. Ready.")
