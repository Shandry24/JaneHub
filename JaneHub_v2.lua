-- ╔══════════════════════════════════════════╗
-- ║         JANE HUB v2 - Fixed             ║
-- ║     Ghost Mode | Fly | TP | SavePos     ║
-- ╚══════════════════════════════════════════╝

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local Player = Players.LocalPlayer
local Mouse = Player:GetMouse()

-- ══════════════════════════
--        VARIABLES
-- ══════════════════════════
local flyEnabled = false
local flySpeed = 50
local ghostEnabled = false
local savedLocation = nil
local hideKey = Enum.KeyCode.RightShift
local waitingForKey = false
local guiVisible = true

local flyBodyVelocity = nil
local flyBodyGyro = nil

-- Destroy old GUI if exists
local oldGui = game:GetService("CoreGui"):FindFirstChild("JaneHub")
if oldGui then oldGui:Destroy() end

-- ══════════════════════════
--         GUI SETUP
-- ══════════════════════════
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "JaneHub"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = game:GetService("CoreGui")

local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, 380, 0, 500)
MainFrame.Position = UDim2.new(0.5, -190, 0.5, -250)
MainFrame.BackgroundColor3 = Color3.fromRGB(10, 10, 18)
MainFrame.BorderSizePixel = 0
MainFrame.ClipsDescendants = true
MainFrame.Parent = ScreenGui

local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 16)
MainCorner.Parent = MainFrame

local Stroke = Instance.new("UIStroke")
Stroke.Color = Color3.fromRGB(180, 100, 255)
Stroke.Thickness = 1.5
Stroke.Transparency = 0.3
Stroke.Parent = MainFrame

local Gradient = Instance.new("UIGradient")
Gradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(10, 10, 20)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(20, 10, 35))
})
Gradient.Rotation = 135
Gradient.Parent = MainFrame

-- Top bar
local TopBar = Instance.new("Frame")
TopBar.Size = UDim2.new(1, 0, 0, 55)
TopBar.BackgroundColor3 = Color3.fromRGB(18, 10, 32)
TopBar.BorderSizePixel = 0
TopBar.Parent = MainFrame

local TopCorner = Instance.new("UICorner")
TopCorner.CornerRadius = UDim.new(0, 16)
TopCorner.Parent = TopBar

local TopFix = Instance.new("Frame")
TopFix.Size = UDim2.new(1, 0, 0.5, 0)
TopFix.Position = UDim2.new(0, 0, 0.5, 0)
TopFix.BackgroundColor3 = Color3.fromRGB(18, 10, 32)
TopFix.BorderSizePixel = 0
TopFix.Parent = TopBar

local LogoDot = Instance.new("Frame")
LogoDot.Size = UDim2.new(0, 10, 0, 10)
LogoDot.Position = UDim2.new(0, 18, 0.5, -5)
LogoDot.BackgroundColor3 = Color3.fromRGB(200, 120, 255)
LogoDot.BorderSizePixel = 0
LogoDot.Parent = TopBar
local LogoDotCorner = Instance.new("UICorner")
LogoDotCorner.CornerRadius = UDim.new(1, 0)
LogoDotCorner.Parent = LogoDot

local TitleLabel = Instance.new("TextLabel")
TitleLabel.Size = UDim2.new(0, 200, 1, 0)
TitleLabel.Position = UDim2.new(0, 36, 0, 0)
TitleLabel.BackgroundTransparency = 1
TitleLabel.Text = "Jane Hub"
TitleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
TitleLabel.TextSize = 20
TitleLabel.Font = Enum.Font.GothamBold
TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
TitleLabel.Parent = TopBar

