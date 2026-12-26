
--[[
    DEADLOCKED HUB v2.1
    Made from France ❤️ 🇫🇷
    Compact Edition
]]

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TextService = game:GetService("TextService")

local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")

-- SETTINGS
local SCAN_INTERVAL = 0.15
local TEXT_SIZE = 12

-- CLEAN OLD GUI
local old = PlayerGui:FindFirstChild("DEADLOCKED_HUB_GUI")
if old then old:Destroy() end

-- STATE
local detecting = false
local minimized = false
local previous = {}

-- GUI
local gui = Instance.new("ScreenGui")
gui.Name = "DEADLOCKED_HUB_GUI"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 9999
gui.Parent = PlayerGui

-- MAIN WINDOW
local main = Instance.new("Frame")
main.Name = "Main"
main.Size = UDim2.fromOffset(240, 320)
main.Position = UDim2.new(0.5, -120, 0.5, -160)
main.BackgroundColor3 = Color3.fromRGB(17, 17, 22)
main.BorderSizePixel = 0
main.Parent = gui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 8)
corner.Parent = main

local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(180, 35, 45)
stroke.Thickness = 1.5
stroke.Parent = main

-- HEADER
local header = Instance.new("Frame")
header.Size = UDim2.new(1, 0, 0, 34)
header.BackgroundColor3 = Color3.fromRGB(28, 20, 23)
header.BorderSizePixel = 0
header.Parent = main

local headerCorner = Instance.new("UICorner")
headerCorner.CornerRadius = UDim.new(0, 8)
headerCorner.Parent = header

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -48, 1, 0)
title.Position = UDim2.fromOffset(9, 0)
title.BackgroundTransparency = 1
title.Text = "DEADLOCKED HUB"
title.TextColor3 = Color3.new(1, 1, 1)
title.Font = Enum.Font.GothamBlack
title.TextSize = 14
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = header

-- MINIMIZE BUTTON
local minimizeButton = Instance.new("TextButton")
minimizeButton.Size = UDim2.fromOffset(26, 24)
minimizeButton.Position = UDim2.new(1, -30, 0, 5)
minimizeButton.BackgroundColor3 = Color3.fromRGB(95, 30, 38)
minimizeButton.Text = "-"
minimizeButton.TextColor3 = Color3.new(1, 1, 1)
minimizeButton.Font = Enum.Font.GothamBold
minimizeButton.TextSize = 18
minimizeButton.Parent = header

local minCorner = Instance.new("UICorner")
minCorner.CornerRadius = UDim.new(0, 5)
minCorner.Parent = minimizeButton

-- SUBTITLE
local subtitle = Instance.new("TextLabel")
subtitle.Size = UDim2.new(1, -20, 0, 16)
subtitle.Position = UDim2.fromOffset(10, 38)
subtitle.BackgroundTransparency = 1
subtitle.Text = "Made from France ❤️ 🇫🇷"
subtitle.TextColor3 = Color3.fromRGB(180, 180, 180)
subtitle.Font = Enum.Font.Gotham
subtitle.TextSize = 10
subtitle.Parent = main

-- DETECT BUTTON
local detectButton = Instance.new("TextButton")
detectButton.Size = UDim2.new(1, -20, 0, 28)
detectButton.Position = UDim2.fromOffset(10, 60)
detectButton.BackgroundColor3 = Color3.fromRGB(125, 30, 40)
detectButton.Text = "DETECT: OFF"
detectButton.TextColor3 = Color3.new(1, 1, 1)
detectButton.Font = Enum.Font.GothamBold
detectButton.TextSize = 12
detectButton.Parent = main

local detectCorner = Instance.new("UICorner")
detectCorner.CornerRadius = UDim.new(0, 5)
detectCorner.Parent = detectButton

-- OUTPUT TITLE
local outputTitle = Instance.new("TextLabel")
outputTitle.Size = UDim2.new(1, -20, 0, 18)
outputTitle.Position = UDim2.fromOffset(10, 94)
outputTitle.BackgroundTransparency = 1
outputTitle.Text = "DETECTED CODE"
outputTitle.TextColor3 = Color3.fromRGB(235, 65, 75)
outputTitle.Font = Enum.Font.GothamBlack
outputTitle.TextSize = 12
outputTitle.TextXAlignment = Enum.TextXAlignment.Left
outputTitle.Parent = main

