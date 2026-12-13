local Util = require("Core.Util")

local Tooltip = {}
Tooltip.__index = Tooltip

function Tooltip.new(parent, context)
    local self = setmetatable({
        Parent = parent,
        Context = context,
        Current = nil,
        Delay = 0.35,
        Visible = false,
        Connections = {},
    }, Tooltip)

    self.Frame = Util.Create("Frame", {
        Name = "CosmosTooltip",
        Size = UDim2.fromOffset(180, 34),
        BackgroundColor3 = context.Theme:Get("Surface2"),
        BackgroundTransparency = 0.04,
        BorderSizePixel = 0,
        Visible = false,
        ZIndex = 900,
    }, parent)

    Util.Corner(self.Frame, 8)
    Util.Stroke(self.Frame, context.Theme:Get("Border"), 0.25)

    self.Text = Util.Label(self.Frame, "", 10,
        context.Theme:Get("Text"), context.Theme.Typography.Medium, {
            Position = UDim2.fromOffset(10, 0),
            Size = UDim2.new(1, -20, 1, 0),
            TextWrapped = true,
            ZIndex = 901,
        })

    return self
end

function Tooltip:Show(text, position)
    self.Current = text
    self.Text.Text = tostring(text or "")

    local bounds = Util.MeasureText(self.Text.Text, 10, self.Text.Font, 260)
    local width = Util.Clamp(bounds.X + 22, 72, 270)
    local height = Util.Clamp(bounds.Y + 12, 32, 90)

    self.Frame.Size = UDim2.fromOffset(width, height)
    self.Frame.Position = UDim2.fromOffset(position.X + 12, position.Y + 18)
    self.Frame.Visible = true
    self.Visible = true
    self.Context.Motion:Scale(self.Frame, 1, 0.12)
end

function Tooltip:Hide()
    if not self.Frame or not self.Frame.Visible then return end
    self.Frame.Visible = false
    self.Visible = false
    self.Current = nil
end

function Tooltip:Bind(object, text)
    if not object or not text then return nil end

    local generation = 0
    local enter = object.MouseEnter:Connect(function()
        generation = generation + 1
        local current = generation

        task.delay(self.Delay, function()
            if current == generation and object.Parent then
                self:Show(text, object.AbsolutePosition + object.AbsoluteSize / 2)
            end
        end)
    end)

    local leave = object.MouseLeave:Connect(function()
        generation = generation + 1
        self:Hide()
    end)

    local moved = object.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement and self.Visible then
            self.Frame.Position = UDim2.fromOffset(input.Position.X + 12, input.Position.Y + 18)
        end
    end)

    local handle = {
        Disconnect = function()
            enter:Disconnect()
            leave:Disconnect()
            moved:Disconnect()
        end,
    }

    table.insert(self.Connections, handle)
    return handle
end

function Tooltip:Destroy()
    for _, connection in ipairs(self.Connections) do
        pcall(function() connection:Disconnect() end)
    end
    table.clear(self.Connections)
    Util.Destroy(self.Frame)
end

return Tooltip
