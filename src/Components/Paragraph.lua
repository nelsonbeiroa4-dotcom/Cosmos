local Util = require("Core.Util")
local Base = require("Components.ControlBase")

local Paragraph = {}
Paragraph.__index = Paragraph

function Paragraph.new(section, configuration)
    local config = configuration or {}
    local description = tostring(config.Content or config.Description or "")
    local bounds = Util.MeasureText(description, config.TextSize or 10, Enum.Font.Gotham, 450)
    local height = math.max(76, bounds.Y + 50)

    local self = setmetatable({}, Paragraph)
    self.Base = Base.new(section, "Paragraph", config, height)
    self.Frame = self.Base.Frame
    self.Context = self.Base.Context
    self.Config = config
    self.Destroyed = false

    self.Base.Title.Position = UDim2.fromOffset(13, 9)
    self.Base.Title.Size = UDim2.new(1, -26, 0, 18)
    self.Base.Description.Position = UDim2.fromOffset(13, 33)
    self.Base.Description.Size = UDim2.new(1, -26, 0, height - 42)
    self.Base.Description.TextYAlignment = Enum.TextYAlignment.Top
    self.Base.Description.TextWrapped = true
    self.Base.Description.TextTruncate = Enum.TextTruncate.None
    self.Base.Description.Text = description
    self.Base.ControlHolder.Visible = false
    self.Base.ControlHolder.Size = UDim2.fromOffset(0, 0)

    return self
end

function Paragraph:SetTitle(value)
    self.Base:SetName(value)
end

function Paragraph:SetContent(value)
    self.Base.Description.Text = tostring(value)
end

function Paragraph:RefreshTheme()
    self.Base.Title.TextColor3 = self.Context.Theme:Get("Text")
    self.Base.Description.TextColor3 = self.Context.Theme:Get("Muted")
end

function Paragraph:Destroy()
    if self.Destroyed then return end
    self.Destroyed = true
    self.Base:Destroy()
end

return Paragraph
