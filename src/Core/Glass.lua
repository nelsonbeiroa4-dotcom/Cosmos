local Util = require("Core.Util")

local Glass = {}
Glass.__index = Glass

function Glass.new(theme, motion)
    return setmetatable({
        Theme = theme,
        Motion = motion,
        Objects = {},
    }, Glass)
end

function Glass:_Remember(object)
    table.insert(self.Objects, object)
    return object
end

function Glass:Shadow(parent, size, radius, transparency)
    local holder = Util.Create("Frame", {
        Name = "GlassShadow",
        Position = UDim2.fromOffset(0, 5),
        Size = size,
        BackgroundColor3 = Color3.fromRGB(0, 0, 0),
        BackgroundTransparency = transparency or 0.55,
        BorderSizePixel = 0,
        ZIndex = 0,
    }, parent)
    Util.Corner(holder, radius or 12)

    local inner = Util.Create("Frame", {
        Position = UDim2.fromOffset(0, 3),
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundColor3 = Color3.fromRGB(0, 0, 0),
        BackgroundTransparency = 0.6,
        BorderSizePixel = 0,
        ZIndex = 0,
    }, holder)
    Util.Corner(inner, radius or 12)
    return holder
end

function Glass:Frame(parent, name, properties)
    local settings = {
        Name = name or "GlassFrame",
        BackgroundColor3 = self.Theme:Get("Surface"),
        BackgroundTransparency = self.Theme:Get("Glass"),
        BorderSizePixel = 0,
        ClipsDescendants = false,
    }
    for key, value in pairs(properties or {}) do settings[key] = value end
    return Util.Create("Frame", settings, parent)
end

function Glass:Panel(parent, configuration)
    local config = configuration or {}
    local radius = config.Radius or 12
    local color = config.Color or self.Theme:Get("Surface")
    local transparency = config.Transparency
        or self.Theme:Get("GlassCard")
    local zIndex = config.ZIndex or 1
    local shadow = nil

    -- Sibling shadows inside a UIListLayout would become extra layout rows.
    -- Only create a sibling shadow when a caller explicitly requests it.
    if config.Shadow == true and config.StandaloneShadow == true then
        shadow = self:Shadow(parent, config.Size or UDim2.new(1, 0, 0, 100), radius, config.ShadowTransparency)
        shadow.Position = config.Position or UDim2.new()
        shadow.Size = config.Size or UDim2.new(1, 0, 0, 100)
        shadow.AnchorPoint = config.AnchorPoint or Vector2.zero
        shadow.LayoutOrder = config.LayoutOrder or 1
        shadow.ZIndex = math.max(0, zIndex - 1)
    end

    local panel = self:Frame(parent, config.Name or "GlassPanel", {
        Position = config.Position or UDim2.new(),
        Size = config.Size or UDim2.new(1, 0, 0, 100),
        AnchorPoint = config.AnchorPoint or Vector2.zero,
        BackgroundColor3 = color,
        BackgroundTransparency = transparency,
        ZIndex = zIndex,
        LayoutOrder = config.LayoutOrder or 1,
    })

    Util.Corner(panel, radius)
    local border = Util.Stroke(
        panel,
        config.BorderColor or self.Theme:Get("Border"),
        config.BorderTransparency or 0.42,
        config.BorderThickness or 1
    )

    Util.Gradient(
        panel,
        config.GradientTop or self.Theme:Get("CardTop"),
        config.GradientBottom or color,
        config.GradientRotation or 90,
        NumberSequence.new({
            NumberSequenceKeypoint.new(0, config.GradientTopAlpha or 0.72),
            NumberSequenceKeypoint.new(1, config.GradientBottomAlpha or 0.94),
        })
    )

    local shine = Util.Create("Frame", {
        Name = "GlassTopHighlight",
        Position = UDim2.fromOffset(1, 1),
        Size = UDim2.new(1, -4, 0, config.HighlightHeight or 2),
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        BackgroundTransparency = config.HighlightTransparency or 0.82,
        BorderSizePixel = 0,
        ZIndex = zIndex + 1,
    }, panel)
    Util.Corner(shine, radius)

    local innerEdge = Util.Create("Frame", {
        Name = "GlassInnerEdge",
        Position = UDim2.fromOffset(1, 1),
        Size = UDim2.new(1, -2, 1, -2),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ZIndex = zIndex + 2,
    }, panel)
    Util.Corner(innerEdge, math.max(1, radius - 1))
    local innerBorder = Util.Stroke(
        innerEdge,
        config.InnerBorderColor or Color3.fromRGB(190, 196, 255),
        config.InnerBorderTransparency or 0.94,
        0.75
    )

    panel:SetAttribute("CosmosGlass", true)
    panel:SetAttribute("CosmosBaseTransparency", transparency)
    panel:SetAttribute("CosmosGlassRadius", radius)
    if shadow then shadow.ZIndex = math.max(0, zIndex - 1) end
    self:_Remember(panel)

    return panel, {
        Border = border,
        Shine = shine,
        InnerBorder = innerBorder,
        Shadow = shadow,
    }
end