local SubLabel = Instance.new("TextLabel")
SubLabel.Size = UDim2.new(0, 200, 0, 14)
SubLabel.Position = UDim2.new(0, 37, 0, 32)
SubLabel.BackgroundTransparency = 1
SubLabel.Text = "v2.0 • Exploit Hub"
SubLabel.TextColor3 = Color3.fromRGB(180, 100, 255)
SubLabel.TextSize = 11
SubLabel.Font = Enum.Font.Gotham
SubLabel.TextXAlignment = Enum.TextXAlignment.Left
SubLabel.Parent = TopBar

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 30, 0, 30)
CloseBtn.Position = UDim2.new(1, -42, 0.5, -15)
CloseBtn.BackgroundColor3 = Color3.fromRGB(200, 60, 80)
CloseBtn.Text = "✕"
CloseBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
CloseBtn.TextSize = 13
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.BorderSizePixel = 0
CloseBtn.Parent = TopBar
local CloseBtnCorner = Instance.new("UICorner")
CloseBtnCorner.CornerRadius = UDim.new(0, 8)
CloseBtnCorner.Parent = CloseBtn
CloseBtn.MouseButton1Click:Connect(function()
    ScreenGui:Destroy()
end)

local MinBtn = Instance.new("TextButton")
MinBtn.Size = UDim2.new(0, 30, 0, 30)
MinBtn.Position = UDim2.new(1, -80, 0.5, -15)
MinBtn.BackgroundColor3 = Color3.fromRGB(40, 30, 60)
MinBtn.Text = "−"
MinBtn.TextColor3 = Color3.fromRGB(200, 150, 255)
MinBtn.TextSize = 16
MinBtn.Font = Enum.Font.GothamBold
MinBtn.BorderSizePixel = 0
MinBtn.Parent = TopBar
local MinBtnCorner = Instance.new("UICorner")
MinBtnCorner.CornerRadius = UDim.new(0, 8)
MinBtnCorner.Parent = MinBtn

-- Content Frame
local ContentFrame = Instance.new("ScrollingFrame")
ContentFrame.Size = UDim2.new(1, -20, 1, -70)
ContentFrame.Position = UDim2.new(0, 10, 0, 60)
ContentFrame.BackgroundTransparency = 1
ContentFrame.BorderSizePixel = 0
ContentFrame.ScrollBarThickness = 3
ContentFrame.ScrollBarImageColor3 = Color3.fromRGB(180, 100, 255)
ContentFrame.CanvasSize = UDim2.new(0, 0, 0, 640)
ContentFrame.Parent = MainFrame

local ListLayout = Instance.new("UIListLayout")
ListLayout.Padding = UDim.new(0, 10)
ListLayout.Parent = ContentFrame

-- ══════════════════════════
--      HELPER FUNCTIONS
-- ══════════════════════════

local function createSectionLabel(text)
    local Lbl = Instance.new("TextLabel")
    Lbl.Size = UDim2.new(1, -10, 0, 22)
    Lbl.BackgroundTransparency = 1
    Lbl.Text = "  " .. text
    Lbl.TextColor3 = Color3.fromRGB(180, 100, 255)
    Lbl.TextSize = 12
    Lbl.Font = Enum.Font.GothamBold
    Lbl.TextXAlignment = Enum.TextXAlignment.Left
    Lbl.Parent = ContentFrame
    return Lbl
end

local function createCard()
    local Card = Instance.new("Frame")
    Card.Size = UDim2.new(1, -10, 0, 54)
    Card.BackgroundColor3 = Color3.fromRGB(22, 14, 38)
    Card.BorderSizePixel = 0
    Card.Parent = ContentFrame
    local CC = Instance.new("UICorner")
    CC.CornerRadius = UDim.new(0, 12)
    CC.Parent = Card
    local CS = Instance.new("UIStroke")
    CS.Color = Color3.fromRGB(80, 40, 120)
    CS.Thickness = 1
    CS.Transparency = 0.5
    CS.Parent = Card
    return Card
end

