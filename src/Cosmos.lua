--[[
    COSMOS UI Library
    Version: 0.1.0
    Lightweight Roblox/Luau UI framework.
    Uses standard Roblox UI/Input APIs; gethui() is an optional parent fallback only.
]]

local Cosmos = {}
Cosmos.__index = Cosmos
Cosmos.Version = "0.1.0"

local WindowMethods = {}
WindowMethods.__index = WindowMethods
local TabMethods = {}
TabMethods.__index = TabMethods
local SectionMethods = {}
SectionMethods.__index = SectionMethods

local C = {
    bg = Color3.fromRGB(9, 12, 19),
    surface = Color3.fromRGB(14, 19, 29),
    raised = Color3.fromRGB(20, 27, 40),
    hover = Color3.fromRGB(28, 37, 54),
    border = Color3.fromRGB(40, 51, 70),
    text = Color3.fromRGB(235, 240, 249),
    muted = Color3.fromRGB(144, 157, 177),
    accent = Color3.fromRGB(105, 139, 255),
    accent2 = Color3.fromRGB(155, 139, 255),
    success = Color3.fromRGB(65, 205, 153),
}

local function make(className, properties, parent)
    local object = Instance.new(className)
    for key, value in pairs(properties or {}) do
        pcall(function() object[key] = value end)
    end
    object.Parent = parent
    return object
end

local function addCorner(object, radius)
    return make("UICorner", {CornerRadius = UDim.new(0, radius or 9)}, object)
end

local function addStroke(object, color, transparency)
    return make("UIStroke", {
        Color = color or C.border,
        Transparency = transparency or 0,
        Thickness = 1,
    }, object)
end

local function addGradient(object, first, second, rotation)
    return make("UIGradient", {
        Color = ColorSequence.new(first, second),
        Rotation = rotation or 0,
    }, object)
end

local function label(parent, value, size, color, font, properties)
    local props = {
        BackgroundTransparency = 1,
        Text = tostring(value or ""),
        TextSize = size or 13,
        TextColor3 = color or C.text,
        Font = font or Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
    }
    for key, item in pairs(properties or {}) do props[key] = item end
    return make("TextLabel", props, parent)
end

local function button(parent, value, properties)
    local props = {
        AutoButtonColor = false,
        BackgroundColor3 = C.raised,
        BorderSizePixel = 0,
        Text = tostring(value or ""),
        TextSize = 12,
        TextColor3 = C.text,
        Font = Enum.Font.GothamMedium,
    }
    for key, item in pairs(properties or {}) do props[key] = item end
    return make("TextButton", props, parent)
end

local function call(callback, ...)
    if type(callback) ~= "function" then return true end
    local ok, err = pcall(callback, ...)
    if not ok then warn("[Cosmos] Callback error: " .. tostring(err)) end
    return ok
end

local function guiParents()
    local candidates = {}

    -- Optional executor-specific GUI parent. Cosmos does not need executor APIs.
    if type(gethui) == "function" then
        local ok, result = pcall(gethui)
        if ok and result then table.insert(candidates, result) end
    end

    local okCore, core = pcall(function() return game:GetService("CoreGui") end)
    if okCore and core then table.insert(candidates, core) end

    local okPlayers, players = pcall(function() return game:GetService("Players") end)
    if okPlayers and players and players.LocalPlayer then
        local okGui, playerGui = pcall(function()
            return players.LocalPlayer:WaitForChild("PlayerGui", 5)
        end)
        if okGui and playerGui then table.insert(candidates, playerGui) end
    end

    return candidates
end

local function services()
    return {
        Tween = game:GetService("TweenService"),
        Input = game:GetService("UserInputService"),
        Workspace = game:GetService("Workspace"),
    }
end

function WindowMethods:_Connect(signal, fn)
    if self.Destroyed then return nil end
    local connection = signal:Connect(fn)
    table.insert(self.Connections, connection)
    return connection
end

function WindowMethods:_Call(callback, ...)
    return call(callback, ...)
end

