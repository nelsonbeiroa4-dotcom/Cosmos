local Util = require("Core.Util")

local ControlBase = {}
ControlBase.__index = ControlBase

function ControlBase.new(section, kind, configuration, height)
    local self = setmetatable({}, ControlBase)

    self.Section = section
    self.Window = section.Window
    self.Context = section.Context
    self.Config = configuration or {}
    self.Kind = kind or "Control"
    self.Value = self.Config.Default
    self.Disabled = self.Config.Disabled == true
    self.Destroyed = false
    self.Connections = {}

    self.Frame = self.Context.Glass:Panel(section.Content, {
        Name = "Cosmos" .. self.Kind,
        Size = UDim2.new(1, 0, 0, height or 62),
        Radius = self.Config.Radius or 9,
        Transparency = self.Config.Transparency or self.Context.Theme:Get("GlassCard"),
        Shadow = self.Config.Shadow == true,
        LayoutOrder = section:NextOrder(),
        ZIndex = 10,
    })

    self.Frame.ClipsDescendants = false

    self.Title = Util.Label(self.Frame, self.Config.Name or self.Kind, 11,
        self.Context.Theme:Get("Text"), self.Context.Theme.Typography.Title, {
            Position = UDim2.fromOffset(13, 8),
            Size = UDim2.new(1, -155, 0, 19),
            TextTruncate = Enum.TextTruncate.AtEnd,
            ZIndex = 13,
        })

    self.Description = Util.Label(self.Frame, self.Config.Description or "", 9,
        self.Context.Theme:Get("Muted"), self.Context.Theme.Typography.Body, {
            Position = UDim2.fromOffset(13, 29),
            Size = UDim2.new(1, -155, 0, 17),
            TextTruncate = Enum.TextTruncate.AtEnd,
            ZIndex = 13,
        })

    self.ControlHolder = Util.Create("Frame", {
        Name = "ControlHolder",
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -12, 0.5, 0),
        Size = UDim2.fromOffset(self.Config.ControlWidth or 140, self.Config.ControlHeight or 36),
        BackgroundTransparency = 1,
        ZIndex = 14,
    }, self.Frame)

    if self.Disabled then
        self:SetDisabled(true)
    end

    return self
end

function ControlBase:Connect(signal, callback, key)
    if self.Destroyed then return nil end
    local connection = signal:Connect(callback)
    table.insert(self.Connections, connection)
    return connection
end

function ControlBase:Fire(value, metadata)
    if self.Destroyed or self.Disabled then return end

    if type(self.Config.Callback) == "function" then
        Util.Safe(self.Config.Callback, value, metadata, self)
    end

    if self.Window and self.Window.Events and self.Window.Events.ControlChanged then
        self.Window.Events.ControlChanged:Fire(self, value, metadata)
    end
end

function ControlBase:SetName(value)
    self.Config.Name = tostring(value)
    self.Title.Text = self.Config.Name
end

function ControlBase:SetDescription(value)
    self.Config.Description = tostring(value)
    self.Description.Text = self.Config.Description
end

function ControlBase:SetDisabled(disabled)
    self.Disabled = disabled == true
    self.Frame.BackgroundTransparency = self.Disabled and 0.42 or self.Context.Theme:Get("GlassCard")
    self.Title.TextTransparency = self.Disabled and 0.45 or 0
    self.Description.TextTransparency = self.Disabled and 0.55 or 0
    self.ControlHolder.Active = not self.Disabled
end

function ControlBase:SetVisible(visible)
    self.Frame.Visible = visible == true
end

function ControlBase:GetValue()
    return self.Value
end

function ControlBase:Destroy()
    if self.Destroyed then return end
    self.Destroyed = true

    for _, connection in ipairs(self.Connections) do
        Util.Disconnect(connection)
    end

    table.clear(self.Connections)
    Util.Destroy(self.Frame)
end

return ControlBase
