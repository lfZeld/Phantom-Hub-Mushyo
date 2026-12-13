local env = getgenv and getgenv() or _G
local S = env.PhantomShared
local frame = S.frame
local gui = S.gui
local create = S.create
local label = S.label
local button = S.button
local round = S.round
local connect = S.connect
local white = S.white
local purple = S.purple
local green = S.green
local red = S.red
local muted = S.muted
local TweenService = S.TweenService
local UIS = S.UIS
do
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local a = S.aimPage
local overlay = Instance.new("Frame", gui)
overlay.Name = "AimLockOverlay"
overlay.Size = UDim2.fromScale(1,1)
overlay.BackgroundTransparency = 1
local b = Instance.new("Frame")
local c = Instance.new("TextButton")
local d = Instance.new("UICorner")
local e = Instance.new("UIStroke")



b.Name = "B"
b.Parent = a
b.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
b.Position = UDim2.fromOffset(8,40)
b.Size = UDim2.fromOffset(302,45)
b.Size = UDim2.fromOffset(302,45)
b.Active = true

d.CornerRadius = UDim.new(0, 8)
d.Parent = b

e.Color = Color3.fromRGB(138, 43, 226)
e.Thickness = 2
e.Parent = b

c.Name = "C"
c.Parent = b
c.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
c.BackgroundTransparency = 1
c.Size = UDim2.new(1, 0, 1, 0)
c.Font = Enum.Font.SourceSansBold
c.Text = "Aim: 0"
c.TextColor3 = Color3.fromRGB(255, 65, 65)
c.TextSize = 16

local holdProgressBg = Instance.new("Frame", b)
holdProgressBg.Size = UDim2.new(1, -10, 0, 4)
holdProgressBg.Position = UDim2.new(0, 5, 1, -8)
holdProgressBg.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
holdProgressBg.BorderSizePixel = 0
holdProgressBg.ZIndex = 10
Instance.new("UICorner", holdProgressBg).CornerRadius = UDim.new(1, 0)

local holdProgressBar = Instance.new("Frame", holdProgressBg)
holdProgressBar.Size = UDim2.new(0, 0, 1, 0)
holdProgressBar.BackgroundColor3 = Color3.fromRGB(138, 43, 226)
holdProgressBar.BorderSizePixel = 0
holdProgressBar.ZIndex = 11
Instance.new("UICorner", holdProgressBar).CornerRadius = UDim.new(1, 0)

local g, h, i, j
local k = 0
local dragStartPos = Vector2.new(0, 0)

local function l(m)
    local n = m.Position - i
    -- Embedded control stays fixed.
end

local function o(m)
    if m.UserInputType == Enum.UserInputType.MouseButton1 or m.UserInputType == Enum.UserInputType.Touch then
        g = true
        i = m.Position
        j = b.Position
        dragStartPos = Vector2.new(m.Position.X, m.Position.Y)
        k = 0

        m.Changed:Connect(function()
            if m.UserInputState == Enum.UserInputState.End then
                g = false
            end
        end)
    end
end

b.InputBegan:Connect(o)
c.InputBegan:Connect(o)

local function p(m)
    if m.UserInputType == Enum.UserInputType.MouseMovement or m.UserInputType == Enum.UserInputType.Touch then
        h = m

        if g then
            k = k + (m.Position - i).Magnitude
        end
    end
end

b.InputChanged:Connect(p)
c.InputChanged:Connect(p)

connect(UserInputService.InputChanged,function(m)
    if m == h and g then
        l(m)
    end
end)

local r = Players.LocalPlayer
local s = workspace.CurrentCamera

local u = false
local v = nil

local y = 24
local smoothness = 0
local infJumpEnabled = false
local currentPresetName = "Medium Safety"

local notificationsEnabled = false
local ultWarnEnabled = false

--========================================================--
-- BIND CONFIGURATION
--========================================================--

local aimBindType = Enum.UserInputType.Keyboard
local aimBindKeyCode = Enum.KeyCode.V
local aimBindName = "V"

local bindMode = "Toggle"
local waitingForBind = false
local bindHoldActive = false

--========================================================--
-- ADDONS
--========================================================--

local addonPrediction = false
local predictionStrength = 0.12 -- Prediction ajustável pela GUI
local addonTeamCheck = false
local addonTargetLine = false
local addonShake = false
local addonLowHealthSafe = false
local addonTargetStats = false

--========================================================--
-- NOTIFICATIONS
--========================================================--

local notifContainer = Instance.new("Frame", overlay)
notifContainer.Name = "NotifContainer"
notifContainer.Position = UDim2.new(0.78, 0, 0.65, 0)
notifContainer.Size = UDim2.new(0, 220, 0, 200)
notifContainer.BackgroundTransparency = 1

local UIListLayout = Instance.new("UIListLayout", notifContainer)
UIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
UIListLayout.Padding = UDim.new(0, 5)

local function sendNotification(text, color)
    if not notificationsEnabled then
        return
    end

    local notif = Instance.new("Frame", notifContainer)
    notif.Size = UDim2.new(1, 0, 0, 30)
    notif.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
    notif.BackgroundTransparency = 0.2

    Instance.new("UICorner", notif).CornerRadius = UDim.new(0, 6)

    local stroke = Instance.new("UIStroke", notif)
    stroke.Color = color or Color3.fromRGB(138, 43, 226)
    stroke.Thickness = 1

    local label = Instance.new("TextLabel", notif)
    label.Size = UDim2.new(1, -10, 1, 0)
    label.Position = UDim2.new(0, 5, 0, 0)
    label.BackgroundTransparency = 1
    label.Font = Enum.Font.SourceSansBold
    label.Text = text
    label.TextColor3 = color or Color3.fromRGB(255, 255, 255)
    label.TextSize = 13
    label.TextXAlignment = Enum.TextXAlignment.Left

    task.delay(2.5, function()
        TweenService:Create(notif, TweenInfo.new(0.5), {
            BackgroundTransparency = 1
        }):Play()

        TweenService:Create(label, TweenInfo.new(0.5), {
            TextTransparency = 1
        }):Play()

        task.wait(0.5)

        if notif then
            notif:Destroy()
        end
    end)
end

--========================================================--
-- TARGET STATS
--========================================================--

local statsFrame = Instance.new("Frame", overlay)
statsFrame.Name = "StatsFrame"
statsFrame.Size = UDim2.new(0, 180, 0, 65)
statsFrame.Position = UDim2.new(0.02, 0, 0.75, 0)
statsFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
statsFrame.Visible = false

Instance.new("UICorner", statsFrame).CornerRadius = UDim.new(0, 8)

local statsStroke = Instance.new("UIStroke", statsFrame)
statsStroke.Color = Color3.fromRGB(138, 43, 226)
statsStroke.Thickness = 1.5

local statsName = Instance.new("TextLabel", statsFrame)
statsName.Size = UDim2.new(1, -10, 0, 20)
statsName.Position = UDim2.new(0, 5, 0, 4)
statsName.BackgroundTransparency = 1
statsName.Font = Enum.Font.SourceSansBold
statsName.Text = "Target: None"
statsName.TextColor3 = Color3.fromRGB(255, 255, 255)
statsName.TextSize = 13
statsName.TextXAlignment = Enum.TextXAlignment.Left

local statsHealth = Instance.new("TextLabel", statsFrame)
statsHealth.Size = UDim2.new(1, -10, 0, 18)
statsHealth.Position = UDim2.new(0, 5, 0, 22)
statsHealth.BackgroundTransparency = 1
statsHealth.Font = Enum.Font.SourceSansBold
statsHealth.Text = "HP: 100/100"
statsHealth.TextColor3 = Color3.fromRGB(65, 255, 65)
statsHealth.TextSize = 12
statsHealth.TextXAlignment = Enum.TextXAlignment.Left

local statsDist = Instance.new("TextLabel", statsFrame)
statsDist.Size = UDim2.new(1, -10, 0, 18)
statsDist.Position = UDim2.new(0, 5, 0, 40)
statsDist.BackgroundTransparency = 1
statsDist.Font = Enum.Font.SourceSansBold
statsDist.Text = "Distance: 0m"
statsDist.TextColor3 = Color3.fromRGB(200, 200, 255)
statsDist.TextSize = 12
statsDist.TextXAlignment = Enum.TextXAlignment.Left

--========================================================--
-- TARGET LINE
--========================================================--

local targetLine
do
    local okDl, objDl = pcall(function() return Drawing.new("Line") end)
    targetLine = (okDl and objDl) or {Visible = false, Remove = function() end}
end
targetLine.Visible = false
targetLine.Thickness = 1.5
targetLine.Color = Color3.fromRGB(255, 0, 128)

--========================================================--
-- PRESETS
--========================================================--

local defaultPresets = {
    High = {
        Speed = 18,
        Smooth = 0.15,
        InfJump = false,
        Title = "High Safety"
    },

    Medium = {
        Speed = 24,
        Smooth = 0,
        InfJump = false,
        Title = "Medium Safety"
    },

    Low = {
        Speed = 32,
        Smooth = 0,
        InfJump = true,
        Title = "Low Safety (Rage)"
    }
}

local activePresets = {
    High = {
        Speed = 18,
        Smooth = 0.15,
        InfJump = false,
        Title = "High Safety"
    },

    Medium = {
        Speed = 24,
        Smooth = 0,
        InfJump = false,
        Title = "Medium Safety"
    },

    Low = {
        Speed = 32,
        Smooth = 0,
        InfJump = true,
        Title = "Low Safety (Rage)"
    }
}

--========================================================--
-- INFINITE JUMP
--========================================================--

connect(UserInputService.JumpRequest,function()
    if infJumpEnabled and u then
        if r.Character and r.Character:FindFirstChildOfClass("Humanoid") then
            r.Character:FindFirstChildOfClass("Humanoid"):ChangeState("Jumping")
        end
    end
end)

--========================================================--
-- AIM VISUAL
--========================================================--

local aimVisualFrame = Instance.new("Frame", overlay)
aimVisualFrame.Name = "AimVisual"
aimVisualFrame.AnchorPoint = Vector2.new(0.5, 0.5)
aimVisualFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
aimVisualFrame.BackgroundTransparency = 1
aimVisualFrame.Visible = false

local aimStroke = Instance.new("UIStroke", aimVisualFrame)
aimStroke.Thickness = 2
aimStroke.Color = Color3.fromRGB(255, 0, 128)

local aimCorner = Instance.new("UICorner", aimVisualFrame)

local aimShapes = {
    "Circle",
    "Square",
    "Rectangle",
    "Dot"
}

local currentShapeIndex = 1
local visualEnabled = false

local hlModes = {
    "Static",
    "Smooth RGB",
    "Distance",
    "Health"
}

local currentHlModeIdx = 1

local availableColors = {
    {
        Name = "Pink",
        Color = Color3.fromRGB(255, 0, 128)
    },

    {
        Name = "Red",
        Color = Color3.fromRGB(255, 0, 0)
    },

    {
        Name = "Green",
        Color = Color3.fromRGB(0, 255, 0)
    },

    {
        Name = "Blue",
        Color = Color3.fromRGB(0, 150, 255)
    },

    {
        Name = "Yellow",
        Color = Color3.fromRGB(255, 255, 0)
    },

    {
        Name = "White",
        Color = Color3.fromRGB(255, 255, 255)
    }
}

