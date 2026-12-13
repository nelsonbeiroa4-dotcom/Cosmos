local Util = require("Core.Util")
local Base = require("Components.ControlBase")

local Input = {}
Input.__index = Input

function Input.new(section, configuration)
    local self = setmetatable({}, Input)
    self.Base = Base.new(section, "Input", configuration, 68)
    self.Frame = self.Base.Frame
    self.Context = self.Base.Context
    self.Config = self.Base.Config
    self.Value = tostring(self.Config.Default or "")
    self.Destroyed = false

    self.Base.ControlHolder.Size = UDim2.fromOffset(self.Config.Width or 158, 33)

    self.Box = Util.Create("TextBox", {
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = self.Context.Theme:Get("Surface2"),
        BackgroundTransparency = 0.08,
        BorderSizePixel = 0,
        ClearTextOnFocus = false,
        Text = self.Value,
        PlaceholderText = self.Config.Placeholder or "Type here...",
        PlaceholderColor3 = self.Context.Theme:Get("Muted2"),
        TextColor3 = self.Context.Theme:Get("Text"),
        TextSize = self.Config.TextSize or 10,
        Font = self.Context.Theme.Typography.Body,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        ZIndex = 15,
    }, self.Base.ControlHolder)

    Util.Corner(self.Box, 7)
    self.Border = Util.Stroke(self.Box, self.Context.Theme:Get("Border"), 0.5)
    Util.Padding(self.Box, 9, 9, 0, 0)

    self.Base:Connect(self.Box.Focused, function()
        self.Context.Motion:Create(self.Border, {
            Transparency = 0.05,
            Color = self.Context.Theme:Get("Accent"),
        }, 0.12)
    end)

    self.Base:Connect(self.Box.FocusLost, function(enterPressed)
        self:_Submit(enterPressed)
        self.Context.Motion:Create(self.Border, {
            Transparency = 0.5,
            Color = self.Context.Theme:Get("Border"),
        }, 0.12)
    end)

    self.Base:Connect(self.Box:GetPropertyChangedSignal("Text"), function()
        self:_ValidateLive()
    end)

    return self
end

function Input:_ValidateLive()
    local maximum = tonumber(self.Config.MaxLength)
    if maximum and #self.Box.Text > maximum then
        self.Box.Text = string.sub(self.Box.Text, 1, maximum)
    end
end

function Input:_Validate(value)
    if self.Config.Numeric then
        local numeric = tonumber(value)
        if numeric == nil then return false, nil, "Value must be numeric." end
        if self.Config.Min ~= nil then numeric = math.max(numeric, tonumber(self.Config.Min)) end
        if self.Config.Max ~= nil then numeric = math.min(numeric, tonumber(self.Config.Max)) end
        return true, numeric
    end

    if type(self.Config.Validate) == "function" then
        local ok, valid, normalized, message = pcall(self.Config.Validate, value)
        if not ok then return false, nil, tostring(valid) end
        if valid == false then return false, nil, message or "Invalid value." end
        return true, normalized or value
    end

    if self.Config.Pattern and not string.match(value, self.Config.Pattern) then
        return false, nil, self.Config.ValidationMessage or "Invalid format."
    end

    return true, value
end

function Input:_Submit(enterPressed)
    local valid, normalized, message = self:_Validate(self.Box.Text)

    if not valid then
        self.Box.Text = tostring(self.Value or "")
        self.Context.Motion:Shake(self.Box, 3, 0.2)

        if message then
            self.Window:Notify({
                Title = "Invalid input",
                Content = message,
                Icon = "alert-circle",
                Duration = 2.4,
                Color = self.Context.Theme:Get("Danger"),
            })
        end

        return false
    end

    self.Value = normalized
    self.Box.Text = tostring(normalized)

    if self.Config.FireOnEnterOnly and not enterPressed then return true end

    self.Base:Fire(normalized, {EnterPressed = enterPressed == true})
    return true
end

function Input:SetValue(value, silent)
    self.Value = value
    self.Box.Text = tostring(value or "")
    if not silent then self.Base:Fire(value) end
end

function Input:GetValue()
    return self.Value
end

function Input:Focus()
    self.Box:CaptureFocus()
end

function Input:ReleaseFocus()
    self.Box:ReleaseFocus()
end

function Input:RefreshTheme()
    self.Box.TextColor3 = self.Context.Theme:Get("Text")
    self.Box.BackgroundColor3 = self.Context.Theme:Get("Surface2")
    self.Border.Color = self.Context.Theme:Get("Border")
end

function Input:SetDisabled(disabled)
    self.Base:SetDisabled(disabled)
    self.Box.Active = not disabled
    self.Box.TextEditable = not disabled
end

function Input:Destroy()
    if self.Destroyed then return end
    self.Destroyed = true
    self.Base:Destroy()
end

return Input
