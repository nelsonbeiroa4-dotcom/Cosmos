local Util = require("Core.Util")

local Popup = {}
Popup.__index = Popup

function Popup.new(window, context)
    return setmetatable({
        Window = window,
        Context = context,
        Current = nil,
        Stack = {},
        Closing = false,
    }, Popup)
end

function Popup:Create(configuration)
    local config = configuration or {}
    if self.Current then self:Close() end

    local screen = self.Window.Gui
    local width = config.Width or 210
    local height = config.Height or 180

    local panel = self.Context.Glass:Panel(screen, {
        Name = "CosmosPopup",
        Position = config.Position or UDim2.fromOffset(100, 100),
        Size = UDim2.fromOffset(width, height),
        Radius = 10,
        Transparency = self.Context.Theme:Get("GlassStrong"),
        Shadow = true,
        ShadowTransparency = 0.32,
        ZIndex = 200,
    })

    panel.ZIndex = 200

    local content = Util.Create("Frame", {
        Name = "PopupContent",
        Position = UDim2.fromOffset(7, 7),
        Size = UDim2.new(1, -14, 1, -14),
        BackgroundTransparency = 1,
        ZIndex = 202,
    }, panel)

    self.Current = {
        Panel = panel,
        Content = content,
        Configuration = config,
    }

    self.Context.Motion:Scale(panel, 1, 0.12)
    return self.Current
end

function Popup:PlaceNear(object, width, height)
    local viewport = Util.GetViewport()
    local position = object.AbsolutePosition
    local size = object.AbsoluteSize
    local x = Util.Clamp(position.X, 8, viewport.X - (width or 210) - 8)
    local y = position.Y + size.Y + 5

    if y + (height or 180) > viewport.Y - 8 then
        y = math.max(8, position.Y - (height or 180) - 5)
    end

    return UDim2.fromOffset(x, y)
end

function Popup:OpenList(object, options, configuration)
    local config = configuration or {}
    local height = math.min(config.MaxHeight or 220, math.max(44, #options * 34 + 8))
    local width = config.Width or math.max(180, object.AbsoluteSize.X)
    local popup = self:Create({
        Width = width,
        Height = height,
        Position = self:PlaceNear(object, width, height),
    })

    local scroll = Util.Create("ScrollingFrame", {
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 2,
        ScrollBarImageColor3 = self.Context.Theme:Get("Accent"),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        ZIndex = 203,
    }, popup.Content)

    local layout = Util.List(scroll, {Padding = UDim.new(0, 3)})

    for index, option in ipairs(options) do
        local value = option.Value
        local caption = option.Name or tostring(value)

        if value == nil then
            value = option
            caption = tostring(option)
        end

        local item = Util.Button(scroll, "", {
            Size = UDim2.new(1, -2, 0, 31),
            BackgroundColor3 = self.Context.Theme:Get("Surface2"),
            BackgroundTransparency = 1,
            Text = "",
            LayoutOrder = index,
            ZIndex = 204,
        })

        Util.Corner(item, 6)
        Util.Label(item, caption, 10, self.Context.Theme:Get("Text"),
            self.Context.Theme.Typography.Medium, {
                Position = UDim2.fromOffset(10, 0),
                Size = UDim2.new(1, -20, 1, 0),
                ZIndex = 205,
            })

        item.MouseEnter:Connect(function()
            item.BackgroundTransparency = 0
            item.BackgroundColor3 = self.Context.Theme:Get("Surface3")
        end)

        item.MouseLeave:Connect(function()
            item.BackgroundTransparency = 1
        end)

        item.MouseButton1Click:Connect(function()
            if type(config.Callback) == "function" then
                config.Callback(value, option)
            end
            self:Close()
        end)
    end

    scroll.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y + 4)
    return popup
end

function Popup:Close()
    if not self.Current or self.Closing then return end
    self.Closing = true
    local current = self.Current
    self.Current = nil

    self.Context.Motion:Scale(current.Panel, 0.94, 0.1)
    task.delay(0.11, function()
        Util.Destroy(current.Panel)
        self.Closing = false
    end)
end

function Popup:Destroy()
    self:Close()
    table.clear(self.Stack)
end

return Popup
