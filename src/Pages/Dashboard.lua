local Util = require("Core.Util")

local Dashboard = {}

local function panel(window, parent, name, position, size, transparency, radius)
    local frame = window.Context.Glass:Panel(parent, {
        Name = name,
        Position = position,
        Size = size,
        Radius = radius or 12,
        Transparency = transparency or 0.10,
        BorderTransparency = 0.26,
        BorderThickness = 1,
        Shadow = true,
        StandaloneShadow = true,
        ShadowTransparency = 0.66,
        ZIndex = 11,
        GradientTop = Color3.fromRGB(31, 31, 47),
        GradientBottom = window.Context.Theme:Get("Surface"),
        GradientTopAlpha = 0.18,
        GradientBottomAlpha = 0.46,
        InnerBorderTransparency = 0.93,
    })

    frame:SetAttribute("CosmosGlass", true)
    frame:SetAttribute("CosmosBaseTransparency", transparency or 0.10)
    return frame
end

local function sectionHeading(window, parent, text, y, iconName)
    local holder = Util.Create("Frame", {
        Position = UDim2.fromOffset(1, y),
        Size = UDim2.new(1, -2, 0, 17),
        BackgroundTransparency = 1,
        ZIndex = 10,
    }, parent)

    if iconName then
        window.Context.Icon:Create(holder, iconName, 11, window.Context.Theme:Get("Muted"), {
            Position = UDim2.fromOffset(0, 3),
            ZIndex = 12,
        })
    end

    Util.Label(holder, string.upper(text), 10,
        window.Context.Theme:Get("Muted"), window.Context.Theme.Typography.Heading, {
            Position = UDim2.fromOffset(iconName and 18 or 0, 0),
            Size = UDim2.new(1, -18, 1, 0),
            ZIndex = 12,
        })

    return holder
end

local function statusPill(window, parent, text, color, position, size)
    local frame = Util.Create("Frame", {
        Position = position,
        Size = size or UDim2.fromOffset(76, 19),
        BackgroundColor3 = color,
        BackgroundTransparency = 0.84,
        BorderSizePixel = 0,
        ZIndex = 15,
    }, parent)

    Util.Corner(frame, 6)
    Util.Stroke(frame, color, 0.72, 1)

    Util.Label(frame, string.upper(text), 8, color,
        window.Context.Theme.Typography.Heading, {
            Size = UDim2.fromScale(1, 1),
            TextXAlignment = Enum.TextXAlignment.Center,
            ZIndex = 16,
        })

    return frame
end

local function buildProfile(window, parent, config)
    local players = Util.Service("Players")
    local player = players and players.LocalPlayer
    local profileConfig = config.Profile or {}

    local displayName = tostring(profileConfig.DisplayName or (player and player.DisplayName) or "Player")
    local username = tostring(profileConfig.Username or (player and player.Name) or "player")
    local userId = tonumber(profileConfig.UserId or (player and player.UserId))
    local avatar = profileConfig.Avatar or (
        userId and ("rbxthumb://type=AvatarHeadShot&id=" .. tostring(userId) .. "&w=150&h=150")
        or ""
    )

    local profile = panel(
        window,
        parent,
        "ProfileCard",
        UDim2.fromOffset(0, 0),
        UDim2.new(1, 0, 0, 104),
        0.08,
        12
    )

    local avatarImage = Util.Image(profile, avatar, {
        Position = UDim2.fromOffset(16, 15),
        Size = UDim2.fromOffset(72, 72),
        ScaleType = Enum.ScaleType.Crop,
        ZIndex = 14,
    })

    Util.Corner(avatarImage, 36)
    Util.Stroke(avatarImage, window.Context.Theme:Get("Accent"), 0.28, 1.2)

    local online = Util.Create("Frame", {
        AnchorPoint = Vector2.new(1, 1),
        Position = UDim2.new(0, 90, 0, 87),
        Size = UDim2.fromOffset(13, 13),
        BackgroundColor3 = window.Context.Theme:Get("Success"),
        BorderSizePixel = 0,
        ZIndex = 16,
    }, profile)

    Util.Corner(online, 7)
    Util.Stroke(online, window.Context.Theme:Get("Surface"), 0.08, 2)

    local hour = tonumber(os.date("%H")) or 12
    local greeting = profileConfig.Greeting or (
        hour < 12 and "Good morning,"
        or (hour < 18 and "Good afternoon," or "Good evening,")
    )

    Util.Label(profile, greeting, 11, window.Context.Theme:Get("Muted"),
        window.Context.Theme.Typography.Body, {
            Position = UDim2.fromOffset(102, 17),
            Size = UDim2.new(0.52, -102, 0, 17),
            ZIndex = 14,
        })

    Util.Label(profile, displayName, 20, window.Context.Theme:Get("Text"),
        window.Context.Theme.Typography.Heading, {
            Position = UDim2.fromOffset(102, 36),
            Size = UDim2.new(0.52, -102, 0, 26),
            TextTruncate = Enum.TextTruncate.AtEnd,
            ZIndex = 14,
        })

    Util.Label(profile, "@" .. username, 9, window.Context.Theme:Get("Muted"),
        window.Context.Theme.Typography.Body, {
            Position = UDim2.fromOffset(103, 65),
            Size = UDim2.new(0.52, -103, 0, 15),
            ZIndex = 14,
        })

    local timeLabel = Util.Label(profile, Util.FormatClock(), 22,
        window.Context.Theme:Get("Text"), window.Context.Theme.Typography.Heading, {
            AnchorPoint = Vector2.new(1, 0),
            Position = UDim2.new(1, -18, 0, 16),
            Size = UDim2.fromOffset(148, 29),
            TextXAlignment = Enum.TextXAlignment.Right,
            ZIndex = 14,
        })

    local dateLabel = Util.Label(profile, Util.FormatDate(), 10,
        window.Context.Theme:Get("Muted"), window.Context.Theme.Typography.Body, {
            AnchorPoint = Vector2.new(1, 0),
            Position = UDim2.new(1, -18, 0, 49),
            Size = UDim2.fromOffset(190, 18),
            TextXAlignment = Enum.TextXAlignment.Right,
            ZIndex = 14,
        })

    task.spawn(function()
        while timeLabel.Parent and dateLabel.Parent and not window.Destroyed do
            timeLabel.Text = Util.FormatClock()
            dateLabel.Text = Util.FormatDate()
            task.wait(1)
        end
    end)

    return profile
