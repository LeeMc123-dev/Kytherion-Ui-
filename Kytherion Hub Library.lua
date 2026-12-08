--[[
    =========================================================================
    KYTHERION HUB - UI LIBRARY (CORE + FOXNAME BACKGROUND FULL CLEAR)
    Author: Moizrgi
    Background Asset: rbxassetid://4880579497
    Optimization: Mobile Touch & Joystick Safe (Zero Input Sink)
    =========================================================================
]]

local Kytherion = {}
Kytherion.__index = Kytherion

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer

local function GetSafeParent()
    local success, gui = pcall(function()
        return gethui and gethui() or CoreGui
    end)
    if success and gui then
        return gui
    end
    return LocalPlayer:WaitForChild("PlayerGui")
end

local Utility = {}

function Utility:Tween(instance, properties, duration, style, direction)
    local tweenInfo = TweenInfo.new(
        duration or 0.2,
        style or Enum.EasingStyle.Quart,
        direction or Enum.EasingDirection.Out
    )
    local tween = TweenService:Create(instance, tweenInfo, properties)
    tween:Play()
    return tween
end

function Utility:Create(className, properties, children)
    local inst = Instance.new(className)
    for k, v in pairs(properties or {}) do
        inst[k] = v
    end
    for _, child in pairs(children or {}) do
        child.Parent = inst
    end
    return inst
end

function Utility:MakeDraggable(dragFrame, targetFrame)
    local dragging = false
    local dragInput, dragStart, startPos

    dragFrame.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = targetFrame.Position

            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end)

    dragFrame.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if input == dragInput and dragging then
            local delta = input.Position - dragStart
            Utility:Tween(targetFrame, {
                Position = UDim2.new(
                    startPos.X.Scale,
                    startPos.X.Offset + delta.X,
                    startPos.Y.Scale,
                    startPos.Y.Offset + delta.Y
                )
            }, 0.08, Enum.EasingStyle.Sine)
        end
    end)
end

-- // Iconos vectoriales propios (sin imágenes externas)
local CustomIcons = {}

function CustomIcons:Create(iconName, parent, color)
    color = color or Color3.fromRGB(235, 240, 248)
    local container = Utility:Create("Frame", {
        Name = "VectorIcon_" .. tostring(iconName),
        Size = UDim2.new(0, 16, 0, 16),
        BackgroundTransparency = 1,
        Parent = parent
    })

    if iconName == "Combat" then
        Utility:Create("Frame", {
            Size = UDim2.new(0, 12, 0, 12),
            Position = UDim2.new(0.5, -6, 0.5, -6),
            BackgroundTransparency = 1,
            Parent = container
        }, {
            Utility:Create("UICorner", { CornerRadius = UDim.new(1, 0) }),
            Utility:Create("UIStroke", { Color = color, Thickness = 1.4 })
        })

        for _, pos in ipairs({
            { UDim2.new(0, 2, 0, 4), UDim2.new(0.5, -1, 0, 0) },
            { UDim2.new(0, 2, 0, 4), UDim2.new(0.5, -1, 1, -4) },
            { UDim2.new(0, 4, 0, 2), UDim2.new(0, 0, 0.5, -1) },
            { UDim2.new(0, 4, 0, 2), UDim2.new(1, -4, 0.5, -1) }
        }) do
            Utility:Create("Frame", {
                Size = pos[1],
                Position = pos[2],
                BackgroundColor3 = Color3.fromRGB(230, 25, 46),
                BorderSizePixel = 0,
                Parent = container
            })
        end
    elseif iconName == "Visuals" then
        local eye = Utility:Create("Frame", {
            Size = UDim2.new(0, 14, 0, 8),
            Position = UDim2.new(0.5, -7, 0.5, -4),
            BackgroundTransparency = 1,
            Parent = container
        }, {
            Utility:Create("UICorner", { CornerRadius = UDim.new(1, 0) }),
            Utility:Create("UIStroke", { Color = color, Thickness = 1.4 })
        })
        Utility:Create("Frame", {
            Size = UDim2.new(0, 4, 0, 4),
            Position = UDim2.new(0.5, -2, 0.5, -2),
            BackgroundColor3 = Color3.fromRGB(230, 25, 46),
            Parent = eye
        }, {
            Utility:Create("UICorner", { CornerRadius = UDim.new(1, 0) })
        })
    elseif iconName == "Settings" then
        Utility:Create("Frame", {
            Size = UDim2.new(0, 11, 0, 11),
            Position = UDim2.new(0.5, -5.5, 0.5, -5.5),
            Rotation = 45,
            BackgroundTransparency = 1,
            Parent = container
        }, {
            Utility:Create("UICorner", { CornerRadius = UDim.new(0, 2) }),
            Utility:Create("UIStroke", { Color = color, Thickness = 1.4 })
        })
        Utility:Create("Frame", {
            Size = UDim2.new(0, 3, 0, 3),
            Position = UDim2.new(0.5, -1.5, 0.5, -1.5),
            BackgroundColor3 = Color3.fromRGB(230, 25, 46),
            Parent = container
        }, {
            Utility:Create("UICorner", { CornerRadius = UDim.new(1, 0) })
        })
    else
        Utility:Create("Frame", {
            Size = UDim2.new(0, 8, 0, 8),
            Position = UDim2.new(0.5, -4, 0.5, -4),
            Rotation = 45,
            BackgroundColor3 = color,
            Parent = container
        }, {
            Utility:Create("UICorner", { CornerRadius = UDim.new(0, 1) })
        })
    end

    return container
