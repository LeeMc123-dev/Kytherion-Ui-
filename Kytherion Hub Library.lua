--[[
    ====================================================================================================
    KYTHERION HUB - COMPLETE UI LIBRARY ARCHITECTURE (EXPANDED EDITION)
    Author: Moizrgi
    Format: Standalone Lua Module (.txt / .lua)
    Features:
      - Formal, compact, high-density layout with small crisp text & large elaborated red "K" title
      - Foxname-style safe background image loader with opacity/overlay control & zero-error fallbacks
      - Animated LED border gradients & customizable themes
      - WindUI-style minimize button, draggable floating "K" reopen button, and close confirmation dialog
      - Player Info card anchored in the bottom-left sidebar edge with live stats
      - Custom vector icon engine (no external image dependencies for icons)
      - Unique laser-core Toggles, touch-friendly Sliders, Dropdowns, Keybinds, ColorPickers, Notifications
      - Built-in Theme & Config persistence helpers
    ====================================================================================================
]]

local Kytherion = {}
Kytherion.__index = Kytherion
Kytherion.Version = "2.0.0-Expanded"

-- // Core Roblox Services
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")
local HttpService = game:GetService("HttpService")

local LocalPlayer = Players.LocalPlayer

-- // Built-in Formal Themes
local Themes = {
    CrimsonFormal = {
        Name = "CrimsonFormal",
        Accent = Color3.fromRGB(230, 25, 46),
        AccentBright = Color3.fromRGB(255, 65, 85),
        AccentDark = Color3.fromRGB(165, 12, 26),
        Background = Color3.fromRGB(13, 14, 18),
        TopBar = Color3.fromRGB(17, 19, 24),
        Sidebar = Color3.fromRGB(16, 18, 23),
        Card = Color3.fromRGB(21, 24, 31),
        CardHover = Color3.fromRGB(27, 31, 40),
        Border = Color3.fromRGB(44, 48, 60),
        TextPrimary = Color3.fromRGB(240, 242, 248),
        TextSecondary = Color3.fromRGB(162, 169, 184),
        TextMuted = Color3.fromRGB(115, 122, 138),
        Success = Color3.fromRGB(45, 200, 120),
        Warning = Color3.fromRGB(235, 175, 45)
    },
    ObsidianGold = {
        Name = "ObsidianGold",
        Accent = Color3.fromRGB(218, 165, 32),
        AccentBright = Color3.fromRGB(245, 198, 70),
        AccentDark = Color3.fromRGB(150, 110, 18),
        Background = Color3.fromRGB(13, 13, 15),
        TopBar = Color3.fromRGB(18, 17, 20),
        Sidebar = Color3.fromRGB(16, 15, 18),
        Card = Color3.fromRGB(23, 22, 27),
        CardHover = Color3.fromRGB(30, 28, 35),
        Border = Color3.fromRGB(52, 48, 58),
        TextPrimary = Color3.fromRGB(244, 242, 236),
        TextSecondary = Color3.fromRGB(172, 166, 152),
        TextMuted = Color3.fromRGB(120, 115, 105),
        Success = Color3.fromRGB(55, 195, 125),
        Warning = Color3.fromRGB(235, 165, 45)
    },
    CyberSlate = {
        Name = "CyberSlate",
        Accent = Color3.fromRGB(220, 38, 64),
        AccentBright = Color3.fromRGB(248, 82, 104),
        AccentDark = Color3.fromRGB(145, 20, 40),
        Background = Color3.fromRGB(11, 14, 20),
        TopBar = Color3.fromRGB(15, 19, 27),
        Sidebar = Color3.fromRGB(14, 17, 24),
        Card = Color3.fromRGB(19, 24, 33),
        CardHover = Color3.fromRGB(25, 31, 43),
        Border = Color3.fromRGB(38, 47, 64),
        TextPrimary = Color3.fromRGB(238, 242, 250),
        TextSecondary = Color3.fromRGB(154, 165, 186),
        TextMuted = Color3.fromRGB(106, 116, 136),
        Success = Color3.fromRGB(45, 205, 135),
        Warning = Color3.fromRGB(235, 175, 45)
    },
    ShadowNoir = {
        Name = "ShadowNoir",
        Accent = Color3.fromRGB(205, 24, 42),
        AccentBright = Color3.fromRGB(235, 58, 76),
        AccentDark = Color3.fromRGB(130, 12, 24),
        Background = Color3.fromRGB(10, 10, 12),
        TopBar = Color3.fromRGB(14, 14, 17),
        Sidebar = Color3.fromRGB(13, 13, 16),
        Card = Color3.fromRGB(18, 18, 22),
        CardHover = Color3.fromRGB(24, 24, 29),
        Border = Color3.fromRGB(38, 38, 46),
        TextPrimary = Color3.fromRGB(236, 236, 240),
        TextSecondary = Color3.fromRGB(155, 155, 165),
        TextMuted = Color3.fromRGB(105, 105, 115),
        Success = Color3.fromRGB(50, 190, 120),
        Warning = Color3.fromRGB(225, 165, 45)
    }
}

Kytherion.Themes = Themes

-- // Safe UI Parent Resolution for Mobile & Desktop Executors
local function GetSafeParent()
    local success, target = pcall(function()
        if typeof(gethui) == "function" then
            return gethui()
        end
        return CoreGui
    end)
    if success and target then
        return target
    end
    if LocalPlayer then
        return LocalPlayer:WaitForChild("PlayerGui")
    end
    return game:GetService("StarterGui")
end

-- // Safe Executor File Helpers (Foxname-style compatibility without errors)
local FileSystem = {}

function FileSystem:HasFileSupport()
    return typeof(isfile) == "function" and typeof(readfile) == "function" and typeof(writefile) == "function"
end

function FileSystem:HasCustomAsset()
    return typeof(getcustomasset) == "function" or typeof(getsynasset) == "function"
end

function FileSystem:ResolveImageAsset(rawInput)
    if not rawInput or typeof(rawInput) ~= "string" then
        return ""
    end
    local trimmed = rawInput:match("^%s*(.-)%s*$")
    if trimmed == "" then
        return ""
    end

    -- Direct Roblox asset IDs or URLs
    if trimmed:match("^rbxassetid://%d+$") or trimmed:match("^rbxthumb://") or trimmed:match("^https?://") then
        return trimmed
    end

    -- Numeric asset ID passed as string
    if trimmed:match("^%d+$") then
        return "rbxassetid://" .. trimmed
    end

    -- Local file path via executor custom asset API
    if self:HasFileSupport() and self:HasCustomAsset() then
        local ok, exists = pcall(isfile, trimmed)
        if ok and exists then
            local assetOk, assetUri = pcall(function()
                if typeof(getcustomasset) == "function" then
                    return getcustomasset(trimmed)
                end
                return getsynasset(trimmed)
            end)
            if assetOk and typeof(assetUri) == "string" then
                return assetUri
            end
        end
    end

    return ""
end

function FileSystem:SaveJson(fileName, dataTable)
    if not self:HasFileSupport() then
        return false, "Executor does not support file APIs"
    end
    local ok, encoded = pcall(function()
        return HttpService:JSONEncode(dataTable)
    end)
    if not ok or not encoded then
        return false, "Failed to encode JSON"
    end
    local writeOk, err = pcall(writefile, fileName, encoded)
    if not writeOk then
        return false, tostring(err)
    end
    return true, "Saved"
end

function FileSystem:LoadJson(fileName)
    if not self:HasFileSupport() then
        return nil, "Executor does not support file APIs"
    end
    local existsOk, exists = pcall(isfile, fileName)
    if not existsOk or not exists then
        return nil, "File does not exist"
    end
    local readOk, raw = pcall(readfile, fileName)
    if not readOk or not raw then
        return nil, "Failed to read file"
    end
    local decodeOk, decoded = pcall(function()
        return HttpService:JSONDecode(raw)
    end)
    if not decodeOk or typeof(decoded) ~= "table" then
        return nil, "Failed to decode JSON"
    end
    return decoded, "Loaded"
end

-- // Utility Belt
local Utility = {}

function Utility:Create(className, props, children)
    local instance = Instance.new(className)
    for key, value in pairs(props or {}) do
        if key ~= "Parent" then
            pcall(function()
                instance[key] = value
            end)
        end
    end
    for _, child in ipairs(children or {}) do
        if typeof(child) == "Instance" then
            child.Parent = instance
        end
    end
    if props and props.Parent then
        instance.Parent = props.Parent
    end
    return instance
