-- language: Luau, file: payload.lua
-- Instant Market Sniper - Chop a Tree and Grow an Egg
-- Filter: price 10-15, income range (K/M/B/T/Qa/Qi/Sx/Sp/Oc/No/Dc)

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")
local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

local Config = {
    Enabled = true,
    MinPrice = 10,
    MaxPrice = 15,
    MinIncomeT = 1000,
    MaxIncomeT = 1000000,
    PollInterval = 0.05,
}

local SUFFIX = {
    K = 1e3, M = 1e6, B = 1e9, T = 1e12,
    Qa = 1e15, Qi = 1e18, Sx = 1e21, Sp = 1e24,
    Oc = 1e27, No = 1e30, Dc = 1e33,
}

local function parseIncomeInT(str)
    if not str then return 0 end
    local clean = str:gsub("%s+", "")
    local numStr, suf = clean:match("([%d%.]+)(%a+)/s")
    if not numStr then return 0 end
    local num = tonumber(numStr) or 0
    local mult = 1e12
    if suf then
        for k, v in pairs(SUFFIX) do
            if suf:lower() == k:lower() then mult = v; break end
        end
    end
    return (num * mult) / 1e12
end

local function parsePrice(str)
    if not str then return 0 end
    return tonumber(str:match("(%d+)")) or 0
end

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
        if d:IsA("TextLabel") then
            local t = d.Text or ""
            if t:find("/s") then return t end
        end
    end
end

local Logs = {}
local function addLog(msg)
    table.insert(Logs, 1, os.date("%H:%M:%S") .. "  " .. msg)
    if #Logs > 30 then table.remove(Logs) end
end

local function tryBuy(btn)
    if not Config.Enabled then return end
    if not btn or not btn.Parent or not isActive(btn) then return end

    local price = parsePrice(btn.Text)
    if price < Config.MinPrice or price > Config.MaxPrice then return end

    local incomeStr = getIncome(getRow(btn))
    local incomeT = parseIncomeInT(incomeStr)
    if incomeT < Config.MinIncomeT or incomeT > Config.MaxIncomeT then return end

    addLog(string.format("BUY  price=%d  income=%s (%.1fT)", price, incomeStr or "?", incomeT))
    pcall(function() btn:Activate() end)
    pcall(function() btn:MouseButton1Click:Fire() end)
end

PlayerGui.DescendantAdded:Connect(function(obj)
    if isBuyButton(obj) then
        task.defer(function() task.wait(); tryBuy(obj) end)
    end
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

-- ================= GUI =================
if CoreGui:FindFirstChild("MarketSniperGUI") then
    CoreGui:FindFirstChild("MarketSniperGUI"):Destroy()
end

local gui = Instance.new("ScreenGui")
gui.Name = "MarketSniperGUI"
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = CoreGui

local main = Instance.new("Frame")
main.Size = UDim2.new(0, 360, 0, 460)
main.Position = UDim2.new(0.5, -180, 0.5, -230)
main.BackgroundColor3 = Color3.fromRGB(20, 20, 28)
main.BorderSizePixel = 0
main.Parent = gui

local mainCorner = Instance.new("UICorner")
mainCorner.CornerRadius = UDim.new(0, 12)
mainCorner.Parent = main

local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(0, 255, 170)
stroke.Thickness = 1.5
stroke.Parent = main

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 44)
title.BackgroundColor3 = Color3.fromRGB(28, 28, 40)
title.Text = "  Market Sniper"
title.TextColor3 = Color3.fromRGB(0, 255, 170)
title.Font = Enum.Font.GothamBold
title.TextSize = 18
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = main

local titleCorner = Instance.new("UICorner")
titleCorner.CornerRadius = UDim.new(0, 12)
titleCorner.Parent = title

local close = Instance.new("TextButton")
close.Size = UDim2.new(0, 28, 0, 28)
close.Position = UDim2.new(1, -36, 0, 8)
close.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
close.Text = "X"
close.TextColor3 = Color3.new(1, 1, 1)
close.Font = Enum.Font.GothamBold
close.Parent = title

local closeCorner = Instance.new("UICorner")
closeCorner.CornerRadius = UDim.new(0, 6)
closeCorner.Parent = close

close.MouseButton1Click:Connect(function() gui:Destroy() end)

local toggle = Instance.new("TextButton")
toggle.Size = UDim2.new(0, 70, 0, 32)
toggle.Position = UDim2.new(1, -86, 0, 58)
toggle.BackgroundColor3 = Color3.fromRGB(0, 180, 120)
toggle.Text = "ON"
toggle.TextColor3 = Color3.new(1, 1, 1)
toggle.Font = Enum.Font.GothamBold
toggle.Parent = main

