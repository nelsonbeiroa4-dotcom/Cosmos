local Util = require("Core.Util")
local Base = require("Components.ControlBase")

local Toggle = {}
Toggle.__index = Toggle

function Toggle.new(section, configuration)
    local self = setmetatable({}, Toggle)
    self.Base = Base.new(section, "Toggle", configuration, 62)
    self.Frame = self.Base.Frame
    self.Context = self.Base.Context
    self.Config = self.Base.Config
    self.Value = self.Config.Default == true
    self.Destroyed = false

    self.Track = Util.Create("Frame", {
        Size = UDim2.fromOffset(42, 23),
        BackgroundColor3 = self.Context.Theme:Get("Surface3"),
        BorderSizePixel = 0,
        ZIndex = 15,
    }, self.Base.ControlHolder)
    Util.Corner(self.Track, 12)

    self.TrackBorder = Util.Stroke(self.Track, self.Context.Theme:Get("Border"), 0.5)

    self.Knob = Util.Create("Frame", {
        Position = UDim2.fromOffset(3, 3),
        Size = UDim2.fromOffset(17, 17),
        BackgroundColor3 = self.Context.Theme:Get("Muted"),
        BorderSizePixel = 0,
        ZIndex = 16,
    }, self.Track)
    Util.Corner(self.Knob, 9)

    self.ClickArea = Util.Button(self.Base.ControlHolder, "", {
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        Text = "",
        ZIndex = 17,
    })

    self.Base:Connect(self.ClickArea.MouseButton1Click, function()
        self:SetValue(not self.Value)
    end)

    self:SetValue(self.Value, true)
    return self
end

function Toggle:SetValue(value, silent)
    if self.Destroyed then return end
    self.Value = value == true

    self.Context.Motion:Create(self.Track, {
        BackgroundColor3 = self.Value
            and self.Context.Theme:Get("Accent")
            or self.Context.Theme:Get("Surface3"),
    }, 0.14)

    self.Context.Motion:Create(self.Knob, {
        Position = self.Value
            and UDim2.new(1, -20, 0, 3)
            or UDim2.fromOffset(3, 3),
        BackgroundColor3 = self.Value
            and Color3.new(1, 1, 1)
            or self.Context.Theme:Get("Muted"),
    }, 0.14)

    if not silent then self.Base:Fire(self.Value) end
end

function Toggle:GetValue()
    return self.Value
end

function Toggle:SetDisabled(disabled)
    self.Base:SetDisabled(disabled)
    self.ClickArea.Active = not disabled
end

function Toggle:RefreshTheme()
    self.TrackBorder.Color = self.Context.Theme:Get("Border")
    self.Track.BackgroundColor3 = self.Value
        and self.Context.Theme:Get("Accent")
        or self.Context.Theme:Get("Surface3")
    self.Knob.BackgroundColor3 = self.Value and Color3.new(1, 1, 1) or self.Context.Theme:Get("Muted")
end

function Toggle:Destroy()
    if self.Destroyed then return end
    self.Destroyed = true
    self.Base:Destroy()
end

return Toggle
