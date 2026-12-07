--// =========================================================================
--// WOLFY UI LIBRARY (100% WindUI Glass Template Replica - Native & Anti-Crash)
--// Repo: https://raw.githubusercontent.com/akbar0251/WolfyUI/refs/heads/main/wolfy.lua
--// =========================================================================
local WolfyUI = {}
WolfyUI.__index = WolfyUI

local Players          = game:GetService("Players")
local TweenService     = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local CoreGui          = game:GetService("CoreGui")

local IsMobile = UserInputService.TouchEnabled
    and not UserInputService.KeyboardEnabled
    and not UserInputService.MouseEnabled

--// Theme Palette (Calibrated 1:1 to WindUI Dark Glass)
local Palette = {
    WindowBg      = Color3.fromRGB(15, 15, 19),
    TopbarBg      = Color3.fromRGB(18, 18, 23),
    SidebarBg     = Color3.fromRGB(12, 12, 16),
    SectionBg     = Color3.fromRGB(20, 20, 26),
    CardBg        = Color3.fromRGB(26, 26, 33),
    CardHover     = Color3.fromRGB(34, 34, 43),
    InsetBg       = Color3.fromRGB(14, 14, 18),
    PillBg        = Color3.fromRGB(45, 45, 52),
    TabActiveBg   = Color3.fromRGB(255, 255, 255),
    StrokeLight   = Color3.fromRGB(255, 255, 255),
    TextPrimary   = Color3.fromRGB(246, 246, 250),
    TextSecondary = Color3.fromRGB(156, 156, 170),
    TextMuted     = Color3.fromRGB(125, 125, 140),
    SwitchOff     = Color3.fromRGB(48, 48, 58),
    SwitchOn      = Color3.fromRGB(248, 248, 252),
    KnobOff       = Color3.fromRGB(170, 170, 185),
    KnobOn        = Color3.fromRGB(16, 16, 20),
}

local Fonts = {
    Bold     = Enum.Font.GothamBold,
    SemiBold = Enum.Font.GothamSemibold,
    Medium   = Enum.Font.GothamMedium,
    Regular  = Enum.Font.Gotham,
}

local function GetGuiParent()
    local ok, parent = pcall(function()
        return (gethui and gethui()) or CoreGui
    end)
    if ok and parent then
        return parent
    end
    local lp = Players.LocalPlayer
    return (lp and lp:WaitForChild("PlayerGui")) or CoreGui
end

local function Create(className, props, children)
    local inst = Instance.new(className)
    local parent
    for k, v in pairs(props or {}) do
        if k == "Parent" then
            parent = v
        else
            inst[k] = v
        end
    end
    for _, child in ipairs(children or {}) do
        child.Parent = inst
    end
    if parent then
        inst.Parent = parent
    end
    return inst
end

