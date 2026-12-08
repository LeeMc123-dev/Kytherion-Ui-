--[[
    KYTHERION HUB - DELTA EXECUTOR READY BUILD
    Includes safe initialization + built-in demo window so it renders on execution.
]]

local Kytherion = {}
Kytherion.__index = Kytherion
Kytherion.Version = "2.1.0-DeltaSafe"

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")
local HttpService = game:GetService("HttpService")

if not game:IsLoaded() then
    pcall(function()
        game.Loaded:Wait()
    end)
end

local LocalPlayer = Players.LocalPlayer
if not LocalPlayer then
    Players:GetPropertyChangedSignal("LocalPlayer"):Wait()
    LocalPlayer = Players.LocalPlayer
end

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
        TextMuted = Color3.fromRGB(115, 122, 138)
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
        TextMuted = Color3.fromRGB(120, 115, 105)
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
        TextMuted = Color3.fromRGB(106, 116, 136)
    }
}

Kytherion.Themes = Themes

local function GetSafeParent()
    local okGui, gui = pcall(function()
        if type(gethui) == "function" then
            local h = gethui()
            if h then return h end
        end
        return nil
    end)
    if okGui and gui then
        return gui
    end

    local okCore, core = pcall(function()
        return CoreGui
    end)
    if okCore and core then
        local testOk = pcall(function()
            local f = Instance.new("Folder")
            f.Parent = core
            f:Destroy()
        end)
        if testOk then
            return core
        end
    end

    return LocalPlayer:WaitForChild("PlayerGui")
end

local FileSystem = {}

function FileSystem:HasFileSupport()
    return type(isfile) == "function" and type(readfile) == "function" and type(writefile) == "function"
end

function FileSystem:HasCustomAsset()
    return type(getcustomasset) == "function" or type(getsynasset) == "function"
end

function FileSystem:ResolveImageAsset(rawInput)
    if not rawInput or type(rawInput) ~= "string" then
        return ""
    end
    local trimmed = rawInput:match("^%s*(.-)%s*$")
    if trimmed == "" then
        return ""
    end
    if trimmed:match("^rbxassetid://%d+$") or trimmed:match("^rbxthumb://") or trimmed:match("^https?://") then
        return trimmed
    end
    if trimmed:match("^%d+$") then
        return "rbxassetid://" .. trimmed
    end
    if self:HasFileSupport() and self:HasCustomAsset() then
        local ok, exists = pcall(isfile, trimmed)
        if ok and exists then
            local assetOk, uri = pcall(function()
                if type(getcustomasset) == "function" then
                    return getcustomasset(trimmed)
                end
                return getsynasset(trimmed)
            end)
            if assetOk and type(uri) == "string" then
                return uri
            end
        end
    end
    return ""
end

function FileSystem:SaveJson(fileName, dataTable)
    if not self:HasFileSupport() then
        return false, "File API not supported"
    end
    local ok, encoded = pcall(function()
        return HttpService:JSONEncode(dataTable)
    end)
    if not ok or not encoded then
        return false, "JSON encode failed"
    end
    local writeOk, err = pcall(writefile, fileName, encoded)
    if not writeOk then
        return false, tostring(err)
    end
    return true, "Saved"
end

function FileSystem:LoadJson(fileName)
    if not self:HasFileSupport() then
        return nil, "File API not supported"
    end
    local ok, exists = pcall(isfile, fileName)
    if not ok or not exists then
        return nil, "File not found"
    end
    local rOk, raw = pcall(readfile, fileName)
    if not rOk or not raw then
        return nil, "Read failed"
    end
    local dOk, decoded = pcall(function()
        return HttpService:JSONDecode(raw)
    end)
    if not dOk or type(decoded) ~= "table" then
        return nil, "Decode failed"
    end
    return decoded, "Loaded"
end

local Utility = {}

function Utility:Create(className, props, children)
    local inst = Instance.new(className)
    for k, v in pairs(props or {}) do
        if k ~= "Parent" then
            pcall(function()
                inst[k] = v
            end)
        end
    end
    for _, ch in ipairs(children or {}) do
        if typeof(ch) == "Instance" then
            pcall(function()
                ch.Parent = inst
            end)
        end
    end
    if props and props.Parent then
        pcall(function()
            inst.Parent = props.Parent
        end)
    end
    return inst
end

