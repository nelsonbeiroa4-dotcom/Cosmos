local Util = require("Core.Util")
local Base = require("Components.ControlBase")

local Checkbox = {}
Checkbox.__index = Checkbox

function Checkbox.new(section, configuration)
    local self = setmetatable({}, Checkbox)
    self.Base = Base.new(section, "Checkbox", configuration, 60)
    self.Frame = self.Base.Frame
    self.Context = self.Base.Context
    self.Config = self.Base.Config
    self.Value = self.Config.Default == true
    self.Destroyed = false

    self.Base.ControlHolder.Size = UDim2.fromOffset(24, 24)

    self.Box = Util.Create("Frame", {
        Size = UDim2.fromOffset(20, 20),
        Position = UDim2.fromOffset(2, 2),
        BackgroundColor3 = self.Context.Theme:Get("Surface2"),
        BackgroundTransparency = 0.05,
        BorderSizePixel = 0,
        ZIndex = 15,
    }, self.Base.ControlHolder)

    Util.Corner(self.Box, 5)
    self.Border = Util.Stroke(self.Box, self.Context.Theme:Get("Border"), 0.3)

    self.Check = self.Context.Icon:Create(self.Box, "check", 14,
        Color3.new(1, 1, 1), {
            Position = UDim2.fromOffset(3, 3),
            ZIndex = 17,
        })

    self.Click = Util.Button(self.Base.ControlHolder, "", {
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        Text = "",
        ZIndex = 18,
    })

    self.Base:Connect(self.Click.MouseButton1Click, function()
        self:SetValue(not self.Value)
    end)

    self:SetValue(self.Value, true)
    return self
end

function Checkbox:SetValue(value, silent)
    self.Value = value == true
    self.Check:SetVisible(self.Value)

    self.Context.Motion:Create(self.Box, {
        BackgroundColor3 = self.Value
            and self.Context.Theme:Get("Accent")
            or self.Context.Theme:Get("Surface2"),
    }, 0.12)

    self.Border.Color = self.Value
        and self.Context.Theme:Get("Accent")
        or self.Context.Theme:Get("Border")

    if not silent then self.Base:Fire(self.Value) end
end

function Checkbox:GetValue()
    return self.Value
end

function Checkbox:RefreshTheme()
    self.Border.Color = self.Context.Theme:Get("Border")
    self:SetValue(self.Value, true)
end

function Checkbox:SetDisabled(disabled)
    self.Base:SetDisabled(disabled)
    self.Click.Active = not disabled
end

function Checkbox:Destroy()
    if self.Destroyed then return end
    self.Destroyed = true
    self.Check:Destroy()
    self.Base:Destroy()
end

return Checkbox