local function createToggle(card, labelText, callback)
    local Lbl = Instance.new("TextLabel")
    Lbl.Size = UDim2.new(0.7, 0, 1, 0)
    Lbl.Position = UDim2.new(0, 14, 0, 0)
    Lbl.BackgroundTransparency = 1
    Lbl.Text = labelText
    Lbl.TextColor3 = Color3.fromRGB(230, 220, 255)
    Lbl.TextSize = 13
    Lbl.Font = Enum.Font.Gotham
    Lbl.TextXAlignment = Enum.TextXAlignment.Left
    Lbl.Parent = card

    local ToggleBack = Instance.new("Frame")
    ToggleBack.Size = UDim2.new(0, 44, 0, 24)
    ToggleBack.Position = UDim2.new(1, -58, 0.5, -12)
    ToggleBack.BackgroundColor3 = Color3.fromRGB(40, 25, 65)
    ToggleBack.BorderSizePixel = 0
    ToggleBack.Parent = card
    local TBC = Instance.new("UICorner")
    TBC.CornerRadius = UDim.new(1, 0)
    TBC.Parent = ToggleBack

    local ToggleCircle = Instance.new("Frame")
    ToggleCircle.Size = UDim2.new(0, 18, 0, 18)
    ToggleCircle.Position = UDim2.new(0, 3, 0.5, -9)
    ToggleCircle.BackgroundColor3 = Color3.fromRGB(120, 80, 180)
    ToggleCircle.BorderSizePixel = 0
    ToggleCircle.Parent = ToggleBack
    local TCC = Instance.new("UICorner")
    TCC.CornerRadius = UDim.new(1, 0)
    TCC.Parent = ToggleCircle

    local state = false

    local function updateToggle()
        local targetPos = state and UDim2.new(0, 23, 0.5, -9) or UDim2.new(0, 3, 0.5, -9)
        local targetBg = state and Color3.fromRGB(180, 100, 255) or Color3.fromRGB(40, 25, 65)
        local targetCircle = state and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(120, 80, 180)
        TweenService:Create(ToggleCircle, TweenInfo.new(0.2), {Position = targetPos, BackgroundColor3 = targetCircle}):Play()
        TweenService:Create(ToggleBack, TweenInfo.new(0.2), {BackgroundColor3 = targetBg}):Play()
    end

    local ClickDetect = Instance.new("TextButton")
    ClickDetect.Size = UDim2.new(1, 0, 1, 0)
    ClickDetect.BackgroundTransparency = 1
    ClickDetect.Text = ""
    ClickDetect.Parent = card
    ClickDetect.MouseButton1Click:Connect(function()
        state = not state
        updateToggle()
        callback(state)
    end)
end

local function createButton(labelText, subText, btnText, callback)
    local Card = Instance.new("Frame")
    Card.Size = UDim2.new(1, -10, 0, 54)
    Card.BackgroundColor3 = Color3.fromRGB(22, 14, 38)
    Card.BorderSizePixel = 0
    Card.Parent = ContentFrame
    local CC = Instance.new("UICorner")
    CC.CornerRadius = UDim.new(0, 12)
    CC.Parent = Card
    local CS = Instance.new("UIStroke")
    CS.Color = Color3.fromRGB(80, 40, 120)
    CS.Thickness = 1
    CS.Transparency = 0.5
    CS.Parent = Card

    local Lbl = Instance.new("TextLabel")
    Lbl.Size = UDim2.new(0.6, 0, 0.55, 0)
    Lbl.Position = UDim2.new(0, 14, 0, 6)
    Lbl.BackgroundTransparency = 1
    Lbl.Text = labelText
    Lbl.TextColor3 = Color3.fromRGB(230, 220, 255)
    Lbl.TextSize = 13
    Lbl.Font = Enum.Font.GothamBold
    Lbl.TextXAlignment = Enum.TextXAlignment.Left
    Lbl.Parent = Card

    if subText ~= "" then
        local Sub = Instance.new("TextLabel")
        Sub.Size = UDim2.new(0.6, 0, 0.4, 0)
        Sub.Position = UDim2.new(0, 14, 0.55, 0)
        Sub.BackgroundTransparency = 1
        Sub.Text = subText
        Sub.TextColor3 = Color3.fromRGB(120, 100, 160)
        Sub.TextSize = 10
        Sub.Font = Enum.Font.Gotham
        Sub.TextXAlignment = Enum.TextXAlignment.Left
        Sub.Parent = Card
    end

    local Btn = Instance.new("TextButton")
    Btn.Size = UDim2.new(0, 90, 0, 30)
    Btn.Position = UDim2.new(1, -104, 0.5, -15)
    Btn.BackgroundColor3 = Color3.fromRGB(140, 60, 220)
    Btn.Text = btnText
    Btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    Btn.TextSize = 11
    Btn.Font = Enum.Font.GothamBold
    Btn.BorderSizePixel = 0
    Btn.Parent = Card
    local BtnC = Instance.new("UICorner")
    BtnC.CornerRadius = UDim.new(0, 8)
    BtnC.Parent = Btn

    Btn.MouseEnter:Connect(function()
        TweenService:Create(Btn, TweenInfo.new(0.15), {BackgroundColor3 = Color3.fromRGB(180, 90, 255)}):Play()
    end)
    Btn.MouseLeave:Connect(function()
        TweenService:Create(Btn, TweenInfo.new(0.15), {BackgroundColor3 = Color3.fromRGB(140, 60, 220)}):Play()
    end)
    Btn.MouseButton1Click:Connect(callback)
