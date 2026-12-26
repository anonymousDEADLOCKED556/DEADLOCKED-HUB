
--[[
    DEADLOCKED HUB
    Made from France ❤️ 🇫🇷
    
    Install as a LocalScript in StarterPlayerScripts.
]]

local Players = game:GetService("Players")
local TextService = game:GetService("TextService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- SETTINGS
local SCAN_INTERVAL = 0.12

-- Remove previous version
local oldGui = playerGui:FindFirstChild("DEADLOCKED_HUB_GUI")
if oldGui then
    oldGui:Destroy()
end

-- STATE
local detecting = false
local lastStates = setmetatable({}, {__mode = "k"})
local detectedText = ""

-- GUI CREATION
local gui = Instance.new("ScreenGui")
gui.Name = "DEADLOCKED_HUB_GUI"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 9999
gui.Parent = playerGui

local main = Instance.new("Frame")
main.Name = "Main"
main.Size = UDim2.new(0.88, 0, 0, 330)
main.Position = UDim2.new(0.5, 0, 0.5, 0)
main.AnchorPoint = Vector2.new(0.5, 0.5)
main.BackgroundColor3 = Color3.fromRGB(15, 15, 19)
main.BorderSizePixel = 0
main.Parent = gui

local sizeConstraint = Instance.new("UISizeConstraint")
sizeConstraint.MinSize = Vector2.new(260, 300)
sizeConstraint.MaxSize = Vector2.new(480, 360)
sizeConstraint.Parent = main

local mainCorner = Instance.new("UICorner")
mainCorner.CornerRadius = UDim.new(0, 12)
mainCorner.Parent = main

local mainStroke = Instance.new("UIStroke")
mainStroke.Color = Color3.fromRGB(180, 35, 45)
mainStroke.Thickness = 2
mainStroke.Parent = main

-- TITLE
local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -20, 0, 38)
title.Position = UDim2.new(0, 10, 0, 8)
title.BackgroundTransparency = 1
title.Text = "DEADLOCKED HUB"
title.TextColor3 = Color3.fromRGB(240, 240, 240)
title.Font = Enum.Font.GothamBlack
title.TextSize = 23
title.Parent = main

-- SUBTITLE
local subtitle = Instance.new("TextLabel")
subtitle.Size = UDim2.new(1, -20, 0, 20)
subtitle.Position = UDim2.new(0, 10, 0, 43)
subtitle.BackgroundTransparency = 1
subtitle.Text = "Made from France ❤️ 🇫🇷"
subtitle.TextColor3 = Color3.fromRGB(190, 190, 190)
subtitle.Font = Enum.Font.Gotham
subtitle.TextSize = 12
subtitle.Parent = main

-- DETECT BUTTON
local detectButton = Instance.new("TextButton")
detectButton.Size = UDim2.new(1, -30, 0, 42)
detectButton.Position = UDim2.new(0, 15, 0, 75)
detectButton.BackgroundColor3 = Color3.fromRGB(120, 25, 35)
detectButton.Text = "DETECT: OFF"
detectButton.TextColor3 = Color3.fromRGB(255, 255, 255)
detectButton.Font = Enum.Font.GothamBold
detectButton.TextSize = 17
detectButton.AutoButtonColor = true
detectButton.Parent = main

local buttonCorner = Instance.new("UICorner")
buttonCorner.CornerRadius = UDim.new(0, 8)
buttonCorner.Parent = detectButton

-- OUTPUT TITLE
local outputTitle = Instance.new("TextLabel")
outputTitle.Size = UDim2.new(1, -30, 0, 25)
outputTitle.Position = UDim2.new(0, 15, 0, 128)
outputTitle.BackgroundTransparency = 1
outputTitle.Text = "DETECTED CODE"
outputTitle.TextColor3 = Color3.fromRGB(230, 60, 70)
outputTitle.Font = Enum.Font.GothamBlack
outputTitle.TextSize = 16
outputTitle.TextXAlignment = Enum.TextXAlignment.Left
outputTitle.Parent = main

-- OUTPUT SCROLL FRAME
local outputFrame = Instance.new("ScrollingFrame")
outputFrame.Size = UDim2.new(1, -30, 0, 145)
outputFrame.Position = UDim2.new(0, 15, 0, 158)
outputFrame.BackgroundColor3 = Color3.fromRGB(25, 25, 30)
outputFrame.BorderSizePixel = 0
outputFrame.ScrollBarThickness = 4
outputFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
outputFrame.Parent = main