end

local function buildGameCard(window, parent, config)
    local gameName = tostring(config.GameName or window.Config.GameName or "Current experience")
    local description = tostring(config.Description or ("Current experience  ·  Place ID " .. tostring(game.PlaceId)))
    local statusText = tostring(config.Status or "SUPPORTED")
    local callback = config.OnLoad or config.Callback

    local card = panel(
        window,
        parent,
        "CurrentServerCard",
        UDim2.fromOffset(0, 144),
        UDim2.new(1, 0, 0, 128),
        0.08,
        12
    )

    local iconHolder = Util.Create("Frame", {
        Position = UDim2.fromOffset(15, 14),
        Size = UDim2.fromOffset(96, 100),
        BackgroundColor3 = Color3.fromRGB(25, 30, 49),
        BackgroundTransparency = 0.02,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        ZIndex = 14,
    }, card)

    Util.Corner(iconHolder, 11)
    Util.Gradient(iconHolder, Color3.fromRGB(62, 74, 145), Color3.fromRGB(29, 26, 62), 35,
        NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.04),
            NumberSequenceKeypoint.new(1, 0.1),
        }))
    Util.Stroke(iconHolder, window.Context.Theme:Get("Border"), 0.3)

    -- Always render a proper fallback. The game thumbnail is layered above it
    -- and only replaces it visually when Roblox successfully resolves the image.
    window.Context.Icon:Create(iconHolder, "gamepad-2", 46,
        Color3.fromRGB(210, 216, 255), {
            Position = UDim2.fromOffset(25, 27),
            ZIndex = 15,
            Stroke = 1.8,
        })

    window.Context.Icon:Create(iconHolder, "sparkles", 16, Color3.fromRGB(207, 197, 255), {
        Position = UDim2.fromOffset(65, 13),
        ZIndex = 15,
        Stroke = 1.2,
    })

    local gameIcon = config.GameIcon or window.Config.GameIcon or (
        "rbxthumb://type=GameIcon&id=" .. tostring(game.PlaceId) .. "&w=150&h=150"
    )

    local image = Util.Image(iconHolder, gameIcon, {
        Size = UDim2.fromScale(1, 1),
        ScaleType = Enum.ScaleType.Crop,
        ZIndex = 16,
    })
    image.BackgroundTransparency = 1
    Util.Corner(image, 11)

    Util.Label(card, gameName, 16, window.Context.Theme:Get("Text"),
        window.Context.Theme.Typography.Heading, {
            Position = UDim2.fromOffset(127, 24),
            Size = UDim2.new(1, -300, 0, 24),
            TextTruncate = Enum.TextTruncate.AtEnd,
            ZIndex = 15,
        })

    Util.Label(card, description, 10, window.Context.Theme:Get("Muted"),
        window.Context.Theme.Typography.Body, {
            Position = UDim2.fromOffset(128, 54),
            Size = UDim2.new(1, -300, 0, 18),
            TextTruncate = Enum.TextTruncate.AtEnd,
            ZIndex = 15,
        })

    statusPill(
        window,
        card,
        statusText,
        window.Context.Theme:Get("Success"),
        UDim2.fromOffset(128, 82),
        UDim2.fromOffset(math.max(76, #statusText * 6 + 18), 19)
    )

    local loadButton = Util.Button(card, "", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -15, 0.5, 0),
        Size = UDim2.fromOffset(150, 39),
        BackgroundColor3 = Color3.fromRGB(47, 26, 38),
        BackgroundTransparency = 0.04,
        Text = "",
        ZIndex = 16,
    })

    Util.Corner(loadButton, 8)
    Util.Stroke(loadButton, Color3.fromRGB(193, 53, 87), 0.22)

    window.Context.Icon:Create(loadButton, "play", 13, Color3.fromRGB(255, 213, 224), {
        Position = UDim2.fromOffset(14, 12),
        ZIndex = 17,
    })

    Util.Label(loadButton, config.ButtonText or "LOAD SCRIPT", 10,
        Color3.fromRGB(255, 218, 227), window.Context.Theme.Typography.Heading, {
            Position = UDim2.fromOffset(34, 0),
            Size = UDim2.new(1, -41, 1, 0),
            TextXAlignment = Enum.TextXAlignment.Center,
            ZIndex = 17,
        })

    loadButton.MouseEnter:Connect(function()
        window.Context.Motion:Create(loadButton, {
            BackgroundColor3 = Color3.fromRGB(72, 33, 50),
        }, 0.12)
    end)

    loadButton.MouseLeave:Connect(function()
        window.Context.Motion:Create(loadButton, {
            BackgroundColor3 = Color3.fromRGB(47, 26, 38),
        }, 0.12)
    end)

    loadButton.MouseButton1Click:Connect(function()
        if type(callback) == "function" then
            Util.Safe(callback, window)
        else
            window:Notify({
                Title = "No load action configured",
                Content = "Set Dashboard.OnLoad in CreateWindow to connect this button.",
                Icon = "info",
                Duration = 3,
            })
        end
    end)

    return card