end

-- ══════════════════════════
--    SLIDER FIXED v2
-- ══════════════════════════
local function createSlider(labelText, minVal, maxVal, defaultVal, callback)
    local Card = Instance.new("Frame")
    Card.Size = UDim2.new(1, -10, 0, 72)
    Card.BackgroundColor3 = Color3.fromRGB(22, 14, 38)
    Card.BorderSizePixel = 0
    Card.Parent = ContentFrame
    local CC = Instance.new("UICorner")
    CC.CornerRadius = UDim.new(0, 12)
    CC.Parent = Card
    local CS = Instance.new("UIStroke")
    CS.Color = Color3.fromRGB(80, 40, 120)
    CS.Thickness = 1
    CS.Transparency = 0.5
    CS.Parent = Card

    local Lbl = Instance.new("TextLabel")
    Lbl.Size = UDim2.new(0.7, 0, 0, 24)
    Lbl.Position = UDim2.new(0, 14, 0, 8)
    Lbl.BackgroundTransparency = 1
    Lbl.Text = labelText
    Lbl.TextColor3 = Color3.fromRGB(230, 220, 255)
    Lbl.TextSize = 13
    Lbl.Font = Enum.Font.Gotham
    Lbl.TextXAlignment = Enum.TextXAlignment.Left
    Lbl.Parent = Card

    local ValLbl = Instance.new("TextLabel")
    ValLbl.Size = UDim2.new(0.3, -14, 0, 24)
    ValLbl.Position = UDim2.new(0.7, 0, 0, 8)
    ValLbl.BackgroundTransparency = 1
    ValLbl.Text = tostring(defaultVal)
    ValLbl.TextColor3 = Color3.fromRGB(180, 100, 255)
    ValLbl.TextSize = 14
    ValLbl.Font = Enum.Font.GothamBold
    ValLbl.TextXAlignment = Enum.TextXAlignment.Right
    ValLbl.Parent = Card

    -- Track background
    local TrackBack = Instance.new("Frame")
    TrackBack.Size = UDim2.new(1, -28, 0, 8)
    TrackBack.Position = UDim2.new(0, 14, 0, 46)
    TrackBack.BackgroundColor3 = Color3.fromRGB(40, 25, 65)
    TrackBack.BorderSizePixel = 0
    TrackBack.Parent = Card
    local TC = Instance.new("UICorner")
    TC.CornerRadius = UDim.new(1, 0)
    TC.Parent = TrackBack

    local initRatio = (defaultVal - minVal) / (maxVal - minVal)

    local TrackFill = Instance.new("Frame")
    TrackFill.Size = UDim2.new(initRatio, 0, 1, 0)
    TrackFill.BackgroundColor3 = Color3.fromRGB(180, 100, 255)
    TrackFill.BorderSizePixel = 0
    TrackFill.Parent = TrackBack
    local TFC = Instance.new("UICorner")
    TFC.CornerRadius = UDim.new(1, 0)
    TFC.Parent = TrackFill

    -- Handle
    local Handle = Instance.new("Frame")
    Handle.Size = UDim2.new(0, 18, 0, 18)
    Handle.AnchorPoint = Vector2.new(0.5, 0.5)
    Handle.Position = UDim2.new(initRatio, 0, 0.5, 0)
    Handle.BackgroundColor3 = Color3.fromRGB(220, 160, 255)
    Handle.BorderSizePixel = 0
    Handle.ZIndex = 5
    Handle.Parent = TrackBack
    local HC = Instance.new("UICorner")
    HC.CornerRadius = UDim.new(1, 0)
    HC.Parent = Handle

    -- Invisible button over entire track for clicking
    local TrackBtn = Instance.new("TextButton")
    TrackBtn.Size = UDim2.new(1, 0, 0, 30)
    TrackBtn.Position = UDim2.new(0, 0, 0.5, -15)
    TrackBtn.BackgroundTransparency = 1
    TrackBtn.Text = ""
    TrackBtn.ZIndex = 6
    TrackBtn.Parent = TrackBack

    local isDragging = false

    local function updateFromMouse(mouseX)
        local absPos = TrackBack.AbsolutePosition.X
        local absSize = TrackBack.AbsoluteSize.X
        local ratio = math.clamp((mouseX - absPos) / absSize, 0, 1)
        local value = math.floor(minVal + ratio * (maxVal - minVal))
        TrackFill.Size = UDim2.new(ratio, 0, 1, 0)
        Handle.Position = UDim2.new(ratio, 0, 0.5, 0)
        ValLbl.Text = tostring(value)
        callback(value)
    end

    TrackBtn.MouseButton1Down:Connect(function()
        isDragging = true
        updateFromMouse(UserInputService:GetMouseLocation().X)
    end)

    -- Also allow dragging the handle itself
    Handle.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 then
            isDragging = true
        end
    end)

    UserInputService.InputEnded:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 then
            isDragging = false
        end
    end)

    UserInputService.InputChanged:Connect(function(inp)
        if isDragging and inp.UserInputType == Enum.UserInputType.MouseMovement then
            updateFromMouse(inp.Position.X)
        end
    end)