-- OUTPUT FRAME
local outputFrame = Instance.new("ScrollingFrame")
outputFrame.Size = UDim2.new(1, -20, 0, 145)
outputFrame.Position = UDim2.fromOffset(10, 116)
outputFrame.BackgroundColor3 = Color3.fromRGB(27, 27, 33)
outputFrame.BorderSizePixel = 0
outputFrame.ScrollBarThickness = 3
outputFrame.CanvasSize = UDim2.fromOffset(0, 145)
outputFrame.Parent = main

local outputCorner = Instance.new("UICorner")
outputCorner.CornerRadius = UDim.new(0, 6)
outputCorner.Parent = outputFrame

-- EDITABLE TEXT BOX
local outputBox = Instance.new("TextBox")
outputBox.Size = UDim2.new(1, -12, 0, 135)
outputBox.Position = UDim2.fromOffset(6, 5)
outputBox.BackgroundTransparency = 1
outputBox.Text = ""
outputBox.PlaceholderText = "Detected text appears here..."
outputBox.PlaceholderColor3 = Color3.fromRGB(130, 130, 140)
outputBox.TextColor3 = Color3.fromRGB(255, 255, 255)
outputBox.Font = Enum.Font.GothamBold
outputBox.TextSize = TEXT_SIZE
outputBox.TextWrapped = true
outputBox.TextXAlignment = Enum.TextXAlignment.Left
outputBox.TextYAlignment = Enum.TextYAlignment.Top
outputBox.ClearTextOnFocus = false
outputBox.MultiLine = true
outputBox.TextEditable = true
outputBox.Parent = outputFrame

-- CLEAR BUTTON
local clearButton = Instance.new("TextButton")
clearButton.Size = UDim2.new(1, -20, 0, 28)
clearButton.Position = UDim2.fromOffset(10, 270)
clearButton.BackgroundColor3 = Color3.fromRGB(85, 30, 35)
clearButton.Text = "CLEAR"
clearButton.TextColor3 = Color3.new(1, 1, 1)
clearButton.Font = Enum.Font.GothamBold
clearButton.TextSize = 12
clearButton.Parent = main

local clearCorner = Instance.new("UICorner")
clearCorner.CornerRadius = UDim.new(0, 5)
clearCorner.Parent = clearButton

clearButton.MouseButton1Click:Connect(function()
    outputBox.Text = ""
    outputFrame.CanvasPosition = Vector2.zero
end)

-- DRAG WINDOW: PC + MOBILE
local dragging = false
local dragStart
local startPosition

header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then

        dragging = true
        dragStart = input.Position
        startPosition = main.Position

        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and (
        input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch
    ) then
        local delta = input.Position - dragStart

        main.Position = UDim2.new(
            startPosition.X.Scale,
            startPosition.X.Offset + delta.X,
            startPosition.Y.Scale,
            startPosition.Y.Offset + delta.Y
        )
    end
end)

-- MINIMIZE / RESTORE
local preview = Instance.new("TextLabel")
preview.Size = UDim2.new(1, -20, 0, 18)
preview.Position = UDim2.fromOffset(10, 36)
preview.BackgroundTransparency = 1
preview.Text = ""
preview.TextColor3 = Color3.new(1, 1, 1)
preview.Font = Enum.Font.GothamBold
preview.TextSize = 10
preview.TextTruncate = Enum.TextTruncate.AtEnd
preview.TextXAlignment = Enum.TextXAlignment.Left
preview.Visible = false
preview.Parent = main

local function setMinimized(value)
    minimized = value

    subtitle.Visible = not value
    detectButton.Visible = not value
    outputTitle.Visible = not value
    outputFrame.Visible = not value
    clearButton.Visible = not value
    preview.Visible = value

    minimizeButton.Text = value and "+" or "-"

    main.Size = value
        and UDim2.fromOffset(240, 58)
        or UDim2.fromOffset(240, 320)

    preview.Text = string.sub(outputBox.Text, 1, 100)
