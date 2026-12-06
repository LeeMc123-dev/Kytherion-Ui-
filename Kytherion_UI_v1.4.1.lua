--[[
    KYTHERION UI
    Version: 1.3.1
    Design: Dark Dashboard / Red Accent
    Environment: Roblox Studio
    Place this LocalScript in StarterPlayer > StarterPlayerScripts.

    This is a visual interface framework for an experience you own.
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")

-- Remove an older copy
local Previous = PlayerGui:FindFirstChild("KytherionUI")
if Previous then
    Previous:Destroy()
end

local Theme = {
    Background = Color3.fromRGB(12, 13, 19),
    Panel = Color3.fromRGB(19, 20, 29),
    Card = Color3.fromRGB(26, 28, 39),
    CardLight = Color3.fromRGB(37, 39, 53),
    Accent = Color3.fromRGB(205, 43, 60),
    AccentLight = Color3.fromRGB(245, 68, 83),
    Text = Color3.fromRGB(245, 245, 250),
    Muted = Color3.fromRGB(164, 168, 184),
    Border = Color3.fromRGB(65, 68, 84)
}

local function Create(className, properties, parent)
    local object = Instance.new(className)

    for property, value in pairs(properties or {}) do
        object[property] = value
    end

    object.Parent = parent
    return object
end

local function Corner(object, radius)
    Create("UICorner", {
        CornerRadius = UDim.new(0, radius)
    }, object)
end

local function Stroke(object, color, transparency)
    return Create("UIStroke", {
        Color = color or Theme.Border,
        Transparency = transparency or 0.25,
        Thickness = 1
    }, object)
end

local function Animate(object, properties, duration)
    local tween = TweenService:Create(
        object,
        TweenInfo.new(
            duration or 0.18,
            Enum.EasingStyle.Quart,
            Enum.EasingDirection.Out
        ),
        properties
    )
    tween:Play()
    return tween
end

local function MakeLabel(parent, text, size, position, fontSize, color, font)
    return Create("TextLabel", {
        Size = size,
        Position = position,
        BackgroundTransparency = 1,
        Text = text,
        TextColor3 = color or Theme.Text,
        Font = font or Enum.Font.GothamMedium,
        TextSize = fontSize or 11,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        TextStrokeTransparency = 1,
        TextTruncate = Enum.TextTruncate.AtEnd
    }, parent)
end

-- ROOT GUI

local Screen = Create("ScreenGui", {
    Name = "KytherionUI",
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    DisplayOrder = 20
}, PlayerGui)

-- BACKGROUND

local Ambient = Create("Frame", {
    Name = "Ambient",
    Size = UDim2.fromScale(1, 1),
    BackgroundColor3 = Color3.fromRGB(18, 10, 25),
    BorderSizePixel = 0
}, Screen)
Ambient.Visible = false -- Keep the ambient background disabled.

Create("UIGradient", {
    Rotation = 45,
    Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(42, 13, 33)),
        ColorSequenceKeypoint.new(0.5, Color3.fromRGB(14, 13, 23)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(35, 12, 30))
    })
}, Ambient)

-- MAIN WINDOW

local Main = Create("Frame", {
    Name = "Main",
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.fromOffset(850, 530),
    BackgroundColor3 = Theme.Background,
    BorderSizePixel = 0,
    ClipsDescendants = true
}, Screen)

Corner(Main, 16)
Stroke(Main, Color3.fromRGB(110, 52, 75), 0.2)

local MainScale = Create("UIScale", {
    Scale = 1
}, Main)

local function UpdateScale()
    local camera = workspace.CurrentCamera
    if not camera then
        return
    end

    local viewport = camera.ViewportSize
    MainScale.Scale = math.min(1, viewport.X / 900, viewport.Y / 600)
end

UpdateScale()

if workspace.CurrentCamera then
    workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(UpdateScale)
end

-- HEADER

local Header = Create("Frame", {
    Name = "Header",
    Size = UDim2.new(1, 0, 0, 58),
    BackgroundTransparency = 1,
    ZIndex = 2
}, Main)

local Logo = MakeLabel(
    Header, "K",
    UDim2.fromOffset(35, 40),
    UDim2.fromOffset(17, 8),
    28, Theme.AccentLight, Enum.Font.GothamBlack
)

local BrandTitle = MakeLabel(
    Header, "KYTHERION",
    UDim2.fromOffset(160, 20),
    UDim2.fromOffset(54, 8),
    15, Theme.Text, Enum.Font.GothamBold
)

local BrandSubtitle = MakeLabel(
    Header, "UI FRAMEWORK",
    UDim2.fromOffset(150, 15),
    UDim2.fromOffset(55, 29),
    8, Theme.Muted, Enum.Font.GothamMedium
)

local TopNav = Create("Frame", {
    Position = UDim2.new(0.5, -155, 0, 10),
    Size = UDim2.fromOffset(310, 38),
    BackgroundTransparency = 1
}, Header)

Create("UIListLayout", {
    FillDirection = Enum.FillDirection.Horizontal,
    HorizontalAlignment = Enum.HorizontalAlignment.Center,
    Padding = UDim.new(0, 7)
}, TopNav)

local topButtons = {}