function WindowMethods:_Tween(object, properties, duration)
    if self.Destroyed or not object then return end
    local ok, tween = pcall(function()
        return self.Services.Tween:Create(
            object,
            TweenInfo.new(duration or 0.15, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
            properties
        )
    end)
    if ok and tween then tween:Play() end
end

function WindowMethods:_Build()
    local gui = make("ScreenGui", {
        Name = "CosmosUI",
        ResetOnSpawn = false,
        IgnoreGuiInset = true,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        DisplayOrder = 90,
    })

    local parented, lastError = false, nil
    for _, parent in ipairs(guiParents()) do
        local ok, err = pcall(function() gui.Parent = parent end)
        if ok then parented = true break end
        lastError = err
    end
    if not parented then
        gui:Destroy()
        error("[Cosmos] Could not parent ScreenGui: " .. tostring(lastError or "No GUI parent"))
    end
    self.Gui = gui

    local root = make("Frame", {
        Name = "Window",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = self.Config.Size or UDim2.fromOffset(780, 520),
        BackgroundColor3 = C.bg,
        BorderSizePixel = 0,
        ClipsDescendants = true,
    }, gui)
    self.Root = root
    addCorner(root, 15)
    addStroke(root, Color3.fromRGB(58, 69, 92), 0.1)
    addGradient(root, Color3.fromRGB(16, 20, 32), C.bg, 90)

    local top = make("Frame", {
        Name = "Topbar",
        Active = true,
        Size = UDim2.new(1, 0, 0, 58),
        BackgroundColor3 = Color3.fromRGB(11, 15, 23),
        BorderSizePixel = 0,
    }, root)
    self.Topbar = top

    local mark = make("Frame", {
        Position = UDim2.fromOffset(15, 11),
        Size = UDim2.fromOffset(36, 36),
        BackgroundColor3 = C.accent,
        BorderSizePixel = 0,
    }, top)
    addCorner(mark, 11)
    addGradient(mark, C.accent, C.accent2, 35)
    label(mark, "✦", 21, Color3.new(1, 1, 1), Enum.Font.GothamBold, {
        Size = UDim2.fromScale(1, 1),
        TextXAlignment = Enum.TextXAlignment.Center,
    })

    self.TitleLabel = label(top, self.Config.Title or "COSMOS", 17, C.text, Enum.Font.GothamBold, {
        Position = UDim2.fromOffset(61, 8),
        Size = UDim2.new(0, 220, 0, 23),
    })
    self.SubtitleLabel = label(top, self.Config.Subtitle or "ROBLOX UI LIBRARY", 9, C.muted, Enum.Font.GothamBold, {
        Position = UDim2.fromOffset(62, 31),
        Size = UDim2.new(0, 220, 0, 13),
    })

    local chip = make("Frame", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -86, 0.5, 0),
        Size = UDim2.fromOffset(90, 27),
        BackgroundColor3 = C.raised,
        BorderSizePixel = 0,
    }, top)
    addCorner(chip, 14)
    addStroke(chip, C.border, 0.25)
    label(chip, "COSMOS  " .. Cosmos.Version, 9, C.muted, Enum.Font.GothamBold, {
        Size = UDim2.fromScale(1, 1),
        TextXAlignment = Enum.TextXAlignment.Center,
    })

    local hide = button(top, "—", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -48, 0.5, 0),
        Size = UDim2.fromOffset(26, 28),
        BackgroundTransparency = 1,
        TextColor3 = C.muted,
        TextSize = 18,
    })
    local close = button(top, "×", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -12, 0.5, 0),
        Size = UDim2.fromOffset(26, 28),
        BackgroundTransparency = 1,
        TextColor3 = C.muted,
        TextSize = 21,
    })
    make("Frame", {
        Position = UDim2.new(0, 0, 1, -1),
        Size = UDim2.new(1, 0, 0, 1),
        BackgroundColor3 = C.border,
        BackgroundTransparency = 0.3,
        BorderSizePixel = 0,
    }, top)

    local sidebar = make("Frame", {
        Name = "Sidebar",
        Position = UDim2.fromOffset(0, 59),
        Size = UDim2.new(0, 176, 1, -59),
        BackgroundColor3 = Color3.fromRGB(9, 13, 20),
        BorderSizePixel = 0,
    }, root)
    self.Sidebar = sidebar

    label(sidebar, "SELECT TAB", 10, C.muted, Enum.Font.GothamBold, {
        Position = UDim2.fromOffset(18, 15),
        Size = UDim2.new(1, -34, 0, 18),
    })

    local tabList = make("ScrollingFrame", {
        Name = "TabList",
        Position = UDim2.fromOffset(10, 43),
        Size = UDim2.new(1, -20, 1, -105),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 2,
        ScrollBarImageColor3 = C.accent,
        CanvasSize = UDim2.new(0, 0, 0, 0),
    }, sidebar)
    self.TabList = tabList

    local tabLayout = make("UIListLayout", {
        Padding = UDim.new(0, 6),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, tabList)
    self:_Connect(tabLayout:GetPropertyChangedSignal("AbsoluteContentSize"), function()
        tabList.CanvasSize = UDim2.new(0, 0, 0, tabLayout.AbsoluteContentSize.Y + 8)
    end)

    local footer = make("Frame", {
        AnchorPoint = Vector2.new(0, 1),
        Position = UDim2.new(0, 10, 1, -10),
        Size = UDim2.new(1, -20, 0, 44),
        BackgroundColor3 = C.surface,
        BorderSizePixel = 0,
    }, sidebar)
    addCorner(footer, 9)
    addStroke(footer, C.border, 0.45)
    local dot = make("Frame", {
        Position = UDim2.fromOffset(11, 12),
        Size = UDim2.fromOffset(8, 8),
        BackgroundColor3 = C.success,
        BorderSizePixel = 0,
    }, footer)
    addCorner(dot, 5)
    label(footer, "READY", 10, C.success, Enum.Font.GothamBold, {
        Position = UDim2.fromOffset(27, 7),
        Size = UDim2.new(1, -36, 0, 13),
    })
    label(footer, "Cosmos UI  ·  " .. Cosmos.Version, 9, C.muted, Enum.Font.Gotham, {
        Position = UDim2.fromOffset(27, 22),
        Size = UDim2.new(1, -36, 0, 12),
    })

    local content = make("Frame", {
        Name = "Content",
        Position = UDim2.fromOffset(177, 59),
        Size = UDim2.new(1, -177, 1, -59),
        BackgroundColor3 = Color3.fromRGB(13, 17, 27),
        BorderSizePixel = 0,
        ClipsDescendants = true,
    }, root)
    self.Content = content

    local decor = make("Frame", {
        Name = "Ambient",
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        ZIndex = 0,
    }, content)
    for index = 1, 26 do
        local star = make("Frame", {
            Position = UDim2.new(math.random(4, 96) / 100, 0, math.random(4, 96) / 100, 0),
            Size = UDim2.fromOffset(math.random(1, 2), math.random(1, 2)),
            BackgroundColor3 = index % 4 == 0 and C.accent2 or C.muted,
            BackgroundTransparency = math.random(55, 82) / 100,
            BorderSizePixel = 0,
            ZIndex = 0,
        }, decor)
        addCorner(star, 4)
    end

    local notifications = make("Frame", {
        Name = "Notifications",
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -18, 0, 70),
        Size = UDim2.fromOffset(285, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        ZIndex = 100,
    }, gui)
    self.Notifications = notifications
    make("UIListLayout", {
        Padding = UDim.new(0, 8),
        SortOrder = Enum.SortOrder.LayoutOrder,
        HorizontalAlignment = Enum.HorizontalAlignment.Right,
    }, notifications)

    self:_Connect(hide.MouseButton1Click, function() self:Toggle() end)
    self:_Connect(close.MouseButton1Click, function() self:Destroy() end)

    self:_Connect(top.InputBegan, function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            self.Dragging = true
            self.DragStart = input.Position
            self.StartPosition = root.Position
        end
    end)
    self:_Connect(self.Services.Input.InputChanged, function(input)
        if not self.Dragging then return end
        if input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch then
            local delta = input.Position - self.DragStart
            root.Position = UDim2.new(
                self.StartPosition.X.Scale,
                self.StartPosition.X.Offset + delta.X,
                self.StartPosition.Y.Scale,
                self.StartPosition.Y.Offset + delta.Y
            )
        end
    end)
    self:_Connect(self.Services.Input.InputEnded, function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            self.Dragging = false
        end
    end)

    self.ToggleKey = self.Config.ToggleKey or Enum.KeyCode.RightControl
    self:_Connect(self.Services.Input.InputBegan, function(input, processed)
        if processed or self.Destroyed or self.Services.Input:GetFocusedTextBox() then return end
        if input.KeyCode == self.ToggleKey then self:Toggle() end
    end)

    local dashboard = self:CreateTab({
        Name = "Dashboard",
        Icon = "⌂",
        Description = "A clean workspace for your script.",
    })
    local overview = dashboard:CreateSection("OVERVIEW")
    overview:CreateParagraph({
        Title = "Welcome to Cosmos",
        Content = "Your interface is ready. Add tabs, sections and controls from your script to build the workspace you need.",
    })
    local quick = dashboard:CreateSection("QUICK START")
    quick:CreateLabel("Create a tab with Window:CreateTab({Name = \"Main\", Icon = \"◈\"}).")
    quick:CreateLabel("Add controls with CreateButton, CreateToggle, CreateSlider and CreateDropdown.")
    self:SelectTab("Dashboard")
end

function WindowMethods:CreateTab(configuration, icon)
    if self.Destroyed then return nil end
    local config = configuration
    if type(config) == "string" then config = {Name = config, Icon = icon or "◈"} end
    config = config or {}

    local name = tostring(config.Name or ("Tab " .. tostring(#self.Tabs + 1)))
    local tabButton = button(self.TabList, "", {
        Size = UDim2.new(1, 0, 0, 37),
        BackgroundColor3 = C.surface,
        BackgroundTransparency = 1,
        Text = "",
        LayoutOrder = #self.Tabs + 1,
    })
    addCorner(tabButton, 8)

    local selectedBar = make("Frame", {
        Position = UDim2.fromOffset(0, 8),
        Size = UDim2.fromOffset(3, 21),
        BackgroundColor3 = C.accent,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
    }, tabButton)
    addCorner(selectedBar, 4)

    label(tabButton, config.Icon or "◈", 15, C.muted, Enum.Font.GothamBold, {
        Position = UDim2.fromOffset(10, 0),
        Size = UDim2.fromOffset(24, 37),
        TextXAlignment = Enum.TextXAlignment.Center,
    })
    label(tabButton, name, 12, C.muted, Enum.Font.GothamMedium, {
        Position = UDim2.fromOffset(42, 0),
        Size = UDim2.new(1, -50, 1, 0),
    })

    local page = make("Frame", {
        Name = "Page_" .. name:gsub("%W", ""),
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        Visible = false,
        ZIndex = 1,
    }, self.Content)

    label(page, name, 21, C.text, Enum.Font.GothamBold, {
        Position = UDim2.fromOffset(22, 17),
        Size = UDim2.new(1, -44, 0, 27),
    })
    label(page, config.Description or "Configure your options below.", 11, C.muted, Enum.Font.Gotham, {
        Position = UDim2.fromOffset(23, 45),
        Size = UDim2.new(1, -46, 0, 18),
    })

    local scroll = make("ScrollingFrame", {
        Name = "PageContent",
        Position = UDim2.fromOffset(20, 76),
        Size = UDim2.new(1, -40, 1, -91),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = C.accent,
        CanvasSize = UDim2.new(0, 0, 0, 0),
    }, page)

    local layout = make("UIListLayout", {
        Padding = UDim.new(0, 13),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, scroll)
    self:_Connect(layout:GetPropertyChangedSignal("AbsoluteContentSize"), function()
        scroll.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y + 18)
    end)

    local tab = setmetatable({
        Window = self,
        Name = name,
        Button = tabButton,
        SelectedBar = selectedBar,
        Page = page,
        Scroll = scroll,
        Sections = {},
        CurrentSection = nil,
    }, TabMethods)

    table.insert(self.Tabs, tab)
    self:_Connect(tabButton.MouseButton1Click, function() self:SelectTab(tab) end)
    if not self.SelectedTab then self:SelectTab(tab) end
    return tab
end

function WindowMethods:SelectTab(tabOrName)
    if self.Destroyed then return end
    local selected
    for _, tab in ipairs(self.Tabs) do
        if tab == tabOrName or tab.Name == tabOrName then selected = tab break end
    end
    if not selected then return end
    self:CloseDropdown()

    for _, tab in ipairs(self.Tabs) do
        local active = tab == selected
        tab.Page.Visible = active
        tab.Button.BackgroundTransparency = active and 0 or 1
        tab.Button.BackgroundColor3 = active and C.hover or C.surface
        tab.SelectedBar.BackgroundTransparency = active and 0 or 1
        for _, child in ipairs(tab.Button:GetChildren()) do
            if child:IsA("TextLabel") then child.TextColor3 = active and C.text or C.muted end
        end
    end
    self.SelectedTab = selected
end

function WindowMethods:GetTab(name)
    for _, tab in ipairs(self.Tabs) do
        if tab.Name == name then return tab end
    end
    return nil
end

function WindowMethods:SetTitle(title, subtitle)
    if self.Destroyed then return end
    if title ~= nil then self.TitleLabel.Text = tostring(title) end
    if subtitle ~= nil then self.SubtitleLabel.Text = tostring(subtitle) end
end

function WindowMethods:SetVisible(visible)
    if self.Destroyed then return end
    self.Root.Visible = visible == true
end

function WindowMethods:Toggle()
    if self.Destroyed then return end
    self:SetVisible(not self.Root.Visible)
end

function WindowMethods:CloseDropdown()
    if self.OpenDropdown and self.OpenDropdown.Panel then
        self.OpenDropdown.Panel:Destroy()
    end
    self.OpenDropdown = nil
end

function WindowMethods:ToggleDropdown(control)
    if self.OpenDropdown == control then self:CloseDropdown() return end
    self:CloseDropdown()

    local options = control.Options or {}
    local height = math.min(170, math.max(38, #options * 31 + 8))
    local absolute = control.DropdownButton.AbsolutePosition
    local buttonSize = control.DropdownButton.AbsoluteSize
    local camera = self.Services.Workspace.CurrentCamera
    local viewport = camera and camera.ViewportSize or Vector2.new(800, 600)

    local x = math.clamp(absolute.X, 8, math.max(8, viewport.X - buttonSize.X - 8))
    local y = absolute.Y + buttonSize.Y + 5
    if y + height > viewport.Y - 8 then y = math.max(8, absolute.Y - height - 5) end

    local panel = make("Frame", {
        Name = "DropdownOptions",
        Position = UDim2.fromOffset(x, y),
        Size = UDim2.fromOffset(buttonSize.X, height),
        BackgroundColor3 = C.surface,
        BorderSizePixel = 0,
        ZIndex = 100,
    }, self.Gui)
    control.Panel = panel
    self.OpenDropdown = control
    addCorner(panel, 9)
    addStroke(panel, C.border, 0.08)

    local list = make("ScrollingFrame", {
        Position = UDim2.fromOffset(4, 4),
        Size = UDim2.new(1, -8, 1, -8),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 2,
        ScrollBarImageColor3 = C.accent,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        ZIndex = 101,
    }, panel)
    local layout = make("UIListLayout", {
        Padding = UDim.new(0, 3),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, list)

    for index, option in ipairs(options) do
        local value = option
        local caption = tostring(option)
        if type(option) == "table" then
            value = option.Value
            caption = tostring(option.Name or option.Label or option.Value or "Option")
        end

        local item = button(list, caption, {
            Size = UDim2.new(1, -2, 0, 28),
            BackgroundTransparency = 1,
            TextColor3 = C.text,
            TextSize = 11,
            TextXAlignment = Enum.TextXAlignment.Left,
            LayoutOrder = index,
            ZIndex = 102,
        })
        addCorner(item, 6)
        make("UIPadding", {PaddingLeft = UDim.new(0, 9)}, item)
        self:_Connect(item.MouseEnter, function()
            item.BackgroundTransparency = 0
            item.BackgroundColor3 = C.hover
        end)
        self:_Connect(item.MouseLeave, function() item.BackgroundTransparency = 1 end)
        self:_Connect(item.MouseButton1Click, function()
            control:SetValue(value)
            self:CloseDropdown()
        end)
    end

    self:_Connect(layout:GetPropertyChangedSignal("AbsoluteContentSize"), function()
        list.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y + 4)
    end)
    list.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y + 4)
end

function WindowMethods:Notify(configuration)
    if self.Destroyed then return end
    local config = configuration or {}
    local toast = make("Frame", {
        Size = UDim2.new(1, 0, 0, 68),
        BackgroundColor3 = C.surface,
        BorderSizePixel = 0,
        ZIndex = 101,
    }, self.Notifications)
    addCorner(toast, 10)
    addStroke(toast, C.border, 0.08)

    make("Frame", {
        Position = UDim2.fromOffset(0, 10),
        Size = UDim2.fromOffset(3, 48),
        BackgroundColor3 = C.accent,
        BorderSizePixel = 0,
        ZIndex = 102,
    }, toast)

    local title = label(toast, config.Title or "Cosmos", 13, C.text, Enum.Font.GothamBold, {
        Position = UDim2.fromOffset(14, 9),
        Size = UDim2.new(1, -26, 0, 18),
        ZIndex = 102,
    })
    local content = label(toast, config.Content or "", 10, C.muted, Enum.Font.Gotham, {
        Position = UDim2.fromOffset(14, 31),
        Size = UDim2.new(1, -26, 0, 27),
        TextWrapped = true,
        TextYAlignment = Enum.TextYAlignment.Top,
        ZIndex = 102,
    })

    toast.BackgroundTransparency = 1
    title.TextTransparency = 1
    content.TextTransparency = 1
    self:_Tween(toast, {BackgroundTransparency = 0}, 0.18)
    self:_Tween(title, {TextTransparency = 0}, 0.18)
    self:_Tween(content, {TextTransparency = 0}, 0.18)

    task.delay(math.max(0.5, tonumber(config.Duration) or 3.5), function()
        if toast and toast.Parent then
            self:_Tween(toast, {BackgroundTransparency = 1}, 0.18)
            self:_Tween(title, {TextTransparency = 1}, 0.18)
            self:_Tween(content, {TextTransparency = 1}, 0.18)
            task.delay(0.2, function()
                if toast and toast.Parent then toast:Destroy() end
            end)
        end
    end)
    return toast
end

function WindowMethods:Destroy()
    if self.Destroyed then return end
    self.Destroyed = true
    self:CloseDropdown()
    for _, connection in ipairs(self.Connections) do
        pcall(function() connection:Disconnect() end)
    end
    table.clear(self.Connections)
    if self.Gui then self.Gui:Destroy() end
end

function TabMethods:_DefaultSection()
    if not self.CurrentSection then return self:CreateSection("GENERAL") end
    return self.CurrentSection
end

function TabMethods:CreateSection(title)
    if self.Window.Destroyed then return nil end
    self.SectionCount = (self.SectionCount or 0) + 1

    local frame = make("Frame", {
        Name = "Section",
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        LayoutOrder = self.SectionCount,
    }, self.Scroll)
    label(frame, tostring(title or "SECTION"), 10, C.muted, Enum.Font.GothamBold, {
        Size = UDim2.new(1, 0, 0, 17),
    })

    local content = make("Frame", {
        Name = "Controls",
        Position = UDim2.fromOffset(0, 21),
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
    }, frame)
    make("UIListLayout", {
        Padding = UDim.new(0, 7),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, content)

    local section = setmetatable({
        Window = self.Window,
        Tab = self,
        Frame = frame,
        Content = content,
        ControlCount = 0,
    }, SectionMethods)
    table.insert(self.Sections, section)
    self.CurrentSection = section
    return section
end

function TabMethods:CreateButton(config) return self:_DefaultSection():CreateButton(config) end
function TabMethods:CreateToggle(config) return self:_DefaultSection():CreateToggle(config) end
function TabMethods:CreateSlider(config) return self:_DefaultSection():CreateSlider(config) end
function TabMethods:CreateDropdown(config) return self:_DefaultSection():CreateDropdown(config) end
function TabMethods:CreateInput(config) return self:_DefaultSection():CreateInput(config) end
function TabMethods:CreateKeybind(config) return self:_DefaultSection():CreateKeybind(config) end
function TabMethods:CreateLabel(config) return self:_DefaultSection():CreateLabel(config) end
function TabMethods:CreateParagraph(config) return self:_DefaultSection():CreateParagraph(config) end
function TabMethods:CreateDivider() return self:_DefaultSection():CreateDivider() end
function TabMethods:Select() self.Window:SelectTab(self) end

function SectionMethods:_Card(name, height)
    self.ControlCount = self.ControlCount + 1
    local card = make("Frame", {
        Name = name,
        Size = UDim2.new(1, 0, 0, height),
        BackgroundColor3 = C.surface,
        BorderSizePixel = 0,
        LayoutOrder = self.ControlCount,
    }, self.Content)
    addCorner(card, 9)
    addStroke(card, C.border, 0.45)
    return card
end

function SectionMethods:_Text(card, config)
    label(card, config.Name or config.Title or "Control", 13, C.text, Enum.Font.GothamSemibold, {
        Position = UDim2.fromOffset(13, 9),
        Size = UDim2.new(1, -150, 0, 18),
    })
    label(card, config.Description or "", 10, C.muted, Enum.Font.Gotham, {
        Position = UDim2.fromOffset(13, 30),
        Size = UDim2.new(1, -150, 0, 17),
    })
end

function SectionMethods:_Control(config, value)
    return {
        Window = self.Window,
        Config = config,
        Value = value,
        Callback = config.Callback,
    }
end

function SectionMethods:CreateButton(configuration)
    local config = configuration or {}
    local card = self:_Card("Button", 64)
    self:_Text(card, config)
    local run = button(card, config.ButtonText or "RUN", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -12, 0.5, 0),
        Size = UDim2.fromOffset(104, 31),
        BackgroundColor3 = Color3.fromRGB(36, 49, 79),
        TextColor3 = Color3.fromRGB(211, 221, 255),
        TextSize = 11,
        Font = Enum.Font.GothamBold,
    })
    addCorner(run, 8)
    addStroke(run, C.accent, 0.55)
    self.Window:_Connect(run.MouseEnter, function()
        self.Window:_Tween(run, {BackgroundColor3 = Color3.fromRGB(48, 63, 101)}, 0.12)
    end)
    self.Window:_Connect(run.MouseLeave, function()
        self.Window:_Tween(run, {BackgroundColor3 = Color3.fromRGB(36, 49, 79)}, 0.12)
    end)
    self.Window:_Connect(run.MouseButton1Click, function() call(config.Callback) end)
    return self:_Control(config, nil)
end

function SectionMethods:CreateToggle(configuration)
    local config = configuration or {}
    local card = self:_Card("Toggle", 64)
    self:_Text(card, config)

    local track = make("Frame", {
        Active = true,
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -14, 0.5, 0),
        Size = UDim2.fromOffset(42, 23),
        BackgroundColor3 = C.hover,
        BorderSizePixel = 0,
    }, card)
    addCorner(track, 12)
    local knob = make("Frame", {
        Active = true,
        Position = UDim2.fromOffset(3, 3),
        Size = UDim2.fromOffset(17, 17),
        BackgroundColor3 = C.muted,
        BorderSizePixel = 0,
    }, track)
    addCorner(knob, 10)

    local control = self:_Control(config, config.Default == true)
    function control:SetValue(value, silent)
        self.Value = value == true
        if self.Value then
            self.Window:_Tween(track, {BackgroundColor3 = C.accent}, 0.14)
            self.Window:_Tween(knob, {
                Position = UDim2.new(1, -20, 0, 3),
                BackgroundColor3 = Color3.new(1, 1, 1),
            }, 0.14)
        else
            self.Window:_Tween(track, {BackgroundColor3 = C.hover}, 0.14)
            self.Window:_Tween(knob, {
                Position = UDim2.fromOffset(3, 3),
                BackgroundColor3 = C.muted,
            }, 0.14)
        end
        if not silent then self.Window:_Call(self.Callback, self.Value) end
    end

    local function toggle(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            control:SetValue(not control.Value)
        end
    end
    self.Window:_Connect(track.InputBegan, toggle)
    self.Window:_Connect(knob.InputBegan, toggle)
    control:SetValue(control.Value, true)
    return control
end

function SectionMethods:CreateSlider(configuration)
    local config = configuration or {}
    local card = self:_Card("Slider", 81)
    self:_Text(card, config)

    local minimum = tonumber(config.Min) or 0
    local maximum = tonumber(config.Max) or 100
    local step = math.max(0.0001, tonumber(config.Step) or 1)
    if maximum < minimum then minimum, maximum = maximum, minimum end

    local valueText = label(card, "", 11, C.accent2, Enum.Font.GothamBold, {
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -13, 0, 10),
        Size = UDim2.fromOffset(90, 18),
        TextXAlignment = Enum.TextXAlignment.Right,
    })
    local bar = make("Frame", {
        Active = true,
        Position = UDim2.fromOffset(13, 58),
        Size = UDim2.new(1, -26, 0, 5),
        BackgroundColor3 = C.border,
        BorderSizePixel = 0,
    }, card)
    addCorner(bar, 5)
    local fill = make("Frame", {
        Size = UDim2.new(0, 0, 1, 0),
        BackgroundColor3 = C.accent,
        BorderSizePixel = 0,
    }, bar)
    addCorner(fill, 5)

    local control = self:_Control(config, tonumber(config.Default) or minimum)
    local dragging = false
    local function format(value)
        if step < 1 then return string.format("%.2f", value) end
        return tostring(math.floor(value + 0.5))
    end
    function control:SetValue(value, silent)
        value = math.clamp(tonumber(value) or minimum, minimum, maximum)
        value = minimum + math.floor(((value - minimum) / step) + 0.5) * step
        value = math.clamp(value, minimum, maximum)
        self.Value = value
        local ratio = maximum == minimum and 0 or (value - minimum) / (maximum - minimum)
        self.Window:_Tween(fill, {Size = UDim2.new(ratio, 0, 1, 0)}, 0.07)
        valueText.Text = format(value) .. tostring(config.Suffix or "")
        if not silent then self.Window:_Call(self.Callback, value) end
    end
    local function setFromX(x)
        local width = math.max(1, bar.AbsoluteSize.X)
        local ratio = math.clamp((x - bar.AbsolutePosition.X) / width, 0, 1)
        control:SetValue(minimum + (maximum - minimum) * ratio)
    end
    self.Window:_Connect(bar.InputBegan, function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            setFromX(input.Position.X)
        end
    end)
    self.Window:_Connect(self.Window.Services.Input.InputChanged, function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch) then
            setFromX(input.Position.X)
        end
    end)
    self.Window:_Connect(self.Window.Services.Input.InputEnded, function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
    control:SetValue(control.Value, true)
    return control
end

function SectionMethods:CreateDropdown(configuration)
    local config = configuration or {}
    local card = self:_Card("Dropdown", 68)
    self:_Text(card, config)

    local selectButton = button(card, "", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -12, 0.5, 0),
        Size = UDim2.fromOffset(150, 32),
        BackgroundColor3 = C.raised,
        TextColor3 = C.text,
        TextSize = 10,
        TextXAlignment = Enum.TextXAlignment.Left,
    })
    addCorner(selectButton, 7)
    addStroke(selectButton, C.border, 0.2)
    make("UIPadding", {PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 8)}, selectButton)

    local control = self:_Control(config, config.Default)
    control.Options = config.Options or {}
    control.DropdownButton = selectButton

    local function optionName(value)
        for _, option in ipairs(control.Options) do
            if type(option) == "table" and option.Value == value then
                return tostring(option.Name or option.Label or value)
            elseif option == value then
                return tostring(option)
            end
        end
        return value == nil and "Select option" or tostring(value)
    end

    function control:SetValue(value, silent)
        self.Value = value
        selectButton.Text = optionName(value) .. "     ▾"
        if not silent then self.Window:_Call(self.Callback, value) end
    end

    self.Window:_Connect(selectButton.MouseButton1Click, function()
        self.Window:ToggleDropdown(control)
    end)
    control:SetValue(control.Value, true)
    return control