end

function Kytherion:CreateWindow(Config)
    Config = Config or {}
    local TitleText = Config.Title or "YTHERION HUB"
    local SubTitle = Config.SubTitle or "v1.0"
    local BackgroundImage = Config.BackgroundImage or "rbxassetid://4880579497"
    local ImageTransparency = Config.ImageTransparency or 0
    local LedEnabled = (Config.LedEffect ~= false)

    local ParentGui = GetSafeParent()
    if ParentGui:FindFirstChild("KytherionHub_UI") then
        ParentGui:FindFirstChild("KytherionHub_UI"):Destroy()
    end

    local ScreenGui = Utility:Create("ScreenGui", {
        Name = "KytherionHub_UI",
        ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        IgnoreGuiInset = true,
        Parent = ParentGui
    })

    local MainFrame = Utility:Create("Frame", {
        Name = "MainFrame",
        Size = UDim2.new(0, 490, 0, 315),
        Position = UDim2.new(0.5, -245, 0.5, -157),
        BackgroundColor3 = Color3.fromRGB(13, 14, 18),
        BorderSizePixel = 0,
        ClipsDescendants = true,
        Parent = ScreenGui
    }, {
        Utility:Create("UICorner", { CornerRadius = UDim.new(0, 8) })
    })

    -- // Borde LED Dinámico
    local MainStroke = Utility:Create("UIStroke", {
        Name = "LedStroke",
        Color = Color3.fromRGB(230, 25, 46),
        Thickness = 1.4,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        Parent = MainFrame
    })

    local LedGradient = Utility:Create("UIGradient", {
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0.0, Color3.fromRGB(230, 25, 46)),
            ColorSequenceKeypoint.new(0.5, Color3.fromRGB(48, 52, 64)),
            ColorSequenceKeypoint.new(1.0, Color3.fromRGB(230, 25, 46))
        }),
        Rotation = 0,
        Parent = MainStroke
    })

    if LedEnabled then
        task.spawn(function()
            local rot = 0
            while ScreenGui and ScreenGui.Parent do
                rot = (rot + 1.5) % 360
                LedGradient.Rotation = rot
                RunService.Heartbeat:Wait()
            end
        end)
    end

    -- // Imagen de fondo estilo Foxname (4880579497) directa y sin capa oscura
    local BgImageLabel = Utility:Create("ImageLabel", {
        Name = "FoxnameBackground",
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        Image = "",
        ImageTransparency = ImageTransparency,
        ScaleType = Enum.ScaleType.Crop,
        ZIndex = 1,
        Parent = MainFrame
    }, {
        Utility:Create("UICorner", { CornerRadius = UDim.new(0, 8) })
    })

    local function FormatAsset(asset)
        if not asset or tostring(asset) == "" then return "" end
        local str = tostring(asset)
        if str:match("^rbxassetid://") or str:match("^rbxasset://") then
            return str
        end
        return "rbxassetid://" .. str
    end

    local function SetBackground(assetId, transparency)
        pcall(function()
            local formatted = FormatAsset(assetId)
            if formatted ~= "" then
                BgImageLabel.Image = formatted
                BgImageLabel.ImageTransparency = transparency or 0
                MainFrame.BackgroundTransparency = 1
            else
                BgImageLabel.Image = ""
                MainFrame.BackgroundTransparency = 0
            end
        end)
    end

    SetBackground(BackgroundImage, ImageTransparency)

    -- // Barra Superior + "K" Roja Elaborada
    local TopBar = Utility:Create("Frame", {
        Name = "TopBar",
        Size = UDim2.new(1, 0, 0, 38),
        BackgroundColor3 = Color3.fromRGB(17, 19, 24),
        BackgroundTransparency = 0.55,
        BorderSizePixel = 0,
        ZIndex = 3,
        Parent = MainFrame
    })

    Utility:Create("Frame", {
        Size = UDim2.new(1, 0, 0, 1),
        Position = UDim2.new(0, 0, 1, -1),
        BackgroundColor3 = Color3.fromRGB(48, 52, 64),
        BackgroundTransparency = 0.4,
        BorderSizePixel = 0,
        ZIndex = 4,
        Parent = TopBar
    })

    local KBadge = Utility:Create("Frame", {
        Name = "KEmblem",
        Size = UDim2.new(0, 26, 0, 26),
        Position = UDim2.new(0, 10, 0.5, -13),
        BackgroundColor3 = Color3.fromRGB(24, 14, 18),
        BackgroundTransparency = 0.25,
        BorderSizePixel = 0,
        ZIndex = 4,
        Parent = TopBar
    }, {
        Utility:Create("UICorner", { CornerRadius = UDim.new(0, 5) }),
        Utility:Create("UIStroke", {
            Color = Color3.fromRGB(230, 25, 46),
            Thickness = 1.3
        })
    })

    Utility:Create("TextLabel", {
        Name = "KBigLetter",
        Size = UDim2.new(1, 0, 1, 0),
        Position = UDim2.new(0, 0, 0, -1),
        BackgroundTransparency = 1,
        Text = "K",
        Font = Enum.Font.GothamBlack,
        TextSize = 21,
        TextColor3 = Color3.fromRGB(245, 30, 52),
        ZIndex = 5,
        Parent = KBadge
    }, {
        Utility:Create("UIGradient", {
            Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 65, 85)),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(185, 10, 28))
            }),
            Rotation = 90
        })
    })

    Utility:Create("TextLabel", {
        Name = "TitleText",
        Size = UDim2.new(0, 150, 1, 0),
        Position = UDim2.new(0, 41, 0, 0),
        BackgroundTransparency = 1,
        Text = TitleText,
        Font = Enum.Font.GothamBold,
        TextSize = 15,
        TextColor3 = Color3.fromRGB(245, 247, 252),
        TextStrokeTransparency = 0.65,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 4,
        Parent = TopBar
    })

    Utility:Create("TextLabel", {
        Name = "VersionTag",
        Size = UDim2.new(0, 42, 0, 16),
        Position = UDim2.new(0, 162, 0.5, -8),
        BackgroundColor3 = Color3.fromRGB(230, 25, 46),
        BackgroundTransparency = 0.75,
        Text = SubTitle,
        Font = Enum.Font.GothamMedium,
        TextSize = 10,
        TextColor3 = Color3.fromRGB(255, 90, 105),
        ZIndex = 4,
        Parent = TopBar
    }, {
        Utility:Create("UICorner", { CornerRadius = UDim.new(0, 4) }),
        Utility:Create("UIStroke", {
            Color = Color3.fromRGB(230, 25, 46),
            Thickness = 0.8,
            Transparency = 0.4
        })
    })

    -- // Controles Minimizar y Cerrar (Estilo WindUI)
    local ControlsHolder = Utility:Create("Frame", {
        Name = "WindowControls",
        Size = UDim2.new(0, 62, 0, 24),
        Position = UDim2.new(1, -70, 0.5, -12),
        BackgroundTransparency = 1,
        ZIndex = 4,
        Parent = TopBar
    })

    local MinBtn = Utility:Create("TextButton", {
        Name = "MinimizeBtn",
        Size = UDim2.new(0, 26, 0, 24),
        Position = UDim2.new(0, 0, 0, 0),
        BackgroundColor3 = Color3.fromRGB(26, 29, 36),
        BackgroundTransparency = 0.3,
        Text = "—",
        Font = Enum.Font.GothamBold,
        TextSize = 11,
        TextColor3 = Color3.fromRGB(225, 230, 240),
        AutoButtonColor = false,
        ZIndex = 5,
        Parent = ControlsHolder
    }, {
        Utility:Create("UICorner", { CornerRadius = UDim.new(0, 5) }),
        Utility:Create("UIStroke", { Color = Color3.fromRGB(58, 62, 74), Thickness = 1 })
    })

    local CloseBtn = Utility:Create("TextButton", {
        Name = "CloseBtn",
        Size = UDim2.new(0, 26, 0, 24),
        Position = UDim2.new(0, 32, 0, 0),
        BackgroundColor3 = Color3.fromRGB(26, 29, 36),
        BackgroundTransparency = 0.3,
        Text = "✕",
        Font = Enum.Font.GothamBold,
        TextSize = 11,
        TextColor3 = Color3.fromRGB(245, 75, 90),
        AutoButtonColor = false,
        ZIndex = 5,
        Parent = ControlsHolder
    }, {
        Utility:Create("UICorner", { CornerRadius = UDim.new(0, 5) }),
        Utility:Create("UIStroke", { Color = Color3.fromRGB(58, 62, 74), Thickness = 1 })
    })

    Utility:MakeDraggable(TopBar, MainFrame)

    -- // Botón Flotante para Reabrir
    local OpenFloatingBtn = Utility:Create("TextButton", {
        Name = "KytherionOpenButton",
        Size = UDim2.new(0, 42, 0, 42),
        Position = UDim2.new(0, 24, 0.5, -21),
        BackgroundColor3 = Color3.fromRGB(15, 16, 21),
        Text = "",
        Visible = false,
        AutoButtonColor = false,
        ZIndex = 10,
        Parent = ScreenGui
    }, {
        Utility:Create("UICorner", { CornerRadius = UDim.new(0, 10) }),
        Utility:Create("UIStroke", { Color = Color3.fromRGB(230, 25, 46), Thickness = 1.6 }),
        Utility:Create("TextLabel", {
            Size = UDim2.new(1, 0, 1, 0),
            Position = UDim2.new(0, 0, 0, -1),
            BackgroundTransparency = 1,
            Text = "K",
            Font = Enum.Font.GothamBlack,
            TextSize = 24,
            TextColor3 = Color3.fromRGB(240, 30, 50),
            ZIndex = 11
        })
    })
    Utility:MakeDraggable(OpenFloatingBtn, OpenFloatingBtn)

    MinBtn.MouseButton1Click:Connect(function()
        MainFrame.Visible = false
        OpenFloatingBtn.Visible = true
    end)

    OpenFloatingBtn.MouseButton1Click:Connect(function()
        OpenFloatingBtn.Visible = false
        MainFrame.Visible = true
    end)

    -- // Confirmación de Cierre
    local ConfirmOverlay = Utility:Create("Frame", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundColor3 = Color3.fromRGB(8, 9, 12),
        BackgroundTransparency = 0.35,
        Visible = false,
        ZIndex = 20,
        Parent = MainFrame
    })

    local DialogBox = Utility:Create("Frame", {
        Size = UDim2.new(0, 240, 0, 115),
        Position = UDim2.new(0.5, -120, 0.5, -57),
        BackgroundColor3 = Color3.fromRGB(19, 21, 27),
        ZIndex = 21,
        Parent = ConfirmOverlay
    }, {
        Utility:Create("UICorner", { CornerRadius = UDim.new(0, 8) }),
        Utility:Create("UIStroke", { Color = Color3.fromRGB(230, 25, 46), Thickness = 1.2 })
    })

    Utility:Create("TextLabel", {
        Size = UDim2.new(1, -20, 0, 24),
        Position = UDim2.new(0, 10, 0, 10),
        BackgroundTransparency = 1,
        Text = "Cerrar Kytherion Hub",
        Font = Enum.Font.GothamBold,
        TextSize = 13,
        TextColor3 = Color3.fromRGB(240, 242, 248),
        ZIndex = 22,
        Parent = DialogBox
    })

    Utility:Create("TextLabel", {
        Size = UDim2.new(1, -20, 0, 28),
        Position = UDim2.new(0, 10, 0, 34),
        BackgroundTransparency = 1,
        Text = "¿Seguro que deseas cerrar la interfaz?",
        Font = Enum.Font.Gotham,
        TextSize = 11,
        TextWrapped = true,
        TextColor3 = Color3.fromRGB(185, 192, 205),
        ZIndex = 22,
        Parent = DialogBox
    })

    local ConfirmYes = Utility:Create("TextButton", {
        Size = UDim2.new(0, 102, 0, 26),
        Position = UDim2.new(0, 12, 1, -36),
        BackgroundColor3 = Color3.fromRGB(230, 25, 46),
        Text = "Cerrar",
        Font = Enum.Font.GothamBold,
        TextSize = 11,
        TextColor3 = Color3.fromRGB(255, 255, 255),
        ZIndex = 22,
        Parent = DialogBox
    }, {
        Utility:Create("UICorner", { CornerRadius = UDim.new(0, 5) })
    })

    local ConfirmNo = Utility:Create("TextButton", {
        Size = UDim2.new(0, 102, 0, 26),
        Position = UDim2.new(1, -114, 1, -36),
        BackgroundColor3 = Color3.fromRGB(32, 35, 44),
        Text = "Cancelar",
        Font = Enum.Font.GothamMedium,
        TextSize = 11,
        TextColor3 = Color3.fromRGB(215, 220, 230),
        ZIndex = 22,
        Parent = DialogBox
    }, {
        Utility:Create("UICorner", { CornerRadius = UDim.new(0, 5) })
    })

    CloseBtn.MouseButton1Click:Connect(function()
        ConfirmOverlay.Visible = true
    end)

    ConfirmNo.MouseButton1Click:Connect(function()
        ConfirmOverlay.Visible = false
    end)

    ConfirmYes.MouseButton1Click:Connect(function()
        ScreenGui:Destroy()
    end)

    -- // Sidebar + Player Info en esquina inferior
    local Sidebar = Utility:Create("Frame", {
        Name = "Sidebar",
        Size = UDim2.new(0, 138, 1, -38),
        Position = UDim2.new(0, 0, 0, 38),
        BackgroundColor3 = Color3.fromRGB(16, 18, 23),
        BackgroundTransparency = 0.6,
        BorderSizePixel = 0,
        ZIndex = 3,
        Parent = MainFrame
    })

    Utility:Create("Frame", {
        Size = UDim2.new(0, 1, 1, 0),
        Position = UDim2.new(1, -1, 0, 0),
        BackgroundColor3 = Color3.fromRGB(48, 52, 64),
        BackgroundTransparency = 0.4,
        BorderSizePixel = 0,
        ZIndex = 4,
        Parent = Sidebar
    })

    local TabContainer = Utility:Create("ScrollingFrame", {
        Name = "TabList",
        Size = UDim2.new(1, -10, 1, -66),
        Position = UDim2.new(0, 5, 0, 6),
        BackgroundTransparency = 1,
        ScrollBarThickness = 0,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ZIndex = 4,
        Parent = Sidebar
    }, {
        Utility:Create("UIListLayout", {
            Padding = UDim.new(0, 4),
            SortOrder = Enum.SortOrder.LayoutOrder
        })
    })

    local PlayerCard = Utility:Create("Frame", {
        Name = "PlayerInfoCard",
        Size = UDim2.new(1, -10, 0, 48),
        Position = UDim2.new(0, 5, 1, -53),
        BackgroundColor3 = Color3.fromRGB(21, 23, 30),
        BackgroundTransparency = 0.45,
        ZIndex = 4,
        Parent = Sidebar
    }, {
        Utility:Create("UICorner", { CornerRadius = UDim.new(0, 6) }),
        Utility:Create("UIStroke", { Color = Color3.fromRGB(58, 62, 74), Thickness = 1 })
    })

    local AvatarImg = Utility:Create("ImageLabel", {
        Name = "PlayerAvatar",
        Size = UDim2.new(0, 32, 0, 32),
        Position = UDim2.new(0, 6, 0.5, -16),
        BackgroundColor3 = Color3.fromRGB(30, 33, 42),
        Image = "",
        ZIndex = 5,
        Parent = PlayerCard
    }, {
        Utility:Create("UICorner", { CornerRadius = UDim.new(1, 0) }),
        Utility:Create("UIStroke", { Color = Color3.fromRGB(230, 25, 46), Thickness = 1 })
    })

    task.spawn(function()
        local ok, thumb = pcall(function()
            return Players:GetUserThumbnailAsync(
                LocalPlayer.UserId,
                Enum.ThumbnailType.HeadShot,
                Enum.ThumbnailSize.Size100x100
            )
        end)
        if ok and thumb then
            AvatarImg.Image = thumb
        end
    end)

    Utility:Create("TextLabel", {
        Size = UDim2.new(1, -46, 0, 14),
        Position = UDim2.new(0, 43, 0, 7),
        BackgroundTransparency = 1,
        Text = LocalPlayer.DisplayName,
        Font = Enum.Font.GothamBold,
        TextSize = 10,
        TextColor3 = Color3.fromRGB(245, 248, 255),
        TextStrokeTransparency = 0.65,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        ZIndex = 5,
        Parent = PlayerCard
    })

    Utility:Create("TextLabel", {
        Size = UDim2.new(1, -46, 0, 12),
        Position = UDim2.new(0, 43, 0, 22),
        BackgroundTransparency = 1,
        Text = "@" .. LocalPlayer.Name,
        Font = Enum.Font.Gotham,
        TextSize = 9,
        TextColor3 = Color3.fromRGB(190, 198, 212),
        TextStrokeTransparency = 0.7,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        ZIndex = 5,
        Parent = PlayerCard
    })

    local PagesContainer = Utility:Create("Frame", {
        Name = "PagesContainer",
        Size = UDim2.new(1, -138, 1, -38),
        Position = UDim2.new(0, 138, 0, 38),
        BackgroundTransparency = 1,
        ZIndex = 3,
        Parent = MainFrame
    })

    local WindowObj = {
        Tabs = {},
        CurrentTab = nil,
        SetBackground = SetBackground,
        MainFrame = MainFrame,
        ScreenGui = ScreenGui
    }

    function WindowObj:CreateTab(TabName, IconType)
        local TabBtn = Utility:Create("TextButton", {
            Name = "Tab_" .. TabName,
            Size = UDim2.new(1, 0, 0, 28),
            BackgroundColor3 = Color3.fromRGB(24, 27, 35),
            BackgroundTransparency = 1,
            Text = "",
            AutoButtonColor = false,
            ZIndex = 5,
            Parent = TabContainer
        }, {
            Utility:Create("UICorner", { CornerRadius = UDim.new(0, 5) })
        })

        local ActiveIndicator = Utility:Create("Frame", {
            Size = UDim2.new(0, 3, 0, 14),
            Position = UDim2.new(0, 2, 0.5, -7),
            BackgroundColor3 = Color3.fromRGB(230, 25, 46),
            Visible = false,
            ZIndex = 6,
            Parent = TabBtn
        }, {
            Utility:Create("UICorner", { CornerRadius = UDim.new(1, 0) })
        })

        local IconHolder = Utility:Create("Frame", {
            Size = UDim2.new(0, 16, 0, 16),
            Position = UDim2.new(0, 9, 0.5, -8),
            BackgroundTransparency = 1,
            ZIndex = 6,
            Parent = TabBtn
        })
        CustomIcons:Create(IconType or "Default", IconHolder)

        local TabLabel = Utility:Create("TextLabel", {
            Size = UDim2.new(1, -32, 1, 0),
            Position = UDim2.new(0, 30, 0, 0),
            BackgroundTransparency = 1,
            Text = TabName,
            Font = Enum.Font.GothamMedium,
            TextSize = 11,
            TextColor3 = Color3.fromRGB(210, 216, 228),
            TextStrokeTransparency = 0.65,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 6,
            Parent = TabBtn
        })

        local PageScroll = Utility:Create("ScrollingFrame", {
            Name = "Page_" .. TabName,
            Size = UDim2.new(1, -12, 1, -12),
            Position = UDim2.new(0, 6, 0, 6),
            BackgroundTransparency = 1,
            ScrollBarThickness = 2,
            ScrollBarImageColor3 = Color3.fromRGB(230, 25, 46),
            CanvasSize = UDim2.new(0, 0, 0, 0),
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            Visible = false,
            ZIndex = 4,
            Parent = PagesContainer
        }, {
            Utility:Create("UIListLayout", {
                Padding = UDim.new(0, 5),
                SortOrder = Enum.SortOrder.LayoutOrder
            })
        })

        local function SelectTab()
            for _, t in pairs(WindowObj.Tabs) do
                t.Page.Visible = false
                t.Indicator.Visible = false
                Utility:Tween(t.Button, { BackgroundTransparency = 1 }, 0.15)
                Utility:Tween(t.Label, { TextColor3 = Color3.fromRGB(210, 216, 228) }, 0.15)
            end
            PageScroll.Visible = true
            ActiveIndicator.Visible = true
            Utility:Tween(TabBtn, { BackgroundTransparency = 0.45 }, 0.15)
            Utility:Tween(TabLabel, { TextColor3 = Color3.fromRGB(255, 255, 255) }, 0.15)
            WindowObj.CurrentTab = PageScroll
        end

        TabBtn.MouseButton1Click:Connect(SelectTab)

        local TabData = {
            Button = TabBtn,
            Label = TabLabel,
            Indicator = ActiveIndicator,
            Page = PageScroll
        }
        table.insert(WindowObj.Tabs, TabData)

        if #WindowObj.Tabs == 1 then
            SelectTab()
        end

        return TabData
    end

    return WindowObj
end

return Kytherion