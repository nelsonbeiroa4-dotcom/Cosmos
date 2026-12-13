local Util = require("Core.Util")

local Dialog = {}
Dialog.__index = Dialog

function Dialog.new(window, context)
    return setmetatable({
        Window = window,
        Context = context,
        Current = nil,
        Queue = {},
        Busy = false,
    }, Dialog)
end

function Dialog:_Build(configuration)
    local config = configuration or {}
    local screen = self.Window.Gui

    local overlay = Util.Create("Frame", {
        Name = "CosmosDialogOverlay",
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = Color3.fromRGB(2, 4, 8),
        BackgroundTransparency = 0.42,
        BorderSizePixel = 0,
        ZIndex = 1500,
        Active = true,
    }, screen)

    local panelWidth = math.min(config.Width or 390, Util.GetViewport().X - 40)
    local panel = self.Context.Glass:Panel(overlay, {
        Name = "CosmosDialog",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(panelWidth, 170),
        Radius = 13,
        Transparency = self.Context.Theme:Get("GlassStrong"),
        ShadowTransparency = 0.25,
        ZIndex = 1501,
    })

    panel.AnchorPoint = Vector2.new(0.5, 0.5)
    panel.Position = UDim2.fromScale(0.5, 0.5)

    local icon = self.Context.Icon:Create(panel, config.Icon or "circle-help", 24,
        config.IconColor or self.Context.Theme:Get("Accent"), {
            Position = UDim2.fromOffset(18, 17),
            ZIndex = 1503,
        })

    local title = Util.Label(panel, config.Title or "Confirm action", 15,
        self.Context.Theme:Get("Text"), self.Context.Theme.Typography.Heading, {
            Position = UDim2.fromOffset(52, 14),
            Size = UDim2.new(1, -72, 0, 25),
            ZIndex = 1503,
        })

    local body = Util.Label(panel, config.Content or "", 11,
        self.Context.Theme:Get("Muted"), self.Context.Theme.Typography.Body, {
            Position = UDim2.fromOffset(18, 52),
            Size = UDim2.new(1, -36, 0, 40),
            TextWrapped = true,
            TextYAlignment = Enum.TextYAlignment.Top,
            ZIndex = 1503,
        })

    local bodySize = Util.MeasureText(body.Text, body.TextSize, body.Font, panelWidth - 36)
    local bodyHeight = math.max(20, bodySize.Y + 4)
    body.Size = UDim2.new(1, -36, 0, bodyHeight)

    local buttonsY = 52 + bodyHeight + 20
    local buttons = config.Buttons or {
        {Name = "Cancel", Value = false, Style = "Secondary"},
        {Name = "Continue", Value = true, Style = "Accent"},
    }

    local panelHeight = buttonsY + 45
    panel.Size = UDim2.fromOffset(panelWidth, panelHeight)

    local result = {
        Overlay = overlay,
        Panel = panel,
        Title = title,
        Body = body,
        Icon = icon,
        Buttons = {},
        Configuration = config,
        Closed = false,
    }

    for index, buttonConfig in ipairs(buttons) do
        local item = buttonConfig
        local width = math.max(88, (panelWidth - 48 - (#buttons - 1) * 8) / #buttons)

        local button = Util.Button(panel, item.Name or "OK", {
            Position = UDim2.new(0, 18 + (index - 1) * (width + 8), 0, buttonsY),
            Size = UDim2.fromOffset(width, 32),
            BackgroundColor3 = item.Style == "Accent"
                and self.Context.Theme:Get("AccentDark")
                or self.Context.Theme:Get("Surface2"),
            TextColor3 = self.Context.Theme:Get("Text"),
            TextSize = 10,
            Font = self.Context.Theme.Typography.Medium,
            ZIndex = 1504,
        })

        Util.Corner(button, 8)
        if item.Style == "Accent" then
            Util.Stroke(button, self.Context.Theme:Get("Accent"), 0.35)
        end

        button.MouseButton1Click:Connect(function()
            self:Close(item.Value, item)
        end)

        table.insert(result.Buttons, button)
    end

    overlay.InputBegan:Connect(function(input)
        if input.UserInputType ~= Enum.UserInputType.MouseButton1 or config.Modal then return end
        local position = input.Position
        local p = panel.AbsolutePosition
        local size = panel.AbsoluteSize
        local inside = position.X >= p.X and position.X <= p.X + size.X
            and position.Y >= p.Y and position.Y <= p.Y + size.Y
        if not inside then self:Close(nil, nil, true) end
    end)

    self.Current = result
    self.Context.Motion:Scale(panel, 1, 0.18)
    self.Context.Blur:Enable()
    return result
end

function Dialog:Show(configuration)
    if self.Current then
        table.insert(self.Queue, configuration)
        return nil
    end

    self.Busy = true
    return self:_Build(configuration)
end

function Dialog:Confirm(title, content, callback)
    return self:Show({
        Title = title,
        Content = content,
        Buttons = {
            {Name = "Cancel", Value = false, Style = "Secondary"},
            {Name = "Continue", Value = true, Style = "Accent"},
        },
        Callback = callback,
    })
end

function Dialog:Prompt(configuration)
    return self:Show(configuration)
end

function Dialog:Close(value, buttonConfiguration, outside)
    local current = self.Current
    if not current or current.Closed then return end

    current.Closed = true
    self.Current = nil
    self.Busy = false

    if type(current.Configuration.Callback) == "function" then
        Util.Safe(current.Configuration.Callback, value, buttonConfiguration, outside == true)
    end

    if current.Icon then current.Icon:Destroy() end
    self.Context.Motion:Scale(current.Panel, 0.93, 0.1)
    self.Context.Motion:FadeOut(current.Overlay, 0.1)

    task.delay(0.12, function()
        Util.Destroy(current.Overlay)
    end)

    self.Context.Blur:Disable()

    if #self.Queue > 0 then
        local nextDialog = table.remove(self.Queue, 1)
        task.delay(0.14, function()
            self:Show(nextDialog)
        end)
    end
end

function Dialog:Destroy()
    if self.Current then self:Close(nil, nil, true) end
    table.clear(self.Queue)
end

return Dialog
