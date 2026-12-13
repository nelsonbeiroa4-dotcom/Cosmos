local Util = require("Core.Util")
local Base = require("Components.ControlBase")

local Label = {}
Label.__index = Label

function Label.new(section, configuration)
    local config = type(configuration) == "string"
        and {Text = configuration}
        or (configuration or {})

    local self = setmetatable({}, Label)
    self.Base = Base.new(section, "Label", config, config.Height or 34)
    self.Frame = self.Base.Frame
    self.Context = self.Base.Context
    self.Config = config
    self.Destroyed = false

    self.Base.Title.Visible = false
    self.Base.Description.Visible = false
    self.Base.ControlHolder.Position = UDim2.fromOffset(11, 0)
    self.Base.ControlHolder.AnchorPoint = Vector2.zero
    self.Base.ControlHolder.Size = UDim2.new(1, -22, 1, 0)

    self.Text = Util.Label(self.Base.ControlHolder, config.Text or config.Name or "Label",
        config.TextSize or 10,
        config.Color or self.Context.Theme:Get("Muted"),
        config.Font or self.Context.Theme.Typography.Body, {
            Size = UDim2.fromScale(1, 1),
            TextWrapped = config.Wrap == true,
            TextXAlignment = config.Alignment or Enum.TextXAlignment.Left,
            ZIndex = 15,
        })

    self.Base.ControlHolder.Visible = true
    return self
end

function Label:SetText(value)
    self.Text.Text = tostring(value)
end

function Label:SetColor(value)
    self.Text.TextColor3 = value
end

function Label:RefreshTheme()
    self.Text.TextColor3 = self.Config.Color or self.Context.Theme:Get("Muted")
end

function Label:Destroy()
    if self.Destroyed then return end
    self.Destroyed = true
    self.Base:Destroy()
end

return Label