end

-- ══════════════════════════
--      NOTIFICATION
-- ══════════════════════════
local function notify(msg, color)
    color = color or Color3.fromRGB(180, 100, 255)
    local Notif = Instance.new("Frame")
    Notif.Size = UDim2.new(0, 270, 0, 42)
    Notif.Position = UDim2.new(0.5, -135, 1, 10)
    Notif.BackgroundColor3 = Color3.fromRGB(18, 10, 30)
    Notif.BorderSizePixel = 0
    Notif.ZIndex = 20
    Notif.Parent = ScreenGui
    local NC = Instance.new("UICorner")
    NC.CornerRadius = UDim.new(0, 10)
    NC.Parent = Notif
    local NS = Instance.new("UIStroke")
    NS.Color = color
    NS.Thickness = 1.5
    NS.Parent = Notif

    -- Color bar on left
    local Bar = Instance.new("Frame")
    Bar.Size = UDim2.new(0, 4, 1, -12)
    Bar.Position = UDim2.new(0, 8, 0, 6)
    Bar.BackgroundColor3 = color
    Bar.BorderSizePixel = 0
    Bar.ZIndex = 21
    Bar.Parent = Notif
    local BarC = Instance.new("UICorner")
    BarC.CornerRadius = UDim.new(1, 0)
    BarC.Parent = Bar

    local NT = Instance.new("TextLabel")
    NT.Size = UDim2.new(1, -22, 1, 0)
    NT.Position = UDim2.new(0, 18, 0, 0)
    NT.BackgroundTransparency = 1
    NT.Text = msg
    NT.TextColor3 = Color3.fromRGB(240, 230, 255)
    NT.TextSize = 12
    NT.Font = Enum.Font.Gotham
    NT.TextXAlignment = Enum.TextXAlignment.Left
    NT.ZIndex = 21
    NT.Parent = Notif

    TweenService:Create(Notif, TweenInfo.new(0.4, Enum.EasingStyle.Back), {
        Position = UDim2.new(0.5, -135, 1, -58)
    }):Play()

    task.delay(2.5, function()
        TweenService:Create(Notif, TweenInfo.new(0.3), {
            Position = UDim2.new(0.5, -135, 1, 10)
        }):Play()
        task.delay(0.35, function() Notif:Destroy() end)
    end)