local function TopButton(name)
    local button = Create("TextButton", {
        Size = UDim2.fromOffset(96, 34),
        BackgroundColor3 = Theme.Card,
        Text = name,
        TextColor3 = Theme.Muted,
        TextSize = 10,
        Font = Enum.Font.GothamSemibold,
        AutoButtonColor = false
    }, TopNav)

    Corner(button, 8)
    topButtons[name] = button

    button.MouseEnter:Connect(function()
        if button:GetAttribute("Selected") ~= true then
            Animate(button, {BackgroundColor3 = Theme.CardLight})
        end
    end)

    button.MouseLeave:Connect(function()
        if button:GetAttribute("Selected") ~= true then
            Animate(button, {BackgroundColor3 = Theme.Card})
        end
    end)

    return button
end

TopButton("Overview")
TopButton("Configuración")
TopButton("About")

local Minimize = Create("TextButton", {
    AnchorPoint = Vector2.new(1, 0),
    Position = UDim2.new(1, -51, 0, 13),
    Size = UDim2.fromOffset(30, 28),
    BackgroundColor3 = Theme.Card,
    Text = "—",
    TextColor3 = Theme.Text,
    TextSize = 16,
    Font = Enum.Font.GothamBold,
    AutoButtonColor = false
}, Header)
Corner(Minimize, 7)

local Close = Create("TextButton", {
    AnchorPoint = Vector2.new(1, 0),
    Position = UDim2.new(1, -14, 0, 13),
    Size = UDim2.fromOffset(30, 28),
    BackgroundColor3 = Color3.fromRGB(83, 29, 42),
    Text = "×",
    TextColor3 = Theme.Text,
    TextSize = 19,
    Font = Enum.Font.GothamBold,
    AutoButtonColor = false
}, Header)
Corner(Close, 7)

local Sidebar, Content

-- Floating Kytherion launcher (replaces the old minimize bar behavior).
local FloatingR = Create("TextButton", {
    Name = "KytherionFloatingR",
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.new(0, 78, 0.55, 0),
    Size = UDim2.fromOffset(58, 58),
    BackgroundColor3 = Color3.fromRGB(22, 12, 18),
    Text = "R",
    TextColor3 = Color3.fromRGB(255, 48, 65),
    TextSize = 34,
    Font = Enum.Font.GothamBlack,
    AutoButtonColor = false,
    Visible = false,
    ZIndex = 50
}, Screen)
Corner(FloatingR, 17)
Stroke(FloatingR, Color3.fromRGB(255, 45, 65), 0.08)
Create("UIGradient", {
    Rotation = 135,
    Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(48, 17, 27)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(12, 12, 18))
    })
}, FloatingR)

local rScale = Create("UIScale", {Scale = 1}, FloatingR)
local minimized = false
local expandedPosition = Main.Position
local expandedSize = Main.Size
local dragInput = nil
local dragStart = nil
local buttonStart = nil
local dragMoved = false
local dragEnabled = false
local DRAG_THRESHOLD = 8

local function SetMinimized(state)
    minimized = state
    if minimized then
        expandedPosition = Main.Position
        expandedSize = Main.Size
        Main.Visible = false
        FloatingR.Visible = true
        Animate(rScale, {Scale = 1.06}, 0.12)
    else
        Main.Visible = true
        Main.Position = expandedPosition
        Main.Size = expandedSize
        FloatingR.Visible = false
    end
end

Minimize.MouseButton1Click:Connect(function()
    SetMinimized(true)
end)

FloatingR.InputBegan:Connect(function(input)
    local isMouse = input.UserInputType == Enum.UserInputType.MouseButton1
    local isTouch = input.UserInputType == Enum.UserInputType.Touch
    if not isMouse and not isTouch then return end
    if isTouch and #UserInputService:GetTouches() > 1 then return end

    dragInput = input
    dragStart = input.Position
    buttonStart = FloatingR.Position
    dragMoved = false
    dragEnabled = true
end)

UserInputService.TouchStarted:Connect(function()
    -- A second finger cancels movement; it must not reposition the R icon.
    if #UserInputService:GetTouches() > 1 and dragInput
        and dragInput.UserInputType == Enum.UserInputType.Touch then
        dragEnabled = false
        dragInput = nil
        dragMoved = true
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if not dragEnabled or not dragInput then return end

    local matchingMouse = dragInput.UserInputType == Enum.UserInputType.MouseButton1
        and input.UserInputType == Enum.UserInputType.MouseMovement
    local matchingTouch = dragInput.UserInputType == Enum.UserInputType.Touch
        and input.UserInputType == Enum.UserInputType.Touch

    if not matchingMouse and not matchingTouch then return end

    if dragInput.UserInputType == Enum.UserInputType.Touch
        and #UserInputService:GetTouches() > 1 then
        dragEnabled = false
        dragInput = nil
        dragMoved = true
        return
    end

    local delta = input.Position - dragStart
    if delta.Magnitude >= DRAG_THRESHOLD then
        dragMoved = true
    end

    if dragMoved then
        FloatingR.Position = UDim2.new(
            buttonStart.X.Scale, buttonStart.X.Offset + delta.X,
            buttonStart.Y.Scale, buttonStart.Y.Offset + delta.Y
        )
    end
end)