end

function SectionMethods:CreateInput(configuration)
    local config = configuration or {}
    local card = self:_Card("Input", 68)
    self:_Text(card, config)

    local input = make("TextBox", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -12, 0.5, 0),
        Size = UDim2.fromOffset(155, 32),
        BackgroundColor3 = C.raised,
        BorderSizePixel = 0,
        ClearTextOnFocus = false,
        Text = tostring(config.Default or ""),
        PlaceholderText = tostring(config.Placeholder or "Enter value..."),
        PlaceholderColor3 = C.muted,
        TextColor3 = C.text,
        TextSize = 10,
        Font = Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, card)
    addCorner(input, 7)
    addStroke(input, C.border, 0.2)
    make("UIPadding", {PaddingLeft = UDim.new(0, 9), PaddingRight = UDim.new(0, 9)}, input)

    local control = self:_Control(config, input.Text)
    function control:SetValue(value, silent)
        self.Value = tostring(value or "")
        input.Text = self.Value
        if not silent then self.Window:_Call(self.Callback, self.Value) end
    end
    self.Window:_Connect(input.FocusLost, function()
        local value = input.Text
        if config.Numeric then
            value = tonumber(value)
            if value == nil then control:SetValue(control.Value, true) return end
        end
        control.Value = value
        self.Window:_Call(control.Callback, value)
    end)
    return control