end

function Utility:Tween(instance, goal, duration, easingStyle, easingDirection)
    if not instance or not instance.Parent then
        return nil
    end
    local info = TweenInfo.new(
        duration or 0.2,
        easingStyle or Enum.EasingStyle.Quart,
        easingDirection or Enum.EasingDirection.Out
    )
    local tween = TweenService:Create(instance, info, goal)
    tween:Play()
    return tween
end

function Utility:MakeDraggable(handle, target)
    if not handle or not target then
        return
    end
    local dragging = false
    local dragInput = nil
    local dragStart = nil
    local startPos = nil

    handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = target.Position

            local conn
            conn = input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                    if conn then
                        conn:Disconnect()
                    end
                end
            end)
        end
    end)

    handle.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if dragging and input == dragInput then
            local delta = input.Position - dragStart
            target.Position = UDim2.new(
                startPos.X.Scale,
                startPos.X.Offset + delta.X,
                startPos.Y.Scale,
                startPos.Y.Offset + delta.Y
            )
        end
    end)
end

function Utility:FormatNumber(num, decimals)
    decimals = decimals or 0
    local mult = 10 ^ decimals
    return math.floor(num * mult + 0.5) / mult
end

-- // Custom Vector Icon Engine (Zero external image IDs required for icons)
local VectorIcons = {}

function VectorIcons:Build(iconType, parent, primaryColor, accentColor)
    primaryColor = primaryColor or Color3.fromRGB(225, 230, 240)
    accentColor = accentColor or Color3.fromRGB(230, 25, 46)

    local holder = Utility:Create("Frame", {
        Name = "VectorIcon_" .. tostring(iconType or "Default"),
        Size = UDim2.new(0, 16, 0, 16),
        BackgroundTransparency = 1,
        Parent = parent
    })

    if iconType == "Combat" then
        -- Elaborated tactical reticle icon built from geometric frames
        Utility:Create("Frame", {
            Size = UDim2.new(0, 12, 0, 12),
            Position = UDim2.new(0.5, -6, 0.5, -6),
            BackgroundTransparency = 1,
            Parent = holder
        }, {
            Utility:Create("UICorner", { CornerRadius = UDim.new(1, 0) }),
            Utility:Create("UIStroke", { Color = primaryColor, Thickness = 1.3 })
        })

        -- Cardinal crosshair ticks
        local tickSpecs = {
            { UDim2.new(0, 2, 0, 4), UDim2.new(0.5, -1, 0, 0) },
            { UDim2.new(0, 2, 0, 4), UDim2.new(0.5, -1, 1, -4) },
            { UDim2.new(0, 4, 0, 2), UDim2.new(0, 0, 0.5, -1) },
            { UDim2.new(0, 4, 0, 2), UDim2.new(1, -4, 0.5, -1) }
        }
        for _, spec in ipairs(tickSpecs) do
            Utility:Create("Frame", {
                Size = spec[1],
                Position = spec[2],
                BackgroundColor3 = accentColor,
                BorderSizePixel = 0,
                Parent = holder
            })
        end

        Utility:Create("Frame", {
            Size = UDim2.new(0, 2, 0, 2),
            Position = UDim2.new(0.5, -1, 0.5, -1),
            BackgroundColor3 = primaryColor,
            BorderSizePixel = 0,
            Parent = holder
        })

    elseif iconType == "Visuals" then
        -- Optical scanner eye with inner iris
        local eye = Utility:Create("Frame", {
            Size = UDim2.new(0, 14, 0, 8),
            Position = UDim2.new(0.5, -7, 0.5, -4),
            BackgroundTransparency = 1,
            Parent = holder
        }, {
            Utility:Create("UICorner", { CornerRadius = UDim.new(1, 0) }),
            Utility:Create("UIStroke", { Color = primaryColor, Thickness = 1.3 })
        })
        Utility:Create("Frame", {
            Size = UDim2.new(0, 4, 0, 4),
            Position = UDim2.new(0.5, -2, 0.5, -2),
            BackgroundColor3 = accentColor,
            Parent = eye
        }, {
            Utility:Create("UICorner", { CornerRadius = UDim.new(1, 0) })
        })

    elseif iconType == "Movement" then
        -- Double chevron speed indicator
        for i = 0, 1 do
            local offsetX = i * 5
            Utility:Create("Frame", {
                Size = UDim2.new(0, 5, 0, 2),
                Position = UDim2.new(0, 3 + offsetX, 0.5, -3),
                Rotation = 40,
                BackgroundColor3 = i == 1 and accentColor or primaryColor,
                BorderSizePixel = 0,
                Parent = holder
            })
            Utility:Create("Frame", {
                Size = UDim2.new(0, 5, 0, 2),
                Position = UDim2.new(0, 3 + offsetX, 0.5, 1),
                Rotation = -40,
                BackgroundColor3 = i == 1 and accentColor or primaryColor,
                BorderSizePixel = 0,
                Parent = holder
            })
        end

    elseif iconType == "Player" then
        -- Formal user bust silhouette
        Utility:Create("Frame", {
            Size = UDim2.new(0, 6, 0, 6),
            Position = UDim2.new(0.5, -3, 0, 1),
            BackgroundColor3 = primaryColor,
            Parent = holder
        }, {
            Utility:Create("UICorner", { CornerRadius = UDim.new(1, 0) })
        })
        Utility:Create("Frame", {
            Size = UDim2.new(0, 10, 0, 6),
            Position = UDim2.new(0.5, -5, 0, 8),
            BackgroundColor3 = accentColor,
            Parent = holder
        }, {
            Utility:Create("UICorner", { CornerRadius = UDim.new(0, 3) })
        })

    elseif iconType == "World" then
        -- Meridian ring & core
        Utility:Create("Frame", {
            Size = UDim2.new(0, 12, 0, 12),
            Position = UDim2.new(0.5, -6, 0.5, -6),
            BackgroundTransparency = 1,
            Parent = holder
        }, {
            Utility:Create("UICorner", { CornerRadius = UDim.new(1, 0) }),
            Utility:Create("UIStroke", { Color = primaryColor, Thickness = 1.3 })
        })
        Utility:Create("Frame", {
            Size = UDim2.new(0, 12, 0, 2),
            Position = UDim2.new(0.5, -6, 0.5, -1),
            BackgroundColor3 = accentColor,
            BorderSizePixel = 0,
            Parent = holder
        })

    elseif iconType == "Settings" then
        -- Dual rotated geometric plates
        Utility:Create("Frame", {
            Size = UDim2.new(0, 10, 0, 10),
            Position = UDim2.new(0.5, -5, 0.5, -5),
            Rotation = 45,
            BackgroundTransparency = 1,
            Parent = holder
        }, {
            Utility:Create("UICorner", { CornerRadius = UDim.new(0, 2) }),
            Utility:Create("UIStroke", { Color = primaryColor, Thickness = 1.3 })
        })
        Utility:Create("Frame", {
            Size = UDim2.new(0, 3, 0, 3),
            Position = UDim2.new(0.5, -1.5, 0.5, -1.5),
            BackgroundColor3 = accentColor,
            Parent = holder
        }, {
            Utility:Create("UICorner", { CornerRadius = UDim.new(1, 0) })
        })

    else
        -- Default Kytherion diamond emblem
        Utility:Create("Frame", {
            Size = UDim2.new(0, 8, 0, 8),
            Position = UDim2.new(0.5, -4, 0.5, -4),
            Rotation = 45,
            BackgroundColor3 = accentColor,
            Parent = holder
        }, {
            Utility:Create("UICorner", { CornerRadius = UDim.new(0, 1) })
        })
    end

    return holder
end