-- Activated handles both a mouse click and a mobile tap more reliably than
-- relying on a matching Touch InputObject in InputEnded.
FloatingR.Activated:Connect(function()
    if dragMoved then
        dragMoved = false
        return
    end
    SetMinimized(false)
end)

UserInputService.InputEnded:Connect(function(input)
    if not dragInput then return end
    local sameMouse = dragInput.UserInputType == Enum.UserInputType.MouseButton1
        and input.UserInputType == Enum.UserInputType.MouseButton1
    local sameTouch = dragInput.UserInputType == Enum.UserInputType.Touch
        and input.UserInputType == Enum.UserInputType.Touch

    if sameMouse or sameTouch then
        dragInput = nil
        dragEnabled = false
    end
end)

Close.MouseButton1Click:Connect(function()
    Screen:Destroy()
end)

-- SIDEBAR

Sidebar = Create("Frame", {
    Name = "Sidebar",
    Position = UDim2.fromOffset(10, 65),
    Size = UDim2.new(0, 185, 1, -75),
    BackgroundColor3 = Theme.Panel,
    BorderSizePixel = 0
}, Main)

Corner(Sidebar, 12)
Stroke(Sidebar, Theme.Border, 0.55)

MakeLabel(
    Sidebar, "WORKSPACE",
    UDim2.new(1, -25, 0, 25),
    UDim2.fromOffset(14, 10),
    9, Theme.Muted, Enum.Font.GothamSemibold
)

local SideItems = Create("Frame", {
    Position = UDim2.fromOffset(8, 43),
    Size = UDim2.new(1, -16, 0, 205),
    BackgroundTransparency = 1
}, Sidebar)

Create("UIListLayout", {
    Padding = UDim.new(0, 6),
    SortOrder = Enum.SortOrder.LayoutOrder
}, SideItems)

-- CONTENT AND PAGES

Content = Create("Frame", {
    Name = "Content",
    Position = UDim2.fromOffset(205, 65),
    Size = UDim2.new(1, -215, 1, -75),
    BackgroundTransparency = 1
}, Main)

local Pages = {}
local currentPageName

local function CreatePage(name)
    local page = Create("ScrollingFrame", {
        Name = name,
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 4,
        ScrollBarImageColor3 = Theme.Accent,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollingDirection = Enum.ScrollingDirection.Y,
        Visible = false
    }, Content)

    Create("UIGridLayout", {
        CellSize = UDim2.new(0.5, -7, 0, 205),
        CellPadding = UDim2.fromOffset(10, 10),
        SortOrder = Enum.SortOrder.LayoutOrder
    }, page)

    Pages[name] = page
    return page
end

local function ShowPage(name)
    if not Pages[name] then
        return
    end

    currentPageName = name

    for pageName, page in pairs(Pages) do
        page.Visible = pageName == name
    end

    local topName = ({
        Dashboard = "Overview",
        Settings = "Configuración",
        About = "About"
    })[name]

    for buttonName, button in pairs(topButtons) do
        local selected = buttonName == topName
        button:SetAttribute("Selected", selected)

        Animate(button, {
            BackgroundColor3 = selected and Theme.Accent or Theme.Card,
            TextColor3 = selected and Theme.Text or Theme.Muted
        })
    end
end

local function SidebarButton(icon, name, pageName)
    local button = Create("TextButton", {
        Size = UDim2.new(1, 0, 0, 42),
        BackgroundColor3 = Theme.Panel,
        Text = "",
        AutoButtonColor = false
    }, SideItems)

    Corner(button, 9)

    local iconCircle = Create("Frame", {
        Position = UDim2.fromOffset(9, 6),
        Size = UDim2.fromOffset(30, 30),
        BackgroundColor3 = Theme.CardLight,
        BackgroundTransparency = 0.15
    }, button)

    Corner(iconCircle, 15)

    local symbol = MakeLabel(
        iconCircle, icon,
        UDim2.fromScale(1, 1),
        UDim2.fromOffset(0, 0),
        16, Theme.Muted, Enum.Font.GothamBold
    )
    symbol.TextXAlignment = Enum.TextXAlignment.Center

    MakeLabel(
        button, name,
        UDim2.new(1, -55, 1, 0),
        UDim2.fromOffset(48, 0),
        11, Theme.Text, Enum.Font.GothamMedium
    )

    button.MouseEnter:Connect(function()
        if button:GetAttribute("Selected") ~= true then
            Animate(button, {BackgroundColor3 = Theme.CardLight})
        end
    end)

    button.MouseLeave:Connect(function()
        if button:GetAttribute("Selected") ~= true then
            Animate(button, {BackgroundColor3 = Theme.Panel})
        end
    end)

    button.MouseButton1Click:Connect(function()
        for _, child in ipairs(SideItems:GetChildren()) do
            if child:IsA("TextButton") then
                child:SetAttribute("Selected", false)
                Animate(child, {BackgroundColor3 = Theme.Panel})

                local childIcon = child:FindFirstChildOfClass("Frame")
                if childIcon then
                    childIcon.BackgroundColor3 = Theme.CardLight
                    local childSymbol = childIcon:FindFirstChildOfClass("TextLabel")
                    if childSymbol then
                        childSymbol.TextColor3 = Theme.Muted
                    end
                end
            end
        end

        button:SetAttribute("Selected", true)
        Animate(button, {BackgroundColor3 = Theme.CardLight})
        iconCircle.BackgroundColor3 = Color3.fromRGB(75, 27, 39)
        symbol.TextColor3 = Theme.AccentLight

        ShowPage(pageName)
    end)

    return button