end

function SectionMethods:CreateKeybind(configuration)
    local config = configuration or {}
    local card = self:_Card("Keybind", 64)
    self:_Text(card, config)

    local keyButton = button(card, "", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -12, 0.5, 0),
        Size = UDim2.fromOffset(105, 30),
        BackgroundColor3 = C.raised,
        TextColor3 = C.accent2,
        TextSize = 10,
        Font = Enum.Font.GothamBold,
    })
    addCorner(keyButton, 7)
    addStroke(keyButton, C.border, 0.2)

    local control = self:_Control(config, config.Default or Enum.KeyCode.RightShift)
    control.Listening = false
    function control:SetValue(value, silent)
        self.Value = value
        keyButton.Text = typeof(value) == "EnumItem" and value.Name or tostring(value)
        if not silent then self.Window:_Call(self.Callback, value) end
    end

    self.Window:_Connect(keyButton.MouseButton1Click, function()
        control.Listening = true
        keyButton.Text = "Press a key..."
        keyButton.TextColor3 = C.success
    end)
    self.Window:_Connect(self.Window.Services.Input.InputBegan, function(input, processed)
        if control.Listening then
            if input.UserInputType == Enum.UserInputType.Keyboard then
                control.Listening = false
                control:SetValue(input.KeyCode, true)
                keyButton.TextColor3 = C.accent2
            end
            return
        end
        if processed or self.Window.Services.Input:GetFocusedTextBox() then return end
        if input.KeyCode == control.Value then self.Window:_Call(control.Callback, input) end
    end)
    control:SetValue(control.Value, true)
    return control
