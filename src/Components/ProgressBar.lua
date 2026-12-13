local Util = require("Core.Util")
local Base = require("Components.ControlBase")

local ProgressBar = {}
ProgressBar.__index = ProgressBar

function ProgressBar.new(section, configuration)
    local config = configuration or {}
    local self = setmetatable({}, ProgressBar)
    self.Base = Base.new(section, "ProgressBar", config, 68)
    self.Frame = self.Base.Frame
    self.Context = self.Base.Context
    self.Config = config
    self.Value = tonumber(config.Default) or tonumber(config.Min) or 0
    self.Minimum = tonumber(config.Min) or 0
    self.Maximum = tonumber(config.Max) or 100
    self.Destroyed = false

    self.Base.ControlHolder.Position = UDim2.fromOffset(13, 48)
    self.Base.ControlHolder.AnchorPoint = Vector2.zero
    self.Base.ControlHolder.Size = UDim2.new(1, -26, 0, 12)

    self.Track = Util.Create("Frame", {
        Size = UDim2.new(1, 0, 0, 6),
        BackgroundColor3 = self.Context.Theme:Get("Surface3"),
        BorderSizePixel = 0,
        ZIndex = 15,
    }, self.Base.ControlHolder)
    Util.Corner(self.Track, 4)

    self.Fill = Util.Create("Frame", {
        Size = UDim2.new(0, 0, 1, 0),
        BackgroundColor3 = config.Color or self.Context.Theme:Get("Accent"),
        BorderSizePixel = 0,
        ZIndex = 16,
    }, self.Track)
    Util.Corner(self.Fill, 4)

    self.ValueLabel = Util.Label(self.Frame, "", 9, self.Context.Theme:Get("Muted"),
        self.Context.Theme.Typography.Mono, {
            AnchorPoint = Vector2.new(1, 0),
            Position = UDim2.new(1, -13, 0, 9),
            Size = UDim2.fromOffset(80, 16),
            TextXAlignment = Enum.TextXAlignment.Right,
            ZIndex = 15,
        })

    self:SetValue(self.Value, true)
    return self
end

function ProgressBar:SetValue(value, silent)
    self.Value = Util.Clamp(tonumber(value) or self.Minimum, self.Minimum, self.Maximum)
    local ratio = self.Maximum == self.Minimum and 0
        or (self.Value - self.Minimum) / (self.Maximum - self.Minimum)

    self.Context.Motion:Create(self.Fill, {Size = UDim2.new(ratio, 0, 1, 0)}, 0.12)
    self.ValueLabel.Text = Util.FormatNumber(ratio * 100, 0) .. "%"

    if not silent then self.Base:Fire(self.Value) end
end

function ProgressBar:GetValue()
    return self.Value
end

function ProgressBar:RefreshTheme()
    self.Track.BackgroundColor3 = self.Context.Theme:Get("Surface3")
    self.Fill.BackgroundColor3 = self.Config.Color or self.Context.Theme:Get("Accent")
end

function ProgressBar:Destroy()
    if self.Destroyed then return end
    self.Destroyed = true
    self.Base:Destroy()
end

return ProgressBar
