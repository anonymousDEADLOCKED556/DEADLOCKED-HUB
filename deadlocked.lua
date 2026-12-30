
--[[
    DEADLOCKED HUB v2.7
    Made from France ❤️ 🇫🇷
    upd

    Dynamic UI Discovery
    Visual Diagnostics
    Announcement Detection
    Candidate Generation
]]

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

--==================================================
-- SETTINGS
--==================================================

local SCAN_INTERVAL = 0.12

local REQUIRE_WHITE_TEXT = true
local REQUIRE_BLACK_OUTLINE = true

local COLOR_TOLERANCE = 0.12
local MAX_TEXT_TRANSPARENCY = 0.2
local MAX_STROKE_TRANSPARENCY = 0.5

local AREA_LEFT = 0.30
local AREA_RIGHT = 0.70
local AREA_TOP = 0.12
local AREA_BOTTOM = 0.52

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

local previous = {}
local diagnosticSeen = {}
local processed = {}
local generated = {}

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
title.Text = "DEADLOCKED HUB v2.7"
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
outputTitle.Text = "DISCOVERY LOG"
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
output.Size = UDim2.new(1, -10, 0, 180)
output.Position = UDim2.fromOffset(5, 5)
output.BackgroundTransparency = 1
output.TextColor3 = Color3.new(1, 1, 1)
output.PlaceholderText = "Discovery results appear here..."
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
-- LOGGING
--==================================================

