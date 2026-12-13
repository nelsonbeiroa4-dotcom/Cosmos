local Util = require("Core.Util")

local Notifications = {}
Notifications.__index = Notifications

function Notifications.new(window, context, parent)
    local self = setmetatable({
        Window = window,
        Context = context,
        Items = {},
        Counter = 0,
        Maximum = 5,
    }, Notifications)

    self.Container = Util.Create("Frame", {
        Name = "CosmosNotifications",
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -18, 0, 72),
        Size = UDim2.fromOffset(310, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        ZIndex = 1000,
    }, parent)

    Util.List(self.Container, {
        Padding = UDim.new(0, 9),
        HorizontalAlignment = Enum.HorizontalAlignment.Right,
    })

    return self
end

function Notifications:Push(configuration)
    local config = configuration or {}
    if #self.Items >= self.Maximum then
        self:Dismiss(self.Items[1], true)
    end

    self.Counter = self.Counter + 1
    local accent = config.Color or self.Context.Theme:Get("Accent")
    local duration = math.max(1, tonumber(config.Duration) or 3.5)

    local card = self.Context.Glass:Panel(self.Container, {
        Name = "CosmosToast",
        Size = UDim2.fromOffset(300, config.Height or 78),
        Radius = 10,
        Transparency = self.Context.Theme:Get("GlassStrong"),
        BorderTransparency = 0.3,
        ShadowTransparency = 0.45,
        ZIndex = 1001,
        LayoutOrder = self.Counter,
    })

    card.BackgroundTransparency = 1

    local accentBar = Util.Create("Frame", {
        Position = UDim2.fromOffset(0, 9),
        Size = UDim2.fromOffset(3, 60),
        BackgroundColor3 = accent,
        BorderSizePixel = 0,
        ZIndex = 1003,
    }, card)

    Util.Corner(accentBar, 2)

    local icon = self.Context.Icon:Create(card, config.Icon or "info", 18, accent, {
        Position = UDim2.fromOffset(14, 12),
        ZIndex = 1004,
    })

    local title = Util.Label(card, config.Title or "Cosmos", 12,
        self.Context.Theme:Get("Text"), self.Context.Theme.Typography.Title, {
            Position = UDim2.fromOffset(40, 9),
            Size = UDim2.new(1, -82, 0, 20),
            ZIndex = 1004,
            TextTruncate = Enum.TextTruncate.AtEnd,
        })

    local content = Util.Label(card, config.Content or "", 10,
        self.Context.Theme:Get("Muted"), self.Context.Theme.Typography.Body, {
            Position = UDim2.fromOffset(40, 31),
            Size = UDim2.new(1, -54, 0, 28),
            TextWrapped = true,
            TextYAlignment = Enum.TextYAlignment.Top,
            ZIndex = 1004,
        })

    local close = Util.Button(card, "", {
        Position = UDim2.new(1, -29, 0, 7),
        Size = UDim2.fromOffset(22, 22),
        BackgroundTransparency = 1,
        Text = "",
        ZIndex = 1005,
    })

    self.Context.Icon:Create(close, "x", 12, self.Context.Theme:Get("Muted"), {
        Position = UDim2.fromOffset(5, 5),
        ZIndex = 1006,
    })

    local progressBackground = Util.Create("Frame", {
        Position = UDim2.new(0, 40, 1, -6),
        Size = UDim2.new(1, -54, 0, 2),
        BackgroundColor3 = self.Context.Theme:Get("Border"),
        BackgroundTransparency = 0.45,
        BorderSizePixel = 0,
        ZIndex = 1004,
    }, card)

    Util.Corner(progressBackground, 2)

    local progress = Util.Create("Frame", {
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = accent,
        BorderSizePixel = 0,
        ZIndex = 1005,
    }, progressBackground)

    Util.Corner(progress, 2)

    local record = {
        Frame = card,
        Title = title,
        Content = content,
        Progress = progress,
        Icon = icon,
        Duration = duration,
        Dismissed = false,
        Paused = false,
    }

    table.insert(self.Items, record)

    card.MouseEnter:Connect(function()
        record.Paused = true
    end)

    card.MouseLeave:Connect(function()
        record.Paused = false
    end)

    close.MouseButton1Click:Connect(function()
        self:Dismiss(record)
    end)

    self.Context.Motion:Scale(card, 1, 0.2)

    task.spawn(function()
        local remaining = duration

        while remaining > 0 and card.Parent and not record.Dismissed do
            if not record.Paused then
                remaining = remaining - task.wait(0.04)
                progress.Size = UDim2.new(math.max(0, remaining / duration), 0, 1, 0)
            else
                task.wait(0.04)
            end
        end

        if card.Parent and not record.Dismissed then
            self:Dismiss(record)
        end
    end)

    if type(config.Action) == "table" and type(config.Action.Callback) == "function" then
        local action = Util.Button(card, config.Action.Name or "OPEN", {
            AnchorPoint = Vector2.new(1, 1),
            Position = UDim2.new(1, -14, 1, -10),
            Size = UDim2.fromOffset(72, 22),
            BackgroundColor3 = self.Context.Theme:Get("Surface3"),
            TextColor3 = self.Context.Theme:Get("Text"),
            TextSize = 9,
            ZIndex = 1006,
        })

        Util.Corner(action, 6)
        action.MouseButton1Click:Connect(function()
            Util.Safe(config.Action.Callback, record)
            self:Dismiss(record)
        end)
    end

    return record
end

function Notifications:Dismiss(record, instant)
    if not record or record.Dismissed then return end
    record.Dismissed = true

    for index = #self.Items, 1, -1 do
        if self.Items[index] == record then
            table.remove(self.Items, index)
            break
        end
    end

    if instant then
        if record.Icon then record.Icon:Destroy() end
        Util.Destroy(record.Frame)
        return
    end

    self.Context.Motion:Scale(record.Frame, 0.9, 0.12)
    self.Context.Motion:FadeOut(record.Frame, 0.12)

    task.delay(0.14, function()
        if record.Icon then record.Icon:Destroy() end
        Util.Destroy(record.Frame)
    end)
end

function Notifications:Clear()
    local copy = table.clone(self.Items)
    for _, record in ipairs(copy) do self:Dismiss(record, true) end
end

function Notifications:Destroy()
    self:Clear()
    Util.Destroy(self.Container)
end

return Notifications