local currentAimColorIdx = 1
local currentHighlightColorIdx = 1
local aimSize = 100

local espHighlight = Instance.new("Highlight")
espHighlight.Name = "TargetESP"
espHighlight.FillColor = availableColors[1].Color
espHighlight.OutlineColor = Color3.fromRGB(255, 255, 255)
espHighlight.FillTransparency = 0.5
espHighlight.OutlineTransparency = 0

local function updateAimVisual()
    aimStroke.Color = availableColors[currentAimColorIdx].Color

    if not visualEnabled or not u then
        aimVisualFrame.Visible = false
        return
    end

    local shape = aimShapes[currentShapeIndex]

    aimVisualFrame.Visible = true

    if shape == "Circle" then
        aimVisualFrame.Size = UDim2.new(0, aimSize, 0, aimSize)
        aimCorner.CornerRadius = UDim.new(1, 0)
        aimVisualFrame.BackgroundTransparency = 1

    elseif shape == "Square" then
        aimVisualFrame.Size = UDim2.new(0, aimSize, 0, aimSize)
        aimCorner.CornerRadius = UDim.new(0, 0)
        aimVisualFrame.BackgroundTransparency = 1

    elseif shape == "Rectangle" then
        aimVisualFrame.Size = UDim2.new(0, aimSize * 1.4, 0, aimSize * 0.8)
        aimCorner.CornerRadius = UDim.new(0, 0)
        aimVisualFrame.BackgroundTransparency = 1

    elseif shape == "Dot" then
        aimVisualFrame.Size = UDim2.new(0, 8, 0, 8)
        aimCorner.CornerRadius = UDim.new(1, 0)
        aimVisualFrame.BackgroundColor3 = availableColors[currentAimColorIdx].Color
        aimVisualFrame.BackgroundTransparency = 0
    end
end
--========================================================--
-- TARGET FINDER
--========================================================--

local function z()
    local A = nil
    local B = math.huge

    local function checkModel(model)
        if model
            and model ~= r.Character
            and model:FindFirstChild("HumanoidRootPart")
            and model:FindFirstChild("Humanoid")
            and model.Humanoid.Health > 0 then

            if addonTeamCheck then
                local player = Players:GetPlayerFromCharacter(model)

                if player and player.Team and r.Team and player.Team == r.Team then
                    return
                end
            end

            local D, E = s:WorldToViewportPoint(
                model.HumanoidRootPart.Position
            )

            if E then
                local F = (
                    Vector2.new(D.X, D.Y)
                    - Vector2.new(
                        s.ViewportSize.X / 2,
                        s.ViewportSize.Y / 2
                    )
                ).Magnitude

                if F < B then
                    A = model
                    B = F
                end
            end
        end
    end

    for _, player in pairs(Players:GetPlayers()) do
        if player.Character then
            checkModel(player.Character)
        end
    end

    for _, obj in pairs(workspace:GetChildren()) do
        if obj:IsA("Model")
            and not Players:GetPlayerFromCharacter(obj) then
            checkModel(obj)
        end
    end

    return A
end

--========================================================--
-- AIM STATE FUNCTIONS
--========================================================--

local function enableAim()
    if u then
        return
    end

    u = true

    c.Text = "Aim: 1"
    c.TextColor3 = Color3.fromRGB(65, 255, 65)

    v = z()

    if v then
        sendNotification(
            "Locked on: " .. v.Name,
            Color3.fromRGB(65, 255, 65)
        )
    else
        sendNotification(
            "Aim Enabled (No Target)",
            Color3.fromRGB(255, 255, 0)
        )
    end

    updateAimVisual()
end

local function disableAim()
    if not u then
        return
    end

    u = false
    v = nil

    c.Text = "Aim: 0"
    c.TextColor3 = Color3.fromRGB(255, 65, 65)

    espHighlight.Parent = nil
    aimVisualFrame.Visible = false
    targetLine.Visible = false
    statsFrame.Visible = false

    sendNotification(
        "Aim Disabled",
        Color3.fromRGB(255, 65, 65)
    )

    if r.Character and r.Character:FindFirstChild("Humanoid") then
        r.Character.Humanoid.WalkSpeed = 16
        r.Character.Humanoid.CameraOffset = Vector3.new(0, 0, 0)
    end
end

local function toggleAim()
    if u then
        disableAim()
    else
        enableAim()
    end
end

--========================================================--
-- BIND DISPLAY
--========================================================--

local function getInputName(input)
    if input.UserInputType == Enum.UserInputType.Keyboard then
        return input.KeyCode.Name
    end

    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        return "MouseButton1"
    end

    if input.UserInputType == Enum.UserInputType.MouseButton2 then
        return "MouseButton2"
    end

    if input.UserInputType == Enum.UserInputType.MouseButton3 then
        return "MouseButton3"
    end

    if input.UserInputType == Enum.UserInputType.Gamepad1 then
        return input.KeyCode.Name
    end

    return input.UserInputType.Name
end

local function inputMatchesBind(input)
    if aimBindType == Enum.UserInputType.Keyboard then
        return input.UserInputType == Enum.UserInputType.Keyboard
            and input.KeyCode == aimBindKeyCode
    end

    return input.UserInputType == aimBindType
end

--========================================================--
-- SECOND GUI - BIND SETTINGS
--========================================================--

local bindGui = a

local bindFrame = Instance.new("Frame")
bindFrame.Name = "BindFrame"
bindFrame.Parent = bindGui
bindFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
bindFrame.Position = UDim2.fromOffset(8,95)
bindFrame.Size = UDim2.fromOffset(302,220)
bindFrame.Active = true

local bindCorner = Instance.new("UICorner")
bindCorner.CornerRadius = UDim.new(0, 10)
bindCorner.Parent = bindFrame

local bindStroke = Instance.new("UIStroke")
bindStroke.Color = Color3.fromRGB(138, 43, 226)
bindStroke.Thickness = 2
bindStroke.Parent = bindFrame

local bindTitle = Instance.new("TextLabel")
bindTitle.Parent = bindFrame
bindTitle.BackgroundTransparency = 1
bindTitle.Position = UDim2.new(0, 0, 0, 5)
bindTitle.Size = UDim2.new(1, 0, 0, 25)
bindTitle.Font = Enum.Font.SourceSansBold
bindTitle.Text = "Aim Bind Settings"
bindTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
bindTitle.TextSize = 15

local bindButton = Instance.new("TextButton")
bindButton.Name = "BindButton"
bindButton.Parent = bindFrame
bindButton.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
bindButton.Position = UDim2.new(0.08, 0, 0.25, 0)
bindButton.Size = UDim2.new(0.84, 0, 0, 30)
bindButton.Font = Enum.Font.SourceSansBold
bindButton.Text = "Bind: V"
bindButton.TextColor3 = Color3.fromRGB(255, 255, 255)
bindButton.TextSize = 12

Instance.new("UICorner", bindButton).CornerRadius = UDim.new(0, 6)

local modeButton = Instance.new("TextButton")
modeButton.Name = "ModeButton"
modeButton.Parent = bindFrame
modeButton.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
modeButton.Position = UDim2.new(0.08, 0, 0.49, 0)
modeButton.Size = UDim2.new(0.84, 0, 0, 30)
modeButton.Font = Enum.Font.SourceSansBold
modeButton.Text = "Mode: Toggle"
modeButton.TextColor3 = Color3.fromRGB(255, 255, 255)
modeButton.TextSize = 12

Instance.new("UICorner", modeButton).CornerRadius = UDim.new(0, 6)

local bindStatus = Instance.new("TextLabel")
bindStatus.Parent = bindFrame
bindStatus.BackgroundTransparency = 1
bindStatus.Position = UDim2.new(0, 5, 0.91, 0)
bindStatus.Size = UDim2.new(1, -10, 0, 25)
bindStatus.Font = Enum.Font.SourceSans
bindStatus.Text = "Click Bind to change"
bindStatus.TextColor3 = Color3.fromRGB(180, 180, 180)
bindStatus.TextSize = 11
bindStatus.TextXAlignment = Enum.TextXAlignment.Center


--========================================================--
-- PREDICTION CONTROL (DIRECTLY IN AIM BIND SETTINGS)
--========================================================--

local predictionToggle = Instance.new("TextButton")
predictionToggle.Name = "PredictionToggle"
predictionToggle.Parent = bindFrame
predictionToggle.Position = UDim2.new(0.08, 0, 0.68, 0)
predictionToggle.Size = UDim2.new(0.84, 0, 0, 25)
predictionToggle.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
predictionToggle.Font = Enum.Font.SourceSansBold
predictionToggle.TextColor3 = Color3.fromRGB(255, 255, 255)
predictionToggle.TextSize = 11
predictionToggle.ZIndex = 5
Instance.new("UICorner", predictionToggle).CornerRadius = UDim.new(0, 6)

local function updatePredictionToggle()
    predictionToggle.Text = "Prediction: " .. (addonPrediction and "ON" or "OFF")
    predictionToggle.BackgroundColor3 = addonPrediction
        and Color3.fromRGB(95, 45, 145)
        or Color3.fromRGB(50, 50, 50)
end

predictionToggle.MouseButton1Click:Connect(function()
    addonPrediction = not addonPrediction
    updatePredictionToggle()
end)

local bindPredictionLabel = Instance.new("TextLabel")
bindPredictionLabel.Name = "PredictionValue"
bindPredictionLabel.Parent = bindFrame
bindPredictionLabel.BackgroundTransparency = 1
bindPredictionLabel.Position = UDim2.new(0.08, 0, 0.80, 0)
bindPredictionLabel.Size = UDim2.new(0.84, 0, 0, 17)
bindPredictionLabel.Font = Enum.Font.SourceSansBold
bindPredictionLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
bindPredictionLabel.TextSize = 11
bindPredictionLabel.Text = string.format("Prediction: %.2f", predictionStrength)
bindPredictionLabel.TextXAlignment = Enum.TextXAlignment.Left
bindPredictionLabel.ZIndex = 5

local bindPredictionTrack = Instance.new("TextButton")
bindPredictionTrack.Name = "PredictionSlider"
bindPredictionTrack.Parent = bindFrame
bindPredictionTrack.Position = UDim2.new(0.08, 0, 0.88, 0)
bindPredictionTrack.Size = UDim2.new(0.84, 0, 0, 8)
bindPredictionTrack.BackgroundColor3 = Color3.fromRGB(55, 55, 55)
bindPredictionTrack.BorderSizePixel = 0
bindPredictionTrack.Text = ""
bindPredictionTrack.AutoButtonColor = false
bindPredictionTrack.ZIndex = 6
Instance.new("UICorner", bindPredictionTrack).CornerRadius = UDim.new(1, 0)

local bindPredictionFill = Instance.new("Frame")
bindPredictionFill.Name = "Fill"
bindPredictionFill.Parent = bindPredictionTrack
bindPredictionFill.Size = UDim2.new(predictionStrength / 0.5, 0, 1, 0)
bindPredictionFill.BackgroundColor3 = Color3.fromRGB(138, 43, 226)
bindPredictionFill.BorderSizePixel = 0
bindPredictionFill.ZIndex = 7
Instance.new("UICorner", bindPredictionFill).CornerRadius = UDim.new(1, 0)