end

minimizeButton.MouseButton1Click:Connect(function()
    setMinimized(not minimized)
end)

outputBox:GetPropertyChangedSignal("Text"):Connect(function()
    if minimized then
        preview.Text = string.sub(outputBox.Text, 1, 100)
    end
end)

-- ANNOUNCEMENT DETECTION
local keywords = {
    "announcement",
    "notification",
    "broadcast",
    "banner",
    "toast",
    "alert",
    "systemmessage",
    "system_message",
}

local function isTextObject(obj)
    return obj:IsA("TextLabel")
        or obj:IsA("TextButton")
        or obj:IsA("TextBox")
end

local function isAnnouncement(obj)
    local current = obj

    while current and current ~= PlayerGui do
        local name = string.lower(current.Name)

        for _, keyword in ipairs(keywords) do
            if string.find(name, keyword, 1, true) then
                return true
            end
        end

        current = current.Parent
    end

    return false
end

local function isVisible(obj)
    if not obj.Visible or obj.Text == "" then
        return false
    end

    local current = obj.Parent

    while current and current ~= PlayerGui do
        if current:IsA("GuiObject") and not current.Visible then
            return false
        end

        if current:IsA("ScreenGui") and not current.Enabled then
            return false
        end

        current = current.Parent
    end

    return true
end

local function isInTargetArea(obj)
    local camera = workspace.CurrentCamera
    if not camera then return false end

    local viewport = camera.ViewportSize
    local pos = obj.AbsolutePosition
    local size = obj.AbsoluteSize

    local centerX = pos.X + size.X / 2
    local centerY = pos.Y + size.Y / 2

    return centerX >= viewport.X * 0.20
        and centerX <= viewport.X * 0.80
        and centerY >= viewport.Y * 0.01
        and centerY <= viewport.Y * 0.40
end

local function eligible(obj)
    return isTextObject(obj)
        and not obj:IsDescendantOf(gui)
        and isVisible(obj)
        and isAnnouncement(obj)
        and isInTargetArea(obj)
end

-- APPEND TEXT WITHOUT SPACES
local function appendText(value)
    if not value or value:gsub("%s", "") == "" then
        return
    end

    outputBox.Text = outputBox.Text .. string.upper(value)

    task.defer(function()
        local width = math.max(outputFrame.AbsoluteSize.X - 14, 100)

        local bounds = TextService:GetTextSize(
            outputBox.Text .. " ",
            outputBox.TextSize,
            outputBox.Font,
            Vector2.new(width, 100000)
        )

        local height = math.max(135, bounds.Y + 10)

        outputBox.Size = UDim2.new(1, -12, 0, height)
        outputFrame.CanvasSize = UDim2.fromOffset(0, height + 10)

        outputFrame.CanvasPosition = Vector2.new(
            0,
            math.max(0, outputFrame.AbsoluteCanvasSize.Y - outputFrame.AbsoluteSize.Y)
        )
    end)
end

-- INITIAL BASELINE
local function initializeBaseline()
    table.clear(previous)

    for _, obj in ipairs(PlayerGui:GetDescendants()) do
        if isTextObject(obj) then
            previous[obj] = obj.Text
        end
    end
end

-- SCAN FOR NEW TEXT
local function scan()
    for _, obj in ipairs(PlayerGui:GetDescendants()) do
        if isTextObject(obj) then
            local currentText = obj.Text
            local oldText = previous[obj]

            if eligible(obj) then
                if oldText == nil then
                    appendText(currentText)
                elseif currentText ~= oldText then
                    appendText(currentText)
                end
            end

            previous[obj] = currentText
        end
    end
end

-- DETECT TOGGLE
detectButton.MouseButton1Click:Connect(function()
    detecting = not detecting

    if detecting then
        initializeBaseline()

        detectButton.Text = "DETECT: ON"
        detectButton.BackgroundColor3 = Color3.fromRGB(25, 115, 65)
    else
        detectButton.Text = "DETECT: OFF"
        detectButton.BackgroundColor3 = Color3.fromRGB(125, 30, 40)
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