function Utility:Tween(inst, goal, duration, style, dir)
    if not inst or not inst.Parent then
        return
    end
    local ok, tw = pcall(function()
        local info = TweenInfo.new(
            duration or 0.18,
            style or Enum.EasingStyle.Quart,
            dir or Enum.EasingDirection.Out
        )
        local t = TweenService:Create(inst, info, goal)
        t:Play()
        return t
    end)
    return ok and tw or nil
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
        if dragging and input == dragInput and dragStart and startPos then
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
        Utility:Create("Frame", {
            Size = UDim2.new(0, 12, 0, 12),
            Position = UDim2.new(0.5, -6, 0.5, -6),
            BackgroundTransparency = 1,
            Parent = holder
        }, {
            Utility:Create("UICorner", { CornerRadius = UDim.new(1, 0) }),
            Utility:Create("UIStroke", { Color = primaryColor, Thickness = 1.3 })
        })

        local ticks = {
            { UDim2.new(0, 2, 0, 4), UDim2.new(0.5, -1, 0, 0) },
            { UDim2.new(0, 2, 0, 4), UDim2.new(0.5, -1, 1, -4) },
            { UDim2.new(0, 4, 0, 2), UDim2.new(0, 0, 0.5, -1) },
            { UDim2.new(0, 4, 0, 2), UDim2.new(1, -4, 0.5, -1) }
        }
        for _, spec in ipairs(ticks) do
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
    elseif iconType == "Settings" then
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