end

-- CARD SYSTEM

local function Card(parent, title, subtitle, manualLayout)
    local card = Create("Frame", {
        BackgroundColor3 = Theme.Card,
        BorderSizePixel = 0,
        ClipsDescendants = false
    }, parent)

    Corner(card, 11)
    Stroke(card, Theme.Border, 0.35)

    Create("Frame", {
        Position = UDim2.fromOffset(0, 10),
        Size = UDim2.fromOffset(3, 25),
        BackgroundColor3 = Theme.Accent,
        BorderSizePixel = 0
    }, card)

    MakeLabel(
        card, title,
        UDim2.new(1, -25, 0, 23),
        UDim2.fromOffset(13, 8),
        12, Theme.Text, Enum.Font.GothamBold
    )

    MakeLabel(
        card, subtitle,
        UDim2.new(1, -25, 0, 17),
        UDim2.fromOffset(13, 30),
        9, Theme.Muted, Enum.Font.Gotham
    )

    Create("Frame", {
        Position = UDim2.fromOffset(12, 52),
        Size = UDim2.new(1, -24, 0, 1),
        BackgroundColor3 = Theme.Border,
        BackgroundTransparency = 0.65,
        BorderSizePixel = 0
    }, card)

    local body = Create("Frame", {
        Position = UDim2.fromOffset(12, 61),
        Size = UDim2.new(1, -24, 1, -68),
        BackgroundTransparency = 1
    }, card)

    if not manualLayout then
        Create("UIListLayout", {
            Padding = UDim.new(0, 7),
            SortOrder = Enum.SortOrder.LayoutOrder
        }, body)
    end

    return body
end

-- TOGGLE COMPONENT

local function Toggle(parent, text, default, callback)
    local enabled = default == true

    local row = Create("Frame", {
        Size = UDim2.new(1, 0, 0, 27),
        BackgroundTransparency = 1
    }, parent)

    MakeLabel(
        row, text,
        UDim2.new(1, -55, 1, 0),
        UDim2.fromOffset(0, 0),
        10, Theme.Text, Enum.Font.GothamMedium
    )

    local button = Create("TextButton", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, 0, 0.5, 0),
        Size = UDim2.fromOffset(36, 19),
        BackgroundColor3 = enabled and Theme.Accent or Theme.CardLight,
        Text = "",
        AutoButtonColor = false
    }, row)

    Corner(button, 20)

    local knob = Create("Frame", {
        Position = enabled and UDim2.new(1, -16, 0.5, -6)
            or UDim2.new(0, 4, 0.5, -6),
        Size = UDim2.fromOffset(12, 12),
        BackgroundColor3 = Color3.new(1, 1, 1)
    }, button)

    Corner(knob, 20)

    local function Set(value)
        enabled = value == true

        Animate(button, {
            BackgroundColor3 = enabled and Theme.Accent or Theme.CardLight
        })

        Animate(knob, {
            Position = enabled and UDim2.new(1, -16, 0.5, -6)
                or UDim2.new(0, 4, 0.5, -6)
        })

        if callback then
            callback(enabled)
        end
    end

    button.MouseButton1Click:Connect(function()
        Set(not enabled)
    end)

    return {
        Set = Set,
        Get = function()
            return enabled
        end
    }
end

-- SLIDER COMPONENT

local function Slider(parent, text, initial, minimum, maximum, callback)
    assert(maximum > minimum, "Slider maximum must be greater than minimum")

    local value = math.clamp(initial, minimum, maximum)

    local row = Create("Frame", {
        Size = UDim2.new(1, 0, 0, 43),
        BackgroundTransparency = 1
    }, parent)

    MakeLabel(
        row, text,
        UDim2.new(1, -45, 0, 18),
        UDim2.fromOffset(0, 0),
        10, Theme.Text
    )

    local valueLabel = MakeLabel(
        row, tostring(value),
        UDim2.fromOffset(40, 18),
        UDim2.new(1, -40, 0, 0),
        10, Theme.AccentLight
    )
    valueLabel.TextXAlignment = Enum.TextXAlignment.Right

    local bar = Create("TextButton", {
        Position = UDim2.fromOffset(0, 27),
        Size = UDim2.new(1, 0, 0, 7),
        BackgroundColor3 = Theme.CardLight,
        Text = "",
        AutoButtonColor = false
    }, row)

    Corner(bar, 5)

    local ratio = (value - minimum) / (maximum - minimum)

    local fill = Create("Frame", {
        Size = UDim2.new(ratio, 0, 1, 0),
        BackgroundColor3 = Theme.Accent,
        BorderSizePixel = 0
    }, bar)
    Corner(fill, 5)

    local knob = Create("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(ratio, 0, 0.5, 0),
        Size = UDim2.fromOffset(13, 13),
        BackgroundColor3 = Theme.Text,
        BorderSizePixel = 0
    }, bar)
    Corner(knob, 20)
    Stroke(knob, Theme.Accent, 0.2)

    local dragging = false

    local function SetFromX(screenX)
        local width = math.max(bar.AbsoluteSize.X, 1)
        local newRatio = math.clamp(
            (screenX - bar.AbsolutePosition.X) / width,
            0, 1
        )

        value = math.floor(minimum + (maximum - minimum) * newRatio + 0.5)
        local actualRatio = (value - minimum) / (maximum - minimum)

        valueLabel.Text = tostring(value)
        fill.Size = UDim2.new(actualRatio, 0, 1, 0)
        knob.Position = UDim2.new(actualRatio, 0, 0.5, 0)

        if callback then
            callback(value)
        end
    end

    bar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            SetFromX(input.Position.X)
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if dragging and (
            input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch
        ) then
            SetFromX(input.Position.X)
        end
    end)

    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)

    return {
        Get = function()
            return value
        end
    }
