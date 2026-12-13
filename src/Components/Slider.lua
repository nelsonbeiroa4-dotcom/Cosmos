local Util = require("Core.Util")
local Base = require("Components.ControlBase")

local Slider = {}
Slider.__index = Slider

function Slider.new(section, configuration)
    local self = setmetatable({}, Slider)
    self.Base = Base.new(section, "Slider", configuration, 82)
    self.Frame = self.Base.Frame
    self.Context = self.Base.Context
    self.Config = self.Base.Config
    self.Destroyed = false

    self.Minimum = tonumber(self.Config.Min) or 0
    self.Maximum = tonumber(self.Config.Max) or 100
    self.Step = math.max(0.0001, tonumber(self.Config.Step) or 1)
    self.Precision = tonumber(self.Config.Precision) or (self.Step < 1 and 2 or 0)
    if self.Maximum < self.Minimum then
        self.Minimum, self.Maximum = self.Maximum, self.Minimum
    end

    self.Base.ControlHolder.Position = UDim2.fromOffset(13, 51)
    self.Base.ControlHolder.AnchorPoint = Vector2.zero
    self.Base.ControlHolder.Size = UDim2.new(1, -26, 0, 20)

    self.ValueLabel = Util.Label(self.Base.ControlHolder, "", 10,
        self.Context.Theme:Get("Accent2"), self.Context.Theme.Typography.Heading, {
            AnchorPoint = Vector2.new(1, 0),
            Position = UDim2.new(1, 0, 0, -42),
            Size = UDim2.fromOffset(88, 18),
            TextXAlignment = Enum.TextXAlignment.Right,
            ZIndex = 15,
        })

    self.Track = Util.Create("Frame", {
        Position = UDim2.fromOffset(0, 8),
        Size = UDim2.new(1, 0, 0, 5),
        BackgroundColor3 = self.Context.Theme:Get("Surface3"),
        BorderSizePixel = 0,
        ZIndex = 15,
    }, self.Base.ControlHolder)
    Util.Corner(self.Track, 4)

    self.Fill = Util.Create("Frame", {
        Size = UDim2.new(0, 0, 1, 0),
        BackgroundColor3 = self.Context.Theme:Get("Accent"),
        BorderSizePixel = 0,
        ZIndex = 16,
    }, self.Track)
    Util.Corner(self.Fill, 4)

    self.Knob = Util.Create("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0, 0, 0.5, 0),
        Size = UDim2.fromOffset(12, 12),
        BackgroundColor3 = self.Context.Theme:Get("Text"),
        BorderSizePixel = 0,
        ZIndex = 17,
    }, self.Track)
    Util.Corner(self.Knob, 6)
    Util.Stroke(self.Knob, self.Context.Theme:Get("Accent"), 0.15, 1.2)

    self.DragArea = Util.Button(self.Base.ControlHolder, "", {
        Position = UDim2.fromOffset(-6, 0),
        Size = UDim2.new(1, 12, 1, 0),
        BackgroundTransparency = 1,
        Text = "",
        ZIndex = 18,
    })

    local inputService = Util.Service("UserInputService")
    self.Dragging = false

    self.Base:Connect(self.DragArea.InputBegan, function(input)
        if Util.IsPrimaryInput(input) then
            self.Dragging = true
            self:_SetFromPosition(input.Position.X)
        end
    end)

    self.Base:Connect(inputService.InputChanged, function(input)
        if self.Dragging and Util.IsMovementInput(input) then
            self:_SetFromPosition(input.Position.X)
        end
    end)

    self.Base:Connect(inputService.InputEnded, function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            self.Dragging = false
        end
    end)

    self:SetValue(tonumber(self.Config.Default) or self.Minimum, true)
    return self
end

function Slider:_Normalize(value)
    local clamped = Util.Clamp(tonumber(value) or self.Minimum, self.Minimum, self.Maximum)
    if self.Config.Snap ~= false then
        clamped = self.Minimum + math.floor(((clamped - self.Minimum) / self.Step) + 0.5) * self.Step
    end
    return Util.Clamp(clamped, self.Minimum, self.Maximum)
end

function Slider:_Ratio()
    if self.Maximum == self.Minimum then return 0 end
    return (self.Value - self.Minimum) / (self.Maximum - self.Minimum)
end

function Slider:_SetFromPosition(x)
    local left = self.Track.AbsolutePosition.X
    local width = math.max(1, self.Track.AbsoluteSize.X)
    local ratio = Util.Clamp((x - left) / width, 0, 1)
    self:SetValue(self.Minimum + (self.Maximum - self.Minimum) * ratio)
end

function Slider:SetValue(value, silent)
    if self.Destroyed then return end
    self.Value = self:_Normalize(value)
    local ratio = self:_Ratio()
    self.ValueLabel.Text = Util.FormatNumber(self.Value, self.Precision) .. tostring(self.Config.Suffix or "")

    self.Context.Motion:Create(self.Fill, {
        Size = UDim2.new(ratio, 0, 1, 0),
    }, 0.08)
    self.Context.Motion:Create(self.Knob, {
        Position = UDim2.new(ratio, 0, 0.5, 0),
    }, 0.08)

    if not silent then self.Base:Fire(self.Value) end
end

function Slider:GetValue()
    return self.Value
end

function Slider:SetMin(value)
    self.Minimum = tonumber(value) or self.Minimum
    if self.Maximum < self.Minimum then self.Maximum = self.Minimum end
    self:SetValue(self.Value, true)
end

function Slider:SetMax(value)
    self.Maximum = tonumber(value) or self.Maximum
    if self.Minimum > self.Maximum then self.Minimum = self.Maximum end
    self:SetValue(self.Value, true)
end

function Slider:SetRange(minimum, maximum)
    self.Minimum = tonumber(minimum) or self.Minimum
    self.Maximum = tonumber(maximum) or self.Maximum
    if self.Maximum < self.Minimum then
        self.Minimum, self.Maximum = self.Maximum, self.Minimum
    end
    self:SetValue(self.Value, true)
end

function Slider:RefreshTheme()
    self.Track.BackgroundColor3 = self.Context.Theme:Get("Surface3")
    self.Fill.BackgroundColor3 = self.Context.Theme:Get("Accent")
    self.Knob.BackgroundColor3 = self.Context.Theme:Get("Text")
end

function Slider:SetDisabled(disabled)
    self.Base:SetDisabled(disabled)
    self.DragArea.Active = not disabled
    if disabled then self.Dragging = false end
end

function Slider:Destroy()
    if self.Destroyed then return end
    self.Destroyed = true
    self.Base:Destroy()
end

return Slider
