local Util = require("Core.Util")
local Base = require("Components.ControlBase")

local ButtonGroup = {}
ButtonGroup.__index = ButtonGroup

function ButtonGroup.new(section, configuration)
    local config = configuration or {}
    local self = setmetatable({}, ButtonGroup)
    self.Base = Base.new(section, "ButtonGroup", config, config.Height or 72)
    self.Frame = self.Base.Frame
    self.Context = self.Base.Context
    self.Config = config
    self.Options = config.Options or {}
    self.Value = config.Default
    self.Buttons = {}
    self.Destroyed = false

    self.Base.ControlHolder.Position = UDim2.fromOffset(12, 36)
    self.Base.ControlHolder.AnchorPoint = Vector2.zero
    self.Base.ControlHolder.Size = UDim2.new(1, -24, 0, 27)

    self.Layout = Util.List(self.Base.ControlHolder, {
        FillDirection = Enum.FillDirection.Horizontal,
        HorizontalAlignment = Enum.HorizontalAlignment.Left,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        Padding = UDim.new(0, 6),
    })

    for index, option in ipairs(self.Options) do self:_AddOption(option, index) end
    self:SetValue(self.Value, true)
    return self
end

function ButtonGroup:_Option(option)
    if type(option) == "table" then
        return option.Value, tostring(option.Name or option.Label or option.Value)
    end
    return option, tostring(option)
end

function ButtonGroup:_AddOption(option, index)
    local value, caption = self:_Option(option)
    local count = math.max(1, #self.Options)
    local button = Util.Button(self.Base.ControlHolder, caption, {
        Size = UDim2.new(1 / count, -6, 1, 0),
        BackgroundColor3 = self.Context.Theme:Get("Surface2"),
        BackgroundTransparency = 0.2,
        TextColor3 = self.Context.Theme:Get("Muted"),
        TextSize = 9,
        Font = self.Context.Theme.Typography.Medium,
        LayoutOrder = index,
        ZIndex = 15,
    })

    Util.Corner(button, 7)
    Util.Stroke(button, self.Context.Theme:Get("Border"), 0.7)
    self.Base:Connect(button.MouseButton1Click, function() self:SetValue(value) end)

    table.insert(self.Buttons, {Value = value, Button = button, Label = caption})
end

function ButtonGroup:SetValue(value, silent)
    self.Value = value

    for _, record in ipairs(self.Buttons) do
        local active = record.Value == value
        record.Button.BackgroundTransparency = active and 0 or 0.2
        record.Button.BackgroundColor3 = active
            and self.Context.Theme:Get("AccentDark")
            or self.Context.Theme:Get("Surface2")
        record.Button.TextColor3 = active
            and self.Context.Theme:Get("Text")
            or self.Context.Theme:Get("Muted")
    end

    if not silent then self.Base:Fire(value) end
end

function ButtonGroup:GetValue()
    return self.Value
end

function ButtonGroup:RefreshTheme()
    self:SetValue(self.Value, true)
end

function ButtonGroup:Destroy()
    if self.Destroyed then return end
    self.Destroyed = true
    self.Base:Destroy()
end

return ButtonGroup
