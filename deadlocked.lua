--[[
    DEADLOCKED HUB v2.4
    Made from France ❤️ 🇫🇷
    Detection + Redemption Testing
]]

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TextService = game:GetService("TextService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

--==================================================
-- SETTINGS
--==================================================

local SCAN_INTERVAL = 0.12
local DEFAULT_DELAY = 0.1

-- Visual signature
local REQUIRE_WHITE_TEXT = true
local REQUIRE_BLACK_OUTLINE = true
local MAX_TEXT_TRANSPARENCY = 0.2
local MAX_STROKE_TRANSPARENCY = 0.5
local COLOR_TOLERANCE = 0.12

-- Announcement area (adjustable)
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
local scanning = false
local instantMode = false

local previous = {}
local processed = {}
local generated = {}

local currentDelay = DEFAULT_DELAY

--==================================================
-- GUI
--==================================================

local gui = Instance.new("ScreenGui")
gui.Name = "DEADLOCKED_HUB_GUI"
gui.ResetOnSpawn = false
gui.DisplayOrder = 9999
gui.Parent = playerGui

local main = Instance.new("Frame")
main.Size = UDim2.fromOffset(245, 390)
main.Position = UDim2.new(0.5, -122, 0.5, -195)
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

local header = Instance.new("TextButton")
header.Size = UDim2.new(1, 0, 0, 32)
header.BackgroundColor3 = Color3.fromRGB(35, 20, 25)
header.Text = "DEADLOCKED HUB v2.4"
header.TextColor3 = Color3.new(1, 1, 1)
header.Font = Enum.Font.GothamBlack
header.TextSize = 13
header.Parent = main

local subtitle = Instance.new("TextLabel")
subtitle.Size = UDim2.new(1, -12, 0, 18)
subtitle.Position = UDim2.fromOffset(6, 35)
subtitle.BackgroundTransparency = 1
subtitle.Text = "Made from France ❤️ 🇫🇷"
subtitle.TextColor3 = Color3.fromRGB(180, 180, 180)
subtitle.Font = Enum.Font.Gotham
subtitle.TextSize = 10
subtitle.Parent = main

local function makeButton(text, y, color)
    local button = Instance.new("TextButton")
    button.Size = UDim2.new(1, -16, 0, 27)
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
    "DETECT: OFF", 58, Color3.fromRGB(125, 30, 40)
)

local stopButton = makeButton(
    "STOP SCAN", 91, Color3.fromRGB(85, 30, 35)
)

local status = Instance.new("TextLabel")
status.Size = UDim2.new(1, -16, 0, 30)
status.Position = UDim2.fromOffset(8, 123)
status.BackgroundTransparency = 1
status.Text = "Status: Waiting"
status.TextColor3 = Color3.fromRGB(220, 220, 220)
status.TextWrapped = true
status.Font = Enum.Font.Gotham
status.TextSize = 10
status.Parent = main

local delayLabel = Instance.new("TextLabel")
delayLabel.Size = UDim2.new(0.45, 0, 0, 22)
delayLabel.Position = UDim2.fromOffset(8, 155)
delayLabel.BackgroundTransparency = 1
delayLabel.Text = "Delay (seconds)"
delayLabel.TextColor3 = Color3.new(1, 1, 1)
delayLabel.Font = Enum.Font.GothamBold
delayLabel.TextSize = 10
delayLabel.TextXAlignment = Enum.TextXAlignment.Left
delayLabel.Parent = main

local delayBox = Instance.new("TextBox")
delayBox.Size = UDim2.new(0.45, -8, 0, 23)
delayBox.Position = UDim2.new(0.55, 0, 0, 155)
delayBox.BackgroundColor3 = Color3.fromRGB(35, 35, 42)
delayBox.Text = tostring(DEFAULT_DELAY)
delayBox.TextColor3 = Color3.new(1, 1, 1)
delayBox.Font = Enum.Font.Gotham
delayBox.TextSize = 11
delayBox.ClearTextOnFocus = false
delayBox.Parent = main

local instantButton = makeButton(
    "INSTANT MODE: OFF", 184, Color3.fromRGB(75, 55, 25)
)

local outputTitle = Instance.new("TextLabel")
outputTitle.Size = UDim2.new(1, -16, 0, 18)
outputTitle.Position = UDim2.fromOffset(8, 218)
outputTitle.BackgroundTransparency = 1
outputTitle.Text = "GENERATED CANDIDATES"
outputTitle.TextColor3 = Color3.fromRGB(235, 65, 75)
outputTitle.Font = Enum.Font.GothamBlack
outputTitle.TextSize = 11
outputTitle.TextXAlignment = Enum.TextXAlignment.Left
outputTitle.Parent = main