end

-- ══════════════════════════
--         DRAG GUI
-- ══════════════════════════
local draggingGui, dragStart, startPos
TopBar.InputBegan:Connect(function(inp)
    if inp.UserInputType == Enum.UserInputType.MouseButton1 then
        draggingGui = true
        dragStart = inp.Position
        startPos = MainFrame.Position
    end
end)
TopBar.InputEnded:Connect(function(inp)
    if inp.UserInputType == Enum.UserInputType.MouseButton1 then
        draggingGui = false
    end
end)
UserInputService.InputChanged:Connect(function(inp)
    if draggingGui and inp.UserInputType == Enum.UserInputType.MouseMovement then
        local delta = inp.Position - dragStart
        MainFrame.Position = UDim2.new(
            startPos.X.Scale, startPos.X.Offset + delta.X,
            startPos.Y.Scale, startPos.Y.Offset + delta.Y
        )
    end
end)

-- ══════════════════════════
--        INTRO ANIM
-- ══════════════════════════
MainFrame.Size = UDim2.new(0, 0, 0, 0)
MainFrame.Position = UDim2.new(0.5, 0, 0.5, 0)

TweenService:Create(MainFrame, TweenInfo.new(0.55, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
    Size = UDim2.new(0, 380, 0, 500),
    Position = UDim2.new(0.5, -190, 0.5, -250),
}):Play()

task.spawn(function()
    for i = 1, 8 do
        local Spark = Instance.new("Frame")
        Spark.Size = UDim2.new(0, 6, 0, 6)
        Spark.Position = UDim2.new(0.5, math.random(-20, 20), 0.5, math.random(-20, 20))
        Spark.BackgroundColor3 = Color3.fromRGB(200, 120, 255)
        Spark.BorderSizePixel = 0
        Spark.ZIndex = 10
        Spark.Parent = ScreenGui
        local SC = Instance.new("UICorner")
        SC.CornerRadius = UDim.new(1, 0)
        SC.Parent = Spark
        TweenService:Create(Spark, TweenInfo.new(0.8, Enum.EasingStyle.Quad), {
            Position = UDim2.new(0.5, math.random(-150, 150), 0.5, math.random(-150, 150)),
            BackgroundTransparency = 1,
            Size = UDim2.new(0, 0, 0, 0)
        }):Play()
        task.delay(0.85, function() Spark:Destroy() end)
        task.wait(0.04)
    end
end)

-- ══════════════════════════
--       BUILD SECTIONS
-- ══════════════════════════

createSectionLabel("👻  GHOST MODE")

local ghostCard = createCard()
createToggle(ghostCard, "Ghost Mode (Noclip)", function(state)
    ghostEnabled = state
    notify(state and "👻 Ghost Mode: ON" or "👻 Ghost Mode: OFF",
        state and Color3.fromRGB(180, 100, 255) or Color3.fromRGB(100, 100, 140))
end)

createSectionLabel("🕊️  FLY")

