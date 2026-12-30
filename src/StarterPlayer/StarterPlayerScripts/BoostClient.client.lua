local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer

local boostEvent = ReplicatedStorage
    :WaitForChild("Remotes")
    :WaitForChild("BoostAction")

local gui = Instance.new("ScreenGui")
gui.Name = "ModMenu"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

-- Open button

local open = Instance.new("TextButton")
open.Size = UDim2.fromOffset(120, 45)
open.Position = UDim2.new(1, -130, 0, 15)
open.Text = "MOD MENU"
open.TextScaled = true
open.BackgroundColor3 = Color3.fromRGB(95, 45, 160)
open.TextColor3 = Color3.new(1, 1, 1)
open.Parent = gui

-- Main panel

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0.9, 0, 0.75, 0)
frame.Position = UDim2.new(0.05, 0, 0.15, 0)
frame.BackgroundColor3 = Color3.fromRGB(30, 25, 42)
frame.Visible = false
frame.Parent = gui

local sizeLimit = Instance.new("UISizeConstraint")
sizeLimit.MaxSize = Vector2.new(420, 600)
sizeLimit.MinSize = Vector2.new(260, 300)
sizeLimit.Parent = frame

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -20, 0, 40)
title.Position = UDim2.fromOffset(10, 5)
title.Text = "ULTIMATE MOD MENU"
title.TextColor3 = Color3.new(1, 1, 1)
title.BackgroundTransparency = 1
title.TextScaled = true
title.Parent = frame

local scroll = Instance.new("ScrollingFrame")
scroll.Size = UDim2.new(1, -20, 1, -60)
scroll.Position = UDim2.fromOffset(10, 50)
scroll.BackgroundTransparency = 1
scroll.BorderSizePixel = 0
scroll.ScrollBarThickness = 6
scroll.CanvasSize = UDim2.fromOffset(0, 650)
scroll.Parent = frame

local function makeLabel(text, y)
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -10, 0, 30)
    label.Position = UDim2.fromOffset(5, y)
    label.BackgroundTransparency = 1
    label.Text = text
    label.TextColor3 = Color3.new(1, 1, 1)
    label.TextScaled = true
    label.Parent = scroll
    return label
end

-- Presets

makeLabel("PLAYER BOOST PRESETS", 5)

local presets = {
    "Normal",
    "Balanced",
    "Power",
    "Extreme",
    "Ultimate"
}

for i, preset in ipairs(presets) do
    local button = Instance.new("TextButton")
    button.Size = UDim2.new(1, -10, 0, 38)
    button.Position = UDim2.fromOffset(5, 40 + (i - 1) * 43)
    button.Text = preset
    button.TextScaled = true
    button.BackgroundColor3 = Color3.fromRGB(75, 55, 110)
    button.TextColor3 = Color3.new(1, 1, 1)
    button.Parent = scroll

    button.Activated:Connect(function()
        boostEvent:FireServer("SelectPreset", preset)
    end)
end

-- Admin controls

local adminLabel = makeLabel("ADMIN CUSTOM BOOSTS", 270)
adminLabel.Visible = false

local fields = {}
local stats = {
    "Damage",
    "Luck",
    "XP",
    "Gems",
    "Drops",
    "Speed"
}

for i, stat in ipairs(stats) do
    local input = Instance.new("TextBox")

    input.Size = UDim2.new(1, -10, 0, 35)
    input.Position = UDim2.fromOffset(
        5,
        305 + (i - 1) * 42
    )

    input.PlaceholderText = stat .. " multiplier"
    input.Text = "1"
    input.TextScaled = true
    input.ClearTextOnFocus = false
    input.Parent = scroll

    fields[stat] = input
    input.Visible = false
end

local apply = Instance.new("TextButton")
apply.Size = UDim2.new(1, -10, 0, 40)
apply.Position = UDim2.fromOffset(5, 565)
apply.Text = "APPLY ADMIN BOOSTS"
apply.TextScaled = true
apply.BackgroundColor3 = Color3.fromRGB(120, 65, 180)
apply.TextColor3 = Color3.new(1, 1, 1)
apply.Parent = scroll
apply.Visible = false

apply.Activated:Connect(function()
    local values = {}

    for stat, input in pairs(fields) do
        values[stat] = tonumber(input.Text)
    end

    boostEvent:FireServer("SetCustom", values)
end)

-- Receive server information

boostEvent.OnClientEvent:Connect(function(message, state)
    if message ~= "State" or type(state) ~= "table" then
        return
    end

    adminLabel.Visible = state.IsAdmin

    for _, input in pairs(fields) do
        input.Visible = state.IsAdmin
    end

    apply.Visible = state.IsAdmin

    if state.IsAdmin then
        for stat, input in pairs(fields) do
            input.Text = tostring(
                state.GlobalBoosts[stat] or 1
            )
        end
    end
end)

-- Open and close menu

open.Activated:Connect(function()
    frame.Visible = not frame.Visible

    if frame.Visible then
        boostEvent:FireServer("RequestState")
    end
end)

boostEvent:FireServer("RequestState")

print("MOD MENU client loaded!")