local bindPredictionKnob = Instance.new("Frame")
bindPredictionKnob.Name = "Knob"
bindPredictionKnob.Parent = bindPredictionTrack
bindPredictionKnob.AnchorPoint = Vector2.new(0.5, 0.5)
bindPredictionKnob.Position = UDim2.new(predictionStrength / 0.5, 0, 0.5, 0)
bindPredictionKnob.Size = UDim2.new(0, 14, 0, 14)
bindPredictionKnob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
bindPredictionKnob.BorderSizePixel = 0
bindPredictionKnob.ZIndex = 8
Instance.new("UICorner", bindPredictionKnob).CornerRadius = UDim.new(1, 0)

local bindPredictionDragging = false

local function updateBindPredictionSlider(screenX)
    local width = bindPredictionTrack.AbsoluteSize.X
    if width <= 0 then return end

    local alpha = math.clamp(
        (screenX - bindPredictionTrack.AbsolutePosition.X) / width,
        0,
        1
    )

    predictionStrength = math.floor((alpha * 0.5) * 100 + 0.5) / 100
    local value = predictionStrength / 0.5

    bindPredictionFill.Size = UDim2.new(value, 0, 1, 0)
    bindPredictionKnob.Position = UDim2.new(value, 0, 0.5, 0)
    bindPredictionLabel.Text = string.format("Prediction: %.2f", predictionStrength)
end

local function beginBindPredictionDrag(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        bindPredictionDragging = true
        updateBindPredictionSlider(input.Position.X)
    end
end

bindPredictionTrack.InputBegan:Connect(beginBindPredictionDrag)
bindPredictionFill.InputBegan:Connect(beginBindPredictionDrag)
bindPredictionKnob.InputBegan:Connect(beginBindPredictionDrag)

connect(UserInputService.InputChanged,function(input)
    if bindPredictionDragging
        and (input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch) then
        updateBindPredictionSlider(input.Position.X)
    end
end)

connect(UserInputService.InputEnded,function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        bindPredictionDragging = false
    end
end)

updatePredictionToggle()

--========================================================--
-- DRAG SECOND GUI
--========================================================--

local bindDragging = false
local bindDragStart = nil
local bindStartPosition = nil
local bindDragInput = nil

bindFrame.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then

        bindDragging = true
        bindDragStart = input.Position
        bindStartPosition = bindFrame.Position

        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                bindDragging = false
            end
        end)
    end
end)

bindFrame.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch then

        bindDragInput = input
    end
end)

connect(UserInputService.InputChanged,function(input)
    if input == bindDragInput and bindDragging then
        local delta = input.Position - bindDragStart

        bindFrame.Position = UDim2.new(
            bindStartPosition.X.Scale,
            bindStartPosition.X.Offset + delta.X,
            bindStartPosition.Y.Scale,
            bindStartPosition.Y.Offset + delta.Y
        )
    end
end)

--========================================================--
-- UPDATE BIND GUI
--========================================================--

local function updateBindGui()
    bindButton.Text = "Bind: " .. aimBindName
    modeButton.Text = "Mode: " .. bindMode

    if waitingForBind then
        bindButton.BackgroundColor3 = Color3.fromRGB(138, 43, 226)
        bindButton.Text = "Press any button..."
        bindStatus.Text = "Waiting for input..."
        bindStatus.TextColor3 = Color3.fromRGB(200, 150, 255)
    else
        bindButton.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
        bindStatus.Text = "Click Bind to change"
        bindStatus.TextColor3 = Color3.fromRGB(180, 180, 180)
    end
end

--========================================================--
-- CHANGE BIND
--========================================================--

bindButton.MouseButton1Click:Connect(function()
    if waitingForBind then
        waitingForBind = false
    else
        waitingForBind = true
    end

    updateBindGui()
end)

--========================================================--
-- CHANGE MODE
--========================================================--

modeButton.MouseButton1Click:Connect(function()
    if bindMode == "Toggle" then
        bindMode = "Hold"
    else
        bindMode = "Toggle"

        if bindHoldActive then
            bindHoldActive = false
        end
    end

    updateBindGui()
end)

--========================================================--
-- BIND INPUT HANDLING
--========================================================--

connect(UserInputService.InputBegan,function(input, gameProcessed)
    if waitingForBind then
        if input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch then
            return
        end

        if input.UserInputType == Enum.UserInputType.Keyboard then
            if input.KeyCode == Enum.KeyCode.Unknown then
                return
            end

            aimBindType = Enum.UserInputType.Keyboard
            aimBindKeyCode = input.KeyCode
            aimBindName = input.KeyCode.Name

        elseif input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.MouseButton2
            or input.UserInputType == Enum.UserInputType.MouseButton3 then

            aimBindType = input.UserInputType
            aimBindKeyCode = Enum.KeyCode.Unknown
            aimBindName = getInputName(input)

        elseif input.UserInputType == Enum.UserInputType.Gamepad1 then
            aimBindType = Enum.UserInputType.Gamepad1
            aimBindKeyCode = input.KeyCode
            aimBindName = input.KeyCode.Name

        else
            return
        end

        waitingForBind = false
        bindHoldActive = false

        updateBindGui()

        sendNotification(
            "Bind changed to: " .. aimBindName,
            Color3.fromRGB(138, 43, 226)
        )

        return
    end

    if gameProcessed then
        return
    end

    if not inputMatchesBind(input) then
        return
    end

    if bindMode == "Toggle" then
        toggleAim()

    elseif bindMode == "Hold" then
        if not bindHoldActive then
            bindHoldActive = true
            enableAim()
        end
    end
end)

connect(UserInputService.InputEnded,function(input)
    if not inputMatchesBind(input) then
        return
    end

    if bindMode == "Hold" then
        if bindHoldActive then
            bindHoldActive = false
            disableAim()
        end
    end
end)

updateBindGui()
--========================================================--
-- ADDONS MENU
--========================================================--

local openAimAppearanceMenu