local output = Instance.new("TextBox")
output.Size = UDim2.new(1, -16, 0, 110)
output.Position = UDim2.fromOffset(8, 239)
output.BackgroundColor3 = Color3.fromRGB(27, 27, 33)
output.TextColor3 = Color3.new(1, 1, 1)
output.PlaceholderText = "Detected candidates appear here..."
output.PlaceholderColor3 = Color3.fromRGB(130, 130, 140)
output.Text = ""
output.TextWrapped = true
output.TextXAlignment = Enum.TextXAlignment.Left
output.TextYAlignment = Enum.TextYAlignment.Top
output.Font = Enum.Font.Code
output.TextSize = 12
output.MultiLine = true
output.ClearTextOnFocus = false
output.Parent = main

local clearButton = makeButton(
    "CLEAR", 356, Color3.fromRGB(85, 30, 35)
)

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
-- VISUAL FILTERS
--==================================================

local function closeColor(a, b)
    return math.abs(a.R - b.R) <= COLOR_TOLERANCE
        and math.abs(a.G - b.G) <= COLOR_TOLERANCE
        and math.abs(a.B - b.B) <= COLOR_TOLERANCE
end

local function visualMatch(label)
    if REQUIRE_WHITE_TEXT then
        if not closeColor(label.TextColor3, Color3.new(1, 1, 1)) then
            return false
        end
    end

    if REQUIRE_BLACK_OUTLINE then
        if not closeColor(label.TextStrokeColor3, Color3.new(0, 0, 0)) then
            return false
        end

        if label.TextStrokeTransparency > MAX_STROKE_TRANSPARENCY then
            return false
        end
    end

    if label.TextTransparency > MAX_TEXT_TRANSPARENCY then
        return false
    end

    return true
end

local function visibleOnScreen(label)
    if not label.Visible or label.Text == "" then
        return false
    end

    local parent = label.Parent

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

local function inAnnouncementArea(label)
    local camera = workspace.CurrentCamera
    if not camera then return false end

    local viewport = camera.ViewportSize
    if viewport.X <= 0 or viewport.Y <= 0 then return false end

    local pos = label.AbsolutePosition
    local size = label.AbsoluteSize

    local x = (pos.X + size.X / 2) / viewport.X
    local y = (pos.Y + size.Y / 2) / viewport.Y

    return x >= AREA_LEFT and x <= AREA_RIGHT
        and y >= AREA_TOP and y <= AREA_BOTTOM
end

local function eligible(label)
    return label:IsA("TextLabel")
        and not label:IsDescendantOf(gui)
        and visibleOnScreen(label)
        and visualMatch(label)
        and inAnnouncementArea(label)
end

--==================================================
-- CODE CANDIDATE GENERATION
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

        candidate = string.upper(candidate)
        table.insert(candidates, candidate)
    end

    return candidates
end

local function addCandidates(text)
    local candidates = generateCandidates(text)
    if #candidates == 0 then return end

    local key = table.concat(candidates, "|")
    if generated[key] then return end
    generated[key] = true

    for _, candidate in ipairs(candidates) do
        output.Text ..= candidate .. "\n"
    end

    status.Text = "Status: " .. #candidates .. " candidates generated"
end

--==================================================
-- DYNAMIC CODES UI DISCOVERY
--==================================================

local function findCodesButton()
    local keywords = {
        "codes", "redeem", "promo", "gift code"
    }

    for _, obj in ipairs(playerGui:GetDescendants()) do
        if obj:IsA("TextButton") and obj.Visible then
            local combined = (
                obj.Name .. " " .. obj.Text
            ):lower()

            for _, keyword in ipairs(keywords) do
                if combined:find(keyword, 1, true) then
                    return obj
                end
            end
        end
    end

    return nil
end

local function findCodeTextBox()
    local candidates = {}

    for _, obj in ipairs(playerGui:GetDescendants()) do
        if obj:IsA("TextBox") and obj.Visible
            and not obj:IsDescendantOf(gui) then

            local combined = (
                obj.Name .. " " .. obj.PlaceholderText
            ):lower()

            local score = 0

            if combined:find("code", 1, true) then
                score += 3
            end

            if combined:find("redeem", 1, true) then
                score += 3
            end

            if combined:find("enter", 1, true) then
                score += 1
            end

            if score > 0 then
                table.insert(candidates, {
                    box = obj,
                    score = score
                })
            end
        end
    end

    table.sort(candidates, function(a, b)
        return a.score > b.score
    end)

    return candidates[1] and candidates[1].box or nil
