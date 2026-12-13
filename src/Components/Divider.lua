local Util = require("Core.Util")
local Base = require("Components.ControlBase")

local Divider = {}
Divider.__index = Divider

function Divider.new(section, configuration)
    local config = configuration or {}
    local self = setmetatable({}, Divider)
    self.Base = Base.new(section, "Divider", config, config.Height or 14)
    self.Frame = self.Base.Frame
    self.Context = self.Base.Context
    self.Config = config
    self.Destroyed = false

    self.Base.Title.Visible = false
    self.Base.Description.Visible = false
    self.Base.ControlHolder.Visible = false

    self.Line = Util.Create("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.new(1, -24, 0, config.Thickness or 1),
        BackgroundColor3 = config.Color or self.Context.Theme:Get("Border"),
        BackgroundTransparency = config.Transparency or 0.35,
        BorderSizePixel = 0,
        ZIndex = 14,
    }, self.Frame)

    return self
end

function Divider:RefreshTheme()
    self.Line.BackgroundColor3 = self.Config.Color or self.Context.Theme:Get("Border")
end

function Divider:Destroy()
    if self.Destroyed then return end
    self.Destroyed = true
    self.Base:Destroy()
end

return Divider