local function log(message)
    output.Text ..= message .. "\n"

    task.defer(function()
        local height = math.max(
            180,
            output.TextBounds.Y + 20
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
-- VISUAL DIAGNOSTICS
--==================================================

local function closeColor(a, b)
    return math.abs(a.R - b.R) <= COLOR_TOLERANCE
        and math.abs(a.G - b.G) <= COLOR_TOLERANCE
        and math.abs(a.B - b.B) <= COLOR_TOLERANCE
end

local function visualMatch(obj)
    local whiteMatch = closeColor(
        obj.TextColor3,
        Color3.new(1, 1, 1)
    )

    local blackMatch = closeColor(
        obj.TextStrokeColor3,
        Color3.new(0, 0, 0)
    )

    local textVisible =
        obj.TextTransparency <= MAX_TEXT_TRANSPARENCY

    local outlineVisible =
        obj.TextStrokeTransparency <= MAX_STROKE_TRANSPARENCY

    local visual = true

    if REQUIRE_WHITE_TEXT and not whiteMatch then
        visual = false
    end

    if REQUIRE_BLACK_OUTLINE
        and (not blackMatch or not outlineVisible) then
        visual = false
    end

    if not textVisible then
        visual = false
    end

    return visual, whiteMatch, blackMatch,
        textVisible, outlineVisible
end

--==================================================
-- VISIBILITY
--==================================================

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
-- POSITION
--==================================================

local function inAnnouncementArea(obj)
    local camera = workspace.CurrentCamera

    if not camera then
        return false
    end

    local viewport = camera.ViewportSize

    if viewport.X <= 0 or viewport.Y <= 0 then
        return false
    end

    local pos = obj.AbsolutePosition
    local size = obj.AbsoluteSize

    local x = (pos.X + size.X / 2) / viewport.X
    local y = (pos.Y + size.Y / 2) / viewport.Y

    return x >= AREA_LEFT
        and x <= AREA_RIGHT
        and y >= AREA_TOP
        and y <= AREA_BOTTOM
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

local function processAnnouncement(text)
    local cleaned = text:gsub("%s+", " "):match("^%s*(.-)%s*$")

    if cleaned == "" then
        return
    end

    if processed[cleaned] then
        return
    end

    processed[cleaned] = true

    log("[ANNOUNCEMENT] " .. cleaned)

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
-- BASELINE
--==================================================

local function initializeBaseline()
    table.clear(previous)

    for _, obj in ipairs(playerGui:GetDescendants()) do
        if obj:IsA("TextLabel")
            or obj:IsA("TextButton")
            or obj:IsA("TextBox") then

            if not obj:IsDescendantOf(gui) then
                previous[obj] = obj.Text
            end
        end
    end
end

--==================================================
-- DIAGNOSTIC SCANNER
--==================================================

local function scanAnnouncements()
    local stats = {
        scanned = 0,
        visible = 0,
        visualFail = 0,
        positionFail = 0,
        accepted = 0,
        hidden = 0
    }

    for _, obj in ipairs(playerGui:GetDescendants()) do
        if obj:IsDescendantOf(gui) then
            continue
        end

        if not (
            obj:IsA("TextLabel")
            or obj:IsA("TextButton")
            or obj:IsA("TextBox")
        ) then
            continue
        end

        local text = obj.Text

        if not text or text:gsub("%s", "") == "" then
            continue
        end

        stats.scanned += 1

        local visible = isVisible(obj)

        if not visible then
            stats.hidden += 1
            previous[obj] = text
            continue
        end

        stats.visible += 1

        local visual, whiteMatch, blackMatch,
            textVisible, outlineVisible = visualMatch(obj)

        local position = inAnnouncementArea(obj)

        if not visual then
            stats.visualFail += 1
        end

        if not position then
            stats.positionFail += 1
        end

        -- Diagnostic output for each object once.
        if not diagnosticSeen[obj] then
            diagnosticSeen[obj] = true

            local pos = obj.AbsolutePosition

            log(
                "[DISCOVERED] " ..
                obj.ClassName ..
                " | " ..
                string.sub(text, 1, 70)
            )

            log(
                "  Visual: " .. tostring(visual) ..
                " | Position: " .. tostring(position)
            )

            log(
                "  White: " .. tostring(whiteMatch) ..
                " | Black outline: " .. tostring(blackMatch)
            )

            log(
                "  Text visible: " .. tostring(textVisible) ..
                " | Outline visible: " .. tostring(outlineVisible)
            )

            log(
                string.format(
                    "  Coordinates: %.3f, %.3f",
                    pos.X,
                    pos.Y
                )
            )
        end

        -- IMPORTANT:
        -- Visual and position are diagnostic only.
        -- They do not reject visible text anymore.

        local oldText = previous[obj]

        if oldText ~= text then
            stats.accepted += 1

            log("[ACCEPTED] " .. string.sub(text, 1, 100))

            processAnnouncement(text)
        end

        previous[obj] = text
    end

    status.Text = string.format(
        "Scanned:%d Visible:%d Visual fail:%d Position fail:%d Accepted:%d",
        stats.scanned,
        stats.visible,
        stats.visualFail,
        stats.positionFail,
        stats.accepted
    )
end

--==================================================
-- BUTTONS
--==================================================

detectButton.Activated:Connect(function()
    detecting = not detecting

    if detecting then
        initializeBaseline()

        table.clear(diagnosticSeen)
        table.clear(processed)
        table.clear(generated)

        detectButton.Text = "DETECT: ON"
        detectButton.BackgroundColor3 =
            Color3.fromRGB(25, 115, 65)

        status.Text = "Scanning for new text changes..."

        log("[SYSTEM] Detection enabled")
        log("[SYSTEM] Existing text ignored by baseline")

    else
        detectButton.Text = "DETECT: OFF"
        detectButton.BackgroundColor3 =
            Color3.fromRGB(125, 30, 40)

        status.Text = "Detection stopped"

        log("[SYSTEM] Detection disabled")
    end
end)

clearButton.Activated:Connect(function()
    output.Text = ""

    table.clear(diagnosticSeen)
    table.clear(processed)
    table.clear(generated)

    status.Text = "Log cleared"
end)

--==================================================
-- MAIN LOOP
--==================================================

task.spawn(function()
    while gui.Parent do
        if detecting then
            scanAnnouncements()
        end

        task.wait(SCAN_INTERVAL)
    end
end)
