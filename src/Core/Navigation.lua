local Util = require("Core.Util")
local Signal = require("Core.Signal")

local Navigation = {}
Navigation.__index = Navigation

function Navigation.new(window, context, parent)
    local self = setmetatable({}, Navigation)
    self.Window = window
    self.Context = context
    self.Parent = parent
    self.Items = {}
    self.Groups = {}
    self.Active = nil
    self.Changed = Signal.new()
    self.Counter = 0

    self.List = Util.Create("ScrollingFrame", {
        Name = "CosmosNavigation",
        Position = UDim2.fromOffset(10, 50),
        Size = UDim2.new(1, -20, 1, -112),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 2,
        ScrollBarImageColor3 = context.Theme:Get("Accent"),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ZIndex = 9,
        CanvasSize = UDim2.new(0, 0, 0, 0),
    }, parent)

    self.Layout = Util.List(self.List, {Padding = UDim.new(0, 4)})
    return self
end

function Navigation:_Group(name)
    local normalized = string.upper(tostring(name or "CUSTOM"))
    if self.Groups[normalized] then return self.Groups[normalized] end

    self.Counter = self.Counter + 1
    local group = Util.Label(self.List, normalized, 10, self.Context.Theme:Get("Muted"),
        self.Context.Theme.Typography.Heading, {
            Size = UDim2.new(1, -8, 0, 20),
            Position = UDim2.fromOffset(4, 0),
            LayoutOrder = self.Counter,
            TextTransparency = 0.08,
        })
    self.Groups[normalized] = group
    return group
end

function Navigation:Add(name, iconName, groupName, callback, page)
    self:_Group(groupName)
    self.Counter = self.Counter + 1

    local item = {
        Name = tostring(name),
        Icon = tostring(iconName or "circle"),
        Group = string.upper(tostring(groupName or "CUSTOM")),
        Callback = callback,
        Page = page,
        Order = self.Counter,
    }

    local button = Util.Button(self.List, "", {
        Size = UDim2.new(1, 0, 0, 36),
        BackgroundColor3 = self.Context.Theme:Get("Surface2"),
        BackgroundTransparency = 1,
        Text = "",
        LayoutOrder = item.Order,
        ZIndex = 2,
    })

    Util.Corner(button, 8)

    local bar = Util.Create("Frame", {
        Position = UDim2.fromOffset(0, 8),
        Size = UDim2.fromOffset(3, 20),
        BackgroundColor3 = self.Context.Theme:Get("Accent"),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ZIndex = 4,
    }, button)

    Util.Corner(bar, 2)

    local icon = self.Context.Icon:Create(button, item.Icon, 17, self.Context.Theme:Get("Muted"), {
        Position = UDim2.fromOffset(12, 10),
        ZIndex = 4,
    })

    local text = Util.Label(button, item.Name, 12, self.Context.Theme:Get("Muted"),
        self.Context.Theme.Typography.Medium, {
            Position = UDim2.fromOffset(39, 0),
            Size = UDim2.new(1, -48, 1, 0),
            ZIndex = 4,
        })

    item.Button = button
    item.Bar = bar
    item.IconObject = icon
    item.Label = text

    item.Connection = button.MouseButton1Click:Connect(function()
        self:Select(item)
    end)

    table.insert(self.Items, item)
    return item
end

function Navigation:Select(itemOrName, silent)
    local selected = nil

    for _, item in ipairs(self.Items) do
        if item == itemOrName or item.Name == itemOrName then
            selected = item
            break
        end
    end

    if not selected then return false end
    self.Active = selected

    for _, item in ipairs(self.Items) do
        local active = item == selected
        local theme = self.Context.Theme

        item.Button.BackgroundTransparency = active and 0 or 1
        item.Button.BackgroundColor3 = active and theme:Get("Surface3") or theme:Get("Surface2")
        item.Bar.BackgroundTransparency = active and 0 or 1
        item.Label.TextColor3 = active and theme:Get("Text") or theme:Get("Muted")

        if item.IconObject and item.IconObject.SetColor then
            item.IconObject:SetColor(active and theme:Get("Accent") or theme:Get("Muted"))
        end
    end

    self.Changed:Fire(selected)

    if not silent and type(selected.Callback) == "function" then
        Util.Safe(selected.Callback, selected)
    end

    return true
end

function Navigation:Find(name)
    for _, item in ipairs(self.Items) do
        if item.Name == name then return item end
    end
    return nil
end

function Navigation:GetActive()
    return self.Active
end

function Navigation:SetVisible(name, visible)
    local item = self:Find(name)
    if item then item.Button.Visible = visible == true end
end

function Navigation:Remove(name)
    for index = #self.Items, 1, -1 do
        local item = self.Items[index]
        if item.Name == name then
            Util.Disconnect(item.Connection)
            Util.Destroy(item.Button)
            table.remove(self.Items, index)
            if self.Active == item then self.Active = nil end
            return true
        end
    end
    return false
end

function Navigation:Destroy()
    for _, item in ipairs(self.Items) do
        Util.Disconnect(item.Connection)
        if item.IconObject then item.IconObject:Destroy() end
        Util.Destroy(item.Button)
    end
    self.Changed:Destroy()
    table.clear(self.Items)
    table.clear(self.Groups)
end

return Navigation