local function openAddonsMenu()
    if a:FindFirstChild("AddonsFrame") then
        a.AddonsFrame:Destroy()
    end

    local addonsFrame = Instance.new("Frame", a)
    addonsFrame.ZIndex = 20
    addonsFrame.Name = "AddonsFrame"
    addonsFrame.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
    addonsFrame.Position = UDim2.new(0.5, -120, 0.5, -160)
    addonsFrame.Size = UDim2.new(0, 240, 0, 390)
    addonsFrame.ZIndex = 30

    Instance.new("UICorner", addonsFrame).CornerRadius = UDim.new(0, 10)

    local stroke = Instance.new("UIStroke", addonsFrame)
    stroke.Color = Color3.fromRGB(138, 43, 226)
    stroke.Thickness = 2

    local title = Instance.new("TextLabel", addonsFrame)
    title.BackgroundTransparency = 1
    title.Size = UDim2.new(1, 0, 0, 28)
    title.Text = "Extra Addons 🧩"
    title.TextColor3 = Color3.fromRGB(255, 255, 255)
    title.Font = Enum.Font.SourceSansBold
    title.TextSize = 15
    title.ZIndex = 31

    local function createAddonToggle(posY, text, currentVal, onClick)
        local btn = Instance.new("TextButton", addonsFrame)
        btn.Position = UDim2.new(0.1, 0, posY, 0)
        btn.Size = UDim2.new(0.8, 0, 0, 25)
        btn.BackgroundColor3 = currentVal
            and Color3.fromRGB(40, 160, 60)
            or Color3.fromRGB(180, 40, 40)

        btn.Text = text .. ": " .. (currentVal and "ON" or "OFF")
        btn.TextColor3 = Color3.fromRGB(255, 255, 255)
        btn.Font = Enum.Font.SourceSansBold
        btn.TextSize = 11
        btn.ZIndex = 31

        Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)

        btn.MouseButton1Click:Connect(function()
            local newVal = onClick()

            btn.Text = text .. ": " .. (newVal and "ON" or "OFF")

            btn.BackgroundColor3 = newVal
                and Color3.fromRGB(40, 160, 60)
                or Color3.fromRGB(180, 40, 40)
        end)
    end

    local autoBestBtn = Instance.new("TextButton", addonsFrame)
    autoBestBtn.Position = UDim2.new(0.1, 0, 0.1, 0)
    autoBestBtn.Size = UDim2.new(0.8, 0, 0, 25)
    autoBestBtn.BackgroundColor3 = Color3.fromRGB(138, 43, 226)
    autoBestBtn.Text = "⚡ Auto Best Settings"
    autoBestBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    autoBestBtn.Font = Enum.Font.SourceSansBold
    autoBestBtn.TextSize = 11
    autoBestBtn.ZIndex = 31

    Instance.new("UICorner", autoBestBtn).CornerRadius = UDim.new(0, 6)

    autoBestBtn.MouseButton1Click:Connect(function()
        addonPrediction = true
        addonTeamCheck = true
        addonShake = true
        addonLowHealthSafe = true
        addonTargetLine = false
        addonTargetStats = true

        sendNotification(
            "Applied Best Stealth Addons! ⚡",
            Color3.fromRGB(65, 255, 65)
        )

        addonsFrame:Destroy()
        openAddonsMenu()
    end)

    createAddonToggle(
        0.16,
        "Prediction (توقع)",
        addonPrediction,
        function()
            addonPrediction = not addonPrediction
            return addonPrediction
        end
    )

    -- Prediction slider (0.00 a 0.50)
    local predictionLabel = Instance.new("TextLabel", addonsFrame)
    predictionLabel.BackgroundTransparency = 1
    predictionLabel.Position = UDim2.new(0.1, 0, 0.235, 0)
    predictionLabel.Size = UDim2.new(0.8, 0, 0, 20)
    predictionLabel.Font = Enum.Font.SourceSansBold
    predictionLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    predictionLabel.TextSize = 12
    predictionLabel.Text = string.format("Prediction: %.2f", predictionStrength)
    predictionLabel.TextXAlignment = Enum.TextXAlignment.Left
    predictionLabel.ZIndex = 31

    local predictionTrack = Instance.new("TextButton", addonsFrame)
    predictionTrack.Name = "PredictionSlider"
    predictionTrack.Position = UDim2.new(0.1, 0, 0.30, 0)
    predictionTrack.Size = UDim2.new(0.8, 0, 0, 10)
    predictionTrack.BackgroundColor3 = Color3.fromRGB(55, 55, 55)
    predictionTrack.BorderSizePixel = 0
    predictionTrack.Text = ""
    predictionTrack.AutoButtonColor = false
    predictionTrack.ZIndex = 31
    Instance.new("UICorner", predictionTrack).CornerRadius = UDim.new(1, 0)

    local predictionFill = Instance.new("Frame", predictionTrack)
    predictionFill.Name = "Fill"
    predictionFill.Size = UDim2.new(predictionStrength / 0.5, 0, 1, 0)
    predictionFill.BackgroundColor3 = Color3.fromRGB(138, 43, 226)
    predictionFill.BorderSizePixel = 0
    predictionFill.ZIndex = 32
    Instance.new("UICorner", predictionFill).CornerRadius = UDim.new(1, 0)

    local predictionKnob = Instance.new("Frame", predictionTrack)
    predictionKnob.Name = "Knob"
    predictionKnob.AnchorPoint = Vector2.new(0.5, 0.5)
    predictionKnob.Position = UDim2.new(predictionStrength / 0.5, 0, 0.5, 0)
    predictionKnob.Size = UDim2.new(0, 14, 0, 14)
    predictionKnob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    predictionKnob.BorderSizePixel = 0
    predictionKnob.ZIndex = 33
    Instance.new("UICorner", predictionKnob).CornerRadius = UDim.new(1, 0)

    local predictionDragging = false

    local function updatePredictionSlider(inputX)
        local trackWidth = predictionTrack.AbsoluteSize.X
        if trackWidth <= 0 then
            return
        end

        local alpha = math.clamp(
            (inputX - predictionTrack.AbsolutePosition.X) / trackWidth,
            0,
            1
        )

        predictionStrength = math.floor((alpha * 0.5) * 100 + 0.5) / 100
        local sliderValue = predictionStrength / 0.5

        predictionFill.Size = UDim2.new(sliderValue, 0, 1, 0)
        predictionKnob.Position = UDim2.new(sliderValue, 0, 0.5, 0)
        predictionLabel.Text = string.format("Prediction: %.2f", predictionStrength)
    end

    local function beginPredictionDrag(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            predictionDragging = true
            updatePredictionSlider(input.Position.X)
        end
    end

    predictionTrack.InputBegan:Connect(beginPredictionDrag)
    predictionFill.InputBegan:Connect(beginPredictionDrag)
    predictionKnob.InputBegan:Connect(beginPredictionDrag)

    connect(UserInputService.InputChanged,function(input)
        if predictionDragging
            and (input.UserInputType == Enum.UserInputType.MouseMovement
                or input.UserInputType == Enum.UserInputType.Touch) then
            updatePredictionSlider(input.Position.X)
        end
    end)

    connect(UserInputService.InputEnded,function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            predictionDragging = false
        end
    end)

    createAddonToggle(
        0.39,
        "Team Check (تجاهل التيم)",
        addonTeamCheck,
        function()
            addonTeamCheck = not addonTeamCheck
            return addonTeamCheck
        end
    )

    createAddonToggle(
        0.48,
        "Target Line (خط الليزر)",
        addonTargetLine,
        function()
            addonTargetLine = not addonTargetLine

            if not addonTargetLine then
                targetLine.Visible = false
            end

            return addonTargetLine
        end
    )

    createAddonToggle(
        0.57,
        "Realistic Shake (اهتزاز)",
        addonShake,
        function()
            addonShake = not addonShake
            return addonShake
        end
    )

    createAddonToggle(
        0.66,
        "Low Health Safe (هروب)",
        addonLowHealthSafe,
        function()
            addonLowHealthSafe = not addonLowHealthSafe
            return addonLowHealthSafe
        end
    )

    createAddonToggle(
        0.75,
        "Target Stats (معلومات الخصم)",
        addonTargetStats,
        function()
            addonTargetStats = not addonTargetStats
            statsFrame.Visible = addonTargetStats and u and v ~= nil
            return addonTargetStats
        end
    )

    local backBtn = Instance.new("TextButton", addonsFrame)
    backBtn.Position = UDim2.new(0.1, 0, 0.88, 0)
    backBtn.Size = UDim2.new(0.8, 0, 0, 25)
    backBtn.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
    backBtn.Text = "◀ Back to Visuals"
    backBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    backBtn.Font = Enum.Font.SourceSansBold
    backBtn.TextSize = 12
    backBtn.ZIndex = 31

    Instance.new("UICorner", backBtn).CornerRadius = UDim.new(0, 6)

    backBtn.MouseButton1Click:Connect(function()
        addonsFrame:Destroy()
        openAimAppearanceMenu()
    end)
end
--========================================================--
-- NOTIFICATION MENU
--========================================================--

local function openNotificationMenu()
    if a:FindFirstChild("SubSettingsFrame") then
        a.SubSettingsFrame:Destroy()
    end

    if a:FindFirstChild("NotifSettingsFrame") then
        a.NotifSettingsFrame:Destroy()
    end

    local notifFrame = Instance.new("Frame", a)
    notifFrame.ZIndex = 20
    notifFrame.Name = "NotifSettingsFrame"
    notifFrame.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
    notifFrame.Position = UDim2.new(0.5, -120, 0.5, -90)
    notifFrame.Size = UDim2.new(0, 240, 0, 180)
    notifFrame.ZIndex = 30

    Instance.new("UICorner", notifFrame).CornerRadius = UDim.new(0, 10)

    local stroke = Instance.new("UIStroke", notifFrame)
    stroke.Color = Color3.fromRGB(138, 43, 226)
    stroke.Thickness = 2

    local title = Instance.new("TextLabel", notifFrame)
    title.BackgroundTransparency = 1
    title.Size = UDim2.new(1, 0, 0, 30)
    title.Text = "Notification Settings 🔔"
    title.TextColor3 = Color3.fromRGB(255, 255, 255)
    title.Font = Enum.Font.SourceSansBold
    title.TextSize = 15
    title.ZIndex = 31

    local notifToggleBtn = Instance.new("TextButton", notifFrame)
    notifToggleBtn.Position = UDim2.new(0.1, 0, 0.25, 0)
    notifToggleBtn.Size = UDim2.new(0.8, 0, 0, 30)
    notifToggleBtn.BackgroundColor3 = notificationsEnabled
        and Color3.fromRGB(40, 160, 60)
        or Color3.fromRGB(180, 40, 40)

    notifToggleBtn.Text = "Notifications: "
        .. (notificationsEnabled and "ON" or "OFF")

    notifToggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    notifToggleBtn.Font = Enum.Font.SourceSansBold
    notifToggleBtn.TextSize = 13
    notifToggleBtn.ZIndex = 31

    Instance.new("UICorner", notifToggleBtn).CornerRadius = UDim.new(0, 6)

    notifToggleBtn.MouseButton1Click:Connect(function()
        notificationsEnabled = not notificationsEnabled

        notifToggleBtn.Text = "Notifications: "
            .. (notificationsEnabled and "ON" or "OFF")

        notifToggleBtn.BackgroundColor3 = notificationsEnabled
            and Color3.fromRGB(40, 160, 60)
            or Color3.fromRGB(180, 40, 40)
    end)

    local ultWarnBtn = Instance.new("TextButton", notifFrame)
    ultWarnBtn.Position = UDim2.new(0.1, 0, 0.48, 0)
    ultWarnBtn.Size = UDim2.new(0.8, 0, 0, 30)
    ultWarnBtn.BackgroundColor3 = ultWarnEnabled
        and Color3.fromRGB(40, 160, 60)
        or Color3.fromRGB(180, 40, 40)

    ultWarnBtn.Text = "Ult Warning: "
        .. (ultWarnEnabled and "ON" or "OFF")

    ultWarnBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    ultWarnBtn.Font = Enum.Font.SourceSansBold
    ultWarnBtn.TextSize = 13
    ultWarnBtn.ZIndex = 31

    Instance.new("UICorner", ultWarnBtn).CornerRadius = UDim.new(0, 6)

    ultWarnBtn.MouseButton1Click:Connect(function()
        ultWarnEnabled = not ultWarnEnabled

        ultWarnBtn.Text = "Ult Warning: "
            .. (ultWarnEnabled and "ON" or "OFF")

        ultWarnBtn.BackgroundColor3 = ultWarnEnabled
            and Color3.fromRGB(40, 160, 60)
            or Color3.fromRGB(180, 40, 40)
    end)

    local backBtn = Instance.new("TextButton", notifFrame)
    backBtn.Position = UDim2.new(0.1, 0, 0.72, 0)
    backBtn.Size = UDim2.new(0.8, 0, 0, 30)
    backBtn.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
    backBtn.Text = "◀ Back to Visuals"
    backBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    backBtn.Font = Enum.Font.SourceSansBold
    backBtn.TextSize = 13
    backBtn.ZIndex = 31

    Instance.new("UICorner", backBtn).CornerRadius = UDim.new(0, 6)

    backBtn.MouseButton1Click:Connect(function()
        notifFrame:Destroy()
        openAimAppearanceMenu()
    end)
end
--========================================================--
-- VISUAL SETTINGS
--========================================================--

openAimAppearanceMenu = function()
    if a:FindFirstChild("SubSettingsFrame") then
        a.SubSettingsFrame:Destroy()
    end

    if a:FindFirstChild("NotifSettingsFrame") then
        a.NotifSettingsFrame:Destroy()
    end

    if a:FindFirstChild("AddonsFrame") then
        a.AddonsFrame:Destroy()
    end

    local subFrame = Instance.new("Frame", a)
    subFrame.ZIndex = 20
    subFrame.Name = "SubSettingsFrame"
    subFrame.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
    subFrame.Position = UDim2.new(0.5, -120, 0.5, -150)
    subFrame.Size = UDim2.new(0, 240, 0, 310)
    subFrame.ZIndex = 30

    Instance.new("UICorner", subFrame).CornerRadius = UDim.new(0, 10)

    local stroke = Instance.new("UIStroke", subFrame)
    stroke.Color = Color3.fromRGB(138, 43, 226)
    stroke.Thickness = 2

    local subTitle = Instance.new("TextLabel", subFrame)
    subTitle.BackgroundTransparency = 1
    subTitle.Size = UDim2.new(1, 0, 0, 28)
    subTitle.Text = "Visual Settings"
    subTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
    subTitle.Font = Enum.Font.SourceSansBold
    subTitle.TextSize = 15
    subTitle.ZIndex = 31

    local toggleVisualBtn = Instance.new("TextButton", subFrame)
    toggleVisualBtn.Position = UDim2.new(0.1, 0, 0.1, 0)
    toggleVisualBtn.Size = UDim2.new(0.8, 0, 0, 25)
    toggleVisualBtn.BackgroundColor3 = visualEnabled
        and Color3.fromRGB(40, 160, 60)
        or Color3.fromRGB(180, 40, 40)

    toggleVisualBtn.Text = "Visual Shapes: "
        .. (visualEnabled and "ON" or "OFF")

    toggleVisualBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    toggleVisualBtn.Font = Enum.Font.SourceSansBold
    toggleVisualBtn.TextSize = 12
    toggleVisualBtn.ZIndex = 31

    Instance.new("UICorner", toggleVisualBtn).CornerRadius = UDim.new(0, 6)

    toggleVisualBtn.MouseButton1Click:Connect(function()
        visualEnabled = not visualEnabled

        toggleVisualBtn.Text = "Visual Shapes: "
            .. (visualEnabled and "ON" or "OFF")

        toggleVisualBtn.BackgroundColor3 = visualEnabled
            and Color3.fromRGB(40, 160, 60)
            or Color3.fromRGB(180, 40, 40)

        updateAimVisual()
    end)

    local shapeLabel = Instance.new("TextLabel", subFrame)
    shapeLabel.Position = UDim2.new(0.25, 0, 0.21, 0)
    shapeLabel.Size = UDim2.new(0.5, 0, 0, 25)
    shapeLabel.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
    shapeLabel.Text = "Shape: " .. aimShapes[currentShapeIndex]
    shapeLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    shapeLabel.Font = Enum.Font.SourceSansBold
    shapeLabel.TextSize = 12
    shapeLabel.ZIndex = 31

    Instance.new("UICorner", shapeLabel).CornerRadius = UDim.new(0, 6)

    local shapeLeft = Instance.new("TextButton", subFrame)
    shapeLeft.Position = UDim2.new(0.08, 0, 0.21, 0)
    shapeLeft.Size = UDim2.new(0, 25, 0, 25)
    shapeLeft.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
    shapeLeft.Text = "◀"
    shapeLeft.TextColor3 = Color3.fromRGB(255, 255, 255)
    shapeLeft.ZIndex = 31

    Instance.new("UICorner", shapeLeft).CornerRadius = UDim.new(0, 6)

    local shapeRight = Instance.new("TextButton", subFrame)
    shapeRight.Position = UDim2.new(0.8, 0, 0.21, 0)
    shapeRight.Size = UDim2.new(0, 25, 0, 25)
    shapeRight.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
    shapeRight.Text = "▶"
    shapeRight.TextColor3 = Color3.fromRGB(255, 255, 255)
    shapeRight.ZIndex = 31

    Instance.new("UICorner", shapeRight).CornerRadius = UDim.new(0, 6)

    shapeLeft.MouseButton1Click:Connect(function()
        currentShapeIndex = currentShapeIndex - 1

        if currentShapeIndex < 1 then
            currentShapeIndex = #aimShapes
        end

        shapeLabel.Text = "Shape: " .. aimShapes[currentShapeIndex]
        updateAimVisual()
    end)

    shapeRight.MouseButton1Click:Connect(function()
        currentShapeIndex = currentShapeIndex + 1

        if currentShapeIndex > #aimShapes then
            currentShapeIndex = 1
        end

        shapeLabel.Text = "Shape: " .. aimShapes[currentShapeIndex]
        updateAimVisual()
    end)

    local sizeLabel = Instance.new("TextLabel", subFrame)
    sizeLabel.Position = UDim2.new(0.25, 0, 0.32, 0)
    sizeLabel.Size = UDim2.new(0.5, 0, 0, 25)
    sizeLabel.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
    sizeLabel.Text = "Size: " .. aimSize
    sizeLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    sizeLabel.Font = Enum.Font.SourceSansBold
    sizeLabel.TextSize = 12
    sizeLabel.ZIndex = 31

    Instance.new("UICorner", sizeLabel).CornerRadius = UDim.new(0, 6)

    local sizeLeft = Instance.new("TextButton", subFrame)
    sizeLeft.Position = UDim2.new(0.08, 0, 0.32, 0)
    sizeLeft.Size = UDim2.new(0, 25, 0, 25)
    sizeLeft.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
    sizeLeft.Text = "◀"
    sizeLeft.TextColor3 = Color3.fromRGB(255, 255, 255)
    sizeLeft.ZIndex = 31

    Instance.new("UICorner", sizeLeft).CornerRadius = UDim.new(0, 6)

    local sizeRight = Instance.new("TextButton", subFrame)
    sizeRight.Position = UDim2.new(0.8, 0, 0.32, 0)
    sizeRight.Size = UDim2.new(0, 25, 0, 25)
    sizeRight.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
    sizeRight.Text = "▶"
    sizeRight.TextColor3 = Color3.fromRGB(255, 255, 255)
    sizeRight.ZIndex = 31

    Instance.new("UICorner", sizeRight).CornerRadius = UDim.new(0, 6)

    sizeLeft.MouseButton1Click:Connect(function()
        aimSize = math.max(20, aimSize - 10)
        sizeLabel.Text = "Size: " .. aimSize
        updateAimVisual()
    end)

    sizeRight.MouseButton1Click:Connect(function()
        aimSize = math.min(300, aimSize + 10)
        sizeLabel.Text = "Size: " .. aimSize
        updateAimVisual()
    end)
    local colorLabel = Instance.new("TextLabel", subFrame)
    colorLabel.Position = UDim2.new(0.25, 0, 0.43, 0)
    colorLabel.Size = UDim2.new(0.5, 0, 0, 25)
    colorLabel.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
    colorLabel.Text = "Aim: " .. availableColors[currentAimColorIdx].Name
    colorLabel.TextColor3 = availableColors[currentAimColorIdx].Color
    colorLabel.Font = Enum.Font.SourceSansBold
    colorLabel.TextSize = 12
    colorLabel.ZIndex = 31

    Instance.new("UICorner", colorLabel).CornerRadius = UDim.new(0, 6)

    local colorLeft = Instance.new("TextButton", subFrame)
    colorLeft.Position = UDim2.new(0.08, 0, 0.43, 0)
    colorLeft.Size = UDim2.new(0, 25, 0, 25)
    colorLeft.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
    colorLeft.Text = "◀"
    colorLeft.TextColor3 = Color3.fromRGB(255, 255, 255)
    colorLeft.ZIndex = 31

    Instance.new("UICorner", colorLeft).CornerRadius = UDim.new(0, 6)

    local colorRight = Instance.new("TextButton", subFrame)
    colorRight.Position = UDim2.new(0.8, 0, 0.43, 0)
    colorRight.Size = UDim2.new(0, 25, 0, 25)
    colorRight.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
    colorRight.Text = "▶"
    colorRight.TextColor3 = Color3.fromRGB(255, 255, 255)
    colorRight.ZIndex = 31

    Instance.new("UICorner", colorRight).CornerRadius = UDim.new(0, 6)

    colorLeft.MouseButton1Click:Connect(function()
        currentAimColorIdx = currentAimColorIdx - 1

        if currentAimColorIdx < 1 then
            currentAimColorIdx = #availableColors
        end

        colorLabel.Text = "Aim: " .. availableColors[currentAimColorIdx].Name
        colorLabel.TextColor3 = availableColors[currentAimColorIdx].Color

        updateAimVisual()
    end)

    colorRight.MouseButton1Click:Connect(function()
        currentAimColorIdx = currentAimColorIdx + 1

        if currentAimColorIdx > #availableColors then
            currentAimColorIdx = 1
        end

        colorLabel.Text = "Aim: " .. availableColors[currentAimColorIdx].Name
        colorLabel.TextColor3 = availableColors[currentAimColorIdx].Color

        updateAimVisual()
    end)

    local hlLabel = Instance.new("TextLabel", subFrame)
    hlLabel.Position = UDim2.new(0.25, 0, 0.54, 0)
    hlLabel.Size = UDim2.new(0.5, 0, 0, 25)
    hlLabel.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
    hlLabel.Text = "HL Color: " .. availableColors[currentHighlightColorIdx].Name
    hlLabel.TextColor3 = availableColors[currentHighlightColorIdx].Color
    hlLabel.Font = Enum.Font.SourceSansBold
    hlLabel.TextSize = 12
    hlLabel.ZIndex = 31

    Instance.new("UICorner", hlLabel).CornerRadius = UDim.new(0, 6)

    local hlLeft = Instance.new("TextButton", subFrame)
    hlLeft.Position = UDim2.new(0.08, 0, 0.54, 0)
    hlLeft.Size = UDim2.new(0, 25, 0, 25)
    hlLeft.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
    hlLeft.Text = "◀"
    hlLeft.TextColor3 = Color3.fromRGB(255, 255, 255)
    hlLeft.ZIndex = 31

    Instance.new("UICorner", hlLeft).CornerRadius = UDim.new(0, 6)

    local hlRight = Instance.new("TextButton", subFrame)
    hlRight.Position = UDim2.new(0.8, 0, 0.54, 0)
    hlRight.Size = UDim2.new(0, 25, 0, 25)
    hlRight.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
    hlRight.Text = "▶"
    hlRight.TextColor3 = Color3.fromRGB(255, 255, 255)
    hlRight.ZIndex = 31

    Instance.new("UICorner", hlRight).CornerRadius = UDim.new(0, 6)

    hlLeft.MouseButton1Click:Connect(function()
        currentHighlightColorIdx = currentHighlightColorIdx - 1

        if currentHighlightColorIdx < 1 then
            currentHighlightColorIdx = #availableColors
        end

        hlLabel.Text = "HL Color: "
            .. availableColors[currentHighlightColorIdx].Name

        hlLabel.TextColor3 =
            availableColors[currentHighlightColorIdx].Color
    end)

    hlRight.MouseButton1Click:Connect(function()
        currentHighlightColorIdx = currentHighlightColorIdx + 1

        if currentHighlightColorIdx > #availableColors then
            currentHighlightColorIdx = 1
        end

        hlLabel.Text = "HL Color: "
            .. availableColors[currentHighlightColorIdx].Name

        hlLabel.TextColor3 =
            availableColors[currentHighlightColorIdx].Color
    end)

    local modeLabel = Instance.new("TextLabel", subFrame)
    modeLabel.Position = UDim2.new(0.25, 0, 0.65, 0)
    modeLabel.Size = UDim2.new(0.5, 0, 0, 25)
    modeLabel.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
    modeLabel.Text = "HL Mode: " .. hlModes[currentHlModeIdx]
    modeLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    modeLabel.Font = Enum.Font.SourceSansBold
    modeLabel.TextSize = 11
    modeLabel.ZIndex = 31

    Instance.new("UICorner", modeLabel).CornerRadius = UDim.new(0, 6)

    local modeLeft = Instance.new("TextButton", subFrame)
    modeLeft.Position = UDim2.new(0.08, 0, 0.65, 0)
    modeLeft.Size = UDim2.new(0, 25, 0, 25)
    modeLeft.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
    modeLeft.Text = "◀"
    modeLeft.TextColor3 = Color3.fromRGB(255, 255, 255)
    modeLeft.ZIndex = 31

    Instance.new("UICorner", modeLeft).CornerRadius = UDim.new(0, 6)

    local modeRight = Instance.new("TextButton", subFrame)
    modeRight.Position = UDim2.new(0.8, 0, 0.65, 0)
    modeRight.Size = UDim2.new(0, 25, 0, 25)
    modeRight.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
    modeRight.Text = "▶"
    modeRight.TextColor3 = Color3.fromRGB(255, 255, 255)
    modeRight.ZIndex = 31

    Instance.new("UICorner", modeRight).CornerRadius = UDim.new(0, 6)

    modeLeft.MouseButton1Click:Connect(function()
        currentHlModeIdx = currentHlModeIdx - 1

        if currentHlModeIdx < 1 then
            currentHlModeIdx = #hlModes
        end

        modeLabel.Text = "HL Mode: " .. hlModes[currentHlModeIdx]
    end)

    modeRight.MouseButton1Click:Connect(function()
        currentHlModeIdx = currentHlModeIdx + 1

        if currentHlModeIdx > #hlModes then
            currentHlModeIdx = 1
        end

        modeLabel.Text = "HL Mode: " .. hlModes[currentHlModeIdx]
    end)

    local addonsBtn = Instance.new("TextButton", subFrame)
    addonsBtn.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
    addonsBtn.Position = UDim2.new(0.08, 0, 0.84, 0)
    addonsBtn.Size = UDim2.new(0, 28, 0, 28)
    addonsBtn.Text = "🧩"
    addonsBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    addonsBtn.Font = Enum.Font.SourceSansBold
    addonsBtn.TextSize = 14
    addonsBtn.ZIndex = 31

    Instance.new("UICorner", addonsBtn).CornerRadius = UDim.new(0, 6)

    addonsBtn.MouseButton1Click:Connect(function()
        subFrame:Destroy()
        openAddonsMenu()
    end)

    local applyBtn = Instance.new("TextButton", subFrame)
    applyBtn.BackgroundColor3 = Color3.fromRGB(138, 43, 226)
    applyBtn.Position = UDim2.new(0.23, 0, 0.84, 0)
    applyBtn.Size = UDim2.new(0.52, 0, 0, 28)
    applyBtn.Text = "Apply & Save"
    applyBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    applyBtn.Font = Enum.Font.SourceSansBold
    applyBtn.TextSize = 12
    applyBtn.ZIndex = 31

    Instance.new("UICorner", applyBtn).CornerRadius = UDim.new(0, 6)

    local notifMenuBtn = Instance.new("TextButton", subFrame)
    notifMenuBtn.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
    notifMenuBtn.Position = UDim2.new(0.78, 0, 0.84, 0)
    notifMenuBtn.Size = UDim2.new(0, 28, 0, 28)
    notifMenuBtn.Text = "🔔"
    notifMenuBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    notifMenuBtn.Font = Enum.Font.SourceSansBold
    notifMenuBtn.TextSize = 14
    notifMenuBtn.ZIndex = 31

    Instance.new("UICorner", notifMenuBtn).CornerRadius = UDim.new(0, 6)

    notifMenuBtn.MouseButton1Click:Connect(function()
        subFrame:Destroy()
        openNotificationMenu()
    end)

    applyBtn.MouseButton1Click:Connect(function()
        espHighlight.FillColor =
            availableColors[currentHighlightColorIdx].Color

        updateAimVisual()

        subFrame:Destroy()

        if a:FindFirstChild("SafetyFrame") then
            a.SafetyFrame:Destroy()
        end
    end)
end
--========================================================--
-- PRESET EDIT MENU
--========================================================--

local function openPresetEditMenu(presetKey)
    if a:FindFirstChild("PresetEditFrame") then
        a.PresetEditFrame:Destroy()
    end

    local editFrame = Instance.new("Frame", a)
    editFrame.ZIndex = 20
    editFrame.Name = "PresetEditFrame"
    editFrame.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
    editFrame.Position = UDim2.new(0.5, -120, 0.5, -110)
    editFrame.Size = UDim2.new(0, 240, 0, 220)
    editFrame.ZIndex = 30

    Instance.new("UICorner", editFrame).CornerRadius = UDim.new(0, 10)

    local stroke = Instance.new("UIStroke", editFrame)
    stroke.Color = Color3.fromRGB(138, 43, 226)
    stroke.Thickness = 2

    local presetData = activePresets[presetKey]

    local title = Instance.new("TextLabel", editFrame)
    title.BackgroundTransparency = 1
    title.Size = UDim2.new(1, 0, 0, 30)
    title.Text = "Edit: " .. presetData.Title
    title.TextColor3 = Color3.fromRGB(255, 255, 255)
    title.Font = Enum.Font.SourceSansBold
    title.TextSize = 14
    title.ZIndex = 31

    local spdLabel = Instance.new("TextLabel", editFrame)
    spdLabel.Position = UDim2.new(0.25, 0, 0.18, 0)
    spdLabel.Size = UDim2.new(0.5, 0, 0, 26)
    spdLabel.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
    spdLabel.Text = "Speed: " .. presetData.Speed
    spdLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    spdLabel.Font = Enum.Font.SourceSansBold
    spdLabel.TextSize = 12
    spdLabel.ZIndex = 31

    Instance.new("UICorner", spdLabel).CornerRadius = UDim.new(0, 6)

    local spdLeft = Instance.new("TextButton", editFrame)
    spdLeft.Position = UDim2.new(0.08, 0, 0.18, 0)
    spdLeft.Size = UDim2.new(0, 26, 0, 26)
    spdLeft.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
    spdLeft.Text = "◀"
    spdLeft.TextColor3 = Color3.fromRGB(255, 255, 255)
    spdLeft.ZIndex = 31

    Instance.new("UICorner", spdLeft).CornerRadius = UDim.new(0, 6)

    local spdRight = Instance.new("TextButton", editFrame)
    spdRight.Position = UDim2.new(0.8, 0, 0.18, 0)
    spdRight.Size = UDim2.new(0, 26, 0, 26)
    spdRight.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
    spdRight.Text = "▶"
    spdRight.TextColor3 = Color3.fromRGB(255, 255, 255)
    spdRight.ZIndex = 31

    Instance.new("UICorner", spdRight).CornerRadius = UDim.new(0, 6)

    spdLeft.MouseButton1Click:Connect(function()
        presetData.Speed = math.max(16, presetData.Speed - 2)
        spdLabel.Text = "Speed: " .. presetData.Speed
    end)

    spdRight.MouseButton1Click:Connect(function()
        presetData.Speed = math.min(100, presetData.Speed + 2)
        spdLabel.Text = "Speed: " .. presetData.Speed
    end)

    local smtLabel = Instance.new("TextLabel", editFrame)
    smtLabel.Position = UDim2.new(0.25, 0, 0.36, 0)
    smtLabel.Size = UDim2.new(0.5, 0, 0, 26)
    smtLabel.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
    smtLabel.Text = "Smooth: " .. tostring(presetData.Smooth)
    smtLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    smtLabel.Font = Enum.Font.SourceSansBold
    smtLabel.TextSize = 12
    smtLabel.ZIndex = 31

    Instance.new("UICorner", smtLabel).CornerRadius = UDim.new(0, 6)

    local smtLeft = Instance.new("TextButton", editFrame)
    smtLeft.Position = UDim2.new(0.08, 0, 0.36, 0)
    smtLeft.Size = UDim2.new(0, 26, 0, 26)
    smtLeft.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
    smtLeft.Text = "◀"
    smtLeft.TextColor3 = Color3.fromRGB(255, 255, 255)
    smtLeft.ZIndex = 31

    Instance.new("UICorner", smtLeft).CornerRadius = UDim.new(0, 6)

    local smtRight = Instance.new("TextButton", editFrame)
    smtRight.Position = UDim2.new(0.8, 0, 0.36, 0)
    smtRight.Size = UDim2.new(0, 26, 0, 26)
    smtRight.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
    smtRight.Text = "▶"
    smtRight.TextColor3 = Color3.fromRGB(255, 255, 255)
    smtRight.ZIndex = 31

    Instance.new("UICorner", smtRight).CornerRadius = UDim.new(0, 6)

    smtLeft.MouseButton1Click:Connect(function()
        presetData.Smooth = math.max(
            0,
            math.floor(
                (presetData.Smooth - 0.05) * 100 + 0.5
            ) / 100
        )

        smtLabel.Text = "Smooth: " .. tostring(presetData.Smooth)
    end)

    smtRight.MouseButton1Click:Connect(function()
        presetData.Smooth = math.min(
            1,
            math.floor(
                (presetData.Smooth + 0.05) * 100 + 0.5
            ) / 100
        )

        smtLabel.Text = "Smooth: " .. tostring(presetData.Smooth)
    end)

    local jmpLabel = Instance.new("TextLabel", editFrame)
    jmpLabel.Position = UDim2.new(0.25, 0, 0.54, 0)
    jmpLabel.Size = UDim2.new(0.5, 0, 0, 26)
    jmpLabel.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
    jmpLabel.Text = "Inf Jump: "
        .. (presetData.InfJump and "ON" or "OFF")

    jmpLabel.TextColor3 = presetData.InfJump
        and Color3.fromRGB(65, 255, 65)
        or Color3.fromRGB(255, 65, 65)

    jmpLabel.Font = Enum.Font.SourceSansBold
    jmpLabel.TextSize = 12
    jmpLabel.ZIndex = 31

    Instance.new("UICorner", jmpLabel).CornerRadius = UDim.new(0, 6)

    local jmpBtnLeft = Instance.new("TextButton", editFrame)
    jmpBtnLeft.Position = UDim2.new(0.08, 0, 0.54, 0)
    jmpBtnLeft.Size = UDim2.new(0, 26, 0, 26)
    jmpBtnLeft.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
    jmpBtnLeft.Text = "◀"
    jmpBtnLeft.TextColor3 = Color3.fromRGB(255, 255, 255)
    jmpBtnLeft.ZIndex = 31

    Instance.new("UICorner", jmpBtnLeft).CornerRadius = UDim.new(0, 6)

    local jmpBtnRight = Instance.new("TextButton", editFrame)
    jmpBtnRight.Position = UDim2.new(0.8, 0, 0.54, 0)
    jmpBtnRight.Size = UDim2.new(0, 26, 0, 26)
    jmpBtnRight.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
    jmpBtnRight.Text = "▶"
    jmpBtnRight.TextColor3 = Color3.fromRGB(255, 255, 255)
    jmpBtnRight.ZIndex = 31

    Instance.new("UICorner", jmpBtnRight).CornerRadius = UDim.new(0, 6)

    local function toggleJump()
        presetData.InfJump = not presetData.InfJump

        jmpLabel.Text = "Inf Jump: "
            .. (presetData.InfJump and "ON" or "OFF")

        jmpLabel.TextColor3 = presetData.InfJump
            and Color3.fromRGB(65, 255, 65)
            or Color3.fromRGB(255, 65, 65)
    end

    jmpBtnLeft.MouseButton1Click:Connect(toggleJump)
    jmpBtnRight.MouseButton1Click:Connect(toggleJump)

    local saveBtn = Instance.new("TextButton", editFrame)
    saveBtn.BackgroundColor3 = Color3.fromRGB(40, 160, 60)
    saveBtn.Position = UDim2.new(0.1, 0, 0.76, 0)
    saveBtn.Size = UDim2.new(0.8, 0, 0, 28)
    saveBtn.Text = "Select & Apply"
    saveBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    saveBtn.Font = Enum.Font.SourceSansBold
    saveBtn.TextSize = 13
    saveBtn.ZIndex = 31

    Instance.new("UICorner", saveBtn).CornerRadius = UDim.new(0, 6)

    saveBtn.MouseButton1Click:Connect(function()
        currentPresetName = presetKey
        y = presetData.Speed
        smoothness = presetData.Smooth
        infJumpEnabled = presetData.InfJump

        editFrame:Destroy()

        if a:FindFirstChild("SafetyFrame") then
            a.SafetyFrame:Destroy()
        end
    end)
end
--========================================================--
-- RESET CONFIRMATION
--========================================================--

local function showResetConfirmation()
    if a:FindFirstChild("ResetConfirmFrame") then
        a.ResetConfirmFrame:Destroy()
    end

    local confirmBox = Instance.new("Frame", a)
    confirmBox.ZIndex = 20
    confirmBox.Name = "ResetConfirmFrame"
    confirmBox.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
    confirmBox.Position = UDim2.new(0.5, -110, 0.5, -50)
    confirmBox.Size = UDim2.new(0, 220, 0, 100)
    confirmBox.ZIndex = 50

    Instance.new("UICorner", confirmBox).CornerRadius = UDim.new(0, 10)

    local stroke = Instance.new("UIStroke", confirmBox)
    stroke.Color = Color3.fromRGB(220, 50, 50)
    stroke.Thickness = 2

    local text = Instance.new("TextLabel", confirmBox)
    text.BackgroundTransparency = 1
    text.Position = UDim2.new(0, 10, 0, 10)
    text.Size = UDim2.new(1, -20, 0, 40)
    text.Font = Enum.Font.SourceSansBold
    text.Text = "Reset all settings\nto defaults?"
    text.TextColor3 = Color3.fromRGB(255, 255, 255)
    text.TextSize = 14
    text.ZIndex = 51

    local yes = Instance.new("TextButton", confirmBox)
    yes.BackgroundColor3 = Color3.fromRGB(40, 160, 60)
    yes.Position = UDim2.new(0.1, 0, 0.6, 0)
    yes.Size = UDim2.new(0, 80, 0, 26)
    yes.Font = Enum.Font.SourceSansBold
    yes.Text = "Yes"
    yes.TextColor3 = Color3.fromRGB(255, 255, 255)
    yes.TextSize = 13
    yes.ZIndex = 51

    Instance.new("UICorner", yes).CornerRadius = UDim.new(0, 6)

    local no = Instance.new("TextButton", confirmBox)
    no.BackgroundColor3 = Color3.fromRGB(180, 40, 40)
    no.Position = UDim2.new(0.52, 0, 0.6, 0)
    no.Size = UDim2.new(0, 80, 0, 26)
    no.Font = Enum.Font.SourceSansBold
    no.Text = "No"
    no.TextColor3 = Color3.fromRGB(255, 255, 255)
    no.TextSize = 13
    no.ZIndex = 51

    Instance.new("UICorner", no).CornerRadius = UDim.new(0, 6)

    no.MouseButton1Click:Connect(function()
        confirmBox:Destroy()
    end)

    yes.MouseButton1Click:Connect(function()
        for key, value in pairs(defaultPresets) do
            activePresets[key].Speed = value.Speed
            activePresets[key].Smooth = value.Smooth
            activePresets[key].InfJump = value.InfJump
        end

        currentPresetName = "Medium"
        y = activePresets.Medium.Speed
        smoothness = activePresets.Medium.Smooth
        infJumpEnabled = activePresets.Medium.InfJump

        visualEnabled = false
        notificationsEnabled = false
        ultWarnEnabled = false
        currentHlModeIdx = 1

        addonPrediction = false
        predictionStrength = 0.12
        if bindPredictionLabel then
            bindPredictionLabel.Text = string.format("Prediction: %.2f", predictionStrength)
            bindPredictionFill.Size = UDim2.new(predictionStrength / 0.5, 0, 1, 0)
            bindPredictionKnob.Position = UDim2.new(predictionStrength / 0.5, 0, 0.5, 0)
        end
        if predictionToggle then updatePredictionToggle() end
        addonTeamCheck = false
        addonTargetLine = false
        addonShake = false
        addonLowHealthSafe = false
        addonTargetStats = false

        statsFrame.Visible = false
        targetLine.Visible = false

        updateAimVisual()

        confirmBox:Destroy()
    end)
end

--========================================================--
-- SAFETY MENU
--========================================================--

local function showSafetyMenu()
    if a:FindFirstChild("SafetyFrame") then
        a.SafetyFrame:Destroy()
        return
    end

    local menuFrame = Instance.new("Frame", a)
    menuFrame.ZIndex = 20
    menuFrame.Name = "SafetyFrame"
    menuFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
    menuFrame.Position = UDim2.new(0.5, -125, 0.5, -110)
    menuFrame.Size = UDim2.new(0, 250, 0, 220)
    menuFrame.ZIndex = 20

    Instance.new("UICorner", menuFrame).CornerRadius = UDim.new(0, 12)

    local stroke = Instance.new("UIStroke", menuFrame)
    stroke.Color = Color3.fromRGB(138, 43, 226)
    stroke.Thickness = 2

    local titleLabel = Instance.new("TextLabel", menuFrame)
    titleLabel.BackgroundTransparency = 1
    titleLabel.Position = UDim2.new(0, 12, 0, 6)
    titleLabel.Size = UDim2.new(0, 180, 0, 25)
    titleLabel.Text = "Safety Settings"
    titleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    titleLabel.TextSize = 15
    titleLabel.Font = Enum.Font.SourceSansBold
    titleLabel.TextXAlignment = Enum.TextXAlignment.Left
    titleLabel.ZIndex = 21

    local resetBtn = Instance.new("TextButton", menuFrame)
    resetBtn.Name = "ResetBtn"
    resetBtn.Position = UDim2.new(0.85, 0, 0.05, 0)
    resetBtn.Size = UDim2.new(0, 20, 0, 20)
    resetBtn.BackgroundColor3 = Color3.fromRGB(200, 40, 40)
    resetBtn.Text = "R"
    resetBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    resetBtn.Font = Enum.Font.SourceSansBold
    resetBtn.TextSize = 11
    resetBtn.ZIndex = 22

    Instance.new("UICorner", resetBtn).CornerRadius = UDim.new(0, 4)

    resetBtn.MouseButton1Click:Connect(function()
        showResetConfirmation()
    end)

    local btnConfigs = {
        {
            Key = "High",
            Text = "High Safety (Legit)",
            Color = Color3.fromRGB(40, 180, 80)
        },

        {
            Key = "Medium",
            Text = "Medium Safety (Normal)",
            Color = Color3.fromRGB(230, 140, 30)
        },

        {
            Key = "Low",
            Text = "Low Safety (Rage)",
            Color = Color3.fromRGB(220, 50, 50)
        }
    }

    for idx, cfg in ipairs(btnConfigs) do
        local btn = Instance.new("TextButton", menuFrame)
        btn.BackgroundColor3 = cfg.Color
        btn.Position = UDim2.new(
            0.08,
            0,
            0.18 + (idx - 1) * 0.18,
            0
        )

        btn.Size = UDim2.new(0.84, 0, 0, 30)
        btn.Text = cfg.Text
        btn.TextColor3 = Color3.fromRGB(255, 255, 255)
        btn.Font = Enum.Font.SourceSansBold
        btn.TextSize = 13
        btn.ZIndex = 21

        Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)

        btn.MouseButton1Click:Connect(function()
            openPresetEditMenu(cfg.Key)
        end)
    end

    local visualSettingsBtn = Instance.new("TextButton", menuFrame)
    visualSettingsBtn.BackgroundColor3 = Color3.fromRGB(70, 30, 120)
    visualSettingsBtn.Position = UDim2.new(0.08, 0, 0.76, 0)
    visualSettingsBtn.Size = UDim2.new(0.84, 0, 0, 30)
    visualSettingsBtn.Text = "⚙ Aim & Visual Settings"
    visualSettingsBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    visualSettingsBtn.Font = Enum.Font.SourceSansBold
    visualSettingsBtn.TextSize = 12
    visualSettingsBtn.ZIndex = 21

    Instance.new("UICorner", visualSettingsBtn).CornerRadius = UDim.new(0, 6)

    visualSettingsBtn.MouseButton1Click:Connect(function()
        openAimAppearanceMenu()
    end)