end

function SectionMethods:CreateLabel(configuration)
    local config = type(configuration) == "string" and {Text = configuration} or (configuration or {})
    local card = self:_Card("Label", 35)
    local text = label(card, config.Text or config.Name or "Label", 11, C.muted, Enum.Font.Gotham, {
        Position = UDim2.fromOffset(12, 0),
        Size = UDim2.new(1, -24, 1, 0),
        TextWrapped = true,
    })
    return {SetText = function(_, value) text.Text = tostring(value) end}
end

function SectionMethods:CreateParagraph(configuration)
    local config = configuration or {}
    local card = self:_Card("Paragraph", 77)
    local title = label(card, config.Title or "Information", 12, C.text, Enum.Font.GothamSemibold, {
        Position = UDim2.fromOffset(13, 9),
        Size = UDim2.new(1, -26, 0, 18),
    })
    local content = label(card, config.Content or "", 10, C.muted, Enum.Font.Gotham, {
        Position = UDim2.fromOffset(13, 31),
        Size = UDim2.new(1, -26, 0, 36),
        TextWrapped = true,
        TextYAlignment = Enum.TextYAlignment.Top,
    })
    return {
        SetTitle = function(_, value) title.Text = tostring(value) end,
        SetContent = function(_, value) content.Text = tostring(value) end,
    }
end

function SectionMethods:CreateDivider()
    self.ControlCount = self.ControlCount + 1
    return make("Frame", {
        Name = "Divider",
        Size = UDim2.new(1, 0, 0, 1),
        BackgroundColor3 = C.border,
        BackgroundTransparency = 0.22,
        BorderSizePixel = 0,
        LayoutOrder = self.ControlCount,
    }, self.Content)
end

function Cosmos:CreateWindow(configuration)
    local window = setmetatable({
        Config = configuration or {},
        Services = services(),
        Connections = {},
        Tabs = {},
        SelectedTab = nil,
        OpenDropdown = nil,
        Destroyed = false,
    }, WindowMethods)
    window:_Build()
    return window
end

function Cosmos:Notify(window, configuration)
    if window and type(window.Notify) == "function" then
        return window:Notify(configuration)
    end
end

return setmetatable(Cosmos, {
    __call = function(self, configuration)
        return self:CreateWindow(configuration)
    end,
})