end

-- DROPDOWN COMPONENT

local function Dropdown(parent, text, options, callback)
    assert(#options > 0, "Dropdown requires at least one option")

    local selectedIndex = 1

    local row = Create("Frame", {
        Size = UDim2.new(1, 0, 0, 35),
        BackgroundTransparency = 1,
        ClipsDescendants = false,
        ZIndex = 5
    }, parent)

    MakeLabel(
        row, text,
        UDim2.new(0.48, 0, 1, 0),
        UDim2.fromOffset(0, 0),
        10, Theme.Text
    )

    local button = Create("TextButton", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, 0, 0.5, 0),
        Size = UDim2.fromOffset(116, 28),
        BackgroundColor3 = Theme.CardLight,
        Text = tostring(options[selectedIndex]) .. "  ▾",
        TextColor3 = Theme.Text,
        Font = Enum.Font.GothamMedium,
        TextSize = 10,
        AutoButtonColor = false,
        ZIndex = 6
    }, row)

    Corner(button, 7)
    Stroke(button, Theme.Border, 0.65)

    local menu = Create("Frame", {
        Position = UDim2.new(0, 0, 1, 4),
        Size = UDim2.new(1, 0, 0, #options * 29),
        BackgroundColor3 = Theme.Panel,
        BorderSizePixel = 0,
        Visible = false,
        ZIndex = 30
    }, button)

    Corner(menu, 7)
    Stroke(menu, Theme.Border, 0.1)

    for index, option in ipairs(options) do
        local optionButton = Create("TextButton", {
            Position = UDim2.fromOffset(0, (index - 1) * 29),
            Size = UDim2.new(1, 0, 0, 29),
            BackgroundTransparency = 1,
            Text = tostring(option),
            TextColor3 = Theme.Text,
            Font = Enum.Font.GothamMedium,
            TextSize = 10,
            AutoButtonColor = false,
            ZIndex = 31
        }, menu)

        optionButton.MouseEnter:Connect(function()
            optionButton.BackgroundTransparency = 0
            optionButton.BackgroundColor3 = Theme.CardLight
        end)

        optionButton.MouseLeave:Connect(function()
            optionButton.BackgroundTransparency = 1
        end)

        optionButton.MouseButton1Click:Connect(function()
            selectedIndex = index
            button.Text = tostring(option) .. "  ▾"
            menu.Visible = false

            if callback then
                callback(option, index)
            end
        end)
    end

    button.MouseButton1Click:Connect(function()
        menu.Visible = not menu.Visible
    end)

    return {
        Get = function()
            return options[selectedIndex]
        end,
        Set = function(index)
            if options[index] ~= nil then
                selectedIndex = index
                button.Text = tostring(options[index]) .. "  ▾"
                if callback then
                    callback(options[index], index)
                end
            end
        end
    }
end

-- CREATE PAGES

local Dashboard = CreatePage("Dashboard")
local Visuals = CreatePage("Visuals")
local Settings = CreatePage("Settings")
local Utilities = CreatePage("Utilities")
local About = CreatePage("About")

-- SIDEBAR PROFILE (LIVE ROBLOX AVATAR)

local SideProfile = Create("Frame", {
    AnchorPoint = Vector2.new(0, 1),
    Position = UDim2.new(0, 8, 1, -8),
    Size = UDim2.new(1, -16, 0, 76),
    BackgroundColor3 = Theme.Card
}, Sidebar)

Corner(SideProfile, 10)
Stroke(SideProfile, Theme.Border, 0.55)

local SideAvatar = Create("ImageLabel", {
    Position = UDim2.fromOffset(9, 13),
    Size = UDim2.fromOffset(48, 48),
    BackgroundColor3 = Theme.CardLight,
    Image = "",
    ScaleType = Enum.ScaleType.Crop
}, SideProfile)

Corner(SideAvatar, 24)
Stroke(SideAvatar, Theme.Accent, 0.2)

local SideDisplayName = MakeLabel(
    SideProfile, Player.DisplayName,
    UDim2.new(1, -68, 0, 20),
    UDim2.fromOffset(64, 13),
    11, Theme.Text, Enum.Font.GothamBold
)

local SideUsername = MakeLabel(
    SideProfile, "@" .. Player.Name,
    UDim2.new(1, -68, 0, 17),
    UDim2.fromOffset(64, 36),
    9, Theme.Muted
)

local function LoadAvatar()
    local ok, image = pcall(function()
        return Players:GetUserThumbnailAsync(
            Player.UserId,
            Enum.ThumbnailType.HeadShot,
            Enum.ThumbnailSize.Size420x420
        )
    end)

    if ok and image then
        SideAvatar.Image = image
    end
end

task.spawn(LoadAvatar)

-- DASHBOARD: kept intentionally open for community extensions

local profile = Card(
    Dashboard,
    "My Profile",
    "Live player information",
    true
)

local DashboardAvatar = Create("ImageLabel", {
    Position = UDim2.fromOffset(2, 5),
    Size = UDim2.fromOffset(58, 58),
    BackgroundColor3 = Theme.CardLight,
    Image = "",
    ScaleType = Enum.ScaleType.Crop
}, profile)

Corner(DashboardAvatar, 29)
Stroke(DashboardAvatar, Theme.Accent, 0.2)

local DashboardName = MakeLabel(
    profile, Player.DisplayName,
    UDim2.new(1, -75, 0, 22),
    UDim2.fromOffset(70, 4),
    14, Theme.Text, Enum.Font.GothamBold
)

local DashboardUsername = MakeLabel(
    profile, "@" .. Player.Name,
    UDim2.new(1, -75, 0, 18),
    UDim2.fromOffset(70, 27),
    10, Theme.Muted
)

MakeLabel(
    profile, "User ID: " .. tostring(Player.UserId),
    UDim2.new(1, -5, 0, 18),
    UDim2.fromOffset(2, 72),
    9, Theme.Muted
)

local ClockLabel = MakeLabel(
    profile, "Perú: --:--:--",
    UDim2.new(1, -5, 0, 22),
    UDim2.fromOffset(2, 99),
    11, Theme.AccentLight, Enum.Font.GothamSemibold
)

local DateLabel = MakeLabel(
    profile, "Cargando fecha...",
    UDim2.new(1, -5, 0, 17),
    UDim2.fromOffset(2, 121),
    9, Theme.Muted
)

local function UpdateProfileImage()
    if SideAvatar.Image ~= "" then
        DashboardAvatar.Image = SideAvatar.Image
    end
end

task.spawn(function()
    for _ = 1, 20 do
        if SideAvatar.Image ~= "" then
            UpdateProfileImage()
            break
        end
        task.wait(0.25)
    end
end)

-- UTC-5 is Peru time. The timestamp is converted independently of device timezone.
task.spawn(function()
    while Screen.Parent do
        local timestamp = DateTime.now().UnixTimestamp - (5 * 60 * 60)

        ClockLabel.Text = "Perú: " .. os.date("!%H:%M:%S", timestamp)
        DateLabel.Text = os.date("!%d/%m/%Y", timestamp)

        task.wait(1)
    end
end)

-- VISUALS PAGE: intentionally open for community extensions

-- SETTINGS PAGE

-- GENERAL MENU SETTINGS (moved from Dashboard into Configuraciones)

local general = Card(
    Settings,
    "General Settings",
    "Main interface controls"
)

Toggle(general, "Enable interface animations", true)
Toggle(general, "Show visual indicators", true)
Toggle(general, "Remember preferences", false)

Dropdown(general, "Interface mode", {
    "Dark", "Midnight", "Carbon"
}, function(choice)
    if choice == "Dark" then
        Theme.Background = Color3.fromRGB(12, 13, 19)
        Theme.Panel = Color3.fromRGB(19, 20, 29)
        Theme.Card = Color3.fromRGB(26, 28, 39)
    elseif choice == "Midnight" then
        Theme.Background = Color3.fromRGB(8, 12, 23)
        Theme.Panel = Color3.fromRGB(14, 20, 35)
        Theme.Card = Color3.fromRGB(20, 28, 45)
    elseif choice == "Carbon" then
        Theme.Background = Color3.fromRGB(14, 14, 16)
        Theme.Panel = Color3.fromRGB(24, 24, 27)
        Theme.Card = Color3.fromRGB(32, 32, 36)
    end

    Main.BackgroundColor3 = Theme.Background
    Sidebar.BackgroundColor3 = Theme.Panel

    for _, object in ipairs(Main:GetDescendants()) do
        if object:IsA("Frame") and object.Name ~= "Ambient" then
            if object.BackgroundColor3 == Color3.fromRGB(26, 28, 39) then
                object.BackgroundColor3 = Theme.Card
            elseif object.BackgroundColor3 == Color3.fromRGB(19, 20, 29) then
                object.BackgroundColor3 = Theme.Panel
            end
        end
    end
end)

local settingsCard = Card(
    Settings,
    "Window Settings",
    "Control your dashboard"
)

Toggle(settingsCard, "Start centered", true, function(enabled)
    if enabled then
        Animate(Main, {
            Position = UDim2.fromScale(0.5, 0.5)
        })
    end
end)

Slider(settingsCard, "Window scale", 100, 70, 110, function(value)
    MainScale.Scale = value / 100
end)

Dropdown(settingsCard, "Interface size", {
    "Default", "Compact", "Large"
}, function(choice)
    local sizes = {
        Default = UDim2.fromOffset(850, 530),
        Compact = UDim2.fromOffset(780, 490),
        Large = UDim2.fromOffset(900, 550)
    }

    Animate(Main, {Size = sizes[choice]}, 0.2)
end)

-- APPEARANCE SETTINGS (moved here from the old Visuals page)

local visualCard = Card(
    Settings,
    "Visual Preferences",
    "Customize the interface appearance"
)

Toggle(visualCard, "Ambient background (kept off)", false, function(_enabled)
    Ambient.Visible = false
end)

Toggle(visualCard, "Panel borders", true, function(enabled)
    for _, object in ipairs(Main:GetDescendants()) do
        if object:IsA("UIStroke") then
            object.Enabled = enabled
        end
    end
end)

Toggle(visualCard, "Smooth transitions", true)

local accentCard = Card(
    Settings,
    "Accent Color",
    "Choose your highlight color"
)

Dropdown(accentCard, "Accent", {
    "Red", "Crimson", "Orange", "Gold"
}, function(choice)
    local colors = {
        Red = Color3.fromRGB(205, 43, 60),
        Crimson = Color3.fromRGB(150, 20, 42),
        Orange = Color3.fromRGB(230, 90, 35),
        Gold = Color3.fromRGB(205, 155, 40)
    }

    Theme.Accent = colors[choice]
    Theme.AccentLight = colors[choice]

    for _, object in ipairs(Main:GetDescendants()) do
        if object:IsA("UIStroke") then
            object.Color = colors[choice]
        elseif object:IsA("Frame") and object.Name == "AccentBar" then
            object.BackgroundColor3 = colors[choice]
        end
    end

    Logo.TextColor3 = colors[choice]
    ClockLabel.TextColor3 = colors[choice]
end)

-- UTILITIES PAGE: intentionally open for community extensions

local Reopen = Create("TextButton", {
    Position = UDim2.new(0, 15, 0.5, -24),
    Size = UDim2.fromOffset(48, 48),
    BackgroundColor3 = Theme.Accent,
    Text = "K",
    TextColor3 = Theme.Text,
    Font = Enum.Font.GothamBlack,
    TextSize = 23,
    Visible = false,
    AutoButtonColor = false,
    ZIndex = 50
}, Screen)

Corner(Reopen, 12)

ActionButton(utilityCard, "Hide interface", function()
    Main.Visible = false
    Reopen.Visible = true
end)

Reopen.MouseButton1Click:Connect(function()
    Main.Visible = true
    Reopen.Visible = false
end)

-- ABOUT PAGE

local aboutCard = Card(
    About,
    "Kytherion UI",
    "Interface framework information",
    true
)

local AboutTitle = MakeLabel(
    aboutCard, "KYTHERION",
    UDim2.new(1, 0, 0, 35),
    UDim2.fromOffset(0, 0),
    21, Theme.AccentLight, Enum.Font.GothamBlack
)

local AboutVersion = MakeLabel(
    aboutCard, "Version 1.4.1",
    UDim2.new(1, 0, 0, 22),
    UDim2.fromOffset(0, 38),
    11, Theme.Text, Enum.Font.GothamSemibold
)

local AboutDescription = MakeLabel(
    aboutCard, "Created by Moizrgi",
    UDim2.new(1, 0, 0, 20),
    UDim2.fromOffset(0, 62),
    10, Theme.Muted
)

MakeLabel(
    aboutCard, "Designed for Roblox Studio experiences.",
    UDim2.new(1, -5, 0, 35),
    UDim2.fromOffset(0, 95),
    9, Theme.Muted
)

-- SIDEBAR NAVIGATION

local dashboardButton = SidebarButton("⌂", "Dashboard", "Dashboard")
SidebarButton("◇", "Visuals", "Visuals")
SidebarButton("⚙", "Configuraciones", "Settings")
SidebarButton("✧", "Utilities", "Utilities")

-- TOP NAVIGATION ACTIONS

topButtons.Overview.MouseButton1Click:Connect(function()
    ShowPage("Dashboard")
end)

topButtons["Configuración"].MouseButton1Click:Connect(function()
    ShowPage("Settings")
end)

topButtons.About.MouseButton1Click:Connect(function()
    ShowPage("About")
end)

-- DRAG WINDOW (MOUSE AND TOUCH)

local dragging = false
local dragStart
local startPosition

Header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPosition = Main.Position
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and (
        input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch
    ) then
        local delta = input.Position - dragStart

        Main.Position = UDim2.new(
            startPosition.X.Scale,
            startPosition.X.Offset + delta.X,
            startPosition.Y.Scale,
            startPosition.Y.Offset + delta.Y
        )
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)