end
--========================================================--
-- MAIN BUTTON HOLD / CLICK
--========================================================--

local isHolding = false
local holdTween = nil
local safeZoneRadius = 40

c.InputBegan:Connect(function(m)
    if m.UserInputType == Enum.UserInputType.MouseButton1
        or m.UserInputType == Enum.UserInputType.Touch then

        isHolding = true

        holdProgressBar.Size = UDim2.new(0, 0, 1, 0)

        holdTween = TweenService:Create(
            holdProgressBar,
            TweenInfo.new(1.5, Enum.EasingStyle.Linear),
            {
                Size = UDim2.new(1, 0, 1, 0)
            }
        )

        holdTween:Play()
    end
end)

c.InputEnded:Connect(function(m)
    if m.UserInputType == Enum.UserInputType.MouseButton1
        or m.UserInputType == Enum.UserInputType.Touch then

        local holdTimeElapsed = false

        if holdTween then
            if holdProgressBar.Size.X.Scale >= 0.95 then
                holdTimeElapsed = true
            end

            holdTween:Cancel()
        end

        holdProgressBar.Size = UDim2.new(0, 0, 1, 0)

        local endPos = Vector2.new(
            m.Position.X,
            m.Position.Y
        )

        local dragDistance = (
            endPos - dragStartPos
        ).Magnitude

        if dragDistance > safeZoneRadius then
            isHolding = false
            return
        end

        if holdTimeElapsed then
            showSafetyMenu()
        else
            toggleAim()
        end

        isHolding = false
    end
end)