function Glass:Card(parent, title, configuration)
    local config = configuration or {}
    local card = self:Panel(parent, {
        Name = config.Name or "GlassCard",
        Size = config.Size or UDim2.new(1, 0, 0, 72),
        Radius = config.Radius or 10,
        Transparency = config.Transparency or self.Theme:Get("GlassCard"),
        Shadow = config.Shadow,
        LayoutOrder = config.LayoutOrder,
    })

    if title then
        Util.Label(card, title, 13, self.Theme:Get("Text"), self.Theme.Typography.Title, {
            Position = UDim2.fromOffset(14, 8),
            Size = UDim2.new(1, -28, 0, 19),
            ZIndex = 4,
        })
    end

    return card
end

function Glass:Pill(parent, text, configuration)
    local config = configuration or {}
    local pill = Util.Button(parent, "", {
        Size = config.Size or UDim2.fromOffset(100, 31),
        BackgroundColor3 = config.Background or self.Theme:Get("Surface2"),
        BackgroundTransparency = config.Transparency or 0.1,
        Text = "",
        TextSize = config.TextSize or 10,
        TextColor3 = config.TextColor or self.Theme:Get("Text"),
        LayoutOrder = config.LayoutOrder or 1,
    })

    Util.Corner(pill, 18)
    local stroke = Util.Stroke(
        pill,
        config.BorderColor or self.Theme:Get("Border"),
        config.BorderTransparency or 0.65
    )

    local content = Util.Create("Frame", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(10, 0),
        Size = UDim2.new(1, -20, 1, 0),
        ZIndex = pill.ZIndex + 1,
    }, pill)

    Util.Label(content, text or "", config.TextSize or 10,
        config.TextColor or self.Theme:Get("Text"), self.Theme.Typography.Medium, {
            Size = UDim2.fromScale(1, 1),
            TextXAlignment = config.Alignment or Enum.TextXAlignment.Center,
            TextTruncate = Enum.TextTruncate.AtEnd,
        })

    return pill, stroke, content
end

function Glass:ApplyHover(object, baseColor, hoverColor)
    if not object then return nil end
    local enter = object.MouseEnter:Connect(function()
        self.Motion:Create(object, {
            BackgroundColor3 = hoverColor or self.Theme:Get("Surface3"),
        }, 0.12)
    end)
    local leave = object.MouseLeave:Connect(function()
        self.Motion:Create(object, {
            BackgroundColor3 = baseColor or self.Theme:Get("Surface2"),
        }, 0.12)
    end)
    return {
        Disconnect = function()
            enter:Disconnect()
            leave:Disconnect()
        end,
    }
end

function Glass:Button(parent, configuration)
    local config = configuration or {}
    local button = Util.Button(parent, "", {
        BackgroundColor3 = config.Background or self.Theme:Get("Surface2"),
        BackgroundTransparency = config.Transparency or 0.08,
        Size = config.Size or UDim2.fromOffset(120, 34),
        Text = "",
        LayoutOrder = config.LayoutOrder or 1,
        ZIndex = config.ZIndex or 2,
    })

    Util.Corner(button, config.Radius or 8)
    local stroke = Util.Stroke(
        button,
        config.BorderColor or self.Theme:Get("Border"),
        config.BorderTransparency or 0.55
    )

    local title = Util.Label(button, config.Text or "Button", config.TextSize or 11,
        config.TextColor or self.Theme:Get("Text"), self.Theme.Typography.Medium, {
            Position = UDim2.fromOffset(10, 0),
            Size = UDim2.new(1, -20, 1, 0),
            TextXAlignment = Enum.TextXAlignment.Center,
            ZIndex = button.ZIndex + 1,
        })

    self:ApplyHover(button, config.Background or self.Theme:Get("Surface2"), config.HoverColor)
    return button, title, stroke
end

function Glass:AccentLine(parent, position, size, rotation)
    local line = Util.Create("Frame", {
        Position = position,
        Size = size,
        BackgroundColor3 = self.Theme:Get("Accent"),
        BackgroundTransparency = 0.12,
        BorderSizePixel = 0,
        Rotation = rotation or 0,
    }, parent)
    Util.Corner(line, 5)
    Util.Gradient(line, self.Theme:Get("Accent"), self.Theme:Get("Accent2"), 0)
    return line
end

function Glass:Specular(parent, size, radius, opacity)
    local specular = Util.Create("Frame", {
        Size = size,
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        BackgroundTransparency = opacity or 0.94,
        BorderSizePixel = 0,
    }, parent)
    Util.Corner(specular, radius or 10)
    Util.Gradient(specular, Color3.fromRGB(255, 255, 255), Color3.fromRGB(255, 255, 255), 90,
        NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.6),
            NumberSequenceKeypoint.new(1, 1),
        }))
    return specular
end

function Glass:SetOpacity(object, transparency, duration)
    if not object then return end
    if self.Motion then
        self.Motion:Create(object, {
            BackgroundTransparency = Util.Clamp(transparency, 0, 1),
        }, duration or 0.16)
    else
        object.BackgroundTransparency = Util.Clamp(transparency, 0, 1)
    end
end

function Glass:Destroy()
    table.clear(self.Objects)
end

return Glass
