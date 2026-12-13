local Util = require("Core.Util")
local Base = require("Components.ControlBase")

local Button = {}
Button.__index = Button

function Button.new(section, configuration)
    local self = setmetatable({}, Button)
    self.Base = Base.new(section, "Button", configuration, configuration and configuration.Height or 64)
    self.Frame = self.Base.Frame
    self.Context = self.Base.Context
    self.Config = self.Base.Config
    self.Destroyed = false

    local config = self.Config
    local holder = self.Base.ControlHolder
    holder.Size = UDim2.fromOffset(config.Width or 122, 34)

    self.Button = Util.Button(holder, "", {
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = config.Accent
            and self.Context.Theme:Get("AccentDark")
            or self.Context.Theme:Get("Surface3"),
        BackgroundTransparency = 0.04,
        Text = "",
        ZIndex = 15,
    })

    Util.Corner(self.Button, config.Radius or 8)
    self.Border = Util.Stroke(
        self.Button,
        config.Accent and self.Context.Theme:Get("Accent") or self.Context.Theme:Get("Border"),
        config.Accent and 0.35 or 0.65
    )

    if config.Icon then
        self.Icon = self.Context.Icon:Create(self.Button, config.Icon, 14,
            config.Accent and Color3.new(1, 1, 1) or self.Context.Theme:Get("Accent"), {
                Position = UDim2.fromOffset(10, 10),
                ZIndex = 17,
            })
    end

    self.Text = Util.Label(self.Button, config.ButtonText or config.Text or "RUN",
        config.ButtonTextSize or 10,
        config.Accent and Color3.new(1, 1, 1) or self.Context.Theme:Get("Text"),
        self.Context.Theme.Typography.Heading, {
            Position = UDim2.fromOffset(config.Icon and 30 or 8, 0),
            Size = UDim2.new(1, config.Icon and -36 or -16, 1, 0),
            TextXAlignment = Enum.TextXAlignment.Center,
            TextTruncate = Enum.TextTruncate.AtEnd,
            ZIndex = 17,
        })

    self.Base:Connect(self.Button.MouseEnter, function()
        if self.Base.Disabled then return end
        self.Context.Motion:Create(self.Button, {
            BackgroundColor3 = config.Accent
                and self.Context.Theme:Get("Accent")
                or self.Context.Theme:Get("Surface3"),
        }, 0.12)
        self.Context.Motion:Create(self.Border, {Transparency = 0.2}, 0.12)
    end)

    self.Base:Connect(self.Button.MouseLeave, function()
        self.Context.Motion:Create(self.Button, {
            BackgroundColor3 = config.Accent
                and self.Context.Theme:Get("AccentDark")
                or self.Context.Theme:Get("Surface3"),
        }, 0.12)
        self.Context.Motion:Create(self.Border, {
            Transparency = config.Accent and 0.35 or 0.65,
        }, 0.12)
    end)

    self.Base:Connect(self.Button.MouseButton1Click, function()
        if self.Base.Disabled or self.Destroyed then return end
        self:Activate()
    end)

    return self
end

function Button:Activate()
    if self.Base.Disabled or self.Destroyed then return false end

    self.Context.Motion:Scale(self.Button, 0.97, 0.06)
    task.delay(0.07, function()
        if self.Button and self.Button.Parent then
            self.Context.Motion:Scale(self.Button, 1, 0.1)
        end
    end)

    self.Base:Fire(nil, {Source = "Button"})
    return true
end

function Button:SetText(text)
    self.Config.ButtonText = tostring(text)
    self.Text.Text = self.Config.ButtonText
end

function Button:SetLoading(loading, text)
    self.Loading = loading == true

    if self.Loading then
        self.Button.Active = false
        self.Text.Text = text or "PLEASE WAIT"
        if self.Icon then self.Icon:SetVisible(false) end
    else
        self.Button.Active = true
        self.Text.Text = self.Config.ButtonText or "RUN"
        if self.Icon then self.Icon:SetVisible(true) end
    end
end

function Button:SetDisabled(disabled)
    self.Base:SetDisabled(disabled)
    self.Button.Active = not disabled
    self.Button.BackgroundTransparency = disabled and 0.45 or 0.04
end

function Button:RefreshTheme()
    self.Text.TextColor3 = self.Config.Accent
        and Color3.new(1, 1, 1)
        or self.Context.Theme:Get("Text")
    self.Border.Color = self.Context.Theme:Get("Border")
end

function Button:Destroy()
    if self.Destroyed then return end
    self.Destroyed = true
    if self.Icon then self.Icon:Destroy() end
    self.Base:Destroy()
end

return Button
