
--[[
    DEADLOCKED HUB v2.8
    Made from France ❤️ 🇫🇷

    Event-driven UI text detection
    Existing text ignored when detection starts
    Supports TextLabel, TextButton and TextBox
    Candidate generation: first 2, 3 and 4 words
]]

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

--==================================================
-- SETTINGS
--==================================================

local MAX_LOG_LINES = 80
local MAX_LOG_TEXT = 100
local OUTPUT_HEIGHT = 180

--==================================================
-- CLEAN OLD GUI
--==================================================

local old = playerGui:FindFirstChild("DEADLOCKED_HUB_GUI")
if old then
    old:Destroy()
end

--==================================================
-- STATE
--==================================================

local detecting = false
local knownObjects = {}
local processed = {}
local generated = {}
local logLines = {}
local logUpdateQueued = false

--==================================================
-- GUI
--==================================================

local gui = Instance.new("ScreenGui")
gui.Name = "DEADLOCKED_HUB_GUI"
gui.ResetOnSpawn = false
gui.DisplayOrder = 9999
gui.Parent = playerGui

local main = Instance.new("Frame")
main.Name = "Main"
main.Size = UDim2.fromOffset(245, 405)
main.Position = UDim2.new(0.5, -122, 0.5, -202)
main.BackgroundColor3 = Color3.fromRGB(17, 17, 22)
main.BorderSizePixel = 0
main.Parent = gui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 8)
corner.Parent = main

local outline = Instance.new("UIStroke")
outline.Color = Color3.fromRGB(180, 35, 45)
outline.Thickness = 1.5
outline.Parent = main

local header = Instance.new("Frame")
header.Size = UDim2.new(1, 0, 0, 34)
header.BackgroundColor3 = Color3.fromRGB(35, 20, 25)
header.BorderSizePixel = 0
header.Parent = main

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -12, 1, 0)
title.Position = UDim2.fromOffset(8, 0)
title.BackgroundTransparency = 1
title.Text = "DEADLOCKED HUB v2.8"
title.TextColor3 = Color3.new(1, 1, 1)
title.Font = Enum.Font.GothamBlack
title.TextSize = 13
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = header

local subtitle = Instance.new("TextLabel")
subtitle.Size = UDim2.new(1, -12, 0, 20)
subtitle.Position = UDim2.fromOffset(6, 37)
subtitle.BackgroundTransparency = 1
subtitle.Text = "Made from France ❤️ 🇫🇷"
subtitle.TextColor3 = Color3.fromRGB(180, 180, 180)
subtitle.Font = Enum.Font.Gotham
subtitle.TextSize = 10
subtitle.Parent = main

local function makeButton(text, y, color)
    local button = Instance.new("TextButton")
    button.Size = UDim2.new(1, -16, 0, 29)
    button.Position = UDim2.fromOffset(8, y)
    button.BackgroundColor3 = color
    button.Text = text
    button.TextColor3 = Color3.new(1, 1, 1)
    button.Font = Enum.Font.GothamBold
    button.TextSize = 11
    button.Parent = main

    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 5)
    c.Parent = button

    return button
end

local detectButton = makeButton(
    "DETECT: OFF",
    61,
    Color3.fromRGB(125, 30, 40)
)

local status = Instance.new("TextLabel")
status.Size = UDim2.new(1, -16, 0, 34)
status.Position = UDim2.fromOffset(8, 96)
status.BackgroundTransparency = 1
status.Text = "Status: Waiting"
status.TextColor3 = Color3.fromRGB(220, 220, 220)
status.TextWrapped = true
status.Font = Enum.Font.Gotham
status.TextSize = 10
status.Parent = main

local outputTitle = Instance.new("TextLabel")
outputTitle.Size = UDim2.new(1, -16, 0, 18)
outputTitle.Position = UDim2.fromOffset(8, 135)
outputTitle.BackgroundTransparency = 1
outputTitle.Text = "DETECTION LOG"
outputTitle.TextColor3 = Color3.fromRGB(235, 65, 75)
outputTitle.Font = Enum.Font.GothamBlack
outputTitle.TextSize = 11
outputTitle.TextXAlignment = Enum.TextXAlignment.Left
outputTitle.Parent = main

local outputFrame = Instance.new("ScrollingFrame")
outputFrame.Size = UDim2.new(1, -16, 0, 190)
outputFrame.Position = UDim2.fromOffset(8, 156)
outputFrame.BackgroundColor3 = Color3.fromRGB(27, 27, 33)
outputFrame.BorderSizePixel = 0
outputFrame.ScrollBarThickness = 3
outputFrame.CanvasSize = UDim2.new()
outputFrame.Parent = main

local output = Instance.new("TextBox")
output.Size = UDim2.new(1, -10, 0, OUTPUT_HEIGHT)
output.Position = UDim2.fromOffset(5, 5)
output.BackgroundTransparency = 1
output.TextColor3 = Color3.new(1, 1, 1)
output.PlaceholderText = "Detection results appear here..."
output.Text = ""
output.TextWrapped = true
output.TextXAlignment = Enum.TextXAlignment.Left
output.TextYAlignment = Enum.TextYAlignment.Top
output.Font = Enum.Font.Code
output.TextSize = 10
output.MultiLine = true
output.ClearTextOnFocus = false
output.Parent = outputFrame

local clearButton = makeButton(
    "CLEAR LOG",
    356,
    Color3.fromRGB(85, 30, 35)
)

--==================================================
-- LOGGING (BOUNDED)
--==================================================