function Kytherion:CreateWindow(options)
    options = options or {}

    local titleText = options.Title or "YTHERION HUB"
    local subTitleText = options.SubTitle or "v2.1"
    local initialTheme = Themes[options.Theme] or Themes.CrimsonFormal
    local backgroundImage = options.BackgroundImage or ""
    local backgroundOpacity = tonumber(options.BackgroundOpacity) or 0.78
    local ledEnabled = (options.LedEffect ~= false)
    local ledSpeed = tonumber(options.LedSpeed) or 1.6

    local parentGui = GetSafeParent()
    pcall(function()
        local old = parentGui:FindFirstChild("KytherionHub_ScreenGui")
        if old then
            old:Destroy()
        end
    end)

    local screenGui = Utility:Create("ScreenGui", {
        Name = "KytherionHub_ScreenGui",
        ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        IgnoreGuiInset = true,
        Parent = parentGui
    })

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

    local bgImage = Utility:Create("ImageLabel", {
        Name = "BackgroundImage",
        Size = UDim2.new(1, 0, 1, 0),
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
        pcall(function()
            if resolved ~= "" then
                bgImage.Image = resolved
                bgScrim.BackgroundTransparency = currentBgOpacity
            else
                bgImage.Image = ""
                bgScrim.BackgroundTransparency = 0.06
            end
        end)
    end

    ApplyBackground(currentBgRaw, currentBgOpacity)

    local topBar = Utility:Create("Frame", {
        Name = "TopBar",
        Size = UDim2.new(1, 0, 0, 38),
        BackgroundColor3 = initialTheme.TopBar,
        BackgroundTransparency = 0.22,
        BorderSizePixel = 0,
        ZIndex = 4,
        Parent = mainFrame
    })

    local topDivider = Utility:Create("Frame", {
        Size = UDim2.new(1, 0, 0, 1),
        Position = UDim2.new(0, 0, 1, -1),
        BackgroundColor3 = initialTheme.Border,
        BackgroundTransparency = 0.35,
        BorderSizePixel = 0,
        ZIndex = 5,
        Parent = topBar
    })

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
        Utility:Create("UIStroke", { Color = initialTheme.AccentBright, Thickness = 1.4 })
    })

    Utility:Create("TextLabel", {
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

    Utility:Create("TextLabel", {
        Size = UDim2.new(0, 62, 0, 16),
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
        Utility:Create("UIStroke", { Color = initialTheme.Accent, Thickness = 0.8, Transparency = 0.5 })
    })

    local controlsFrame = Utility:Create("Frame", {
        Size = UDim2.new(0, 60, 0, 24),
        Position = UDim2.new(1, -68, 0.5, -12),
        BackgroundTransparency = 1,
        ZIndex = 5,
        Parent = topBar
    })

    local minimizeBtn = Utility:Create("TextButton", {
        Size = UDim2.new(0, 26, 0, 24),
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
        Utility:Create("UIStroke", { Color = initialTheme.AccentBright, Thickness = 1.6 }),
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

    local closeModalBackdrop = Utility:Create("Frame", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundColor3 = Color3.fromRGB(6, 7, 10),
        BackgroundTransparency = 0.35,
        Visible = false,
        ZIndex = 40,
        Parent = mainFrame
    })

    local closeModalBox = Utility:Create("Frame", {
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
        Text = "Cerrar Kytherion Hub?",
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
        Text = "Se cerrara y eliminara la interfaz actual.",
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
        Text = "Confirmar",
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
        Text = "Cancelar",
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

    Utility:Create("Frame", {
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

    Utility:Create("TextLabel", {
        Size = UDim2.new(1, -48, 0, 14),
        Position = UDim2.new(0, 45, 0, 6),
        BackgroundTransparency = 1,
        Text = LocalPlayer.DisplayName,
        Font = Enum.Font.GothamBold,
        TextSize = 10,
        TextColor3 = initialTheme.TextPrimary,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        ZIndex = 6,
        Parent = playerCard
    })

    Utility:Create("TextLabel", {
        Size = UDim2.new(1, -48, 0, 12),
        Position = UDim2.new(0, 45, 0, 19),
        BackgroundTransparency = 1,
        Text = "@" .. LocalPlayer.Name,
        Font = Enum.Font.Gotham,
        TextSize = 9,
        TextColor3 = initialTheme.TextSecondary,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        ZIndex = 6,
        Parent = playerCard
    })

    local fpsLabel = Utility:Create("TextLabel", {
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

    task.spawn(function()
        local frames = 0
        local acc = 0
        while screenGui and screenGui.Parent do
            local dt = RunService.RenderStepped:Wait()
            frames = frames + 1
            acc = acc + dt
            if acc >= 0.5 then
                local fps = math.floor(frames / acc + 0.5)
                if fpsLabel and fpsLabel.Parent then
                    fpsLabel.Text = "FPS: " .. tostring(fps)
                end
                frames = 0
                acc = 0
            end
        end
    end)

    local pagesContainer = Utility:Create("Frame", {
        Name = "PagesContainer",
        Size = UDim2.new(1, -142, 1, -38),
        Position = UDim2.new(0, 142, 0, 38),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ZIndex = 4,
        Parent = mainFrame
    })

    local notifHolder = Utility:Create("Frame", {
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

    local Window = {
        ScreenGui = screenGui,
        MainFrame = mainFrame,
        Theme = initialTheme,
        Tabs = {},
        Flags = {},
        LedEnabled = ledEnabled,
        LedSpeed = ledSpeed
    }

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

    function Window:Notify(cfg)
        cfg = cfg or {}
        local card = Utility:Create("Frame", {
            Size = UDim2.new(1, 0, 0, 50),
            BackgroundColor3 = Window.Theme.TopBar,
            BorderSizePixel = 0,
            ZIndex = 51,
            Parent = notifHolder
        }, {
            Utility:Create("UICorner", { CornerRadius = UDim.new(0, 6) }),
            Utility:Create("UIStroke", { Color = Window.Theme.Accent, Thickness = 1.1 })
        })

        Utility:Create("TextLabel", {
            Size = UDim2.new(1, -16, 0, 16),
            Position = UDim2.new(0, 10, 0, 6),
            BackgroundTransparency = 1,
            Text = tostring(cfg.Title or "Kytherion Hub"),
            Font = Enum.Font.GothamBold,
            TextSize = 11,
            TextColor3 = Window.Theme.TextPrimary,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 52,
            Parent = card
        })

        Utility:Create("TextLabel", {
            Size = UDim2.new(1, -16, 0, 22),
            Position = UDim2.new(0, 10, 0, 22),
            BackgroundTransparency = 1,
            Text = tostring(cfg.Content or ""),
            Font = Enum.Font.Gotham,
            TextSize = 9,
            TextWrapped = true,
            TextColor3 = Window.Theme.TextSecondary,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 52,
            Parent = card
        })

        task.delay(tonumber(cfg.Duration) or 2.8, function()
            if card and card.Parent then
                card:Destroy()
            end
        end)
    end

    function Window:SetBackgroundImage(assetInput, opacity)
        ApplyBackground(assetInput, opacity)
    end

    function Window:CreateTab(tabConfig)
        if type(tabConfig) == "string" then
            tabConfig = { Name = tabConfig, Icon = "Default" }
        end
        tabConfig = tabConfig or {}
        local tabName = tabConfig.Name or "Tab"
        local tabIcon = tabConfig.Icon or "Default"

        local tabBtn = Utility:Create("TextButton", {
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
            Size = UDim2.new(0, 16, 0, 16),
            Position = UDim2.new(0, 9, 0.5, -8),
            BackgroundTransparency = 1,
            ZIndex = 7,
            Parent = tabBtn
        })
        VectorIcons:Build(tabIcon, iconSlot, Window.Theme.TextSecondary, Window.Theme.AccentBright)

        local tabLabel = Utility:Create("TextLabel", {
            Size = UDim2.new(1, -32, 1, 0),
            Position = UDim2.new(0, 30, 0, 0),
            BackgroundTransparency = 1,
            Text = tabName,
            Font = Enum.Font.GothamMedium,
            TextSize = 11,
            TextColor3 = Window.Theme.TextSecondary,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 7,
            Parent = tabBtn
        })

        local pageScroll = Utility:Create("ScrollingFrame", {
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
            for _, t in ipairs(Window.Tabs) do
                t.Page.Visible = false
                t.ActiveBar.Visible = false
                t.Button.BackgroundTransparency = 1
                t.Label.TextColor3 = Window.Theme.TextSecondary
            end
            pageScroll.Visible = true
            activeBar.Visible = true
            tabBtn.BackgroundTransparency = 0.25
            tabLabel.TextColor3 = Window.Theme.TextPrimary
        end

        tabBtn.MouseButton1Click:Connect(ActivateTab)
        table.insert(Window.Tabs, tabObj)

        if #Window.Tabs == 1 then
            ActivateTab()
        end

        function tabObj:CreateSection(secTitle)
            local sec = Utility:Create("Frame", {
                Size = UDim2.new(1, 0, 0, 20),
                BackgroundTransparency = 1,
                ZIndex = 6,
                Parent = pageScroll
            })
            Utility:Create("TextLabel", {
                Size = UDim2.new(1, -8, 1, 0),
                Position = UDim2.new(0, 4, 0, 0),
                BackgroundTransparency = 1,
                Text = string.upper(tostring(secTitle or "SECTION")),
                Font = Enum.Font.GothamBold,
                TextSize = 9,
                TextColor3 = Window.Theme.AccentBright,
                TextXAlignment = Enum.TextXAlignment.Left,
                ZIndex = 7,
                Parent = sec
            })
            return sec
        end

        function tabObj:CreateToggle(cfg)
            cfg = cfg or {}
            local title = cfg.Title or "Toggle"
            local defaultVal = (cfg.Default == true)
            local callback = cfg.Callback or function() end

            local card = Utility:Create("Frame", {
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
                Size = UDim2.new(1, -64, 1, 0),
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

            local housing = Utility:Create("Frame", {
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

            local laserBar = Utility:Create("Frame", {
                Size = UDim2.new(0, 16, 1, -4),
                Position = defaultVal and UDim2.new(1, -18, 0, 2) or UDim2.new(0, 2, 0, 2),
                BackgroundColor3 = defaultVal and Window.Theme.AccentBright or Window.Theme.TextMuted,
                BorderSizePixel = 0,
                ZIndex = 8,
                Parent = housing
            }, {
                Utility:Create("UICorner", { CornerRadius = UDim.new(0, 3) })
            })

            local state = defaultVal

            local function SetState(v, fire)
                state = (v == true)
                laserBar.Position = state and UDim2.new(1, -18, 0, 2) or UDim2.new(0, 2, 0, 2)
                laserBar.BackgroundColor3 = state and Window.Theme.AccentBright or Window.Theme.TextMuted
                local st = housing:FindFirstChild("HousingStroke")
                if st then
                    st.Color = state and Window.Theme.AccentBright or Window.Theme.Border
                end
                if fire then
                    task.spawn(callback, state)
                end
            end

            local btn = Utility:Create("TextButton", {
                Size = UDim2.new(1, 0, 1, 0),
                BackgroundTransparency = 1,
                Text = "",
                ZIndex = 9,
                Parent = card
            })

            btn.MouseButton1Click:Connect(function()
                SetState(not state, true)
            end)

            return {
                Set = function(_, v) SetState(v, true) end,
                Get = function() return state end
            }
        end

        function tabObj:CreateButton(cfg)
            cfg = cfg or {}
            local card = Utility:Create("Frame", {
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
                Text = tostring(cfg.Title or "Button"),
                Font = Enum.Font.GothamMedium,
                TextSize = 11,
                TextColor3 = Window.Theme.TextPrimary,
                TextXAlignment = Enum.TextXAlignment.Left,
                ZIndex = 7,
                Parent = card
            })

            local actionBtn = Utility:Create("TextButton", {
                Size = UDim2.new(0, 68, 0, 18),
                Position = UDim2.new(1, -76, 0.5, -9),
                BackgroundColor3 = Window.Theme.Accent,
                Text = tostring(cfg.ActionText or "Run"),
                Font = Enum.Font.GothamBold,
                TextSize = 10,
                TextColor3 = Color3.fromRGB(255, 255, 255),
                AutoButtonColor = false,
                ZIndex = 8,
                Parent = card
            }, {
                Utility:Create("UICorner", { CornerRadius = UDim.new(0, 4) })
            })

            actionBtn.MouseButton1Click:Connect(function()
                if type(cfg.Callback) == "function" then
                    task.spawn(cfg.Callback)
                end
            end)

            return actionBtn
        end

        function tabObj:CreateSlider(cfg)
            cfg = cfg or {}
            local minVal = tonumber(cfg.Min) or 0
            local maxVal = tonumber(cfg.Max) or 100
            local defVal = math.clamp(tonumber(cfg.Default) or minVal, minVal, maxVal)
            local suffix = tostring(cfg.Suffix or "")
            local callback = cfg.Callback or function() end

            local card = Utility:Create("Frame", {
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
                Text = tostring(cfg.Title or "Slider"),
                Font = Enum.Font.GothamMedium,
                TextSize = 11,
                TextColor3 = Window.Theme.TextPrimary,
                TextXAlignment = Enum.TextXAlignment.Left,
                ZIndex = 7,
                Parent = card
            })

            local valLbl = Utility:Create("TextLabel", {
                Size = UDim2.new(0.35, -10, 0, 14),
                Position = UDim2.new(0.65, 0, 0, 5),
                BackgroundTransparency = 1,
                Text = tostring(defVal) .. suffix,
                Font = Enum.Font.GothamBold,
                TextSize = 10,
                TextColor3 = Window.Theme.AccentBright,
                TextXAlignment = Enum.TextXAlignment.Right,
                ZIndex = 7,
                Parent = card
            })

            local track = Utility:Create("Frame", {
                Size = UDim2.new(1, -18, 0, 6),
                Position = UDim2.new(0, 9, 0, 25),
                BackgroundColor3 = Window.Theme.Background,
                BorderSizePixel = 0,
                ZIndex = 7,
                Parent = card
            }, {
                Utility:Create("UICorner", { CornerRadius = UDim.new(1, 0) })
            })

            local initR = (maxVal > minVal) and ((defVal - minVal) / (maxVal - minVal)) or 0
            local fill = Utility:Create("Frame", {
                Size = UDim2.new(initR, 0, 1, 0),
                BackgroundColor3 = Window.Theme.Accent,
                BorderSizePixel = 0,
                ZIndex = 8,
                Parent = track
            }, {
                Utility:Create("UICorner", { CornerRadius = UDim.new(1, 0) })
            })

            local sliding = false
            local function ApplyX(x)
                local w = track.AbsoluteSize.X
                if w > 0 then
                    local r = math.clamp((x - track.AbsolutePosition.X) / w, 0, 1)
                    local v = math.floor((minVal + (maxVal - minVal) * r) + 0.5)
                    fill.Size = UDim2.new((v - minVal) / math.max(1, maxVal - minVal), 0, 1, 0)
                    valLbl.Text = tostring(v) .. suffix
                    callback(v)
                end
            end

            track.InputBegan:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                    sliding = true
                    ApplyX(input.Position.X)
                end
            end)

            UserInputService.InputEnded:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                    sliding = false
                end
            end)

            UserInputService.InputChanged:Connect(function(input)
                if sliding and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
                    ApplyX(input.Position.X)
                end
            end)
        end

        return tabObj
    end

    return Window
end

-- // Auto-run demo window so executing directly in Delta shows the UI immediately
pcall(function()
    local win = Kytherion:CreateWindow({
        Title = "YTHERION HUB",
        SubTitle = "DELTA v2.1",
        Theme = "CrimsonFormal",
        LedEffect = true
    })

    local combatTab = win:CreateTab({ Name = "Combat", Icon = "Combat" })
    combatTab:CreateSection("Targeting & Precision")
    combatTab:CreateToggle({
        Title = "Silent Aim Assist",
        Default = true,
        Callback = function(v)
            win:Notify({ Title = "Combat", Content = "Silent Aim: " .. tostring(v), Duration = 2 })
        end
    })
    combatTab:CreateSlider({
        Title = "Aim Smoothness",
        Min = 1,
        Max = 100,
        Default = 35,
        Suffix = "%",
        Callback = function() end
    })

    local visualsTab = win:CreateTab({ Name = "Visuals", Icon = "Visuals" })
    visualsTab:CreateSection("Background & Display")
    visualsTab:CreateButton({
        Title = "Test Notification",
        ActionText = "Send",
        Callback = function()
            win:Notify({ Title = "Kytherion Hub", Content = "Ejecutado correctamente en Delta.", Duration = 3 })
        end
    })
end)

return Kytherion