local toggleCorner = Instance.new("UICorner")
toggleCorner.CornerRadius = UDim.new(0, 6)
toggleCorner.Parent = toggle

toggle.MouseButton1Click:Connect(function()
    Config.Enabled = not Config.Enabled
    toggle.Text = Config.Enabled and "ON" or "OFF"
    toggle.BackgroundColor3 = Config.Enabled and Color3.fromRGB(0, 180, 120) or Color3.fromRGB(80, 80, 80)
    addLog(Config.Enabled and "Enabled" or "Disabled")
end)

local toggleLabel = Instance.new("TextLabel")
toggleLabel.Size = UDim2.new(0, 180, 0, 32)
toggleLabel.Position = UDim2.new(0, 16, 0, 58)
toggleLabel.BackgroundTransparency = 1
toggleLabel.Text = "Sniping"
toggleLabel.TextColor3 = Color3.fromRGB(230, 230, 230)
toggleLabel.Font = Enum.Font.Gotham
toggleLabel.TextSize = 14
toggleLabel.TextXAlignment = Enum.TextXAlignment.Left
toggleLabel.Parent = main

local function createSlider(y, labelText, minV, maxV, default, onChange)
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -32, 0, 20)
    label.Position = UDim2.new(0, 16, 0, y)
    label.BackgroundTransparency = 1
    label.Text = string.format("%s: %d", labelText, default)
    label.TextColor3 = Color3.fromRGB(200, 200, 200)
    label.Font = Enum.Font.Gotham
    label.TextSize = 13
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = main

    local bar = Instance.new("Frame")
    bar.Size = UDim2.new(1, -32, 0, 8)
    bar.Position = UDim2.new(0, 16, 0, y + 24)
    bar.BackgroundColor3 = Color3.fromRGB(50, 50, 65)
    bar.Parent = main

    local barCorner = Instance.new("UICorner")
    barCorner.CornerRadius = UDim.new(0, 4)
    barCorner.Parent = bar

    local fill = Instance.new("Frame")
    fill.Size = UDim2.new((default - minV) / (maxV - minV), 0, 1, 0)
    fill.BackgroundColor3 = Color3.fromRGB(0, 255, 170)
    fill.Parent = bar

    local fillCorner = Instance.new("UICorner")
    fillCorner.CornerRadius = UDim.new(0, 4)
    fillCorner.Parent = fill

    local dragging = false
    bar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then dragging = true end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            local pos = math.clamp((input.Position.X - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
            local value = math.floor(minV + (maxV - minV) * pos)
            fill.Size = UDim2.new(pos, 0, 1, 0)
            label.Text = string.format("%s: %d", labelText, value)
            onChange(value)
        end
    end)
end

createSlider(110, "Min price", 1, 100, Config.MinPrice, function(v) Config.MinPrice = v end)
createSlider(160, "Max price", 1, 100, Config.MaxPrice, function(v) Config.MaxPrice = v end)
createSlider(210, "Min income (T/s)", 1, 5000, Config.MinIncomeT, function(v) Config.MinIncomeT = v end)
createSlider(260, "Max income (T/s)", 1, 100000, Config.MaxIncomeT, function(v) Config.MaxIncomeT = v end)

local logFrame = Instance.new("Frame")
logFrame.Size = UDim2.new(1, -32, 0, 120)
logFrame.Position = UDim2.new(0, 16, 0, 316)
logFrame.BackgroundColor3 = Color3.fromRGB(15, 15, 22)
logFrame.Parent = main

local logCorner = Instance.new("UICorner")
logCorner.CornerRadius = UDim.new(0, 8)
logCorner.Parent = logFrame

local logLabel = Instance.new("TextLabel")
logLabel.Size = UDim2.new(1, -12, 1, -12)
logLabel.Position = UDim2.new(0, 6, 0, 6)
logLabel.BackgroundTransparency = 1
logLabel.Text = ""
logLabel.TextColor3 = Color3.fromRGB(180, 220, 200)
logLabel.Font = Enum.Font.Code
logLabel.TextSize = 12
logLabel.TextXAlignment = Enum.TextXAlignment.Left
logLabel.TextYAlignment = Enum.TextYAlignment.Top
logLabel.TextWrapped = true
logLabel.Parent = logFrame

task.spawn(function()
    while true do
        logLabel.Text = table.concat(Logs, "\n")
        task.wait(0.5)
    end
end)

addLog("Loaded. Ready.")