local flyCard = createCard()
createToggle(flyCard, "Fly Mode", function(state)
    flyEnabled = state
    local char = Player.Character
    if not char then return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end

    if state then
        if flyBodyVelocity then flyBodyVelocity:Destroy() end
        if flyBodyGyro then flyBodyGyro:Destroy() end

        flyBodyVelocity = Instance.new("BodyVelocity")
        flyBodyVelocity.Velocity = Vector3.new(0, 0, 0)
        flyBodyVelocity.MaxForce = Vector3.new(1e5, 1e5, 1e5)
        flyBodyVelocity.Parent = hrp

        flyBodyGyro = Instance.new("BodyGyro")
        flyBodyGyro.MaxTorque = Vector3.new(1e5, 1e5, 1e5)
        flyBodyGyro.P = 1e4
        flyBodyGyro.Parent = hrp
        notify("🕊️ Fly: ON")
    else
        if flyBodyVelocity then flyBodyVelocity:Destroy(); flyBodyVelocity = nil end
        if flyBodyGyro then flyBodyGyro:Destroy(); flyBodyGyro = nil end
        local hum = char and char:FindFirstChildWhichIsA("Humanoid")
        if hum then hum.PlatformStand = false end
        notify("🕊️ Fly: OFF", Color3.fromRGB(100, 100, 140))
    end
end)

createSlider("Fly Speed", 10, 200, 50, function(val)
    flySpeed = val
end)

createSectionLabel("📍  TELEPORT & UBICACIÓN")

createButton("Guardar Ubicación", "Guarda tu posición actual", "Guardar", function()
    local char = Player.Character
    if char and char:FindFirstChild("HumanoidRootPart") then
        savedLocation = char.HumanoidRootPart.CFrame
        notify("📍 Ubicación guardada!", Color3.fromRGB(100, 220, 150))
    else
        notify("⚠️ No se encontró personaje", Color3.fromRGB(255, 100, 100))
    end
end)

createButton("TP a Última Ubicación", "Teleport a la posición guardada", "Teleport", function()
    local char = Player.Character
    if char and char:FindFirstChild("HumanoidRootPart") and savedLocation then
        char.HumanoidRootPart.CFrame = savedLocation
        notify("✨ Teleportado!", Color3.fromRGB(180, 100, 255))
    else
        notify("⚠️ Sin ubicación guardada", Color3.fromRGB(255, 150, 50))
    end
end)

createButton("TP a Spawn", "Teleport al punto de inicio", "Ir", function()
    local char = Player.Character
    if char and char:FindFirstChild("HumanoidRootPart") then
        local spawn = workspace:FindFirstChildWhichIsA("SpawnLocation")
        if spawn then
            char.HumanoidRootPart.CFrame = spawn.CFrame + Vector3.new(0, 5, 0)
        else
            char.HumanoidRootPart.CFrame = CFrame.new(0, 10, 0)
        end
        notify("🏠 TP a Spawn!", Color3.fromRGB(100, 200, 255))
    end
end)

createSectionLabel("⚙️  CONFIGURACIÓN")

-- Key binding card
local keyCard = createCard()
local keyLbl = Instance.new("TextLabel")
keyLbl.Size = UDim2.new(0.55, 0, 1, 0)
keyLbl.Position = UDim2.new(0, 14, 0, 0)
keyLbl.BackgroundTransparency = 1
keyLbl.Text = "Tecla Ocultar GUI"
keyLbl.TextColor3 = Color3.fromRGB(230, 220, 255)
keyLbl.TextSize = 13
keyLbl.Font = Enum.Font.Gotham
keyLbl.TextXAlignment = Enum.TextXAlignment.Left
keyLbl.Parent = keyCard