end

--==================================================
-- REDEMPTION TEST
--==================================================

local function openCodesUI()
    local button = findCodesButton()

    if not button then
        status.Text = "Status: Codes button not found"
        return false
    end

    button:Activate()
    task.wait(0.35)

    return true
end

local function redeemCandidate(candidate)
    if not scanning then return false end

    local box = findCodeTextBox()

    if not box then
        status.Text = "Status: Codes input not found"
        return false
    end

    box:CaptureFocus()
    box.Text = candidate

    task.wait(0.05)

    -- ReleaseFocus(true) submits the TextBox through
    -- the game's normal FocusLost handling.
    box:ReleaseFocus(true)

    return true
end

local function runRedemptionTest(candidates)
    if scanning then return end
    scanning = true

    status.Text = "Status: Looking for Codes UI..."

    if not openCodesUI() then
        scanning = false
        return
    end

    for index, candidate in ipairs(candidates) do
        if not scanning then break end

        if not findCodeTextBox() then
            status.Text = "Status: Codes UI closed or input missing"
            break
        end

        status.Text = "Testing candidate " .. index .. "/" .. #candidates

        local success = redeemCandidate(candidate)
        if not success then break end

        local delay = instantMode and 0 or currentDelay
        if delay > 0 then
            task.wait(delay)
        end
    end

    scanning = false

    if status.Text:find("Testing candidate", 1, true) then
        status.Text = "Status: Test sequence finished"
    end
end

--==================================================
-- ANNOUNCEMENT DISCOVERY
--==================================================

local function initializeBaseline()
    table.clear(previous)

    for _, obj in ipairs(playerGui:GetDescendants()) do
        if obj:IsA("TextLabel") then
            previous[obj] = obj.Text
        end
    end
end

local function scanAnnouncements()
    for _, obj in ipairs(playerGui:GetDescendants()) do
        if obj:IsA("TextLabel") then
            local oldText = previous[obj]
            local newText = obj.Text

            if eligible(obj) then
                if oldText == nil or oldText ~= newText then
                    local cleaned = newText:gsub("%s+", " "):match("^%s*(.-)%s*$")

                    if cleaned ~= "" and not processed[cleaned] then
                        processed[cleaned] = true

                        addCandidates(cleaned)

                        local candidates = generateCandidates(cleaned)
                        if #candidates > 0 then
                            task.spawn(runRedemptionTest, candidates)
                        end
                    end
                end
            end

            previous[obj] = newText
        end
    end
end

--==================================================
-- BUTTONS
--==================================================

detectButton.Activated:Connect(function()
    detecting = not detecting

    if detecting then
        initializeBaseline()
        detectButton.Text = "DETECT: ON"
        detectButton.BackgroundColor3 = Color3.fromRGB(25, 115, 65)
        status.Text = "Status: Discovering announcements..."
    else
        detecting = false
        detectButton.Text = "DETECT: OFF"
        detectButton.BackgroundColor3 = Color3.fromRGB(125, 30, 40)
        status.Text = "Status: Detection stopped"
    end
end)

stopButton.Activated:Connect(function()
    scanning = false
    status.Text = "Status: Scan stopped by user"
end)

instantButton.Activated:Connect(function()
    instantMode = not instantMode

    instantButton.Text = instantMode
        and "INSTANT MODE: ON (RISKY)"
        or "INSTANT MODE: OFF"

    instantButton.BackgroundColor3 = instantMode
        and Color3.fromRGB(145, 35, 35)
        or Color3.fromRGB(75, 55, 25)
end)

delayBox.FocusLost:Connect(function()
    local value = tonumber(delayBox.Text)

    if value then
        currentDelay = math.clamp(value, 0, 0.1)
        delayBox.Text = tostring(currentDelay)
    else
        currentDelay = DEFAULT_DELAY
        delayBox.Text = tostring(DEFAULT_DELAY)
    end
end)

clearButton.Activated:Connect(function()
    output.Text = ""
    table.clear(generated)
    table.clear(processed)
    status.Text = "Status: Output cleared"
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
