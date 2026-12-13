local Util = require("Core.Util")
local Base = require("Components.ControlBase")

local TextArea = {}
TextArea.__index = TextArea

function TextArea.new(section, configuration)
    local self = setmetatable({}, TextArea)
    self.Base = Base.new(section, "TextArea", configuration, configuration and configuration.Height or 122)
    self.Frame = self.Base.Frame
    self.Context = self.Base.Context
    self.Config = self.Base.Config
    self.Value = tostring(self.Config.Default or "")
    self.Destroyed = false

    self.Base.ControlHolder.Position = UDim2.fromOffset(12, 37)
    self.Base.ControlHolder.AnchorPoint = Vector2.zero
    self.Base.ControlHolder.Size = UDim2.new(1, -24, 0, self.Config.InputHeight or 72)

    self.Box = Util.Create("TextBox", {
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = self.Context.Theme:Get("Surface2"),
        BackgroundTransparency = 0.08,
        BorderSizePixel = 0,
        ClearTextOnFocus = false,
        MultiLine = true,
        TextWrapped = true,
        Text = self.Value,
        PlaceholderText = self.Config.Placeholder or "Write something...",
        PlaceholderColor3 = self.Context.Theme:Get("Muted"),
        TextColor3 = self.Context.Theme:Get("Text"),
        TextSize = self.Config.TextSize or 10,
        Font = self.Context.Theme.Typography.Body,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Top,
        ZIndex = 15,
    }, self.Base.ControlHolder)

    Util.Corner(self.Box, 7)
    self.Border = Util.Stroke(self.Box, self.Context.Theme:Get("Border"), 0.5)
    Util.Padding(self.Box, 9, 9, 8, 8)

    self.Base:Connect(self.Box.FocusLost, function()
        self.Value = self.Box.Text
        self.Base:Fire(self.Value)
    end)

    self.Base:Connect(self.Box:GetPropertyChangedSignal("Text"), function()
        local maximum = tonumber(self.Config.MaxLength)
        if maximum and #self.Box.Text > maximum then
            self.Box.Text = string.sub(self.Box.Text, 1, maximum)
        end
    end)

    return self
end

function TextArea:SetValue(value, silent)
    self.Value = tostring(value or "")
    self.Box.Text = self.Value
    if not silent then self.Base:Fire(self.Value) end
end

function TextArea:GetValue()
    return self.Value
end

function TextArea:Focus()
    self.Box:CaptureFocus()
end

function TextArea:RefreshTheme()
    self.Box.TextColor3 = self.Context.Theme:Get("Text")
    self.Box.BackgroundColor3 = self.Context.Theme:Get("Surface2")
    self.Border.Color = self.Context.Theme:Get("Border")
end

function TextArea:Destroy()
    if self.Destroyed then return end
    self.Destroyed = true
    self.Base:Destroy()
end

return TextArea