end

local function buildCommunity(window, parent, entries)
    local cards = {}

    for index = 1, math.min(#entries, 2) do
        local item = entries[index]
        local isAccent = item.Accent == true
        local firstColor = isAccent
            and Color3.fromRGB(119, 82, 214)
            or Color3.fromRGB(104, 121, 238)
        local secondColor = isAccent
            and Color3.fromRGB(56, 35, 122)
            or Color3.fromRGB(43, 50, 139)

        local card = Util.Create("Frame", {
            Name = "CommunityCard",
            Position = index == 1
                and UDim2.fromOffset(0, 0)
                or UDim2.new(0.5, 6, 0, 0),
            Size = UDim2.new(0.5, -6, 0, 148),
            BackgroundColor3 = firstColor,
            BackgroundTransparency = 0.06,
            BorderSizePixel = 0,
            ClipsDescendants = true,
            ZIndex = 11,
        }, parent)

        Util.Corner(card, 12)
        Util.Gradient(card, firstColor, secondColor, 25,
            NumberSequence.new({
                NumberSequenceKeypoint.new(0, 0.03),
                NumberSequenceKeypoint.new(1, 0.12),
            }))
        Util.Stroke(card, Color3.fromRGB(178, 185, 255), 0.5)

        local watermark = window.Context.Icon:Create(card, item.WatermarkIcon or item.Icon or "users", 116,
            Color3.fromRGB(255, 255, 255), {
                AnchorPoint = Vector2.new(1, 1),
                Position = UDim2.new(1, 13, 1, 12),
                Size = UDim2.fromOffset(116, 116),
                ZIndex = 12,
                Stroke = 1.45,
            })
        watermark.Frame.BackgroundTransparency = 1
        for _, shape in ipairs(watermark.Objects) do
            shape.BackgroundTransparency = 0.92
            for _, edge in ipairs(shape:GetChildren()) do
                if edge:IsA("UIStroke") then edge.Transparency = 0.92 end
            end
        end

        window.Context.Icon:Create(card, item.Icon or "users", 26,
            Color3.new(1, 1, 1), {
                Position = UDim2.fromOffset(14, 11),
                ZIndex = 14,
            })

        Util.Label(card, item.Title or "Community", 14, Color3.new(1, 1, 1),
            window.Context.Theme.Typography.Heading, {
                Position = UDim2.fromOffset(52, 12),
                Size = UDim2.new(1, -65, 0, 23),
                TextTruncate = Enum.TextTruncate.AtEnd,
                ZIndex = 14,
            })

        Util.Label(card, item.Description or "", 10,
            Color3.fromRGB(225, 228, 255), window.Context.Theme.Typography.Body, {
                Position = UDim2.fromOffset(14, 51),
                Size = UDim2.new(1, -28, 0, 31),
                TextWrapped = true,
                TextYAlignment = Enum.TextYAlignment.Top,
                ZIndex = 14,
            })

        local action = Util.Button(card, "", {
            Position = UDim2.fromOffset(14, 106),
            Size = UDim2.fromOffset(134, 30),
            BackgroundColor3 = Color3.fromRGB(255, 255, 255),
            BackgroundTransparency = 0.83,
            Text = "",
            ZIndex = 15,
        })

        Util.Corner(action, 15)
        Util.Label(action, item.ButtonText or "OPEN", 9,
            Color3.new(1, 1, 1), window.Context.Theme.Typography.Heading, {
                Size = UDim2.new(1, -18, 1, 0),
                TextXAlignment = Enum.TextXAlignment.Center,
                ZIndex = 16,
            })
        window.Context.Icon:Create(action, "arrow-right", 11, Color3.new(1, 1, 1), {
            Position = UDim2.new(1, -17, 0, 9),
            ZIndex = 17,
            Stroke = 1.4,
        })

        action.MouseEnter:Connect(function()
            window.Context.Motion:Create(action, {BackgroundTransparency = 0.72}, 0.1)
        end)

        action.MouseLeave:Connect(function()
            window.Context.Motion:Create(action, {BackgroundTransparency = 0.83}, 0.1)
        end)

        action.MouseButton1Click:Connect(function()
            if type(item.Callback) == "function" then
                Util.Safe(item.Callback, window, item)
            end
        end)

        table.insert(cards, card)
    end

    return cards
end

function Dashboard.Build(window)
    local config = window.Config.Dashboard or {}

    local tab = window:CreateTab({
        Name = "Dashboard",
        Icon = "house",
        Group = "OVERVIEW",
        Description = "Your games and current session.",
    })

    tab.Header.Visible = false
    tab.Scroll.Position = UDim2.fromOffset(18, 49)
    tab.Scroll.Size = UDim2.new(1, -36, 1, -62)
    tab.Scroll.ScrollBarThickness = 2

    if tab.Layout then
        tab.Layout:Destroy()
        tab.Layout = nil
    end

    tab.Content.Size = UDim2.new(1, -4, 1, -4)
    tab.Content.AutomaticSize = Enum.AutomaticSize.None
    tab.Content.Position = UDim2.new()

    tab.Kicker = Util.Label(tab.Page, "YOUR GAMES, AT A GLANCE", 10,
        window.Context.Theme:Get("Muted"), window.Context.Theme.Typography.Heading, {
            Position = UDim2.fromOffset(0, 13),
            Size = UDim2.new(1, 0, 0, 19),
            TextXAlignment = Enum.TextXAlignment.Center,
            ZIndex = 10,
        })

    buildProfile(window, tab.Content, config)

    sectionHeading(window, tab.Content, "THIS SERVER", 119, "map-pin")
    tab.ServerCard = buildGameCard(window, tab.Content, config)

    sectionHeading(window, tab.Content, "COMMUNITY", 291, "link")

    tab.CommunityFrame = Util.Create("Frame", {
        Name = "CommunityCards",
        Position = UDim2.fromOffset(0, 315),
        Size = UDim2.new(1, 0, 0, 148),
        BackgroundTransparency = 1,
        ZIndex = 11,
    }, tab.Content)

    local community = config.Community or window.Config.Community

    if community == nil then
        community = {
            {
                Icon = "discord",
                Title = "Discord",
                Description = "Announcements, updates and community support.",
                ButtonText = "JOIN SERVER",
                Callback = window.Config.DiscordCallback,
            },
            {
                Icon = "book-open",
                Title = "ScriptBlox",
                Description = "Follow releases and discover community scripts.",
                ButtonText = "OPEN PROFILE",
                Accent = true,
                Callback = window.Config.ScriptBloxCallback,
            },
        }
    end

    tab.CommunityCards = buildCommunity(window, tab.CommunityFrame, community)
    tab.Scroll.CanvasSize = UDim2.new(0, 0, 0, #community > 0 and 475 or 286)

    return tab
end

return Dashboard