-- ====================================================================================================
-- // WINDOW CONSTRUCTOR
-- ====================================================================================================
function Kytherion:CreateWindow(options)
    options = options or {}

    local titleText = options.Title or "YTHERION HUB"
    local subTitleText = options.SubTitle or "FORMAL v2.0"
    local initialTheme = Themes[options.Theme] or Themes.CrimsonFormal
    local backgroundImage = options.BackgroundImage or ""
    local backgroundOpacity = tonumber(options.BackgroundOpacity) or 0.78
    local ledEnabled = (options.LedEffect ~= false)
    local ledSpeed = tonumber(options.LedSpeed) or 1.6

    local parentGui = GetSafeParent()
    local existing = parentGui:FindFirstChild("KytherionHub_ScreenGui")
    if existing then
        existing:Destroy()
    end

    local screenGui = Utility:Create("ScreenGui", {
        Name = "KytherionHub_ScreenGui",
        ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        IgnoreGuiInset = true,
        Parent = parentGui
    })

    -- // Compact & Formal Main Window (496x318)
    local mainFrame = Utility:Create("Frame", {
        Name = "MainWindow",
        Size = UDim2.new(0, 496, 0, 318),
        Position = UDim2.new(0.5, -248, 0.5, -159),
        BackgroundColor3 = initialTheme.Background,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        ZIndex = 2,
        Parent = screenGui
    }, {
        Utility:Create("UICorner", { CornerRadius = UDim.new(0, 8) })
    })

    -- // Animated LED Border Stroke
    local mainLedStroke = Utility:Create("UIStroke", {
        Name = "MainLedStroke",
        Color = initialTheme.Accent,
        Thickness = 1.45,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        Parent = mainFrame
    })

    local mainLedGradient = Utility:Create("UIGradient", {
        Name = "MainLedGradient",
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0.00, initialTheme.AccentBright),
            ColorSequenceKeypoint.new(0.35, initialTheme.Border),
            ColorSequenceKeypoint.new(0.70, initialTheme.AccentDark),
            ColorSequenceKeypoint.new(1.00, initialTheme.AccentBright)
        }),
        Rotation = 0,
        Parent = mainLedStroke
    })

    -- // Foxname-Style Background Image System (Error-safe)
    local bgImage = Utility:Create("ImageLabel", {
        Name = "BackgroundImage",
        Size = UDim2.new(1, 0, 1, 0),
        Position = UDim2.new(0, 0, 0, 0),
        BackgroundTransparency = 1,
        Image = "",
        ScaleType = Enum.ScaleType.Crop,
        ZIndex = 0,
        Parent = mainFrame
    }, {
        Utility:Create("UICorner", { CornerRadius = UDim.new(0, 8) })
    })

    local bgScrim = Utility:Create("Frame", {
        Name = "BackgroundScrim",
        Size = UDim2.new(1, 0, 1, 0),
        Position = UDim2.new(0, 0, 0, 0),
        BackgroundColor3 = initialTheme.Background,
        BackgroundTransparency = 0.08,
        BorderSizePixel = 0,
        ZIndex = 1,
        Parent = mainFrame
    }, {
        Utility:Create("UICorner", { CornerRadius = UDim.new(0, 8) })
    })

    local currentBgRaw = backgroundImage
    local currentBgOpacity = math.clamp(backgroundOpacity, 0, 1)

    local function ApplyBackground(rawAsset, opacityOverride)
        if opacityOverride ~= nil then
            currentBgOpacity = math.clamp(tonumber(opacityOverride) or currentBgOpacity, 0, 1)
        end
        if rawAsset ~= nil then
            currentBgRaw = tostring(rawAsset)
        end

        local resolved = FileSystem:ResolveImageAsset(currentBgRaw)
        local ok = pcall(function()
            if resolved ~= "" then
                bgImage.Image = resolved
                bgScrim.BackgroundTransparency = currentBgOpacity
            else
                bgImage.Image = ""
                bgScrim.BackgroundTransparency = 0.06
            end
        end)
        if not ok then
            bgImage.Image = ""
            bgScrim.BackgroundTransparency = 0.06
        end
    end

    ApplyBackground(currentBgRaw, currentBgOpacity)

    -- // Top Bar with Elaborated Large Red "K" Title
    local topBar = Utility:Create("Frame", {
        Name = "TopBar",
        Size = UDim2.new(1, 0, 0, 38),
        Position = UDim2.new(0, 0, 0, 0),
        BackgroundColor3 = initialTheme.TopBar,
        BackgroundTransparency = 0.22,
        BorderSizePixel = 0,
        ZIndex = 4,
        Parent = mainFrame
    })

    local topDivider = Utility:Create("Frame", {
        Name = "TopDivider",
        Size = UDim2.new(1, 0, 0, 1),
        Position = UDim2.new(0, 0, 1, -1),
        BackgroundColor3 = initialTheme.Border,
        BackgroundTransparency = 0.35,
        BorderSizePixel = 0,
        ZIndex = 5,
        Parent = topBar
    })

    -- Elaborated Red "K" Badge
    local kEmblemBox = Utility:Create("Frame", {
        Name = "KEmblemBox",
        Size = UDim2.new(0, 28, 0, 28),
        Position = UDim2.new(0, 10, 0.5, -14),
        BackgroundColor3 = Color3.fromRGB(28, 12, 16),
        BackgroundTransparency = 0.15,
        BorderSizePixel = 0,
        ZIndex = 5,
        Parent = topBar
    }, {
        Utility:Create("UICorner", { CornerRadius = UDim.new(0, 6) }),
        Utility:Create("UIStroke", {
            Color = initialTheme.AccentBright,
            Thickness = 1.4
        })
    })

    -- Inner corner accent frame on the K badge for extra detail
    Utility:Create("Frame", {
        Size = UDim2.new(1, -6, 1, -6),
        Position = UDim2.new(0, 3, 0, 3),
        BackgroundTransparency = 1,
        ZIndex = 5,
        Parent = kEmblemBox
    }, {
        Utility:Create("UICorner", { CornerRadius = UDim.new(0, 4) }),
        Utility:Create("UIStroke", {
            Color = initialTheme.Accent,
            Thickness = 0.7,
            Transparency = 0.45
        })
    })

    local kBigLetter = Utility:Create("TextLabel", {
        Name = "KBigLetter",
        Size = UDim2.new(1, 0, 1, 0),
        Position = UDim2.new(0, 0, 0, -1),
        BackgroundTransparency = 1,
        Text = "K",
        Font = Enum.Font.GothamBlack,
        TextSize = 22,
        TextColor3 = Color3.fromRGB(245, 32, 52),
        ZIndex = 6,
        Parent = kEmblemBox
    }, {
        Utility:Create("UIGradient", {
            Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0.0, Color3.fromRGB(255, 80, 98)),
                ColorSequenceKeypoint.new(0.55, Color3.fromRGB(225, 22, 42)),
                ColorSequenceKeypoint.new(1.0, Color3.fromRGB(150, 8, 22))
            }),
            Rotation = 90
        })
    })

    local titleLabel = Utility:Create("TextLabel", {
        Name = "WindowTitle",
        Size = UDim2.new(0, 165, 1, 0),
        Position = UDim2.new(0, 44, 0, 0),
        BackgroundTransparency = 1,
        Text = titleText,
        Font = Enum.Font.GothamBold,
        TextSize = 15,
        TextColor3 = initialTheme.TextPrimary,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 5,
        Parent = topBar
    })

    local subBadge = Utility:Create("TextLabel", {
        Name = "SubTitleBadge",
        Size = UDim2.new(0, 66, 0, 16),
        Position = UDim2.new(0, 174, 0.5, -8),
        BackgroundColor3 = initialTheme.Accent,
        BackgroundTransparency = 0.84,
        Text = subTitleText,
        Font = Enum.Font.GothamMedium,
        TextSize = 9,
        TextColor3 = initialTheme.AccentBright,
        ZIndex = 5,
        Parent = topBar
    }, {
        Utility:Create("UICorner", { CornerRadius = UDim.new(0, 4) }),
        Utility:Create("UIStroke", {
            Color = initialTheme.Accent,
            Thickness = 0.8,
            Transparency = 0.5
        })
    })

    -- // Window Control Buttons (Minimize & Close Confirmation like WindUI)
    local controlsFrame = Utility:Create("Frame", {
        Name = "WindowControls",
        Size = UDim2.new(0, 60, 0, 24),
        Position = UDim2.new(1, -68, 0.5, -12),
        BackgroundTransparency = 1,
        ZIndex = 5,
        Parent = topBar
    })

    local minimizeBtn = Utility:Create("TextButton", {
        Name = "MinimizeButton",
        Size = UDim2.new(0, 26, 0, 24),
        Position = UDim2.new(0, 0, 0, 0),
        BackgroundColor3 = initialTheme.Card,
        Text = "—",
        Font = Enum.Font.GothamBold,
        TextSize = 11,
        TextColor3 = initialTheme.TextPrimary,
        AutoButtonColor = false,
        ZIndex = 6,
        Parent = controlsFrame
    }, {
        Utility:Create("UICorner", { CornerRadius = UDim.new(0, 5) }),
        Utility:Create("UIStroke", { Color = initialTheme.Border, Thickness = 1 })
    })

    local closeBtn = Utility:Create("TextButton", {
        Name = "CloseButton",
        Size = UDim2.new(0, 26, 0, 24),
        Position = UDim2.new(0, 32, 0, 0),
        BackgroundColor3 = initialTheme.Card,
        Text = "✕",
        Font = Enum.Font.GothamBold,
        TextSize = 11,
        TextColor3 = initialTheme.AccentBright,
        AutoButtonColor = false,
        ZIndex = 6,
        Parent = controlsFrame
    }, {
        Utility:Create("UICorner", { CornerRadius = UDim.new(0, 5) }),
        Utility:Create("UIStroke", { Color = initialTheme.Border, Thickness = 1 })
    })

    Utility:MakeDraggable(topBar, mainFrame)

    -- // Elaborated Floating Reopen Button (Red "K" Emblem)
    local floatingOpenBtn = Utility:Create("TextButton", {
        Name = "FloatingReopenButton",
        Size = UDim2.new(0, 44, 0, 44),
        Position = UDim2.new(0, 22, 0.5, -22),
        BackgroundColor3 = initialTheme.Background,
        Text = "",
        Visible = false,
        AutoButtonColor = false,
        ZIndex = 20,
        Parent = screenGui
    }, {
        Utility:Create("UICorner", { CornerRadius = UDim.new(0, 10) }),
        Utility:Create("UIStroke", {
            Color = initialTheme.AccentBright,
            Thickness = 1.6
        }),
        Utility:Create("TextLabel", {
            Size = UDim2.new(1, 0, 1, 0),
            Position = UDim2.new(0, 0, 0, -1),
            BackgroundTransparency = 1,
            Text = "K",
            Font = Enum.Font.GothamBlack,
            TextSize = 25,
            TextColor3 = Color3.fromRGB(245, 32, 52),
            ZIndex = 21
        })
    })
    Utility:MakeDraggable(floatingOpenBtn, floatingOpenBtn)

    minimizeBtn.MouseButton1Click:Connect(function()
        mainFrame.Visible = false
        floatingOpenBtn.Visible = true
    end)

    floatingOpenBtn.MouseButton1Click:Connect(function()
        floatingOpenBtn.Visible = false
        mainFrame.Visible = true
    end)

    -- // WindUI-Style Close Confirmation Modal
    local closeModalBackdrop = Utility:Create("Frame", {
        Name = "CloseConfirmationBackdrop",
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundColor3 = Color3.fromRGB(6, 7, 10),
        BackgroundTransparency = 0.35,
        Visible = false,
        ZIndex = 40,
        Parent = mainFrame
    })

    local closeModalBox = Utility:Create("Frame", {
        Name = "CloseConfirmationBox",
        Size = UDim2.new(0, 250, 0, 118),
        Position = UDim2.new(0.5, -125, 0.5, -59),
        BackgroundColor3 = initialTheme.TopBar,
        BorderSizePixel = 0,
        ZIndex = 41,
        Parent = closeModalBackdrop
    }, {
        Utility:Create("UICorner", { CornerRadius = UDim.new(0, 8) }),
        Utility:Create("UIStroke", { Color = initialTheme.Accent, Thickness = 1.3 })
    })

    Utility:Create("TextLabel", {
        Size = UDim2.new(1, -20, 0, 22),
        Position = UDim2.new(0, 10, 0, 10),
        BackgroundTransparency = 1,
        Text = "Close Kytherion Hub?",
        Font = Enum.Font.GothamBold,
        TextSize = 13,
        TextColor3 = initialTheme.TextPrimary,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 42,
        Parent = closeModalBox
    })

    Utility:Create("TextLabel", {
        Size = UDim2.new(1, -20, 0, 30),
        Position = UDim2.new(0, 10, 0, 32),
        BackgroundTransparency = 1,
        Text = "This will remove the interface from your screen.",
        Font = Enum.Font.Gotham,
        TextSize = 10,
        TextWrapped = true,
        TextColor3 = initialTheme.TextSecondary,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 42,
        Parent = closeModalBox
    })

    local confirmCloseBtn = Utility:Create("TextButton", {
        Size = UDim2.new(0, 108, 0, 26),
        Position = UDim2.new(0, 12, 1, -36),
        BackgroundColor3 = initialTheme.Accent,
        Text = "Confirm",
        Font = Enum.Font.GothamBold,
        TextSize = 11,
        TextColor3 = Color3.fromRGB(255, 255, 255),
        AutoButtonColor = false,
        ZIndex = 42,
        Parent = closeModalBox
    }, {
        Utility:Create("UICorner", { CornerRadius = UDim.new(0, 5) })
    })

    local cancelCloseBtn = Utility:Create("TextButton", {
        Size = UDim2.new(0, 108, 0, 26),
        Position = UDim2.new(1, -120, 1, -36),
        BackgroundColor3 = initialTheme.Card,
        Text = "Cancel",
        Font = Enum.Font.GothamMedium,
        TextSize = 11,
        TextColor3 = initialTheme.TextPrimary,
        AutoButtonColor = false,
        ZIndex = 42,
        Parent = closeModalBox
    }, {
        Utility:Create("UICorner", { CornerRadius = UDim.new(0, 5) }),
        Utility:Create("UIStroke", { Color = initialTheme.Border, Thickness = 1 })
    })

    closeBtn.MouseButton1Click:Connect(function()
        closeModalBackdrop.Visible = true
    end)

    cancelCloseBtn.MouseButton1Click:Connect(function()
        closeModalBackdrop.Visible = false
    end)

    confirmCloseBtn.MouseButton1Click:Connect(function()
        if screenGui then
            screenGui:Destroy()
        end
    end)

    -- // Sidebar (Tabs + Edge-Anchored Player Info Card)
    local sidebar = Utility:Create("Frame", {
        Name = "Sidebar",
        Size = UDim2.new(0, 142, 1, -38),
        Position = UDim2.new(0, 0, 0, 38),
        BackgroundColor3 = initialTheme.Sidebar,
        BackgroundTransparency = 0.24,
        BorderSizePixel = 0,
        ZIndex = 4,
        Parent = mainFrame
    })

    local sidebarDivider = Utility:Create("Frame", {
        Size = UDim2.new(0, 1, 1, 0),
        Position = UDim2.new(1, -1, 0, 0),
        BackgroundColor3 = initialTheme.Border,
        BackgroundTransparency = 0.35,
        BorderSizePixel = 0,
        ZIndex = 5,
        Parent = sidebar
    })

    local tabList = Utility:Create("ScrollingFrame", {
        Name = "TabList",
        Size = UDim2.new(1, -10, 1, -68),
        Position = UDim2.new(0, 5, 0, 6),
        BackgroundTransparency = 1,
        ScrollBarThickness = 2,
        ScrollBarImageColor3 = initialTheme.Accent,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ZIndex = 5,
        Parent = sidebar
    }, {
        Utility:Create("UIListLayout", {
            Padding = UDim.new(0, 4),
            SortOrder = Enum.SortOrder.LayoutOrder
        })
    })

    -- // Player Info Card Anchored in the Bottom-Left Edge
    local playerCard = Utility:Create("Frame", {
        Name = "PlayerInfoEdgeCard",
        Size = UDim2.new(1, -10, 0, 50),
        Position = UDim2.new(0, 5, 1, -55),
        BackgroundColor3 = initialTheme.Card,
        BackgroundTransparency = 0.15,
        BorderSizePixel = 0,
        ZIndex = 5,
        Parent = sidebar
    }, {
        Utility:Create("UICorner", { CornerRadius = UDim.new(0, 6) }),
        Utility:Create("UIStroke", { Color = initialTheme.Border, Thickness = 1 })
    })

    local avatarFrame = Utility:Create("ImageLabel", {
        Name = "PlayerAvatar",
        Size = UDim2.new(0, 34, 0, 34),
        Position = UDim2.new(0, 6, 0.5, -17),
        BackgroundColor3 = initialTheme.Background,
        Image = "",
        ZIndex = 6,
        Parent = playerCard
    }, {
        Utility:Create("UICorner", { CornerRadius = UDim.new(1, 0) }),
        Utility:Create("UIStroke", { Color = initialTheme.Accent, Thickness = 1.1 })
    })

    if LocalPlayer then
        task.spawn(function()
            local ok, thumb = pcall(function()
                return Players:GetUserThumbnailAsync(
                    LocalPlayer.UserId,
                    Enum.ThumbnailType.HeadShot,
                    Enum.ThumbnailSize.Size100x100
                )
            end)
            if ok and thumb and avatarFrame and avatarFrame.Parent then
                avatarFrame.Image = thumb
            end
        end)
    end

    local displayNameText = LocalPlayer and LocalPlayer.DisplayName or "Guest"
    local userNameText = LocalPlayer and ("@" .. LocalPlayer.Name) or "@player"

    local playerDisplayLabel = Utility:Create("TextLabel", {
        Name = "PlayerDisplayName",
        Size = UDim2.new(1, -48, 0, 14),
        Position = UDim2.new(0, 45, 0, 6),
        BackgroundTransparency = 1,
        Text = displayNameText,
        Font = Enum.Font.GothamBold,
        TextSize = 10,
        TextColor3 = initialTheme.TextPrimary,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        ZIndex = 6,
        Parent = playerCard
    })

    local playerHandleLabel = Utility:Create("TextLabel", {
        Name = "PlayerHandle",
        Size = UDim2.new(1, -48, 0, 12),
        Position = UDim2.new(0, 45, 0, 19),
        BackgroundTransparency = 1,
        Text = userNameText,
        Font = Enum.Font.Gotham,
        TextSize = 9,
        TextColor3 = initialTheme.TextSecondary,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        ZIndex = 6,
        Parent = playerCard
    })

    local playerMetricsLabel = Utility:Create("TextLabel", {
        Name = "PlayerMetrics",
        Size = UDim2.new(1, -48, 0, 11),
        Position = UDim2.new(0, 45, 0, 31),
        BackgroundTransparency = 1,
        Text = "FPS: 60",
        Font = Enum.Font.GothamMedium,
        TextSize = 8,
        TextColor3 = initialTheme.AccentBright,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 6,
        Parent = playerCard
    })

    -- Live FPS counter
    task.spawn(function()
        local frames = 0
        local elapsed = 0
        while screenGui and screenGui.Parent do
            local dt = RunService.RenderStepped:Wait()
            frames = frames + 1
            elapsed = elapsed + dt
            if elapsed >= 0.5 then
                local fps = math.floor(frames / elapsed + 0.5)
                if playerMetricsLabel and playerMetricsLabel.Parent then
                    playerMetricsLabel.Text = "FPS: " .. tostring(fps)
                end
                frames = 0
                elapsed = 0
            end
        end
    end)

    -- // Content Pages Container
    local pagesContainer = Utility:Create("Frame", {
        Name = "PagesContainer",
        Size = UDim2.new(1, -142, 1, -38),
        Position = UDim2.new(0, 142, 0, 38),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ZIndex = 4,
        Parent = mainFrame
    })

    -- // Notification Stack (Top-Right of Window)
    local notifHolder = Utility:Create("Frame", {
        Name = "NotificationStack",
        Size = UDim2.new(0, 210, 1, -46),
        Position = UDim2.new(1, -218, 0, 42),
        BackgroundTransparency = 1,
        ZIndex = 50,
        Parent = screenGui
    }, {
        Utility:Create("UIListLayout", {
            Padding = UDim.new(0, 6),
            SortOrder = Enum.SortOrder.LayoutOrder,
            VerticalAlignment = Enum.VerticalAlignment.Bottom
        })
    })

    -- // Window Controller Object
    local Window = {
        ScreenGui = screenGui,
        MainFrame = mainFrame,
        Theme = initialTheme,
        Tabs = {},
        Flags = {},
        LedEnabled = ledEnabled,
        LedSpeed = ledSpeed
    }

    -- LED rotation loop
    task.spawn(function()
        local angle = 0
        while screenGui and screenGui.Parent do
            local dt = RunService.Heartbeat:Wait()
            if Window.LedEnabled then
                angle = (angle + (dt * 45 * Window.LedSpeed)) % 360
                mainLedGradient.Rotation = angle
            end
        end
    end)

    function Window:Notify(notifConfig)
        notifConfig = notifConfig or {}
        local nTitle = notifConfig.Title or "Kytherion Hub"
        local nMessage = notifConfig.Content or ""
        local nDuration = tonumber(notifConfig.Duration) or 3.0

        local card = Utility:Create("Frame", {
            Size = UDim2.new(1, 0, 0, 52),
            BackgroundColor3 = Window.Theme.TopBar,
            BorderSizePixel = 0,
            ZIndex = 51,
            Parent = notifHolder
        }, {
            Utility:Create("UICorner", { CornerRadius = UDim.new(0, 6) }),
            Utility:Create("UIStroke", { Color = Window.Theme.Accent, Thickness = 1.1 })
        })

        Utility:Create("Frame", {
            Size = UDim2.new(0, 3, 1, -10),
            Position = UDim2.new(0, 5, 0, 5),
            BackgroundColor3 = Window.Theme.AccentBright,
            BorderSizePixel = 0,
            ZIndex = 52,
            Parent = card
        }, {
            Utility:Create("UICorner", { CornerRadius = UDim.new(1, 0) })
        })

        Utility:Create("TextLabel", {
            Size = UDim2.new(1, -20, 0, 16),
            Position = UDim2.new(0, 14, 0, 6),
            BackgroundTransparency = 1,
            Text = nTitle,
            Font = Enum.Font.GothamBold,
            TextSize = 11,
            TextColor3 = Window.Theme.TextPrimary,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 52,
            Parent = card
        })

        Utility:Create("TextLabel", {
            Size = UDim2.new(1, -20, 0, 22),
            Position = UDim2.new(0, 14, 0, 22),
            BackgroundTransparency = 1,
            Text = nMessage,
            Font = Enum.Font.Gotham,
            TextSize = 9,
            TextWrapped = true,
            TextColor3 = Window.Theme.TextSecondary,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 52,
            Parent = card
        })

        task.delay(nDuration, function()
            if card and card.Parent then
                Utility:Tween(card, { BackgroundTransparency = 1 }, 0.25)
                task.wait(0.26)
                if card and card.Parent then
                    card:Destroy()
                end
            end
        end)
    end

    function Window:SetBackgroundImage(assetInput, opacity)
        ApplyBackground(assetInput, opacity)
    end

    function Window:SetTheme(themeNameOrTable)
        local chosen = typeof(themeNameOrTable) == "table" and themeNameOrTable or Themes[themeNameOrTable]
        if not chosen then
            return
        end
        Window.Theme = chosen

        mainFrame.BackgroundColor3 = chosen.Background
        bgScrim.BackgroundColor3 = chosen.Background
        topBar.BackgroundColor3 = chosen.TopBar
        topDivider.BackgroundColor3 = chosen.Border
        sidebar.BackgroundColor3 = chosen.Sidebar
        sidebarDivider.BackgroundColor3 = chosen.Border
        playerCard.BackgroundColor3 = chosen.Card
        titleLabel.TextColor3 = chosen.TextPrimary
        playerDisplayLabel.TextColor3 = chosen.TextPrimary
        playerHandleLabel.TextColor3 = chosen.TextSecondary
        playerMetricsLabel.TextColor3 = chosen.AccentBright
        mainLedStroke.Color = chosen.Accent
        mainLedGradient.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0.00, chosen.AccentBright),
            ColorSequenceKeypoint.new(0.35, chosen.Border),
            ColorSequenceKeypoint.new(0.70, chosen.AccentDark),
            ColorSequenceKeypoint.new(1.00, chosen.AccentBright)
        })
    end

    function Window:SaveConfig(fileName)
        fileName = fileName or "kytherion_config.json"
        local payload = {
            Theme = Window.Theme.Name,
            BackgroundImage = currentBgRaw,
            BackgroundOpacity = currentBgOpacity,
            LedEnabled = Window.LedEnabled,
            Flags = Window.Flags
        }
        return FileSystem:SaveJson(fileName, payload)
    end

    function Window:LoadConfig(fileName)
        fileName = fileName or "kytherion_config.json"
        local data, status = FileSystem:LoadJson(fileName)
        if not data then
            return false, status
        end
        if data.Theme then
            Window:SetTheme(data.Theme)
        end
        if data.BackgroundImage ~= nil or data.BackgroundOpacity ~= nil then
            Window:SetBackgroundImage(data.BackgroundImage, data.BackgroundOpacity)
        end
        if typeof(data.LedEnabled) == "boolean" then
            Window.LedEnabled = data.LedEnabled
        end
        return true, status
    end

    -- ================================================================================================
    -- // TAB & ELEMENT BUILDERS
    -- ================================================================================================
    function Window:CreateTab(tabConfig)
        if typeof(tabConfig) == "string" then
            tabConfig = { Name = tabConfig, Icon = "Default" }
        end
        tabConfig = tabConfig or {}
        local tabName = tabConfig.Name or "Tab"
        local tabIcon = tabConfig.Icon or "Default"

        local tabBtn = Utility:Create("TextButton", {
            Name = "TabButton_" .. tabName,
            Size = UDim2.new(1, 0, 0, 28),
            BackgroundColor3 = Window.Theme.Card,
            BackgroundTransparency = 1,
            Text = "",
            AutoButtonColor = false,
            ZIndex = 6,
            Parent = tabList
        }, {
            Utility:Create("UICorner", { CornerRadius = UDim.new(0, 5) })
        })

        local activeBar = Utility:Create("Frame", {
            Name = "ActiveBar",
            Size = UDim2.new(0, 3, 0, 14),
            Position = UDim2.new(0, 2, 0.5, -7),
            BackgroundColor3 = Window.Theme.AccentBright,
            Visible = false,
            BorderSizePixel = 0,
            ZIndex = 7,
            Parent = tabBtn
        }, {
            Utility:Create("UICorner", { CornerRadius = UDim.new(1, 0) })
        })

        local iconSlot = Utility:Create("Frame", {
            Name = "IconSlot",
            Size = UDim2.new(0, 16, 0, 16),
            Position = UDim2.new(0, 9, 0.5, -8),
            BackgroundTransparency = 1,
            ZIndex = 7,
            Parent = tabBtn
        })
        VectorIcons:Build(tabIcon, iconSlot, Window.Theme.TextSecondary, Window.Theme.AccentBright)

        local tabLabel = Utility:Create("TextLabel", {
            Name = "TabLabel",
            Size = UDim2.new(1, -32, 1, 0),
            Position = UDim2.new(0, 30, 0, 0),
            BackgroundTransparency = 1,
            Text = tabName,
            Font = Enum.Font.GothamMedium,
            TextSize = 11, -- Small & formal
            TextColor3 = Window.Theme.TextSecondary,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            ZIndex = 7,
            Parent = tabBtn
        })

        local pageScroll = Utility:Create("ScrollingFrame", {
            Name = "Page_" .. tabName,
            Size = UDim2.new(1, -12, 1, -12),
            Position = UDim2.new(0, 6, 0, 6),
            BackgroundTransparency = 1,
            ScrollBarThickness = 2,
            ScrollBarImageColor3 = Window.Theme.Accent,
            CanvasSize = UDim2.new(0, 0, 0, 0),
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            Visible = false,
            ZIndex = 5,
            Parent = pagesContainer
        }, {
            Utility:Create("UIListLayout", {
                Padding = UDim.new(0, 5),
                SortOrder = Enum.SortOrder.LayoutOrder
            })
        })

        local tabObj = {
            Name = tabName,
            Button = tabBtn,
            ActiveBar = activeBar,
            Label = tabLabel,
            Page = pageScroll
        }

        local function ActivateTab()
            for _, other in ipairs(Window.Tabs) do
                other.Page.Visible = false
                other.ActiveBar.Visible = false
                Utility:Tween(other.Button, { BackgroundTransparency = 1 }, 0.14)
                Utility:Tween(other.Label, { TextColor3 = Window.Theme.TextSecondary }, 0.14)
            end
            pageScroll.Visible = true
            activeBar.Visible = true
            Utility:Tween(tabBtn, { BackgroundTransparency = 0.25 }, 0.14)
            Utility:Tween(tabLabel, { TextColor3 = Window.Theme.TextPrimary }, 0.14)
        end

        tabBtn.MouseButton1Click:Connect(ActivateTab)
        table.insert(Window.Tabs, tabObj)

        if #Window.Tabs == 1 then
            ActivateTab()
        end

        -- // Section Header
        function tabObj:CreateSection(sectionTitle)
            local secFrame = Utility:Create("Frame", {
                Name = "Section_" .. tostring(sectionTitle),
                Size = UDim2.new(1, 0, 0, 20),
                BackgroundTransparency = 1,
                ZIndex = 6,
                Parent = pageScroll
            })

            Utility:Create("TextLabel", {
                Size = UDim2.new(1, -8, 1, 0),
                Position = UDim2.new(0, 4, 0, 0),
                BackgroundTransparency = 1,
                Text = string.upper(tostring(sectionTitle or "SECTION")),
                Font = Enum.Font.GothamBold,
                TextSize = 9,
                TextColor3 = Window.Theme.AccentBright,
                TextXAlignment = Enum.TextXAlignment.Left,
                ZIndex = 7,
                Parent = secFrame
            })

            Utility:Create("Frame", {
                Size = UDim2.new(1, -8, 0, 1),
                Position = UDim2.new(0, 4, 1, -1),
                BackgroundColor3 = Window.Theme.Border,
                BackgroundTransparency = 0.55,
                BorderSizePixel = 0,
                ZIndex = 7,
                Parent = secFrame
            })

            return secFrame
        end

        -- // Unique Kytherion Toggle (Segmented Laser-Core Indicator)
        function tabObj:CreateToggle(cfg)
            cfg = cfg or {}
            local title = cfg.Title or "Toggle"
            local desc = cfg.Description or ""
            local defaultVal = (cfg.Default == true)
            local callback = cfg.Callback or function() end
            local flag = cfg.Flag

            local hasDesc = desc ~= ""
            local rowHeight = hasDesc and 38 or 28

            local card = Utility:Create("Frame", {
                Name = "Toggle_" .. title,
                Size = UDim2.new(1, 0, 0, rowHeight),
                BackgroundColor3 = Window.Theme.Card,
                BackgroundTransparency = 0.18,
                BorderSizePixel = 0,
                ZIndex = 6,
                Parent = pageScroll
            }, {
                Utility:Create("UICorner", { CornerRadius = UDim.new(0, 5) }),
                Utility:Create("UIStroke", { Color = Window.Theme.Border, Thickness = 0.85, Transparency = 0.35 })
            })

            Utility:Create("TextLabel", {
                Size = UDim2.new(1, -64, 0, 14),
                Position = UDim2.new(0, 9, 0, hasDesc and 5 or 7),
                BackgroundTransparency = 1,
                Text = title,
                Font = Enum.Font.GothamMedium,
                TextSize = 11,
                TextColor3 = Window.Theme.TextPrimary,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
                ZIndex = 7,
                Parent = card
            })

            if hasDesc then
                Utility:Create("TextLabel", {
                    Size = UDim2.new(1, -64, 0, 12),
                    Position = UDim2.new(0, 9, 0, 20),
                    BackgroundTransparency = 1,
                    Text = desc,
                    Font = Enum.Font.Gotham,
                    TextSize = 9,
                    TextColor3 = Window.Theme.TextSecondary,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                    ZIndex = 7,
                    Parent = card
                })
            end

            -- Unique Kytherion Toggle Housing (Not a standard pill switch)
            local housing = Utility:Create("Frame", {
                Name = "LaserHousing",
                Size = UDim2.new(0, 42, 0, 18),
                Position = UDim2.new(1, -50, 0.5, -9),
                BackgroundColor3 = Window.Theme.Background,
                BorderSizePixel = 0,
                ZIndex = 7,
                Parent = card
            }, {
                Utility:Create("UICorner", { CornerRadius = UDim.new(0, 4) }),
                Utility:Create("UIStroke", {
                    Name = "HousingStroke",
                    Color = defaultVal and Window.Theme.AccentBright or Window.Theme.Border,
                    Thickness = 1
                })
            })

            -- Vertical laser bar inside housing
            local laserBar = Utility:Create("Frame", {
                Name = "LaserCore",
                Size = UDim2.new(0, 16, 1, -4),
                Position = defaultVal and UDim2.new(1, -18, 0, 2) or UDim2.new(0, 2, 0, 2),
                BackgroundColor3 = defaultVal and Window.Theme.Accent or Window.Theme.TextMuted,
                BorderSizePixel = 0,
                ZIndex = 8,
                Parent = housing
            }, {
                Utility:Create("UICorner", { CornerRadius = UDim.new(0, 3) })
            })

            local state = defaultVal
            if flag then
                Window.Flags[flag] = state
            end

            local function SetState(newVal, fireCallback)
                state = (newVal == true)
                if flag then
                    Window.Flags[flag] = state
                end

                Utility:Tween(laserBar, {
                    Position = state and UDim2.new(1, -18, 0, 2) or UDim2.new(0, 2, 0, 2),
                    BackgroundColor3 = state and Window.Theme.AccentBright or Window.Theme.TextMuted
                }, 0.16)

                local stroke = housing:FindFirstChild("HousingStroke")
                if stroke then
                    Utility:Tween(stroke, {
                        Color = state and Window.Theme.AccentBright or Window.Theme.Border
                    }, 0.16)
                end

                if fireCallback then
                    task.spawn(callback, state)
                end
            end

            local hitBtn = Utility:Create("TextButton", {
                Size = UDim2.new(1, 0, 1, 0),
                BackgroundTransparency = 1,
                Text = "",
                ZIndex = 9,
                Parent = card
            })

            hitBtn.MouseButton1Click:Connect(function()
                SetState(not state, true)
            end)

            task.defer(function()
                callback(state)
            end)

            return {
                Set = function(_, v) SetState(v, true) end,
                Get = function() return state end
            }
        end

        -- // Button Element
        function tabObj:CreateButton(cfg)
            cfg = cfg or {}
            local title = cfg.Title or "Action"
            local btnLabel = cfg.ActionText or "Run"
            local callback = cfg.Callback or function() end

            local card = Utility:Create("Frame", {
                Name = "Button_" .. title,
                Size = UDim2.new(1, 0, 0, 28),
                BackgroundColor3 = Window.Theme.Card,
                BackgroundTransparency = 0.18,
                BorderSizePixel = 0,
                ZIndex = 6,
                Parent = pageScroll
            }, {
                Utility:Create("UICorner", { CornerRadius = UDim.new(0, 5) }),
                Utility:Create("UIStroke", { Color = Window.Theme.Border, Thickness = 0.85, Transparency = 0.35 })
            })

            Utility:Create("TextLabel", {
                Size = UDim2.new(1, -86, 1, 0),
                Position = UDim2.new(0, 9, 0, 0),
                BackgroundTransparency = 1,
                Text = title,
                Font = Enum.Font.GothamMedium,
                TextSize = 11,
                TextColor3 = Window.Theme.TextPrimary,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
                ZIndex = 7,
                Parent = card
            })

            local actionBtn = Utility:Create("TextButton", {
                Size = UDim2.new(0, 68, 0, 18),
                Position = UDim2.new(1, -76, 0.5, -9),
                BackgroundColor3 = Window.Theme.Accent,
                BackgroundTransparency = 0.15,
                Text = btnLabel,
                Font = Enum.Font.GothamBold,
                TextSize = 10,
                TextColor3 = Color3.fromRGB(255, 255, 255),
                AutoButtonColor = false,
                ZIndex = 8,
                Parent = card
            }, {
                Utility:Create("UICorner", { CornerRadius = UDim.new(0, 4) }),
                Utility:Create("UIStroke", { Color = Window.Theme.AccentBright, Thickness = 0.8 })
            })

            actionBtn.MouseButton1Click:Connect(function()
                Utility:Tween(actionBtn, { BackgroundTransparency = 0.5 }, 0.08)
                task.delay(0.09, function()
                    if actionBtn and actionBtn.Parent then
                        Utility:Tween(actionBtn, { BackgroundTransparency = 0.15 }, 0.12)
                    end
                end)
                task.spawn(callback)
            end)

            return actionBtn
        end

        -- // Precision Touch & Mouse Slider
        function tabObj:CreateSlider(cfg)
            cfg = cfg or {}
            local title = cfg.Title or "Slider"
            local minVal = tonumber(cfg.Min) or 0
            local maxVal = tonumber(cfg.Max) or 100
            local defaultVal = math.clamp(tonumber(cfg.Default) or minVal, minVal, maxVal)
            local decimals = tonumber(cfg.Decimals) or 0
            local suffix = cfg.Suffix or ""
            local callback = cfg.Callback or function() end
            local flag = cfg.Flag

            local card = Utility:Create("Frame", {
                Name = "Slider_" .. title,
                Size = UDim2.new(1, 0, 0, 38),
                BackgroundColor3 = Window.Theme.Card,
                BackgroundTransparency = 0.18,
                BorderSizePixel = 0,
                ZIndex = 6,
                Parent = pageScroll
            }, {
                Utility:Create("UICorner", { CornerRadius = UDim.new(0, 5) }),
                Utility:Create("UIStroke", { Color = Window.Theme.Border, Thickness = 0.85, Transparency = 0.35 })
            })

            Utility:Create("TextLabel", {
                Size = UDim2.new(0.65, -10, 0, 14),
                Position = UDim2.new(0, 9, 0, 5),
                BackgroundTransparency = 1,
                Text = title,
                Font = Enum.Font.GothamMedium,
                TextSize = 11,
                TextColor3 = Window.Theme.TextPrimary,
                TextXAlignment = Enum.TextXAlignment.Left,
                ZIndex = 7,
                Parent = card
            })

            local valueLabel = Utility:Create("TextLabel", {
                Size = UDim2.new(0.35, -10, 0, 14),
                Position = UDim2.new(0.65, 0, 0, 5),
                BackgroundTransparency = 1,
                Text = tostring(Utility:FormatNumber(defaultVal, decimals)) .. suffix,
                Font = Enum.Font.GothamBold,
                TextSize = 10,
                TextColor3 = Window.Theme.AccentBright,
                TextXAlignment = Enum.TextXAlignment.Right,
                ZIndex = 7,
                Parent = card
            })

            local trackBg = Utility:Create("Frame", {
                Size = UDim2.new(1, -18, 0, 6),
                Position = UDim2.new(0, 9, 0, 25),
                BackgroundColor3 = Window.Theme.Background,
                BorderSizePixel = 0,
                ZIndex = 7,
                Parent = card
            }, {
                Utility:Create("UICorner", { CornerRadius = UDim.new(1, 0) })
            })

            local ratioInit = (maxVal > minVal) and ((defaultVal - minVal) / (maxVal - minVal)) or 0
            local fillBar = Utility:Create("Frame", {
                Size = UDim2.new(ratioInit, 0, 1, 0),
                BackgroundColor3 = Window.Theme.Accent,
                BorderSizePixel = 0,
                ZIndex = 8,
                Parent = trackBg
            }, {
                Utility:Create("UICorner", { CornerRadius = UDim.new(1, 0) })
            })

            local currentVal = defaultVal
            if flag then
                Window.Flags[flag] = currentVal
            end

            local function UpdateFromRatio(r, fireCallback)
                r = math.clamp(r, 0, 1)
                local raw = minVal + (maxVal - minVal) * r
                local rounded = math.clamp(Utility:FormatNumber(raw, decimals), minVal, maxVal)
                local exactRatio = (maxVal > minVal) and ((rounded - minVal) / (maxVal - minVal)) or 0

                currentVal = rounded
                if flag then
                    Window.Flags[flag] = currentVal
                end

                fillBar.Size = UDim2.new(exactRatio, 0, 1, 0)
                valueLabel.Text = tostring(rounded) .. suffix

                if fireCallback then
                    callback(currentVal)
                end
            end

            local sliding = false

            local function UpdateFromInputX(xPos)
                local absX = trackBg.AbsolutePosition.X
                local absW = trackBg.AbsoluteSize.X
                if absW > 0 then
                    UpdateFromRatio((xPos - absX) / absW, true)
                end
            end

            trackBg.InputBegan:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                    sliding = true
                    UpdateFromInputX(input.Position.X)
                end
            end)

            UserInputService.InputEnded:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                    sliding = false
                end
            end)

            UserInputService.InputChanged:Connect(function(input)
                if sliding and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
                    UpdateFromInputX(input.Position.X)
                end
            end)

            return {
                Set = function(_, v)
                    local r = (maxVal > minVal) and ((tonumber(v) or minVal) - minVal) / (maxVal - minVal) or 0
                    UpdateFromRatio(r, true)
                end,
                Get = function() return currentVal end
            }
        end

        -- // Dropdown Selector
        function tabObj:CreateDropdown(cfg)
            cfg = cfg or {}
            local title = cfg.Title or "Dropdown"
            local optionsList = cfg.Options or {}
            local defaultOpt = cfg.Default or optionsList[1] or "None"
            local callback = cfg.Callback or function() end
            local flag = cfg.Flag

            local isOpen = false
            local selected = defaultOpt
            if flag then
                Window.Flags[flag] = selected
            end

            local optionHeight = 22
            local headerHeight = 28

            local container = Utility:Create("Frame", {
                Name = "Dropdown_" .. title,
                Size = UDim2.new(1, 0, 0, headerHeight),
                BackgroundColor3 = Window.Theme.Card,
                BackgroundTransparency = 0.18,
                BorderSizePixel = 0,
                ClipsDescendants = true,
                ZIndex = 6,
                Parent = pageScroll
            }, {
                Utility:Create("UICorner", { CornerRadius = UDim.new(0, 5) }),
                Utility:Create("UIStroke", { Color = Window.Theme.Border, Thickness = 0.85, Transparency = 0.35 })
            })

            Utility:Create("TextLabel", {
                Size = UDim2.new(0.48, -8, 0, headerHeight),
                Position = UDim2.new(0, 9, 0, 0),
                BackgroundTransparency = 1,
                Text = title,
                Font = Enum.Font.GothamMedium,
                TextSize = 11,
                TextColor3 = Window.Theme.TextPrimary,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
                ZIndex = 7,
                Parent = container
            })

            local selectedBadge = Utility:Create("TextButton", {
                Size = UDim2.new(0.50, -14, 0, 20),
                Position = UDim2.new(0.50, 4, 0, 4),
                BackgroundColor3 = Window.Theme.Background,
                Text = tostring(selected) .. "  ▾",
                Font = Enum.Font.GothamMedium,
                TextSize = 10,
                TextColor3 = Window.Theme.AccentBright,
                AutoButtonColor = false,
                ZIndex = 8,
                Parent = container
            }, {
                Utility:Create("UICorner", { CornerRadius = UDim.new(0, 4) }),
                Utility:Create("UIStroke", { Color = Window.Theme.Border, Thickness = 0.8 })
            })

            local optionsHolder = Utility:Create("Frame", {
                Size = UDim2.new(1, -16, 0, #optionsList * optionHeight),
                Position = UDim2.new(0, 8, 0, headerHeight + 2),
                BackgroundTransparency = 1,
                ZIndex = 7,
                Parent = container
            }, {
                Utility:Create("UIListLayout", {
                    Padding = UDim.new(0, 2),
                    SortOrder = Enum.SortOrder.LayoutOrder
                })
            })

            for _, opt in ipairs(optionsList) do
                local optBtn = Utility:Create("TextButton", {
                    Size = UDim2.new(1, 0, 0, optionHeight - 2),
                    BackgroundColor3 = Window.Theme.Background,
                    BackgroundTransparency = 0.25,
                    Text = tostring(opt),
                    Font = Enum.Font.Gotham,
                    TextSize = 10,
                    TextColor3 = Window.Theme.TextPrimary,
                    AutoButtonColor = false,
                    ZIndex = 8,
                    Parent = optionsHolder
                }, {
                    Utility:Create("UICorner", { CornerRadius = UDim.new(0, 4) })
                })

                optBtn.MouseButton1Click:Connect(function()
                    selected = opt
                    if flag then
                        Window.Flags[flag] = selected
                    end
                    selectedBadge.Text = tostring(selected) .. "  ▾"
                    isOpen = false
                    Utility:Tween(container, { Size = UDim2.new(1, 0, 0, headerHeight) }, 0.16)
                    callback(selected)
                end)
            end

            selectedBadge.MouseButton1Click:Connect(function()
                isOpen = not isOpen
                local targetH = isOpen and (headerHeight + 6 + (#optionsList * optionHeight)) or headerHeight
                Utility:Tween(container, { Size = UDim2.new(1, 0, 0, targetH) }, 0.16)
            end)

            return {
                Set = function(_, val)
                    selected = val
                    if flag then
                        Window.Flags[flag] = selected
                    end
                    selectedBadge.Text = tostring(selected) .. "  ▾"
                    callback(selected)
                end,
                Get = function() return selected end
            }
        end

        -- // Text Input Box
        function tabObj:CreateInput(cfg)
            cfg = cfg or {}
            local title = cfg.Title or "Input"
            local placeholder = cfg.Placeholder or "Enter value..."
            local defaultText = cfg.Default or ""
            local clearOnFocus = (cfg.ClearOnFocus == true)
            local callback = cfg.Callback or function() end

            local card = Utility:Create("Frame", {
                Name = "Input_" .. title,
                Size = UDim2.new(1, 0, 0, 28),
                BackgroundColor3 = Window.Theme.Card,
                BackgroundTransparency = 0.18,
                BorderSizePixel = 0,
                ZIndex = 6,
                Parent = pageScroll
            }, {
                Utility:Create("UICorner", { CornerRadius = UDim.new(0, 5) }),
                Utility:Create("UIStroke", { Color = Window.Theme.Border, Thickness = 0.85, Transparency = 0.35 })
            })

            Utility:Create("TextLabel", {
                Size = UDim2.new(0.45, -8, 1, 0),
                Position = UDim2.new(0, 9, 0, 0),
                BackgroundTransparency = 1,
                Text = title,
                Font = Enum.Font.GothamMedium,
                TextSize = 11,
                TextColor3 = Window.Theme.TextPrimary,
                TextXAlignment = Enum.TextXAlignment.Left,
                ZIndex = 7,
                Parent = card
            })

            local box = Utility:Create("TextBox", {
                Size = UDim2.new(0.53, -12, 0, 20),
                Position = UDim2.new(0.47, 4, 0.5, -10),
                BackgroundColor3 = Window.Theme.Background,
                Text = tostring(defaultText),
                PlaceholderText = placeholder,
                PlaceholderColor3 = Window.Theme.TextMuted,
                ClearTextOnFocus = clearOnFocus,
                Font = Enum.Font.Gotham,
                TextSize = 10,
                TextColor3 = Window.Theme.TextPrimary,
                ZIndex = 8,
                Parent = card
            }, {
                Utility:Create("UICorner", { CornerRadius = UDim.new(0, 4) }),
                Utility:Create("UIStroke", { Color = Window.Theme.Border, Thickness = 0.8 })
            })

            box.FocusLost:Connect(function(enterPressed)
                callback(box.Text, enterPressed)
            end)

            return box
        end

        -- // Keybind Selector
        function tabObj:CreateKeybind(cfg)
            cfg = cfg or {}
            local title = cfg.Title or "Keybind"
            local defaultKey = cfg.Default or Enum.KeyCode.RightShift
            local callback = cfg.Callback or function() end

            local currentKey = defaultKey
            local listening = false

            local card = Utility:Create("Frame", {
                Name = "Keybind_" .. title,
                Size = UDim2.new(1, 0, 0, 28),
                BackgroundColor3 = Window.Theme.Card,
                BackgroundTransparency = 0.18,
                BorderSizePixel = 0,
                ZIndex = 6,
                Parent = pageScroll
            }, {
                Utility:Create("UICorner", { CornerRadius = UDim.new(0, 5) }),
                Utility:Create("UIStroke", { Color = Window.Theme.Border, Thickness = 0.85, Transparency = 0.35 })
            })

            Utility:Create("TextLabel", {
                Size = UDim2.new(1, -96, 1, 0),
                Position = UDim2.new(0, 9, 0, 0),
                BackgroundTransparency = 1,
                Text = title,
                Font = Enum.Font.GothamMedium,
                TextSize = 11,
                TextColor3 = Window.Theme.TextPrimary,
                TextXAlignment = Enum.TextXAlignment.Left,
                ZIndex = 7,
                Parent = card
            })

            local keyBtn = Utility:Create("TextButton", {
                Size = UDim2.new(0, 78, 0, 18),
                Position = UDim2.new(1, -86, 0.5, -9),
                BackgroundColor3 = Window.Theme.Background,
                Text = currentKey.Name,
                Font = Enum.Font.GothamBold,
                TextSize = 10,
                TextColor3 = Window.Theme.AccentBright,
                AutoButtonColor = false,
                ZIndex = 8,
                Parent = card
            }, {
                Utility:Create("UICorner", { CornerRadius = UDim.new(0, 4) }),
                Utility:Create("UIStroke", { Color = Window.Theme.Border, Thickness = 0.85 })
            })

            keyBtn.MouseButton1Click:Connect(function()
                listening = true
                keyBtn.Text = "..."
            end)

            UserInputService.InputBegan:Connect(function(input, gameProcessed)
                if listening then
                    if input.UserInputType == Enum.UserInputType.Keyboard then
                        currentKey = input.KeyCode
                        keyBtn.Text = currentKey.Name
                        listening = false
                    end
                    return
                end

                if not gameProcessed and input.KeyCode == currentKey then
                    callback(currentKey)
                end
            end)

            return {
                Get = function() return currentKey end
            }
        end

        return tabObj
    end

    return Window
end

return Kytherion