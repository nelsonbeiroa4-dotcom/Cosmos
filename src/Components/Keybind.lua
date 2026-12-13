local Util = require("Core.Util")
local Base = require("Components.ControlBase")

local Keybind = {}
Keybind.__index = Keybind

function Keybind.new(section, configuration)
    local self = setmetatable({}, Keybind)
    self.Base = Base.new(section, "Keybind", configuration, 64)
    self.Frame = self.Base.Frame
    self.Context = self.Base.Context
    self.Config = self.Base.Config
    self.Value = self.Config.Default or Enum.KeyCode.RightShift
    self.Listening = false
    self.Destroyed = false
    self.InputService = Util.Service("UserInputService")

    self.Base.ControlHolder.Size = UDim2.fromOffset(106, 31)

    self.Button = Util.Button(self.Base.ControlHolder, "", {
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = self.Context.Theme:Get("Surface2"),
        BackgroundTransparency = 0.08,
        Text = "",
        ZIndex = 15,
    })

    Util.Corner(self.Button, 7)
    self.Border = Util.Stroke(self.Button, self.Context.Theme:Get("Border"), 0.45)

    self.Text = Util.Label(self.Button, self:_Name(), 9,
        self.Context.Theme:Get("Accent2"), self.Context.Theme.Typography.Heading, {
            Size = UDim2.fromScale(1, 1),
            TextXAlignment = Enum.TextXAlignment.Center,
            ZIndex = 16,
        })

    self.Base:Connect(self.Button.MouseButton1Click, function()
        self:BeginCapture()
    end)

    self.Base:Connect(self.InputService.InputBegan, function(input, processed)
        self:_HandleInput(input, processed)
    end)

    return self
end

function Keybind:_Name()
    if typeof(self.Value) == "EnumItem" then return self.Value.Name end
    return tostring(self.Value or "None")
end

function Keybind:BeginCapture()
    if self.Base.Disabled or self.Destroyed then return end
    self.Listening = true
    self.Text.Text = "PRESS KEY"
    self.Text.TextColor3 = self.Context.Theme:Get("Success")
    self.Border.Color = self.Context.Theme:Get("Accent")
end

function Keybind:CancelCapture()
    self.Listening = false
    self.Text.Text = self:_Name()
    self.Text.TextColor3 = self.Context.Theme:Get("Accent2")
    self.Border.Color = self.Context.Theme:Get("Border")
end

function Keybind:_HandleInput(input, processed)
    if self.Destroyed then return end

    if self.Listening then
        if input.KeyCode == Enum.KeyCode.Escape then
            self:CancelCapture()
            return
        end

        if input.UserInputType == Enum.UserInputType.Keyboard then
            local key = input.KeyCode
            self:SetValue(key, true)
            self:CancelCapture()
            self.Base:Fire(key, {Rebound = true})
        end

        return
    end

    if processed or self.InputService:GetFocusedTextBox() then return end
    if input.KeyCode == self.Value then
        self.Base:Fire(input, {
            KeyCode = input.KeyCode,
            KeyName = input.KeyCode.Name,
        })
    end
end

function Keybind:SetValue(value, silent)
    self.Value = value
    self.Text.Text = self:_Name()
    if not silent then
        self.Base:Fire(value, {Rebound = true})
    end
end

function Keybind:GetValue()
    return self.Value
end

function Keybind:RefreshTheme()
    self.Text.TextColor3 = self.Context.Theme:Get("Accent2")
    self.Border.Color = self.Context.Theme:Get("Border")
end

function Keybind:SetDisabled(disabled)
    self.Base:SetDisabled(disabled)
    self.Button.Active = not disabled
    if disabled and self.Listening then self:CancelCapture() end
end

function Keybind:Destroy()
    if self.Destroyed then return end
    self.Destroyed = true
    self.Base:Destroy()
end

return Keybind