--========================================================--
-- MAIN LOOP
--========================================================--

local lastUltState = false

connect(RunService.RenderStepped,function()
    -- Low Health Safe
    if u
        and addonLowHealthSafe
        and r.Character
        and r.Character:FindFirstChild("Humanoid") then

        local myHum = r.Character.Humanoid

        if (myHum.Health / myHum.MaxHealth) <= 0.2 then
            disableAim()

            sendNotification(
                "🚨 Low Health! Aim Disabled Safely",
                Color3.fromRGB(255, 40, 40)
            )

            return
        end
    end

    if u then
        if r.Character
            and r.Character:FindFirstChild("Humanoid") then

            if r.Character.Humanoid.WalkSpeed ~= y then
                r.Character.Humanoid.WalkSpeed = y
            end

            r.Character.Humanoid.CameraOffset = Vector3.new(0, 4, 0)
        end

        local targetModel = v

        if targetModel
            and targetModel:FindFirstChild("HumanoidRootPart")
            and targetModel:FindFirstChild("Humanoid")
            and targetModel.Humanoid.Health > 0 then

            local targetPart =
                targetModel:FindFirstChild("Head")
                or targetModel.HumanoidRootPart

            local targetPos = targetPart.Position

            -- Prediction
            if addonPrediction then
                local targetVel =
                    targetModel.HumanoidRootPart.Velocity

                targetPos = targetPos + (targetVel * predictionStrength)
            end

            -- Realistic Shake
            if addonShake then
                local shakeOffset = Vector3.new(
                    (math.random() - 0.5) * 0.25,
                    (math.random() - 0.5) * 0.25,
                    (math.random() - 0.5) * 0.25
                )

                targetPos = targetPos + shakeOffset
            end

            if smoothness > 0 then
                s.CFrame = s.CFrame:Lerp(
                    CFrame.new(
                        s.CFrame.Position,
                        targetPos
                    ),
                    smoothness
                )
            else
                s.CFrame = CFrame.new(
                    s.CFrame.Position,
                    targetPos
                )
            end

            if espHighlight.Parent ~= targetModel then
                espHighlight.Parent = targetModel
            end

            -- Target Line
            if addonTargetLine
                and r.Character
                and r.Character:FindFirstChild("HumanoidRootPart") then

                local myPos2D, onScreen1 =
                    s:WorldToViewportPoint(
                        r.Character.HumanoidRootPart.Position
                    )

                local targetPos2D, onScreen2 =
                    s:WorldToViewportPoint(
                        targetModel.HumanoidRootPart.Position
                    )

                if onScreen1 and onScreen2 then
                    targetLine.From =
                        Vector2.new(myPos2D.X, myPos2D.Y)

                    targetLine.To =
                        Vector2.new(targetPos2D.X, targetPos2D.Y)

                    targetLine.Visible = true
                else
                    targetLine.Visible = false
                end
            else
                targetLine.Visible = false
            end

            -- Target Stats
            if addonTargetStats then
                statsFrame.Visible = true

                statsName.Text =
                    "Target: " .. targetModel.Name

                local hum = targetModel.Humanoid

                statsHealth.Text =
                    "HP: "
                    .. math.floor(hum.Health)
                    .. "/"
                    .. math.floor(hum.MaxHealth)

                if r.Character
                    and r.Character:FindFirstChild("HumanoidRootPart") then

                    local dist =
                        math.floor(
                            (
                                r.Character.HumanoidRootPart.Position
                                - targetModel.HumanoidRootPart.Position
                            ).Magnitude
                        )

                    statsDist.Text =
                        "Distance: " .. dist .. "m"
                end
            else
                statsFrame.Visible = false
            end

            -- Highlight Modes
            local mode = hlModes[currentHlModeIdx]

            if mode == "Static" then

                espHighlight.FillColor =
                    availableColors[currentHighlightColorIdx].Color

            elseif mode == "Smooth RGB" then

                local hue = (tick() % 3) / 3

                espHighlight.FillColor =
                    Color3.fromHSV(hue, 0.9, 1)

            elseif mode == "Distance" then

                local myChar = r.Character

                if myChar
                    and myChar:FindFirstChild("HumanoidRootPart") then

                    local dist =
                        (
                            myChar.HumanoidRootPart.Position
                            - targetModel.HumanoidRootPart.Position
                        ).Magnitude

                    if dist <= 25 then
                        espHighlight.FillColor =
                            Color3.fromRGB(0, 255, 100)

                    elseif dist <= 60 then
                        espHighlight.FillColor =
                            Color3.fromRGB(255, 220, 0)

                    else
                        espHighlight.FillColor =
                            Color3.fromRGB(255, 40, 40)
                    end
                end

            elseif mode == "Health" then

                local hum = targetModel.Humanoid

                local hpPercent =
                    math.clamp(
                        hum.Health / hum.MaxHealth,
                        0,
                        1
                    )

                espHighlight.FillColor =
                    Color3.fromRGB(
                        255 * (1 - hpPercent),
                        255 * hpPercent,
                        0
                    )
            end

            -- Ult Warning
            if ultWarnEnabled then
                local hasUlt =
                    targetModel:FindFirstChild("Ultimate")
                    or targetModel:FindFirstChild("Awakening")
                    or targetModel:FindFirstChild("UltBar")

                if hasUlt and not lastUltState then
                    lastUltState = true

                    sendNotification(
                        "⚠️ WARNING: Target Used Ult!",
                        Color3.fromRGB(255, 40, 40)
                    )

                elseif not hasUlt then
                    lastUltState = false
                end
            end

        elseif u then

            if os.clock() - (env.PhantomAimUltimaBusca or 0) > 0.2 then
                env.PhantomAimUltimaBusca = os.clock()
                v = z()
            end
            lastUltState = false
            targetLine.Visible = false
            statsFrame.Visible = false

            if not v then
                espHighlight.Parent = nil

                c.Text = "Aim: X"
                c.TextColor3 = Color3.fromRGB(255, 165, 0)

            else
                c.Text = "Aim: 1"
                c.TextColor3 = Color3.fromRGB(65, 255, 65)

                sendNotification(
                    "Switched Target: " .. v.Name,
                    Color3.fromRGB(138, 43, 226)
                )
            end
        end
    end
end)
env.YangAimCleanup = function()
    disableAim()
    espHighlight:Destroy()
    targetLine:Remove()
    env.YangAimCleanup = nil