local keyBtn = Instance.new("TextButton")
keyBtn.Size = UDim2.new(0, 100, 0, 30)
keyBtn.Position = UDim2.new(1, -114, 0.5, -15)
keyBtn.BackgroundColor3 = Color3.fromRGB(40, 25, 65)
keyBtn.Text = "RShift"
keyBtn.TextColor3 = Color3.fromRGB(200, 160, 255)
keyBtn.TextSize = 11
keyBtn.Font = Enum.Font.GothamBold
keyBtn.BorderSizePixel = 0
keyBtn.Parent = keyCard
local KBC = Instance.new("UICorner")
KBC.CornerRadius = UDim.new(0, 8)
KBC.Parent = keyBtn

keyBtn.MouseButton1Click:Connect(function()
    waitingForKey = true
    keyBtn.Text = "Presiona..."
    keyBtn.TextColor3 = Color3.fromRGB(255, 200, 100)
    notify("⌨️ Presiona una tecla...", Color3.fromRGB(255, 200, 100))
end)

-- ══════════════════════════
--     MINIMIZE (FIX)
-- ══════════════════════════
local minimized = false
local fullH = 500
local miniH = 55

MinBtn.MouseButton1Click:Connect(function()
    minimized = not minimized
    TweenService:Create(MainFrame, TweenInfo.new(0.3, Enum.EasingStyle.Quad), {
        Size = UDim2.new(0, 380, 0, minimized and miniH or fullH)
    }):Play()
    MinBtn.Text = minimized and "+" or "−"
end)

-- ══════════════════════════
--   HIDE GUI FIX - solo usa Visible, sin tweens en hijos
-- ══════════════════════════
UserInputService.InputBegan:Connect(function(inp, gpe)
    if gpe then return end

    if waitingForKey and inp.UserInputType == Enum.UserInputType.Keyboard then
        hideKey = inp.KeyCode
        local keyName = tostring(inp.KeyCode):gsub("Enum.KeyCode.", "")
        keyBtn.Text = keyName
        keyBtn.TextColor3 = Color3.fromRGB(200, 160, 255)
        waitingForKey = false
        notify("✅ Tecla: " .. keyName, Color3.fromRGB(100, 220, 150))
        return
    end

    if inp.KeyCode == hideKey then
        guiVisible = not guiVisible
        -- Simple toggle: solo cambia Visible del frame principal
        MainFrame.Visible = guiVisible
    end
end)

-- ══════════════════════════
--       GAME LOOPS
-- ══════════════════════════

-- Noclip
RunService.Stepped:Connect(function()
    if ghostEnabled then
        local char = Player.Character
        if char then
            for _, part in pairs(char:GetDescendants()) do
                if part:IsA("BasePart") then
                    part.CanCollide = false
                end
            end
        end
    end
end)

-- Fly
RunService.RenderStepped:Connect(function()
    if flyEnabled and flyBodyVelocity and flyBodyGyro then
        local char = Player.Character
        if not char then return end
        local hrp = char:FindFirstChild("HumanoidRootPart")
        local hum = char:FindFirstChildWhichIsA("Humanoid")
        if not hrp or not hum then return end

        hum.PlatformStand = true

        local cam = workspace.CurrentCamera
        local dir = Vector3.new(0, 0, 0)

        if UserInputService:IsKeyDown(Enum.KeyCode.W) then dir += cam.CFrame.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then dir -= cam.CFrame.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then dir -= cam.CFrame.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then dir += cam.CFrame.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then dir += Vector3.new(0, 1, 0) end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then dir -= Vector3.new(0, 1, 0) end

        flyBodyVelocity.Velocity = dir.Magnitude > 0 and (dir.Unit * flySpeed) or Vector3.new(0, 0, 0)
        flyBodyGyro.CFrame = cam.CFrame
    else
        if not flyEnabled then
            local char = Player.Character
            local hum = char and char:FindFirstChildWhichIsA("Humanoid")
            if hum then hum.PlatformStand = false end
        end
    end
end)

-- Respawn cleanup
Player.CharacterAdded:Connect(function()
    flyEnabled = false
    flyBodyVelocity = nil
    flyBodyGyro = nil
    ghostEnabled = false
end)

notify("✨ Jane Hub v2 cargado!", Color3.fromRGB(180, 100, 255))
