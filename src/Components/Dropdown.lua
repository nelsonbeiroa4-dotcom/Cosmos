local Util = require("Core.Util")
local Base = require("Components.ControlBase")

local Dropdown = {}
Dropdown.__index = Dropdown

function Dropdown.new(section, configuration)
    local self = setmetatable({}, Dropdown)
    self.Base = Base.new(section, "Dropdown", configuration, 68)
    self.Frame = self.Base.Frame
    self.Context = self.Base.Context
    self.Config = self.Base.Config
    self.Options = self.Config.Options or {}
    self.Value = self.Config.Default
    self.Destroyed = false

    self.Base.ControlHolder.Size = UDim2.fromOffset(self.Config.Width or 150, 33)

    self.Button = Util.Button(self.Base.ControlHolder, "", {
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = self.Context.Theme:Get("Surface2"),
        BackgroundTransparency = 0.1,
        Text = "",
        ZIndex = 15,
    })
    Util.Corner(self.Button, 7)
    self.Border = Util.Stroke(self.Button, self.Context.Theme:Get("Border"), 0.48)

    self.Selected = Util.Label(self.Button, self:_LabelFor(self.Value), 9,
        self.Context.Theme:Get("Text"), self.Context.Theme.Typography.Medium, {
            Position = UDim2.fromOffset(10, 0),
            Size = UDim2.new(1, -34, 1, 0),
            TextTruncate = Enum.TextTruncate.AtEnd,
            ZIndex = 16,
        })

    self.Chevron = self.Context.Icon:Create(self.Button, "chevron-down", 13,
        self.Context.Theme:Get("Muted"), {
            Position = UDim2.new(1, -22, 0, 10),
            ZIndex = 16,
        })

    self.Base:Connect(self.Button.MouseButton1Click, function()
        if not self.Base.Disabled then self:Open() end
    end)

    self:SetValue(self.Value, true)
    return self
end

function Dropdown:_Option(option)
    if type(option) == "table" then
        return option.Value, tostring(option.Name or option.Label or option.Value)
    end
    return option, tostring(option)
end

function Dropdown:_LabelFor(value)
    if value == nil then return self.Config.Placeholder or "Select option" end
    for _, option in ipairs(self.Options) do
        local optionValue, optionLabel = self:_Option(option)
        if optionValue == value then return optionLabel end
    end
    return tostring(value)
end

function Dropdown:Open()
    if self.Destroyed then return end
    local options = {}

    for _, option in ipairs(self.Options) do
        local value, caption = self:_Option(option)
        table.insert(options, {Value = value, Name = caption, Source = option})
    end

    self.Window.Popup:OpenList(self.Button, options, {
        Width = self.Button.AbsoluteSize.X,
        MaxHeight = self.Config.MaxHeight or 220,
        Callback = function(value)
            self:SetValue(value)
        end,
    })
end

function Dropdown:SetValue(value, silent)
    if self.Destroyed then return end
    self.Value = value
    self.Selected.Text = self:_LabelFor(value)
    if not silent then self.Base:Fire(value) end
end

function Dropdown:GetValue()
    return self.Value
end

function Dropdown:SetOptions(options)
    self.Options = options or {}
    self.Config.Options = self.Options
    self.Selected.Text = self:_LabelFor(self.Value)
end

function Dropdown:RefreshTheme()
    self.Selected.TextColor3 = self.Context.Theme:Get("Text")
    self.Border.Color = self.Context.Theme:Get("Border")
end

function Dropdown:SetDisabled(disabled)
    self.Base:SetDisabled(disabled)
    self.Button.Active = not disabled
end

function Dropdown:Destroy()
    if self.Destroyed then return end
    self.Destroyed = true
    if self.Chevron then self.Chevron:Destroy() end
    self.Base:Destroy()
end

return Dropdown