--[[
    KYTHERION UI v1.4.1 — SETTINGS ORGANIZED / OPEN EXTENSION API
    Original framework creator: Moizrgi
    Intended for Roblox Studio experiences you own or are authorized to develop.
]]

local API = {
    Name = "Kytherion UI",
    Creator = "Moizrgi",
    Version = "1.4.1",
    Icons = {},
    Extensions = {},
    Tabs = {}
}

local function ResolveExtensionPage(tab)
    if typeof(tab) == "Instance" then
        return tab
    elseif type(tab) == "table" then
        return tab.Page or (tab.Id and Pages[tab.Id]) or (tab.Name and Pages[tab.Name])
    elseif type(tab) == "string" then
        return Pages[tab]
    end
    return nil
end

function API:SetBranding(options)
    assert(type(options) == "table", "SetBranding expects a table")

    if options.Name then
        self.Name = tostring(options.Name)
        BrandTitle.Text = self.Name:upper()
        AboutTitle.Text = self.Name
    end

    if options.Creator then
        self.Creator = tostring(options.Creator)
        AboutDescription.Text = "Created by " .. self.Creator
    end

    if options.Version then
        self.Version = tostring(options.Version)
        AboutVersion.Text = "Version " .. self.Version
    end

    if options.Subtitle then
        BrandSubtitle.Text = tostring(options.Subtitle)
    end

    if options.Logo then
        Logo.Text = tostring(options.Logo)
    end

    if options.Accent and typeof(options.Accent) == "Color3" then
        Theme.Accent = options.Accent
        Theme.AccentLight = options.Accent
        Logo.TextColor3 = options.Accent
        AboutTitle.TextColor3 = options.Accent
    end

    return self