local outputCorner = Instance.new("UICorner")
outputCorner.CornerRadius = UDim.new(0, 7)
outputCorner.Parent = outputFrame

local outputLabel = Instance.new("TextLabel")
outputLabel.Size = UDim2.new(1, -12, 0, 40)
outputLabel.Position = UDim2.new(0, 6, 0, 6)
outputLabel.BackgroundTransparency = 1
outputLabel.Text = ""
outputLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
outputLabel.Font = Enum.Font.GothamBlack
outputLabel.TextSize = 30
outputLabel.TextWrapped = true
outputLabel.TextXAlignment = Enum.TextXAlignment.Left
outputLabel.TextYAlignment = Enum.TextYAlignment.Top
outputLabel.Parent = outputFrame

-- OUTPUT UPDATE
local function appendText(text)
    if not text or text:gsub("%s", "") == "" then
        return
    end

    detectedText = detectedText .. string.upper(text)
    outputLabel.Text = detectedText

    local availableWidth = math.max(outputFrame.AbsoluteSize.X - 18, 100)

    local bounds = TextService:GetTextSize(
        detectedText,
        outputLabel.TextSize,
        outputLabel.Font,
        Vector2.new(availableWidth, 100000)
    )

    outputLabel.Size = UDim2.new(1, -12, 0, bounds.Y + 12)
    outputFrame.CanvasSize = UDim2.new(0, 0, 0, bounds.Y + 20)

    task.defer(function()
        outputFrame.CanvasPosition = Vector2.new(
            0,
            math.max(0, outputFrame.AbsoluteCanvasSize.Y - outputFrame.AbsoluteSize.Y)
        )
    end)
end

-- CHECK IF AN OBJECT IS VISIBLE
local function isVisible(obj)
    if not obj.Visible then
        return false
    end

    local parent = obj.Parent

    while parent and parent ~= playerGui do
        if parent:IsA("GuiObject") and not parent.Visible then
            return false
        end

        if parent:IsA("ScreenGui") and not parent.Enabled then
            return false
        end

        parent = parent.Parent
    end

    return true
end

-- CHECK TOP-MIDDLE SCREEN AREA
local function isInTargetArea(obj)
    local camera = workspace.CurrentCamera
    if not camera then
        return false
    end

    local viewport = camera.ViewportSize
    local pos = obj.AbsolutePosition
    local size = obj.AbsoluteSize

    local centerX = pos.X + size.X / 2
    local centerY = pos.Y + size.Y / 2

    return centerX >= viewport.X * 0.25
        and centerX <= viewport.X * 0.75
        and centerY >= viewport.Y * 0.02
        and centerY <= viewport.Y * 0.35
end

local function isTextObject(obj)
    return obj:IsA("TextLabel")
        or obj:IsA("TextButton")
        or obj:IsA("TextBox")
end

local function isEligible(obj)
    if not isTextObject(obj) then
        return false
    end

    if obj:IsDescendantOf(gui) then
        return false
    end

    if not isVisible(obj) then
        return false
    end

    if obj.Text == "" then
        return false
    end

    return isInTargetArea(obj)
end

-- INITIAL BASELINE
local function initializeBaseline()
    table.clear(lastStates)

    for _, obj in ipairs(playerGui:GetDescendants()) do
        if isTextObject(obj) then
            lastStates[obj] = {
                text = obj.Text,
                active = isEligible(obj)
            }
        end
    end
end

-- SCAN FOR NEW TEXT
local function scan()
    for _, obj in ipairs(playerGui:GetDescendants()) do
        if isTextObject(obj) then
            local currentText = obj.Text
            local active = isEligible(obj)
            local previous = lastStates[obj]

            if active then
                if not previous then
                    appendText(currentText)

                elseif not previous.active or currentText ~= previous.text then
                    appendText(currentText)
                end
            end

            lastStates[obj] = {
                text = currentText,
                active = active
            }
        end
    end
end

-- TOGGLE DETECTION
detectButton.MouseButton1Click:Connect(function()
    detecting = not detecting

    if detecting then
        initializeBaseline()

        detectButton.Text = "DETECT: ON"
        detectButton.BackgroundColor3 = Color3.fromRGB(25, 125, 65)
    else
        detectButton.Text = "DETECT: OFF"
        detectButton.BackgroundColor3 = Color3.fromRGB(120, 25, 35)
    end
end)

-- MAIN LOOP
task.spawn(function()
    while gui.Parent do
        if detecting then
            scan()
        end

        task.wait(SCAN_INTERVAL)
    end
end)