end

env.YangAimConfig = {
	get = function()
		return {
			BindKey = aimBindKeyCode.Name, BindMode = bindMode,
			Prediction = addonPrediction, PredictionStrength = predictionStrength,
			TeamCheck = addonTeamCheck, TargetLine = addonTargetLine, Shake = addonShake,
			LowHealthSafe = addonLowHealthSafe, TargetStats = addonTargetStats,
			Visual = visualEnabled, ShapeIndex = currentShapeIndex, HlModeIndex = currentHlModeIdx,
			AimColorIndex = currentAimColorIdx, HighlightColorIndex = currentHighlightColorIdx,
			AimSize = aimSize, Notifications = notificationsEnabled, UltWarn = ultWarnEnabled,
			Preset = currentPresetName, Speed = y, Smooth = smoothness, InfJump = infJumpEnabled,
			Presets = activePresets
		}
	end,
	set = function(cfg)
		if type(cfg) ~= "table" then return end
		if type(cfg.BindKey) == "string" then
			local kc = Enum.KeyCode[cfg.BindKey]
			if kc then aimBindKeyCode = kc; aimBindType = Enum.UserInputType.Keyboard end
		end
		if cfg.BindMode == "Hold" or cfg.BindMode == "Toggle" then bindMode = cfg.BindMode end
		aimBindName = aimBindKeyCode.Name
		if type(cfg.Prediction) == "boolean" then addonPrediction = cfg.Prediction end
		if type(cfg.PredictionStrength) == "number" then predictionStrength = math.clamp(cfg.PredictionStrength, 0, 0.5) end
		if type(cfg.TeamCheck) == "boolean" then addonTeamCheck = cfg.TeamCheck end
		if type(cfg.TargetLine) == "boolean" then addonTargetLine = cfg.TargetLine; if not addonTargetLine then targetLine.Visible = false end end
		if type(cfg.Shake) == "boolean" then addonShake = cfg.Shake end
		if type(cfg.LowHealthSafe) == "boolean" then addonLowHealthSafe = cfg.LowHealthSafe end
		if type(cfg.TargetStats) == "boolean" then addonTargetStats = cfg.TargetStats end
		if type(cfg.Visual) == "boolean" then visualEnabled = cfg.Visual end
		if type(cfg.ShapeIndex) == "number" then currentShapeIndex = math.clamp(math.floor(cfg.ShapeIndex), 1, #aimShapes) end
		if type(cfg.HlModeIndex) == "number" then currentHlModeIdx = math.clamp(math.floor(cfg.HlModeIndex), 1, #hlModes) end
		if type(cfg.AimColorIndex) == "number" then currentAimColorIdx = math.clamp(math.floor(cfg.AimColorIndex), 1, #availableColors) end
		if type(cfg.HighlightColorIndex) == "number" then currentHighlightColorIdx = math.clamp(math.floor(cfg.HighlightColorIndex), 1, #availableColors) end
		if type(cfg.AimSize) == "number" then aimSize = math.clamp(cfg.AimSize, 20, 300) end
		if type(cfg.Notifications) == "boolean" then notificationsEnabled = cfg.Notifications end
		if type(cfg.UltWarn) == "boolean" then ultWarnEnabled = cfg.UltWarn end
		if type(cfg.Preset) == "string" and activePresets[cfg.Preset] then currentPresetName = cfg.Preset end
		if type(cfg.Speed) == "number" then y = cfg.Speed end
		if type(cfg.Smooth) == "number" then smoothness = cfg.Smooth end
		if type(cfg.InfJump) == "boolean" then infJumpEnabled = cfg.InfJump end
		if type(cfg.Presets) == "table" then
			for k, v in pairs(cfg.Presets) do
				if type(activePresets[k]) == "table" and type(v) == "table" then
					for kk, vv in pairs(v) do activePresets[k][kk] = vv end
				end
			end
		end
		updateBindGui()
		updatePredictionToggle()
		updateAimVisual()
		if not u then c.Text = "Aim: 0"; c.TextColor3 = Color3.fromRGB(255, 65, 65) end
	end
}
label(S.aimPage,"Aim Lock",8,0,302,28,19,white)
local aimSettingsButton=button(S.aimPage,"Aim Lock Settings",8,330,302,34)
connect(aimSettingsButton.Activated,showSafetyMenu)

env.PhantomAimToggle = toggleAim
env.PhantomAimButton = c
env.PhantomAimIsOn = function() return u == true end



end

do
    local mobileOption=button(S.aimPage,"Botão flutuante — OFF",8,372,302,34)
    local mobile=create("TextButton",gui,{
        Name="AimMobileButton",Size=UDim2.fromOffset(82,64),
        Position=UDim2.new(1,-100,0.55,0),BackgroundColor3=Color3.fromRGB(28,23,40),
        BorderSizePixel=0,Text="",AutoButtonColor=false,Visible=false,ZIndex=30
    })
    round(mobile,16)
    local stroke=create("UIStroke",mobile,{Color=purple,Thickness=2})
    local title=create("TextLabel",mobile,{Size=UDim2.new(1,0,0,34),BackgroundTransparency=1,Text="◎ AIM",Font=Enum.Font.GothamBold,TextSize=17,TextColor3=white,ZIndex=31})
    local status=create("TextLabel",mobile,{Position=UDim2.fromOffset(0,34),Size=UDim2.new(1,0,0,23),BackgroundTransparency=1,Font=Enum.Font.GothamBold,TextSize=12,ZIndex=31})
    local function refreshMobile()
        status.Text=env.PhantomAimIsOn() and "ON" or "OFF"
        status.TextColor3=env.PhantomAimIsOn() and green or Color3.fromRGB(255,100,115)
        stroke.Color=env.PhantomAimIsOn() and green or purple
    end
    refreshMobile()
    connect(env.PhantomAimButton:GetPropertyChangedSignal("Text"),refreshMobile)
    local drag,origin,start,moved
    connect(mobileOption.Activated,function()
        mobile.Visible=not mobile.Visible
        mobileOption.Text=mobile.Visible and "Botão flutuante — ON" or "Botão flutuante — OFF"
        mobileOption.BackgroundColor3=mobile.Visible and Color3.fromRGB(48,35,68) or Color3.fromRGB(30,30,40)
        drag=nil
        refreshMobile()
    end)
    connect(mobile.InputBegan,function(input)
        if drag or (input.UserInputType~=Enum.UserInputType.Touch and input.UserInputType~=Enum.UserInputType.MouseButton1) then return end
        drag=input
        origin=Vector2.new(input.Position.X,input.Position.Y)
        start=mobile.AbsolutePosition
        moved=false
    end)
    connect(UIS.InputChanged,function(input)
        if not drag then return end
        if drag.UserInputType==Enum.UserInputType.Touch then
            if input~=drag then return end
        elseif input.UserInputType~=Enum.UserInputType.MouseMovement then return end
        local delta=Vector2.new(input.Position.X,input.Position.Y)-origin
        if delta.Magnitude>=7 then moved=true end
        if not moved then return end
        local camera=workspace.CurrentCamera
        if not camera then return end
        local inset=game:GetService("GuiService"):GetGuiInset()
        local limit=camera.ViewportSize-(gui.IgnoreGuiInset and Vector2.zero or inset)
        local pos=start+delta
        mobile.Position=UDim2.fromOffset(math.clamp(pos.X,0,math.max(0,limit.X-mobile.AbsoluteSize.X)),math.clamp(pos.Y,0,math.max(0,limit.Y-mobile.AbsoluteSize.Y)))
    end)
    connect(UIS.InputEnded,function(input)
        if input~=drag then return end
        drag=nil
        if not moved and mobile.Visible then env.PhantomAimToggle(); refreshMobile() end
    end)
    connect(UIS.WindowFocusReleased,function() drag=nil end)
end