local function Tween(obj, duration, props)
    local t = TweenService:Create(
        obj,
        TweenInfo.new(duration, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
        props
    )
    t:Play()
    return t
end

--// =========================================================================
--// LUCIDE-STYLE VECTOR ICON ENGINE (Presisi Tinggi, Tanpa Font Tofu/Kotak)
--// =========================================================================
local function BuildIcon(iconName, sizePx, color)
    sizePx = sizePx or 14
    color = color or Palette.TextSecondary

    local Holder = Create("Frame", {
        Size = UDim2.fromOffset(sizePx, sizePx),
        BackgroundTransparency = 1,
    })

    local parts = {}
    local function line(w, h, x, y, rot, radius)
        local f = Create("Frame", {
            Size = UDim2.fromOffset(w, h),
            Position = UDim2.fromOffset(x, y),
            AnchorPoint = Vector2.new(0.5, 0.5),
            Rotation = rot or 0,
            BackgroundColor3 = color,
            BorderSizePixel = 0,
            Parent = Holder,
        }, {
            Create("UICorner", { CornerRadius = UDim.new(0, radius or 1) }),
        })
        table.insert(parts, f)
        return f
    end

    local function boxStroke(w, h, x, y, radius, thick)
        local f = Create("Frame", {
            Size = UDim2.fromOffset(w, h),
            Position = UDim2.fromOffset(x, y),
            AnchorPoint = Vector2.new(0.5, 0.5),
            BackgroundTransparency = 1,
            Parent = Holder,
        }, {
            Create("UICorner", { CornerRadius = UDim.new(0, radius or 3) }),
            Create("UIStroke", { Color = color, Thickness = thick or 1.4 }),
        })
        table.insert(parts, f)
        return f
    end

    local key = type(iconName) == "string" and string.lower(iconName) or "home"
    local c = sizePx / 2

    if type(iconName) == "string" and string.find(iconName, "rbxassetid://") then
        local img = Create("ImageLabel", {
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            Image = iconName,
            ImageColor3 = color,
            ScaleType = Enum.ScaleType.Fit,
            Parent = Holder,
        })
        table.insert(parts, img)
    elseif key == "close" then
        line(sizePx * 0.82, 1.5, c, c, 45)
        line(sizePx * 0.82, 1.5, c, c, -45)
    elseif key == "minimize" then
        line(sizePx * 0.72, 1.5, c, c, 0)
    elseif key == "chevron_down" then
        line(sizePx * 0.46, 1.5, c - sizePx * 0.14, c, 42)
        line(sizePx * 0.46, 1.5, c + sizePx * 0.14, c, -42)
    elseif key == "chevron_right" then
        line(sizePx * 0.46, 1.5, c, c - sizePx * 0.14, 42)
        line(sizePx * 0.46, 1.5, c, c + sizePx * 0.14, -42)
    elseif key == "check" then
        line(sizePx * 0.35, 1.6, c - sizePx * 0.18, c + sizePx * 0.08, 45)
        line(sizePx * 0.64, 1.6, c + sizePx * 0.12, c - sizePx * 0.04, -45)
    elseif key == "search" then
        boxStroke(sizePx * 0.60, sizePx * 0.60, c - 1, c - 1, 99, 1.4)
        line(sizePx * 0.35, 1.5, c + sizePx * 0.27, c + sizePx * 0.27, 45)
    elseif key == "user" or key == "users" or key == "player" then
        boxStroke(sizePx * 0.40, sizePx * 0.40, c, c - sizePx * 0.21, 99, 1.4)
        boxStroke(sizePx * 0.72, sizePx * 0.34, c, c + sizePx * 0.27, 4, 1.4)
    elseif key == "settings" or key == "sliders" or key == "misc" then
        for i = -1, 1 do
            local y = c + i * (sizePx * 0.28)
            line(sizePx * 0.80, 1.3, c, y, 0)
            line(3, 4, c + (i * 2.4), y, 0, 2)
        end
    elseif key == "zap" or key == "bolt" or key == "combat" then
        line(sizePx * 0.55, 1.5, c - 1, c - 2, -55)
        line(sizePx * 0.44, 1.5, c, c, 0)
        line(sizePx * 0.55, 1.5, c + 1, c + 2, -55)
    elseif key == "play" or key == "farm" then
        line(sizePx * 0.64, 1.5, c - 2, c, 90)
        line(sizePx * 0.56, 1.5, c + 1, c - 2, 30)
        line(sizePx * 0.56, 1.5, c + 1, c + 2, -30)
    elseif key == "car" or key == "vehicle" or key == "truck" then
        boxStroke(sizePx * 0.82, sizePx * 0.42, c, c + 1, 3, 1.4)
        line(sizePx * 0.56, 1.4, c, c - sizePx * 0.22, 0)
        boxStroke(sizePx * 0.22, sizePx * 0.22, c - sizePx * 0.22, c + sizePx * 0.26, 99, 1.3)
        boxStroke(sizePx * 0.22, sizePx * 0.22, c + sizePx * 0.22, c + sizePx * 0.26, 99, 1.3)
    elseif key == "shield" then
        boxStroke(sizePx * 0.66, sizePx * 0.74, c, c, 4, 1.4)
    elseif key == "map" or key == "compass" or key == "teleport" or key == "navigation" then
        boxStroke(sizePx * 0.76, sizePx * 0.76, c, c, 99, 1.4)
        line(sizePx * 0.46, 1.5, c, c, -45)
    elseif key == "eye" or key == "visual" or key == "esp" then
        boxStroke(sizePx * 0.84, sizePx * 0.48, c, c, 99, 1.4)
        boxStroke(sizePx * 0.28, sizePx * 0.28, c, c, 99, 1.4)
    elseif key == "box" or key == "package" or key == "inventory" then
        boxStroke(sizePx * 0.74, sizePx * 0.74, c, c, 3, 1.4)
        line(sizePx * 0.72, 1.2, c, c - 1, 0)
        line(1.2, sizePx * 0.36, c, c + sizePx * 0.18, 0)
    elseif key == "info" or key == "help" then
        boxStroke(sizePx * 0.78, sizePx * 0.78, c, c, 99, 1.4)
        line(1.6, sizePx * 0.34, c, c + 1, 0)
        line(1.6, 1.6, c, c - sizePx * 0.2, 0)
    else
        -- Default: Home Icon (Lucide style)
        line(sizePx * 0.54, 1.5, c - sizePx * 0.16, c - sizePx * 0.16, -38)
        line(sizePx * 0.54, 1.5, c + sizePx * 0.16, c - sizePx * 0.16, 38)
        boxStroke(sizePx * 0.56, sizePx * 0.46, c, c + sizePx * 0.16, 2, 1.4)
    end

    local function setColor(newColor)
        for _, p in ipairs(parts) do
            if p:IsA("ImageLabel") then
                p.ImageColor3 = newColor
            elseif p:IsA("Frame") then
                if p.BackgroundTransparency < 1 then
                    p.BackgroundColor3 = newColor
                end
                local st = p:FindFirstChildOfClass("UIStroke")
                if st then
                    st.Color = newColor
                end
            end
        end
    end

    return Holder, setColor
end

--// =========================================================================
--// TOAST NOTIFICATION (WindUI Bottom-Right Glass Card)
--// =========================================================================
local NotifHolder
function WolfyUI:Notify(opts)
    opts = opts or {}
    local guiParent = GetGuiParent()
    if not NotifHolder or not NotifHolder.Parent then
        local old = guiParent:FindFirstChild("WolfyNotifGui")
        if old then old:Destroy() end
        local nGui = Create("ScreenGui", {
            Name = "WolfyNotifGui",
            ResetOnSpawn = false,
            IgnoreGuiInset = true,
            DisplayOrder = 1005,
            Parent = guiParent,
        })
        NotifHolder = Create("Frame", {
            Name = "Holder",
            Size = UDim2.new(0, 255, 1, -24),
            Position = UDim2.new(1, -267, 0, 12),
            BackgroundTransparency = 1,
            Parent = nGui,
        }, {
            Create("UIListLayout", {
                VerticalAlignment = Enum.VerticalAlignment.Bottom,
                HorizontalAlignment = Enum.HorizontalAlignment.Right,
                Padding = UDim.new(0, 8),
            }),
        })
    end

    local Card = Create("Frame", {
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundColor3 = Palette.WindowBg,
        BackgroundTransparency = 0.12,
        BorderSizePixel = 0,
        Parent = NotifHolder,
    }, {
        Create("UICorner", { CornerRadius = UDim.new(0, 10) }),
        Create("UIStroke", {
            Color = Palette.StrokeLight,
            Thickness = 1,
            Transparency = 0.88,
        }),
        Create("UIPadding", {
            PaddingTop = UDim.new(0, 10),
            PaddingBottom = UDim.new(0, 10),
            PaddingLeft = UDim.new(0, 12),
            PaddingRight = UDim.new(0, 12),
        }),
        Create("UIListLayout", { Padding = UDim.new(0, 3) }),
    })

    Create("TextLabel", {
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        Text = tostring(opts.Title or "Notification"),
        TextColor3 = Palette.TextPrimary,
        TextSize = 13,
        Font = Fonts.Bold,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextWrapped = true,
        Parent = Card,
    })

    if opts.Content and opts.Content ~= "" then
        Create("TextLabel", {
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            Text = tostring(opts.Content),
            TextColor3 = Palette.TextSecondary,
            TextSize = 11,
            Font = Fonts.Regular,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextWrapped = true,
            Parent = Card,
        })
    end

    local dur = tonumber(opts.Duration) or 3.5
    task.delay(dur, function()
        if Card and Card.Parent then
            Tween(Card, 0.2, { BackgroundTransparency = 1 })
            task.wait(0.22)
            if Card and Card.Parent then Card:Destroy() end
        end
    end)
end

function WolfyUI:SetTheme()
    return true
end

--// =========================================================================
--// CREATE WINDOW (100% WindUI Glass Template Architecture)
--// =========================================================================
function WolfyUI:CreateWindow(opts)
    opts = opts or {}
    local title       = opts.Title or "WOLFY"
    local author      = opts.Author or "Game Name"
    local iconId      = opts.Icon or "rbxassetid://130824958223452"
    local bgImage     = opts.Background or "rbxassetid://127295801178451"
    local bgTrans     = opts.BackgroundImageTransparency or opts.BackgroundTransparency or 0.65
    local isTrans     = opts.Transparent ~= false
    local sideWidth   = opts.SideBarWidth or 165
    local hideSearch  = opts.HideSearchBar == true
    local resizable   = opts.Resizable ~= false
    local minSize     = opts.MinSize or Vector2.new(460, 290)
    local maxSize     = opts.MaxSize or Vector2.new(860, 560)
    local defaultSize = opts.Size or (IsMobile and UDim2.fromOffset(530, 340) or UDim2.fromOffset(620, 440))
    local defaultPos  = IsMobile and UDim2.new(0.5, 14, 0.5, 10) or UDim2.fromScale(0.5, 0.5)

    local guiParent = GetGuiParent()

    -- Clean previous instances on re-execute
    for _, oldName in ipairs({ "WolfyUI", "WolfyStandaloneUI", "WolfyIconToggle", "WolfyUINotify", "WolfyNotifGui" }) do
        local old = guiParent:FindFirstChild(oldName)
        if old then old:Destroy() end
    end

    local ScreenGui = Create("ScreenGui", {
        Name = "WolfyStandaloneUI",
        ResetOnSpawn = false,
        IgnoreGuiInset = true,
        DisplayOrder = 998,
        Parent = guiParent,
    })

    -- Main Glass Panel
    local Main = Create("Frame", {
        Name = "MainWindow",
        Size = defaultSize,
        Position = defaultPos,
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = Palette.WindowBg,
        BackgroundTransparency = isTrans and 0.22 or 0,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        Parent = ScreenGui,
    }, {
        Create("UICorner", { CornerRadius = UDim.new(0, 14) }),
        Create("UIStroke", {
            Color = Palette.StrokeLight,
            Thickness = 1,
            Transparency = 0.88,
        }),
    })

    -- Translucent Wallpaper Layer (Blends smoothly over dark glass base)
    Create("ImageLabel", {
        Name = "GlassWallpaper",
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        Image = bgImage,
        ImageTransparency = bgTrans,
        ScaleType = Enum.ScaleType.Crop,
        ZIndex = 1,
        Parent = Main,
    })

    -- Topbar (Height: 50)
    local Topbar = Create("Frame", {
        Name = "Topbar",
        Size = UDim2.new(1, 0, 0, 50),
        BackgroundColor3 = Palette.TopbarBg,
        BackgroundTransparency = 0.55,
        BorderSizePixel = 0,
        ZIndex = 4,
        Parent = Main,
    })

    Create("Frame", {
        Name = "TopHairline",
        Size = UDim2.new(1, 0, 0, 1),
        Position = UDim2.new(0, 0, 1, -1),
        BackgroundColor3 = Palette.StrokeLight,
        BackgroundTransparency = 0.92,
        BorderSizePixel = 0,
        ZIndex = 4,
        Parent = Topbar,
    })

    -- Brand Icon
    Create("ImageLabel", {
        Name = "WindowLogo",
        Size = UDim2.fromOffset(26, 26),
        Position = UDim2.new(0, 14, 0.5, 0),
        AnchorPoint = Vector2.new(0, 0.5),
        BackgroundTransparency = 1,
        Image = iconId,
        ScaleType = Enum.ScaleType.Fit,
        ZIndex = 6,
        Parent = Topbar,
    }, {
        Create("UICorner", { CornerRadius = UDim.new(0, 6) }),
    })

    -- Title + Author + Inline Pill Tags
    local TopLeftInfo = Create("Frame", {
        Size = UDim2.new(1, -116, 1, 0),
        Position = UDim2.fromOffset(48, 0),
        BackgroundTransparency = 1,
        ZIndex = 5,
        Parent = Topbar,
    }, {
        Create("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            HorizontalAlignment = Enum.HorizontalAlignment.Left,
            Padding = UDim.new(0, 10),
        }),
    })

    local TitleStack = Create("Frame", {
        Size = UDim2.fromOffset(0, 34),
        AutomaticSize = Enum.AutomaticSize.X,
        BackgroundTransparency = 1,
        LayoutOrder = 1,
        ZIndex = 5,
        Parent = TopLeftInfo,
    }, {
        Create("UIListLayout", {
            VerticalAlignment = Enum.VerticalAlignment.Center,
            Padding = UDim.new(0, 1),
        }),
    })

    Create("TextLabel", {
        Size = UDim2.fromOffset(0, 17),
        AutomaticSize = Enum.AutomaticSize.X,
        BackgroundTransparency = 1,
        Text = title,
        TextColor3 = Palette.TextPrimary,
        TextSize = 15,
        Font = Fonts.Bold,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 6,
        Parent = TitleStack,
    })

    Create("TextLabel", {
        Size = UDim2.fromOffset(0, 13),
        AutomaticSize = Enum.AutomaticSize.X,
        BackgroundTransparency = 1,
        Text = author,
        TextColor3 = Palette.TextSecondary,
        TextSize = 11,
        Font = Fonts.Regular,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 6,
        Parent = TitleStack,
    })

    local TagHolder = Create("Frame", {
        Name = "TagHolder",
        Size = UDim2.fromOffset(0, 24),
        AutomaticSize = Enum.AutomaticSize.X,
        BackgroundTransparency = 1,
        LayoutOrder = 2,
        ZIndex = 5,
        Parent = TopLeftInfo,
    }, {
        Create("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            Padding = UDim.new(0, 6),
        }),
    })

    -- Top-Right Controls: Minimize (—) & Close (×)
    local ControlsHolder = Create("Frame", {
        Size = UDim2.fromOffset(60, 28),
        Position = UDim2.new(1, -70, 0.5, 0),
        AnchorPoint = Vector2.new(0, 0.5),
        BackgroundTransparency = 1,
        ZIndex = 6,
        Parent = Topbar,
    }, {
        Create("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            HorizontalAlignment = Enum.HorizontalAlignment.Right,
            Padding = UDim.new(0, 4),
        }),
    })

    local MinBtn = Create("TextButton", {
        Size = UDim2.fromOffset(26, 26),
        BackgroundColor3 = Palette.StrokeLight,
        BackgroundTransparency = 1,
        Text = "",
        AutoButtonColor = false,
        ZIndex = 6,
        Parent = ControlsHolder,
    }, {
        Create("UICorner", { CornerRadius = UDim.new(0, 7) }),
    })
    local minIcon = BuildIcon("minimize", 12, Color3.fromRGB(205, 205, 218))
    minIcon.Position = UDim2.fromScale(0.5, 0.5)
    minIcon.AnchorPoint = Vector2.new(0.5, 0.5)
    minIcon.ZIndex = 7
    minIcon.Parent = MinBtn

    local CloseBtn = Create("TextButton", {
        Size = UDim2.fromOffset(26, 26),
        BackgroundColor3 = Palette.StrokeLight,
        BackgroundTransparency = 1,
        Text = "",
        AutoButtonColor = false,
        ZIndex = 6,
        Parent = ControlsHolder,
    }, {
        Create("UICorner", { CornerRadius = UDim.new(0, 7) }),
    })
    local closeIcon = BuildIcon("close", 12, Color3.fromRGB(205, 205, 218))
    closeIcon.Position = UDim2.fromScale(0.5, 0.5)
    closeIcon.AnchorPoint = Vector2.new(0.5, 0.5)
    closeIcon.ZIndex = 7
    closeIcon.Parent = CloseBtn

    -- Drag Window via Topbar
    do
        local dragging, dragStart, startPos
        Topbar.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1
                or input.UserInputType == Enum.UserInputType.Touch then
                dragging = true
                dragStart = input.Position
                startPos = Main.Position
            end
        end)
        UserInputService.InputChanged:Connect(function(input)
            if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
                or input.UserInputType == Enum.UserInputType.Touch) then
                local delta = input.Position - dragStart
                Main.Position = UDim2.new(
                    startPos.X.Scale, startPos.X.Offset + delta.X,
                    startPos.Y.Scale, startPos.Y.Offset + delta.Y
                )
            end
        end)
        UserInputService.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1
                or input.UserInputType == Enum.UserInputType.Touch then
                dragging = false
            end
        end)
    end

    -- Body Container
    local Body = Create("Frame", {
        Name = "Body",
        Size = UDim2.new(1, 0, 1, -50),
        Position = UDim2.fromOffset(0, 50),
        BackgroundTransparency = 1,
        ZIndex = 3,
        Parent = Main,
    })

    -- Left Sidebar (Width: 165)
    local Sidebar = Create("Frame", {
        Name = "Sidebar",
        Size = UDim2.new(0, sideWidth, 1, 0),
        BackgroundColor3 = Palette.SidebarBg,
        BackgroundTransparency = 0.55,
        BorderSizePixel = 0,
        ZIndex = 4,
        Parent = Body,
    })

    Create("Frame", {
        Size = UDim2.new(0, 1, 1, 0),
        Position = UDim2.new(1, -1, 0, 0),
        BackgroundColor3 = Palette.StrokeLight,
        BackgroundTransparency = 0.93,
        BorderSizePixel = 0,
        ZIndex = 4,
        Parent = Sidebar,
    })

    local sideTopOffset = 10
    local SearchBox
    if not hideSearch then
        local SearchFrame = Create("Frame", {
            Size = UDim2.new(1, -18, 0, 32),
            Position = UDim2.fromOffset(9, 8),
            BackgroundColor3 = Palette.StrokeLight,
            BackgroundTransparency = 0.94,
            BorderSizePixel = 0,
            ZIndex = 5,
            Parent = Sidebar,
        }, {
            Create("UICorner", { CornerRadius = UDim.new(0, 8) }),
            Create("UIStroke", {
                Color = Palette.StrokeLight,
                Thickness = 1,
                Transparency = 0.90,
            }),
        })

        local sIcon = BuildIcon("search", 13, Palette.TextSecondary)
        sIcon.Position = UDim2.new(0, 10, 0.5, 0)
        sIcon.AnchorPoint = Vector2.new(0, 0.5)
        sIcon.ZIndex = 6
        sIcon.Parent = SearchFrame

        SearchBox = Create("TextBox", {
            Size = UDim2.new(1, -32, 1, 0),
            Position = UDim2.fromOffset(29, 0),
            BackgroundTransparency = 1,
            PlaceholderText = "Search",
            PlaceholderColor3 = Palette.TextMuted,
            Text = "",
            TextColor3 = Palette.TextPrimary,
            TextSize = 12,
            Font = Fonts.Regular,
            TextXAlignment = Enum.TextXAlignment.Left,
            ClearTextOnFocus = false,
            ZIndex = 6,
            Parent = SearchFrame,
        })
        sideTopOffset = 48
    end

    local TabList = Create("ScrollingFrame", {
        Size = UDim2.new(1, -14, 1, -sideTopOffset - 8),
        Position = UDim2.fromOffset(7, sideTopOffset),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 2,
        ScrollBarImageColor3 = Color3.fromRGB(110, 110, 125),
        CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ZIndex = 5,
        Parent = Sidebar,
    }, {
        Create("UIListLayout", {
            Padding = UDim.new(0, 4),
            SortOrder = Enum.SortOrder.LayoutOrder,
        }),
    })

    -- Right Content Area
    local ContentHolder = Create("Frame", {
        Name = "ContentHolder",
        Size = UDim2.new(1, -sideWidth, 1, 0),
        Position = UDim2.fromOffset(sideWidth, 0),
        BackgroundTransparency = 1,
        ZIndex = 4,
        Parent = Body,
    })

    -- Optional Bottom-Right Resize Handle (WindUI Resizable = true)
    if resizable then
        local ResizeGrip = Create("TextButton", {
            Name = "ResizeGrip",
            Size = UDim2.fromOffset(16, 16),
            Position = UDim2.new(1, -16, 1, -16),
            BackgroundTransparency = 1,
            Text = "",
            AutoButtonColor = false,
            ZIndex = 12,
            Parent = Main,
        }, {
            Create("Frame", {
                Size = UDim2.fromOffset(8, 2),
                Position = UDim2.fromOffset(5, 11),
                Rotation = -45,
                BackgroundColor3 = Palette.StrokeLight,
                BackgroundTransparency = 0.72,
                BorderSizePixel = 0,
            }),
            Create("Frame", {
                Size = UDim2.fromOffset(4, 2),
                Position = UDim2.fromOffset(9, 12),
                Rotation = -45,
                BackgroundColor3 = Palette.StrokeLight,
                BackgroundTransparency = 0.72,
                BorderSizePixel = 0,
            }),
        })

        local resizing, rStart, sSize = false, nil, nil
        ResizeGrip.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                resizing = true
                rStart = input.Position
                sSize = Main.AbsoluteSize
            end
        end)
        UserInputService.InputChanged:Connect(function(input)
            if resizing and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
                local d = input.Position - rStart
                local nx = math.clamp(sSize.X + d.X, minSize.X, maxSize.X)
                local ny = math.clamp(sSize.Y + d.Y, minSize.Y, maxSize.Y)
                Main.Size = UDim2.fromOffset(nx, ny)
            end
        end)
        UserInputService.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                resizing = false
            end
        end)
    end

    local WindowObj = {
        Opened = true,
        _tabs = {},
        _activeTab = nil,
        _searchRegistry = {},
    }

    function WindowObj:Open()
        self.Opened = true
        Main.Visible = true
    end

    function WindowObj:Close()
        self.Opened = false
        Main.Visible = false
    end

    function WindowObj:Toggle()
        if self.Opened then self:Close() else self:Open() end
    end

    function WindowObj:Destroy()
        if ScreenGui then ScreenGui:Destroy() end
        local t = guiParent:FindFirstChild("WolfyIconToggle")
        if t then t:Destroy() end
    end

    function WindowObj:EditOpenButton() end

    MinBtn.MouseButton1Click:Connect(function()
        WindowObj:Close()
    end)

    CloseBtn.MouseButton1Click:Connect(function()
        WindowObj:Close()
    end)

    -- Topbar Pill Tag Method (Radius = 999, Color = RGB(45,45,52), Borderless)
    function WindowObj:Tag(tagOpts)
        tagOpts = tagOpts or {}
        local pillColor = tagOpts.Color or Palette.PillBg
        local radius    = tagOpts.Radius or 999

        local Pill = Create("Frame", {
            Size = UDim2.fromOffset(0, 22),
            AutomaticSize = Enum.AutomaticSize.X,
            BackgroundColor3 = pillColor,
            BackgroundTransparency = 0.14,
            BorderSizePixel = 0,
            ZIndex = 6,
            Parent = TagHolder,
        }, {
            Create("UICorner", { CornerRadius = UDim.new(0, radius) }),
            Create("UIPadding", {
                PaddingLeft = UDim.new(0, 10),
                PaddingRight = UDim.new(0, 10),
            }),
        })

        local PillLabel = Create("TextLabel", {
            Size = UDim2.new(0, 0, 1, 0),
            AutomaticSize = Enum.AutomaticSize.X,
            BackgroundTransparency = 1,
            Text = tagOpts.Title or "Tag",
            TextColor3 = Palette.TextPrimary,
            TextSize = 11,
            Font = Fonts.Medium,
            ZIndex = 7,
            Parent = Pill,
        })

        return {
            SetTitle = function(_, newText)
                PillLabel.Text = tostring(newText)
            end,
            SetColor = function(_, newCol)
                Pill.BackgroundColor3 = newCol
            end,
        }
    end

    -- Search Filter Logic
    if SearchBox then
        SearchBox:GetPropertyChangedSignal("Text"):Connect(function()
            local q = string.lower(SearchBox.Text)
            for _, item in ipairs(WindowObj._searchRegistry) do
                if q == "" then
                    item.frame.Visible = true
                    if item.section then
                        item.section._restoreState()
                    end
                else
                    local match = string.find(item.title, q, 1, true) ~= nil
                        or string.find(item.desc, q, 1, true) ~= nil
                    item.frame.Visible = match
                    if match and item.section then
                        item.section._forceOpen()
                    end
                end
            end
        end)
    end

    -- Helper membuat teks Title + Desc di dalam kartu elemen
    local function CreateElementText(parent, titleText, descText, rightReserve)
        local hasDesc = descText ~= nil and descText ~= ""
        local Holder = Create("Frame", {
            Size = UDim2.new(1, -(rightReserve + 16), 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            Position = UDim2.new(0, 12, 0.5, 0),
            AnchorPoint = Vector2.new(0, 0.5),
            BackgroundTransparency = 1,
            ZIndex = 7,
            Parent = parent,
        }, {
            Create("UIListLayout", {
                VerticalAlignment = Enum.VerticalAlignment.Center,
                Padding = UDim.new(0, 2),
            }),
        })

        local TLabel = Create("TextLabel", {
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            Text = tostring(titleText or ""),
            TextColor3 = Palette.TextPrimary,
            TextSize = 12,
            Font = Fonts.Medium,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextWrapped = true,
            ZIndex = 7,
            Parent = Holder,
        })

        local DLabel
        if hasDesc then
            DLabel = Create("TextLabel", {
                Size = UDim2.new(1, 0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                Text = tostring(descText),
                TextColor3 = Palette.TextSecondary,
                TextSize = 10,
                Font = Fonts.Regular,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextWrapped = true,
                ZIndex = 7,
                Parent = Holder,
            })
        end

        return TLabel, DLabel
    end

    -- Element Methods Builder (Shared between Tab & Section)
    local function AttachElementMethods(targetObj, containerFrame, parentSection)
        local function registerSearch(t, d, frame)
            table.insert(WindowObj._searchRegistry, {
                title = string.lower(t or ""),
                desc = string.lower(d or ""),
                frame = frame,
                section = parentSection,
            })
        end

        function targetObj:Divider()
            Create("Frame", {
                Size = UDim2.new(1, 0, 0, 1),
                BackgroundColor3 = Palette.StrokeLight,
                BackgroundTransparency = 0.91,
                BorderSizePixel = 0,
                ZIndex = 6,
                Parent = containerFrame,
            })
        end

        function targetObj:Space()
            Create("Frame", {
                Size = UDim2.new(1, 0, 0, 4),
                BackgroundTransparency = 1,
                ZIndex = 6,
                Parent = containerFrame,
            })
        end

        function targetObj:Paragraph(pOpts)
            pOpts = pOpts or {}
            local Row = Create("Frame", {
                Size = UDim2.new(1, 0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundColor3 = Palette.CardBg,
                BackgroundTransparency = 0.34,
                BorderSizePixel = 0,
                ZIndex = 6,
                Parent = containerFrame,
            }, {
                Create("UICorner", { CornerRadius = UDim.new(0, 8) }),
                Create("UIStroke", {
                    Color = Palette.StrokeLight,
                    Thickness = 1,
                    Transparency = 0.91,
                }),
                Create("UIPadding", {
                    PaddingTop = UDim.new(0, 9),
                    PaddingBottom = UDim.new(0, 9),
                    PaddingLeft = UDim.new(0, 12),
                    PaddingRight = UDim.new(0, 12),
                }),
                Create("UIListLayout", { Padding = UDim.new(0, 3) }),
            })

            local TLabel = Create("TextLabel", {
                Size = UDim2.new(1, 0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                Text = pOpts.Title or "Info",
                TextColor3 = Palette.TextPrimary,
                TextSize = 13,
                Font = Fonts.SemiBold,
                TextWrapped = true,
                TextXAlignment = Enum.TextXAlignment.Left,
                ZIndex = 7,
                Parent = Row,
            })

            local DLabel = Create("TextLabel", {
                Size = UDim2.new(1, 0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                Text = pOpts.Desc or "",
                TextColor3 = Palette.TextSecondary,
                TextSize = 11,
                Font = Fonts.Regular,
                TextWrapped = true,
                TextXAlignment = Enum.TextXAlignment.Left,
                Visible = (pOpts.Desc ~= nil and pOpts.Desc ~= ""),
                ZIndex = 7,
                Parent = Row,
            })

            registerSearch(pOpts.Title, pOpts.Desc, Row)

            return {
                SetTitle = function(_, txt) TLabel.Text = tostring(txt) end,
                SetDesc = function(_, txt)
                    DLabel.Text = tostring(txt)
                    DLabel.Visible = (txt ~= nil and txt ~= "")
                end,
                Set = function(_, a, b)
                    if type(a) == "table" then
                        if a.Title then TLabel.Text = tostring(a.Title) end
                        if a.Desc ~= nil then
                            DLabel.Text = tostring(a.Desc)
                            DLabel.Visible = (a.Desc ~= "")
                        end
                    else
                        if a then TLabel.Text = tostring(a) end
                        if b ~= nil then
                            DLabel.Text = tostring(b)
                            DLabel.Visible = (b ~= "")
                        end
                    end
                end,
            }
        end

        function targetObj:Button(bOpts)
            bOpts = bOpts or {}
            local hasDesc = bOpts.Desc ~= nil and bOpts.Desc ~= ""
            local Btn = Create("TextButton", {
                Size = UDim2.new(1, 0, 0, hasDesc and 50 or 38),
                BackgroundColor3 = Palette.CardBg,
                BackgroundTransparency = 0.34,
                BorderSizePixel = 0,
                Text = "",
                AutoButtonColor = false,
                ZIndex = 6,
                Parent = containerFrame,
            }, {
                Create("UICorner", { CornerRadius = UDim.new(0, 8) }),
                Create("UIStroke", {
                    Color = Palette.StrokeLight,
                    Thickness = 1,
                    Transparency = 0.91,
                }),
            })

            local TLabel, DLabel = CreateElementText(Btn, bOpts.Title or "Button", bOpts.Desc, 26)

            local rIcon = BuildIcon("chevron_right", 12, Palette.TextSecondary)
            rIcon.Position = UDim2.new(1, -20, 0.5, 0)
            rIcon.AnchorPoint = Vector2.new(0, 0.5)
            rIcon.ZIndex = 7
            rIcon.Parent = Btn

            Btn.MouseButton1Click:Connect(function()
                Tween(Btn, 0.08, { BackgroundColor3 = Palette.CardHover, BackgroundTransparency = 0.22 })
                task.delay(0.1, function()
                    Tween(Btn, 0.14, { BackgroundColor3 = Palette.CardBg, BackgroundTransparency = 0.34 })
                end)
                if bOpts.Callback then
                    task.spawn(function()
                        local ok, err = pcall(bOpts.Callback)
                        if not ok then warn("[WolfyUI Button]:", err) end
                    end)
                end
            end)

            registerSearch(bOpts.Title, bOpts.Desc, Btn)

            return {
                SetTitle = function(_, txt) TLabel.Text = tostring(txt) end,
                SetDesc = function(_, txt) if DLabel then DLabel.Text = tostring(txt) end end,
            }
        end

        function targetObj:Toggle(tOpts)
            tOpts = tOpts or {}
            local state = tOpts.Value == true
            local hasDesc = tOpts.Desc ~= nil and tOpts.Desc ~= ""

            local Row = Create("TextButton", {
                Size = UDim2.new(1, 0, 0, hasDesc and 52 or 40),
                BackgroundColor3 = Palette.CardBg,
                BackgroundTransparency = 0.34,
                BorderSizePixel = 0,
                Text = "",
                AutoButtonColor = false,
                ZIndex = 6,
                Parent = containerFrame,
            }, {
                Create("UICorner", { CornerRadius = UDim.new(0, 8) }),
                Create("UIStroke", {
                    Color = Palette.StrokeLight,
                    Thickness = 1,
                    Transparency = 0.91,
                }),
            })

            CreateElementText(Row, tOpts.Title or "Toggle", tOpts.Desc, 52)

            local Track = Create("Frame", {
                Size = UDim2.fromOffset(40, 20),
                Position = UDim2.new(1, -50, 0.5, 0),
                AnchorPoint = Vector2.new(0, 0.5),
                BackgroundColor3 = state and Palette.SwitchOn or Palette.SwitchOff,
                BorderSizePixel = 0,
                ZIndex = 7,
                Parent = Row,
            }, {
                Create("UICorner", { CornerRadius = UDim.new(1, 0) }),
                Create("UIStroke", {
                    Color = Palette.StrokeLight,
                    Thickness = 1,
                    Transparency = state and 0.65 or 0.88,
                }),
            })

            local Knob = Create("Frame", {
                Size = UDim2.fromOffset(14, 14),
                Position = state and UDim2.fromOffset(23, 3) or UDim2.fromOffset(3, 3),
                BackgroundColor3 = state and Palette.KnobOn or Palette.KnobOff,
                BorderSizePixel = 0,
                ZIndex = 8,
                Parent = Track,
            }, {
                Create("UICorner", { CornerRadius = UDim.new(1, 0) }),
            })

            local function setState(newVal, fireCallback)
                state = newVal == true
                Tween(Track, 0.15, {
                    BackgroundColor3 = state and Palette.SwitchOn or Palette.SwitchOff,
                })
                Tween(Knob, 0.15, {
                    Position = state and UDim2.fromOffset(23, 3) or UDim2.fromOffset(3, 3),
                    BackgroundColor3 = state and Palette.KnobOn or Palette.KnobOff,
                })
                if fireCallback and tOpts.Callback then
                    task.spawn(function()
                        local ok, err = pcall(tOpts.Callback, state)
                        if not ok then warn("[WolfyUI Toggle]:", err) end
                    end)
                end
            end

            Row.MouseButton1Click:Connect(function()
                setState(not state, true)
            end)

            registerSearch(tOpts.Title, tOpts.Desc, Row)

            return {
                Set = function(_, v) setState(v, false) end,
                Get = function() return state end,
            }
        end

        function targetObj:Input(iOpts)
            iOpts = iOpts or {}
            local hasDesc = iOpts.Desc ~= nil and iOpts.Desc ~= ""

            local Row = Create("Frame", {
                Size = UDim2.new(1, 0, 0, hasDesc and 54 or 42),
                BackgroundColor3 = Palette.CardBg,
                BackgroundTransparency = 0.34,
                BorderSizePixel = 0,
                ZIndex = 6,
                Parent = containerFrame,
            }, {
                Create("UICorner", { CornerRadius = UDim.new(0, 8) }),
                Create("UIStroke", {
                    Color = Palette.StrokeLight,
                    Thickness = 1,
                    Transparency = 0.91,
                }),
            })

            CreateElementText(Row, iOpts.Title or "Input", iOpts.Desc, 122)

            local BoxHolder = Create("Frame", {
                Size = UDim2.new(0, 112, 0, 28),
                Position = UDim2.new(1, -122, 0.5, 0),
                AnchorPoint = Vector2.new(0, 0.5),
                BackgroundColor3 = Palette.InsetBg,
                BackgroundTransparency = 0.25,
                BorderSizePixel = 0,
                ZIndex = 7,
                Parent = Row,
            }, {
                Create("UICorner", { CornerRadius = UDim.new(0, 7) }),
                Create("UIStroke", {
                    Color = Palette.StrokeLight,
                    Thickness = 1,
                    Transparency = 0.89,
                }),
            })

            local Box = Create("TextBox", {
                Size = UDim2.new(1, -14, 1, 0),
                Position = UDim2.fromOffset(7, 0),
                BackgroundTransparency = 1,
                PlaceholderText = iOpts.Placeholder or "...",
                PlaceholderColor3 = Palette.TextMuted,
                Text = tostring(iOpts.Value or ""),
                TextColor3 = Palette.TextPrimary,
                TextSize = 11,
                Font = Fonts.Regular,
                ClearTextOnFocus = false,
                ZIndex = 8,
                Parent = BoxHolder,
            })

            Box.FocusLost:Connect(function()
                local val = Box.Text
                if iOpts.Numeric then
                    local num = tonumber(val)
                    if not num then
                        Box.Text = tostring(iOpts.Value or "0")
                        return
                    end
                    val = tostring(num)
                end
                if iOpts.Callback then
                    task.spawn(function()
                        local ok, err = pcall(iOpts.Callback, val)
                        if not ok then warn("[WolfyUI Input]:", err) end
                    end)
                end
            end)

            registerSearch(iOpts.Title, iOpts.Desc, Row)

            return {
                Set = function(_, v) Box.Text = tostring(v) end,
                Get = function() return Box.Text end,
            }
        end

        function targetObj:Slider(sOpts)
            sOpts = sOpts or {}
            local valCfg = sOpts.Value or {}
            local minV = tonumber(valCfg.Min or sOpts.Min) or 0
            local maxV = tonumber(valCfg.Max or sOpts.Max) or 100
            local curV = tonumber(valCfg.Default or sOpts.Default or minV) or minV
            local step = tonumber(sOpts.Step) or 1

            local Row = Create("Frame", {
                Size = UDim2.new(1, 0, 0, 48),
                BackgroundColor3 = Palette.CardBg,
                BackgroundTransparency = 0.34,
                BorderSizePixel = 0,
                ZIndex = 6,
                Parent = containerFrame,
            }, {
                Create("UICorner", { CornerRadius = UDim.new(0, 8) }),
                Create("UIStroke", {
                    Color = Palette.StrokeLight,
                    Thickness = 1,
                    Transparency = 0.91,
                }),
            })

            Create("TextLabel", {
                Size = UDim2.new(1, -70, 0, 18),
                Position = UDim2.fromOffset(12, 6),
                BackgroundTransparency = 1,
                Text = tostring(sOpts.Title or "Slider"),
                TextColor3 = Palette.TextPrimary,
                TextSize = 12,
                Font = Fonts.Medium,
                TextXAlignment = Enum.TextXAlignment.Left,
                ZIndex = 7,
                Parent = Row,
            })

            local ValTxt = Create("TextLabel", {
                Size = UDim2.fromOffset(55, 18),
                Position = UDim2.new(1, -67, 0, 6),
                BackgroundTransparency = 1,
                Text = tostring(curV),
                TextColor3 = Palette.TextSecondary,
                TextSize = 11,
                Font = Fonts.Medium,
                TextXAlignment = Enum.TextXAlignment.Right,
                ZIndex = 7,
                Parent = Row,
            })

            local Bar = Create("TextButton", {
                Size = UDim2.new(1, -24, 0, 5),
                Position = UDim2.fromOffset(12, 32),
                BackgroundColor3 = Palette.SwitchOff,
                BorderSizePixel = 0,
                Text = "",
                AutoButtonColor = false,
                ZIndex = 7,
                Parent = Row,
            }, {
                Create("UICorner", { CornerRadius = UDim.new(1, 0) }),
            })

            local initAlpha = math.clamp((curV - minV) / math.max(maxV - minV, 0.001), 0, 1)
            local Fill = Create("Frame", {
                Size = UDim2.fromScale(initAlpha, 1),
                BackgroundColor3 = Palette.SwitchOn,
                BorderSizePixel = 0,
                ZIndex = 8,
                Parent = Bar,
            }, {
                Create("UICorner", { CornerRadius = UDim.new(1, 0) }),
            })

            local function applyValue(v, fire)
                v = math.clamp(math.floor((v / step) + 0.5) * step, minV, maxV)
                curV = v
                ValTxt.Text = tostring(v)
                local alpha = math.clamp((v - minV) / math.max(maxV - minV, 0.001), 0, 1)
                Fill.Size = UDim2.fromScale(alpha, 1)
                if fire and sOpts.Callback then
                    task.spawn(function()
                        local ok, err = pcall(sOpts.Callback, curV)
                        if not ok then warn("[WolfyUI Slider]:", err) end
                    end)
                end
            end

            local sliding = false
            local function updateFromX(x)
                local rel = math.clamp((x - Bar.AbsolutePosition.X) / math.max(Bar.AbsoluteSize.X, 1), 0, 1)
                applyValue(minV + (maxV - minV) * rel, true)
            end

            Bar.InputBegan:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                    sliding = true
                    updateFromX(input.Position.X)
                end
            end)
            UserInputService.InputChanged:Connect(function(input)
                if sliding and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
                    updateFromX(input.Position.X)
                end
            end)
            UserInputService.InputEnded:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                    sliding = false
                end
            end)

            registerSearch(sOpts.Title, sOpts.Desc, Row)

            return {
                Set = function(_, v) applyValue(tonumber(v) or minV, false) end,
                Get = function() return curV end,
            }
        end

        function targetObj:Dropdown(dOpts)
            dOpts = dOpts or {}
            local values = dOpts.Values or {}
            local isMulti = dOpts.Multi == true
            local expanded = false
            local hasDesc = dOpts.Desc ~= nil and dOpts.Desc ~= ""

            local selectedSingle = not isMulti and (dOpts.Value or values[1] or "None") or nil
            local selectedMap = {}
            if isMulti then
                if type(dOpts.Value) == "table" then
                    for _, v in ipairs(dOpts.Value) do
                        selectedMap[tostring(v)] = true
                    end
                end
            end

            local function formatDisplayText()
                if not isMulti then
                    return tostring(selectedSingle)
                end
                local list = {}
                for _, opt in ipairs(values) do
                    if selectedMap[tostring(opt)] then
                        table.insert(list, tostring(opt))
                    end
                end
                return (#list > 0) and table.concat(list, ", ") or "None"
            end

            local function getMultiResult()
                local list = {}
                for _, opt in ipairs(values) do
                    if selectedMap[tostring(opt)] then
                        table.insert(list, opt)
                    end
                end
                return list
            end

            local Wrapper = Create("Frame", {
                Size = UDim2.new(1, 0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundColor3 = Palette.CardBg,
                BackgroundTransparency = 0.34,
                BorderSizePixel = 0,
                ZIndex = 6,
                Parent = containerFrame,
            }, {
                Create("UICorner", { CornerRadius = UDim.new(0, 8) }),
                Create("UIStroke", {
                    Color = Palette.StrokeLight,
                    Thickness = 1,
                    Transparency = 0.91,
                }),
                Create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }),
            })

            local Header = Create("TextButton", {
                Size = UDim2.new(1, 0, 0, hasDesc and 54 or 42),
                BackgroundTransparency = 1,
                Text = "",
                AutoButtonColor = false,
                LayoutOrder = 1,
                ZIndex = 7,
                Parent = Wrapper,
            })

            CreateElementText(Header, dOpts.Title or "Dropdown", dOpts.Desc, 128)

            local SelectPill = Create("Frame", {
                Size = UDim2.new(0, 118, 0, 28),
                Position = UDim2.new(1, -128, 0.5, 0),
                AnchorPoint = Vector2.new(0, 0.5),
                BackgroundColor3 = Palette.InsetBg,
                BackgroundTransparency = 0.25,
                BorderSizePixel = 0,
                ZIndex = 7,
                Parent = Header,
            }, {
                Create("UICorner", { CornerRadius = UDim.new(0, 7) }),
                Create("UIStroke", {
                    Color = Palette.StrokeLight,
                    Thickness = 1,
                    Transparency = 0.89,
                }),
            })

            local ValLabel = Create("TextLabel", {
                Size = UDim2.new(1, -26, 1, 0),
                Position = UDim2.fromOffset(9, 0),
                BackgroundTransparency = 1,
                Text = formatDisplayText(),
                TextColor3 = Palette.TextPrimary,
                TextSize = 11,
                Font = Fonts.Regular,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
                ZIndex = 8,
                Parent = SelectPill,
            })

            local DropChevron = BuildIcon("chevron_down", 10, Palette.TextSecondary)
            DropChevron.Position = UDim2.new(1, -16, 0.5, 0)
            DropChevron.AnchorPoint = Vector2.new(0, 0.5)
            DropChevron.ZIndex = 8
            DropChevron.Parent = SelectPill

            local ListScroll = Create("ScrollingFrame", {
                Size = UDim2.new(1, 0, 0, 0),
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                ScrollBarThickness = 2,
                ScrollBarImageColor3 = Color3.fromRGB(110, 110, 125),
                CanvasSize = UDim2.new(0, 0, 0, 0),
                AutomaticCanvasSize = Enum.AutomaticSize.Y,
                Visible = false,
                LayoutOrder = 2,
                ZIndex = 7,
                Parent = Wrapper,
            }, {
                Create("UIPadding", {
                    PaddingLeft = UDim.new(0, 10),
                    PaddingRight = UDim.new(0, 10),
                    PaddingBottom = UDim.new(0, 8),
                }),
                Create("UIListLayout", { Padding = UDim.new(0, 4) }),
            })

            local function updateListHeight()
                local count = #values
                local h = math.min(count * 32 + 6, 165)
                ListScroll.Size = UDim2.new(1, 0, 0, math.max(h, 36))
            end

            local function rebuildItems(newList)
                values = newList or values
                for _, ch in ipairs(ListScroll:GetChildren()) do
                    if ch:IsA("TextButton") then ch:Destroy() end
                end
                for _, opt in ipairs(values) do
                    local isSel = isMulti and (selectedMap[tostring(opt)] == true) or (tostring(opt) == tostring(selectedSingle))
                    local OptBtn = Create("TextButton", {
                        Size = UDim2.new(1, 0, 0, 28),
                        BackgroundColor3 = isSel and Color3.fromRGB(46, 46, 56) or Palette.InsetBg,
                        BackgroundTransparency = isSel and 0.15 or 0.30,
                        BorderSizePixel = 0,
                        Text = "",
                        AutoButtonColor = false,
                        ZIndex = 8,
                        Parent = ListScroll,
                    }, {
                        Create("UICorner", { CornerRadius = UDim.new(0, 6) }),
                    })

                    Create("TextLabel", {
                        Size = UDim2.new(1, -30, 1, 0),
                        Position = UDim2.fromOffset(10, 0),
                        BackgroundTransparency = 1,
                        Text = tostring(opt),
                        TextColor3 = isSel and Palette.TextPrimary or Palette.TextSecondary,
                        TextSize = 11,
                        Font = isSel and Fonts.Medium or Fonts.Regular,
                        TextXAlignment = Enum.TextXAlignment.Left,
                        ZIndex = 9,
                        Parent = OptBtn,
                    })

                    if isSel then
                        local chk = BuildIcon("check", 11, Palette.TextPrimary)
                        chk.Position = UDim2.new(1, -20, 0.5, 0)
                        chk.AnchorPoint = Vector2.new(0, 0.5)
                        chk.ZIndex = 9
                        chk.Parent = OptBtn
                    end

                    OptBtn.MouseButton1Click:Connect(function()
                        if isMulti then
                            local k = tostring(opt)
                            selectedMap[k] = not selectedMap[k]
                            ValLabel.Text = formatDisplayText()
                            rebuildItems(values)
                            if dOpts.Callback then
                                task.spawn(function()
                                    local ok, err = pcall(dOpts.Callback, getMultiResult())
                                    if not ok then warn("[WolfyUI Dropdown]:", err) end
                                end)
                            end
                        else
                            selectedSingle = opt
                            ValLabel.Text = tostring(opt)
                            expanded = false
                            ListScroll.Visible = false
                            Tween(DropChevron, 0.15, { Rotation = 0 })
                            rebuildItems(values)
                            if dOpts.Callback then
                                task.spawn(function()
                                    local ok, err = pcall(dOpts.Callback, opt)
                                    if not ok then warn("[WolfyUI Dropdown]:", err) end
                                end)
                            end
                        end
                    end)
                end
                updateListHeight()
            end

            rebuildItems(values)

            Header.MouseButton1Click:Connect(function()
                expanded = not expanded
                ListScroll.Visible = expanded
                Tween(DropChevron, 0.15, { Rotation = expanded and 180 or 0 })
            end)

            registerSearch(dOpts.Title, dOpts.Desc, Wrapper)

            return {
                Set = function(_, v)
                    if isMulti and type(v) == "table" then
                        selectedMap = {}
                        for _, item in ipairs(v) do
                            selectedMap[tostring(item)] = true
                        end
                    else
                        selectedSingle = v
                    end
                    ValLabel.Text = formatDisplayText()
                    rebuildItems(values)
                end,
                Refresh = function(_, newVals)
                    rebuildItems(newVals)
                end,
                Get = function()
                    return isMulti and getMultiResult() or selectedSingle
                end,
            }
        end

        function targetObj:Keybind(kOpts)
            kOpts = kOpts or {}
            local currentKey = tostring(kOpts.Value or "None")
            local listening = false

            local Row = Create("TextButton", {
                Size = UDim2.new(1, 0, 0, 40),
                BackgroundColor3 = Palette.CardBg,
                BackgroundTransparency = 0.34,
                BorderSizePixel = 0,
                Text = "",
                AutoButtonColor = false,
                ZIndex = 6,
                Parent = containerFrame,
            }, {
                Create("UICorner", { CornerRadius = UDim.new(0, 8) }),
                Create("UIStroke", {
                    Color = Palette.StrokeLight,
                    Thickness = 1,
                    Transparency = 0.91,
                }),
            })

            CreateElementText(Row, kOpts.Title or "Keybind", kOpts.Desc, 84)

            local KeyBadge = Create("Frame", {
                Size = UDim2.fromOffset(72, 24),
                Position = UDim2.new(1, -82, 0.5, 0),
                AnchorPoint = Vector2.new(0, 0.5),
                BackgroundColor3 = Palette.InsetBg,
                BackgroundTransparency = 0.25,
                BorderSizePixel = 0,
                ZIndex = 7,
                Parent = Row,
            }, {
                Create("UICorner", { CornerRadius = UDim.new(0, 6) }),
                Create("UIStroke", {
                    Color = Palette.StrokeLight,
                    Thickness = 1,
                    Transparency = 0.89,
                }),
            })

            local KeyLbl = Create("TextLabel", {
                Size = UDim2.fromScale(1, 1),
                BackgroundTransparency = 1,
                Text = currentKey,
                TextColor3 = Palette.TextPrimary,
                TextSize = 11,
                Font = Fonts.Medium,
                ZIndex = 8,
                Parent = KeyBadge,
            })

            Row.MouseButton1Click:Connect(function()
                listening = true
                KeyLbl.Text = "..."
            end)

            UserInputService.InputBegan:Connect(function(input, gp)
                if listening and input.UserInputType == Enum.UserInputType.Keyboard then
                    listening = false
                    currentKey = input.KeyCode.Name
                    KeyLbl.Text = currentKey
                elseif not gp and input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode.Name == currentKey then
                    if kOpts.Callback then
                        task.spawn(function()
                            pcall(kOpts.Callback, currentKey)
                        end)
                    end
                end
            end)

            registerSearch(kOpts.Title, kOpts.Desc, Row)
        end
    end

    --// =====================================================================
    --// TAB & BORDERLESS COLLAPSIBLE SECTION (WindUI Style)
    --// =====================================================================
    function WindowObj:Tab(tabOpts)
        tabOpts = tabOpts or {}
        local TabBtn = Create("TextButton", {
            Size = UDim2.new(1, 0, 0, 34),
            BackgroundColor3 = Palette.TabActiveBg,
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            Text = "",
            AutoButtonColor = false,
            ZIndex = 6,
            Parent = TabList,
        }, {
            Create("UICorner", { CornerRadius = UDim.new(0, 8) }),
        })

        local TabStroke = Create("UIStroke", {
            Color = Palette.StrokeLight,
            Thickness = 1,
            Transparency = 1,
            Parent = TabBtn,
        })

        -- Left Active Pill Indicator (Signature WindUI detail)
        local ActiveBar = Create("Frame", {
            Size = UDim2.fromOffset(3, 14),
            Position = UDim2.new(0, 0, 0.5, 0),
            AnchorPoint = Vector2.new(0, 0.5),
            BackgroundColor3 = Palette.TextPrimary,
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ZIndex = 8,
            Parent = TabBtn,
        }, {
            Create("UICorner", { CornerRadius = UDim.new(1, 0) }),
        })

        local TabIcon, setTabIconColor = BuildIcon(tabOpts.Icon or "home", 14, Palette.TextSecondary)
        TabIcon.Position = UDim2.new(0, 11, 0.5, 0)
        TabIcon.AnchorPoint = Vector2.new(0, 0.5)
        TabIcon.ZIndex = 7
        TabIcon.Parent = TabBtn

        local TabLabel = Create("TextLabel", {
            Size = UDim2.new(1, -36, 1, 0),
            Position = UDim2.fromOffset(32, 0),
            BackgroundTransparency = 1,
            Text = tabOpts.Title or "Tab",
            TextColor3 = Palette.TextSecondary,
            TextSize = 12,
            Font = Fonts.Medium,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            ZIndex = 7,
            Parent = TabBtn,
        })

        local Page = Create("ScrollingFrame", {
            Size = UDim2.new(1, 0, 1, 0),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ScrollBarThickness = 2,
            ScrollBarImageColor3 = Color3.fromRGB(115, 115, 130),
            CanvasSize = UDim2.new(0, 0, 0, 0),
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            Visible = false,
            ZIndex = 5,
            Parent = ContentHolder,
        }, {
            Create("UIPadding", {
                PaddingTop = UDim.new(0, 8),
                PaddingBottom = UDim.new(0, 12),
                PaddingLeft = UDim.new(0, 10),
                PaddingRight = UDim.new(0, 12),
            }),
            Create("UIListLayout", {
                Padding = UDim.new(0, 8),
                SortOrder = Enum.SortOrder.LayoutOrder,
            }),
        })

        local TabObj = {}
        AttachElementMethods(TabObj, Page, nil)

        function TabObj:Select()
            for _, t in ipairs(WindowObj._tabs) do
                t.page.Visible = false
                Tween(t.btn, 0.14, { BackgroundTransparency = 1 })
                Tween(t.stroke, 0.14, { Transparency = 1 })
                Tween(t.bar, 0.14, { BackgroundTransparency = 1 })
                t.label.TextColor3 = Palette.TextSecondary
                t.setIconColor(Palette.TextSecondary)
            end
            Page.Visible = true
            Tween(TabBtn, 0.14, { BackgroundTransparency = 0.89 })
            Tween(TabStroke, 0.14, { Transparency = 0.85 })
            Tween(ActiveBar, 0.14, { BackgroundTransparency = 0 })
            TabLabel.TextColor3 = Palette.TextPrimary
            setTabIconColor(Palette.TextPrimary)
            WindowObj._activeTab = TabObj
        end

        TabBtn.MouseButton1Click:Connect(function()
            TabObj:Select()
        end)

        -- Borderless Collapsible Section (Box = true, BoxBorder = false, Opened = false)
        function TabObj:Section(secOpts)
            secOpts = secOpts or {}
            local isOpened = secOpts.Opened == true

            local SecBox = Create("Frame", {
                Size = UDim2.new(1, 0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundColor3 = Palette.SectionBg,
                BackgroundTransparency = 0.42,
                BorderSizePixel = 0,
                ZIndex = 5,
                Parent = Page,
            }, {
                Create("UICorner", { CornerRadius = UDim.new(0, 10) }),
                Create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }),
            })

            local SecHeader = Create("TextButton", {
                Size = UDim2.new(1, 0, 0, 38),
                BackgroundTransparency = 1,
                Text = "",
                AutoButtonColor = false,
                LayoutOrder = 1,
                ZIndex = 6,
                Parent = SecBox,
            })

            Create("TextLabel", {
                Size = UDim2.new(1, -38, 1, 0),
                Position = UDim2.fromOffset(12, 0),
                BackgroundTransparency = 1,
                Text = secOpts.Title or "Section",
                TextColor3 = Palette.TextPrimary,
                TextSize = 13,
                Font = Fonts.Bold,
                TextXAlignment = Enum.TextXAlignment.Left,
                ZIndex = 7,
                Parent = SecHeader,
            })

            local SecChevron = BuildIcon("chevron_down", 11, Palette.TextSecondary)
            SecChevron.Position = UDim2.new(1, -22, 0.5, 0)
            SecChevron.AnchorPoint = Vector2.new(0, 0.5)
            SecChevron.Rotation = isOpened and 180 or 0
            SecChevron.ZIndex = 7
            SecChevron.Parent = SecHeader

            local ItemsContainer = Create("Frame", {
                Size = UDim2.new(1, 0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                Visible = isOpened,
                LayoutOrder = 2,
                ZIndex = 6,
                Parent = SecBox,
            }, {
                Create("UIPadding", {
                    PaddingLeft = UDim.new(0, 8),
                    PaddingRight = UDim.new(0, 8),
                    PaddingBottom = UDim.new(0, 8),
                }),
                Create("UIListLayout", {
                    Padding = UDim.new(0, 6),
                    SortOrder = Enum.SortOrder.LayoutOrder,
                }),
            })

            local SecObj = {
                _restoreState = function()
                    ItemsContainer.Visible = isOpened
                    Tween(SecChevron, 0.15, { Rotation = isOpened and 180 or 0 })
                end,
                _forceOpen = function()
                    ItemsContainer.Visible = true
                    Tween(SecChevron, 0.15, { Rotation = 180 })
                end,
                Open = function()
                    isOpened = true
                    ItemsContainer.Visible = true
                    Tween(SecChevron, 0.15, { Rotation = 180 })
                end,
                Close = function()
                    isOpened = false
                    ItemsContainer.Visible = false
                    Tween(SecChevron, 0.15, { Rotation = 0 })
                end,
            }

            SecHeader.MouseButton1Click:Connect(function()
                isOpened = not isOpened
                ItemsContainer.Visible = isOpened
                Tween(SecChevron, 0.15, { Rotation = isOpened and 180 or 0 })
            end)

            AttachElementMethods(SecObj, ItemsContainer, SecObj)
            return SecObj
        end

        table.insert(WindowObj._tabs, {
            obj = TabObj,
            btn = TabBtn,
            stroke = TabStroke,
            bar = ActiveBar,
            label = TabLabel,
            setIconColor = setTabIconColor,
            page = Page,
        })

        if #WindowObj._tabs == 1 then
            TabObj:Select()
        end

        return TabObj
    end

    --// =====================================================================
    --// CUSTOM DRAGGABLE 44x44 FLOATING TOGGLE ICON (Auto-Snap Edge)
    --// =====================================================================
    local ToggleGui = Create("ScreenGui", {
        Name = "WolfyIconToggle",
        ResetOnSpawn = false,
        IgnoreGuiInset = false,
        DisplayOrder = 999,
        Parent = guiParent,
    })

    local ToggleBtn = Create("TextButton", {
        Name = "ToggleBtn",
        Size = UDim2.fromOffset(44, 44),
        Position = UDim2.new(0, 18, 0.45, 0),
        BackgroundColor3 = Color3.fromRGB(16, 16, 20),
        BackgroundTransparency = 0.15,
        BorderSizePixel = 0,
        Text = "",
        AutoButtonColor = false,
        Parent = ToggleGui,
    }, {
        Create("UICorner", { CornerRadius = UDim.new(0, 12) }),
        Create("UIStroke", {
            Color = Color3.fromRGB(120, 120, 135),
            Thickness = 1.2,
            Transparency = 0.35,
        }),
        Create("ImageLabel", {
            Name = "Icon",
            Size = UDim2.fromScale(0.76, 0.76),
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
            BackgroundTransparency = 1,
            Image = iconId,
            ScaleType = Enum.ScaleType.Fit,
        }),
    })

    do
        local dragging, moved = false, false
        local dragStart, startPos

        ToggleBtn.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1
                or input.UserInputType == Enum.UserInputType.Touch then
                dragging = true
                moved = false
                dragStart = input.Position
                startPos = ToggleBtn.Position
            end
        end)

        UserInputService.InputChanged:Connect(function(input)
            if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
                or input.UserInputType == Enum.UserInputType.Touch) then
                local delta = input.Position - dragStart
                if delta.Magnitude > 8 then
                    moved = true
                    ToggleBtn.Position = UDim2.new(
                        startPos.X.Scale, startPos.X.Offset + delta.X,
                        startPos.Y.Scale, startPos.Y.Offset + delta.Y
                    )
                end
            end
        end)

        ToggleBtn.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1
                or input.UserInputType == Enum.UserInputType.Touch then
                if dragging then
                    if not moved then
                        Tween(ToggleBtn, 0.08, { Size = UDim2.fromOffset(38, 38) })
                        task.delay(0.08, function()
                            Tween(ToggleBtn, 0.12, { Size = UDim2.fromOffset(44, 44) })
                        end)
                        WindowObj:Toggle()
                    else
                        -- Auto-snap ke tepi kiri/kanan layar
                        local cam = workspace.CurrentCamera
                        local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
                        local absPos = ToggleBtn.AbsolutePosition
                        local snapX = (absPos.X + 22 < vp.X * 0.5) and 18 or (vp.X - 62)
                        local clampedY = math.clamp(absPos.Y, 16, vp.Y - 60)
                        Tween(ToggleBtn, 0.18, {
                            Position = UDim2.fromOffset(snapX, clampedY),
                        })
                    end
                end
                dragging = false
            end
        end)
    end

    return WindowObj
end

return WolfyUI