end

function API:RegisterIcon(name, image)
    assert(type(name) == "string" and name ~= "", "Icon name must be a non-empty string")
    assert(type(image) == "string" or typeof(image) == "number", "Icon must be an asset ID or image string")
    self.Icons[name] = tostring(image)
    return self
end

function API:GetIcon(name)
    return self.Icons[name]
end

function API:CreateTab(options)
    assert(type(options) == "table", "CreateTab expects a table")
    assert(type(options.Name) == "string" and options.Name ~= "", "Tab Name is required")

    local id = options.Id or options.Name
    assert(not Pages[id], "A tab with this name or ID already exists")

    local page = CreatePage(id)
    local button = SidebarButton(options.Icon or "◇", options.Name, id)

    local tab = {
        Name = options.Name,
        Id = id,
        Page = page,
        Button = button
    }

    function tab:Select()
        ShowPage(self.Id)
        return self
    end

    self.Tabs[id] = tab
    return tab
end

function API:CreateCard(tab, title, subtitle, manualLayout)
    local page = ResolveExtensionPage(tab)
    assert(page, "CreateCard: tab/page not found")
    -- Returns the card's content body, ready for AddToggle/AddSlider/etc.
    return Card(page, title or "New section", subtitle or "", manualLayout == true)
end

function API:AddToggle(parent, label, default, callback)
    assert(typeof(parent) == "Instance", "AddToggle expects a UI parent")
    return Toggle(parent, label, default, callback)