local function refreshLog()
    output.Text = table.concat(logLines, "\n")

    local height = math.max(
        OUTPUT_HEIGHT,
        output.TextBounds.Y + 15
    )

    output.Size = UDim2.new(1, -10, 0, height)
    outputFrame.CanvasSize = UDim2.fromOffset(0, height + 10)

    outputFrame.CanvasPosition = Vector2.new(
        0,
        math.max(
            0,
            outputFrame.AbsoluteCanvasSize.Y -
            outputFrame.AbsoluteSize.Y
        )
    )
end

local function log(message)
    table.insert(logLines, tostring(message))

    while #logLines > MAX_LOG_LINES do
        table.remove(logLines, 1)
    end

    if logUpdateQueued then
        return
    end

    logUpdateQueued = true

    task.defer(function()
        logUpdateQueued = false

        if gui.Parent then
            refreshLog()
        end
    end)
end

--==================================================
-- DRAG WINDOW
--==================================================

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

--==================================================
-- TEXT OBJECT HELPERS
--==================================================

local function isTextObject(obj)
    return obj:IsA("TextLabel")
        or obj:IsA("TextButton")
        or obj:IsA("TextBox")
end

local function isVisible(obj)
    if not obj.Visible or obj.Text == "" then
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

--==================================================
-- CANDIDATE GENERATION
--==================================================

local function generateCandidates(text)
    local words = {}

    for word in text:gmatch("%S+") do
        word = word:gsub("[^%w]", "")

        if word ~= "" then
            table.insert(words, word)
        end
    end

    local candidates = {}

    for count = 2, math.min(4, #words) do
        local candidate = ""

        for i = 1, count do
            candidate ..= words[i]
        end

        table.insert(candidates, string.upper(candidate))
    end

    return candidates
end

--==================================================
-- ANNOUNCEMENT PROCESSING
--==================================================

local function processAnnouncement(text)
    local cleaned = text:gsub("%s+", " "):match("^%s*(.-)%s*$")

    if not cleaned or cleaned == "" then
        return
    end

    if processed[cleaned] then
        return
    end

    processed[cleaned] = true

    log("[ANNOUNCEMENT] " .. string.sub(cleaned, 1, MAX_LOG_TEXT))

    local candidates = generateCandidates(cleaned)

    if #candidates == 0 then
        log("[INFO] Fewer than 2 words; no candidates")
        return
    end

    local key = table.concat(candidates, "|")

    if generated[key] then
        return
    end

    generated[key] = true

    for _, candidate in ipairs(candidates) do
        log("[CANDIDATE] " .. candidate)
    end
end

--==================================================
-- EVENT-DRIVEN TEXT REGISTRATION
--==================================================

local function registerTextObject(obj)
    if not isTextObject(obj) then
        return
    end

    if obj:IsDescendantOf(gui) then
        return
    end

    if knownObjects[obj] then
        return
    end

    -- Save the current value as baseline.
    knownObjects[obj] = obj.Text

    obj:GetPropertyChangedSignal("Text"):Connect(function()
        if not gui.Parent then
            return
        end

        local newText = obj.Text
        local oldText = knownObjects[obj]

        knownObjects[obj] = newText

        if not detecting then
            return
        end

        if oldText == newText then
            return
        end

        if not newText or newText:gsub("%s", "") == "" then
            return
        end

        if not obj:IsDescendantOf(playerGui) then
            return
        end

        if not isVisible(obj) then
            return
        end

        log("[DETECTED] " .. string.sub(newText, 1, MAX_LOG_TEXT))
        processAnnouncement(newText)
    end)

    obj.AncestryChanged:Connect(function()
        if not obj:IsDescendantOf(playerGui) then
            knownObjects[obj] = nil
        end
    end)
end

-- Register existing text objects once.
for _, obj in ipairs(playerGui:GetDescendants()) do
    registerTextObject(obj)
end

-- Register newly created objects as they appear.
playerGui.DescendantAdded:Connect(function(obj)
    registerTextObject(obj)
end)

--==================================================
-- DETECT BUTTON
--==================================================

detectButton.Activated:Connect(function()
    detecting = not detecting

    if detecting then
        -- One baseline refresh when detection starts.
        -- No continuous full-GUI scanning.
        for obj in pairs(knownObjects) do
            if obj.Parent and obj:IsDescendantOf(playerGui) then
                knownObjects[obj] = obj.Text
            end
        end

        table.clear(processed)
        table.clear(generated)

        detectButton.Text = "DETECT: ON"
        detectButton.BackgroundColor3 =
            Color3.fromRGB(25, 115, 65)

        status.Text = "Listening for new text changes..."

        log("[SYSTEM] Detection enabled")
        log("[SYSTEM] Existing text ignored")

    else
        detectButton.Text = "DETECT: OFF"
        detectButton.BackgroundColor3 =
            Color3.fromRGB(125, 30, 40)

        status.Text = "Detection stopped"

        log("[SYSTEM] Detection disabled")
    end
end)

--==================================================
-- CLEAR BUTTON
--==================================================

clearButton.Activated:Connect(function()
    table.clear(logLines)
    table.clear(processed)
    table.clear(generated)

    output.Text = ""
    output.Size = UDim2.new(1, -10, 0, OUTPUT_HEIGHT)
    outputFrame.CanvasSize = UDim2.fromOffset(0, OUTPUT_HEIGHT + 10)
    outputFrame.CanvasPosition = Vector2.new(0, 0)

    status.Text = "Log cleared"
end)

log("[SYSTEM] DEADLOCKED HUB v2.8 loaded")
log("[SYSTEM] Event-driven detection ready")