end

function API:AddSlider(parent, label, initial, minimum, maximum, callback)
    assert(typeof(parent) == "Instance", "AddSlider expects a UI parent")
    return Slider(parent, label, initial, minimum, maximum, callback)
end

function API:AddDropdown(parent, label, options, callback)
    assert(typeof(parent) == "Instance", "AddDropdown expects a UI parent")
    return Dropdown(parent, label, options, callback)
end

function API:AddButton(parent, label, callback)
    assert(typeof(parent) == "Instance", "AddButton expects a UI parent")
    return ActionButton(parent, label, callback)
end

function API:RegisterExtension(extension)
    assert(type(extension) == "table", "RegisterExtension expects a table")
    assert(type(extension.Name) == "string" and extension.Name ~= "", "Extension Name is required")
    assert(type(extension.Creator) == "string" and extension.Creator ~= "", "Extension Creator is required")
    assert(type(extension.Load) == "function", "Extension Load function is required")

    local record = {
        Name = extension.Name,
        Creator = extension.Creator,
        Version = tostring(extension.Version or "1.0.0")
    }

    local ok, err = pcall(extension.Load, self)
    record.Loaded = ok
    record.Error = ok and nil or tostring(err)
    table.insert(self.Extensions, record)

    if not ok then
        warn("[Kytherion UI] Extension '" .. record.Name .. "' failed: " .. tostring(err))
    end

    return ok, err
end

-- Extension-ready pages: Dashboard, Visuals and Utilities are intentionally left open.\n-- Put menu/window/appearance customization controls in the Settings page.\n-- Shared client-side API for extension LocalScripts.
_G.KytherionUI = API

API:SetBranding({
    Name = "Kytherion UI",
    Creator = "Moizrgi",
    Version = "1.4.1",
    Subtitle = "OPEN UI FRAMEWORK",
    Logo = "K"
})

-- DEFAULT STATE

ShowPage("Dashboard")

if dashboardButton then
    dashboardButton:SetAttribute("Selected", true)
    dashboardButton.BackgroundColor3 = Theme.CardLight

    local iconCircle = dashboardButton:FindFirstChildOfClass("Frame")
    if iconCircle then
        iconCircle.BackgroundColor3 = Color3.fromRGB(75, 27, 39)
        local symbol = iconCircle:FindFirstChildOfClass("TextLabel")
        if symbol then
            symbol.TextColor3 = Theme.AccentLight
        end
    end
end

print("Kytherion UI v1.4.1 loaded successfully. Original creator: Moizrgi")
