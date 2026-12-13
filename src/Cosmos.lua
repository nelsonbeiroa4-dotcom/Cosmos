--[[
    COSMOS UI Library
    Version: 0.3.0
    Lightweight Roblox/Luau UI framework.
    Uses standard Roblox UI/Input APIs; gethui() is an optional parent fallback only.
]]

local Cosmos = {}
Cosmos.__index = Cosmos
Cosmos.Version = "0.3.0"

local function detectEnvironment()
    local executorName = "Unknown"
    if type(identifyexecutor) == "function" then
        local ok, value = pcall(identifyexecutor)
        if ok and value then executorName = tostring(value) end
    end

    local sharedEnvironment = nil
    if type(getgenv) == "function" then
        local ok, value = pcall(getgenv)
        if ok and type(value) == "table" then sharedEnvironment = value end
    end

    local normalized = string.lower(executorName)
    return {
        Executor = executorName,
        IsPotassium = string.find(normalized, "potassium", 1, true) ~= nil,
        HasGetHui = type(gethui) == "function" or type(get_hidden_gui) == "function",
        HasGetGenv = type(getgenv) == "function",
        HasDrawing = type(Drawing) == "table",
        SharedEnvironment = sharedEnvironment,
    }
end

Cosmos.Environment = detectEnvironment()

local WindowMethods = {}
WindowMethods.__index = WindowMethods
local TabMethods = {}
TabMethods.__index = TabMethods
local SectionMethods = {}
SectionMethods.__index = SectionMethods

local C = {
    bg = Color3.fromRGB(8, 11, 18),
    surface = Color3.fromRGB(11, 16, 25),
    raised = Color3.fromRGB(18, 25, 38),
    hover = Color3.fromRGB(29, 39, 57),
    border = Color3.fromRGB(43, 53, 72),
    text = Color3.fromRGB(237, 241, 249),
    muted = Color3.fromRGB(151, 162, 181),
    accent = Color3.fromRGB(91, 132, 255),
    accent2 = Color3.fromRGB(139, 104, 239),
    success = Color3.fromRGB(65, 205, 153),
    violet = Color3.fromRGB(83, 54, 140),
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

    -- Potassium exposes gethui in its UNC environment. Prefer the hidden
    -- container so the UI stays independent from the game's PlayerGui.
    if type(gethui) == "function" then
        local ok, result = pcall(gethui)
        if ok and typeof(result) == "Instance" then
            table.insert(candidates, result)
        end
    elseif type(get_hidden_gui) == "function" then
        local ok, result = pcall(get_hidden_gui)
        if ok and typeof(result) == "Instance" then
            table.insert(candidates, result)
        end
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
        Players = game:GetService("Players"),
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


function WindowMethods:AddHeaderAction(configuration, order)
    if self.Destroyed or not self.HeaderActions then return nil end
    local config = configuration or {}
    local title = tostring(config.Name or config.Title or config.Text or "Action")
    local icon = config.Icon and (tostring(config.Icon) .. "  ") or ""
    local width = tonumber(config.Width) or math.clamp(48 + (#title * 6), 88, 190)

    local control = button(self.HeaderActions, "", {
        Size = UDim2.fromOffset(width, 31),
        BackgroundColor3 = config.Accent and C.accent or C.raised,
        TextColor3 = config.Accent and Color3.new(1, 1, 1) or C.text,
        TextSize = 10,
        Font = Enum.Font.GothamSemibold,
        LayoutOrder = order or 1,
    })
    addCorner(control, 16)
    addStroke(control, config.Accent and C.accent2 or C.border, 0.35)

    if config.Image then
        local image = make("ImageLabel", {
            Position = UDim2.fromOffset(8, 4),
            Size = UDim2.fromOffset(23, 23),
            BackgroundTransparency = 1,
            Image = tostring(config.Image),
            ScaleType = Enum.ScaleType.Crop,
        }, control)
        addCorner(image, 12)
    elseif icon ~= "" then
        label(control, tostring(config.Icon), 13, config.Accent and Color3.new(1, 1, 1) or C.muted, Enum.Font.GothamBold, {
            Position = UDim2.fromOffset(9, 0),
            Size = UDim2.fromOffset(21, 31),
            TextXAlignment = Enum.TextXAlignment.Center,
        })
    end

    label(control, title, 10, config.Accent and Color3.new(1, 1, 1) or C.text, Enum.Font.GothamSemibold, {
        Position = UDim2.fromOffset((config.Image or icon ~= "") and 35 or 12, 0),
        Size = UDim2.new(1, -((config.Image or icon ~= "") and 42 or 20), 1, 0),
        TextTruncate = Enum.TextTruncate.AtEnd,
    })

    self:_Connect(control.MouseEnter, function()
        self:_Tween(control, {
            BackgroundColor3 = config.Accent and Color3.fromRGB(112, 145, 255) or C.hover,
        }, 0.12)
    end)
    self:_Connect(control.MouseLeave, function()
        self:_Tween(control, {
            BackgroundColor3 = config.Accent and C.accent or C.raised,
        }, 0.12)
    end)
    self:_Connect(control.MouseButton1Click, function()
        self:_Call(config.Callback, self, config)
    end)
    return control
end

function WindowMethods:_Build()
    local gui = make("ScreenGui", {
        Name = "CosmosUI",
        ResetOnSpawn = false,
        IgnoreGuiInset = true,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        DisplayOrder = 1000000,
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
        Size = self.Config.Size or (function()
            local camera = self.Services.Workspace.CurrentCamera
            local viewport = camera and camera.ViewportSize or Vector2.new(1280, 720)
            local width = math.max(360, math.min(740, viewport.X - 32))
            local height = math.max(440, math.min(620, viewport.Y - 40))
            return UDim2.fromOffset(width, height)
        end)(),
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
        Size = UDim2.new(1, 0, 0, 64),
        BackgroundColor3 = Color3.fromRGB(11, 15, 23),
        BorderSizePixel = 0,
    }, root)
    self.Topbar = top

    local mark = make("Frame", {
        Position = UDim2.fromOffset(16, 12),
        Size = UDim2.fromOffset(39, 39),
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
        Size = UDim2.new(0, 92, 0, 23),
        TextTruncate = Enum.TextTruncate.AtEnd,
    })
    self.SubtitleLabel = label(top, self.Config.Subtitle or "ROBLOX UI LIBRARY", 8, C.muted, Enum.Font.GothamBold, {
        Position = UDim2.fromOffset(62, 31),
        Size = UDim2.new(0, 96, 0, 13),
        TextTruncate = Enum.TextTruncate.AtEnd,
    })

    local actionHolder = make("Frame", {
        Name = "HeaderActions",
        Position = UDim2.fromOffset(166, 11),
        Size = UDim2.new(1, -270, 0, 42),
        BackgroundTransparency = 1,
    }, top)
    self.HeaderActions = actionHolder
    make("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        HorizontalAlignment = Enum.HorizontalAlignment.Left,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        Padding = UDim.new(0, 8),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, actionHolder)

    for index, action in ipairs(self.Config.HeaderActions or {}) do
        self:AddHeaderAction(action, index)
    end

    local hide = button(top, "—", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -48, 0.5, 0),
        Size = UDim2.fromOffset(26, 28),
        BackgroundTransparency = 1,
        TextColor3 = C.muted,
        TextSize = 18,
    })
    local maximize = button(top, "□", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -78, 0.5, 0),
        Size = UDim2.fromOffset(26, 28),
        BackgroundTransparency = 1,
        TextColor3 = C.muted,
        TextSize = 14,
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
        Position = UDim2.fromOffset(0, 65),
        Size = UDim2.new(0, 192, 1, -65),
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
        Size = UDim2.new(1, -20, 1, -112),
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
        Size = UDim2.new(1, -20, 0, 50),
        BackgroundColor3 = C.surface,
        BorderSizePixel = 0,
    }, sidebar)
    addCorner(footer, 9)
    addStroke(footer, C.border, 0.45)
    local localPlayer = self.Services.Players.LocalPlayer
    local footerAvatar = make("ImageLabel", {
        Position = UDim2.fromOffset(7, 7),
        Size = UDim2.fromOffset(36, 36),
        BackgroundColor3 = C.raised,
        BorderSizePixel = 0,
        Image = localPlayer
            and ("rbxthumb://type=AvatarHeadShot&id=" .. tostring(localPlayer.UserId) .. "&w=100&h=100")
            or "",
        ScaleType = Enum.ScaleType.Crop,
    }, footer)
    addCorner(footerAvatar, 18)
    addStroke(footerAvatar, C.accent, 0.35)

    local dot = make("Frame", {
        AnchorPoint = Vector2.new(1, 1),
        Position = UDim2.new(0, 42, 1, -4),
        Size = UDim2.fromOffset(9, 9),
        BackgroundColor3 = C.success,
        BorderSizePixel = 0,
    }, footer)
    addCorner(dot, 5)

    label(footer, localPlayer and localPlayer.DisplayName or "Player", 10, C.text, Enum.Font.GothamSemibold, {
        Position = UDim2.fromOffset(51, 7),
        Size = UDim2.new(1, -58, 0, 16),
        TextTruncate = Enum.TextTruncate.AtEnd,
    })
    label(footer, (localPlayer and ("@" .. localPlayer.Name) or "Cosmos user") .. "  ·  " .. Cosmos.Version, 8, C.muted, Enum.Font.Gotham, {
        Position = UDim2.fromOffset(51, 24),
        Size = UDim2.new(1, -58, 0, 13),
        TextTruncate = Enum.TextTruncate.AtEnd,
    })

    local content = make("Frame", {
        Name = "Content",
        Position = UDim2.fromOffset(193, 65),
        Size = UDim2.new(1, -193, 1, -65),
        BackgroundColor3 = Color3.fromRGB(13, 17, 27),
        BorderSizePixel = 0,
        ClipsDescendants = true,
    }, root)
    self.Content = content
    addGradient(content, Color3.fromRGB(27, 20, 43), Color3.fromRGB(12, 17, 28), 28)

    local glow = make("Frame", {
        Name = "AmbientGlow",
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, 90, 0, -120),
        Size = UDim2.fromOffset(460, 360),
        BackgroundColor3 = Color3.fromRGB(94, 59, 144),
        BackgroundTransparency = 0.76,
        BorderSizePixel = 0,
        ZIndex = 0,
    }, content)
    addCorner(glow, 300)
    local glowGradient = addGradient(glow, Color3.fromRGB(89, 58, 147), Color3.fromRGB(31, 32, 63), 110)
    glowGradient.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0.25),
        NumberSequenceKeypoint.new(1, 0.95),
    })

    local decor = make("Frame", {
        Name = "Ambient",
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        ZIndex = 0,
    }, content)
    self.Ambient = decor
    for index = 1, 42 do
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
        Position = UDim2.new(1, -18, 0, 78),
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

    self.NormalSize = root.Size
    self.Maximized = false

    self:_Connect(hide.MouseButton1Click, function() self:Toggle() end)
    self:_Connect(maximize.MouseButton1Click, function()
        self.Maximized = not self.Maximized
        if self.Maximized then
            root.Size = UDim2.new(1, -24, 1, -24)
            maximize.Text = "▣"
        else
            root.Size = self.NormalSize
            maximize.Text = "□"
        end
    end)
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

    self:_BuildDefaultTabs()
end

function WindowMethods:CreateTab(configuration, icon)
    if self.Destroyed then return nil end
    local config = configuration
    if type(config) == "string" then config = {Name = config, Icon = icon or "◈"} end
    config = config or {}

    local name = tostring(config.Name or ("Tab " .. tostring(#self.Tabs + 1)))
    local group = string.upper(tostring(config.Group or "CUSTOM"))

    if self.LastTabGroup ~= group then
        self.NavOrder = (self.NavOrder or 0) + 1
        label(self.TabList, group, 9, C.muted, Enum.Font.GothamBold, {
            Size = UDim2.new(1, 0, 0, 18),
            LayoutOrder = self.NavOrder,
        })
        self.LastTabGroup = group
    end

    self.NavOrder = (self.NavOrder or 0) + 1
    local tabButton = button(self.TabList, "", {
        Size = UDim2.new(1, 0, 0, 37),
        BackgroundColor3 = C.surface,
        BackgroundTransparency = 1,
        Text = "",
        LayoutOrder = self.NavOrder,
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

    local pageTitle = label(page, config.Kicker or config.PageTitle or name, config.Kicker and 10 or 21,
        config.Kicker and C.muted or C.text,
        Enum.Font.GothamBold, {
            Position = UDim2.fromOffset(22, config.Kicker and 13 or 17),
            Size = UDim2.new(1, -44, 0, config.Kicker and 20 or 27),
            TextXAlignment = config.Kicker and Enum.TextXAlignment.Center or Enum.TextXAlignment.Left,
        })
    local pageDescription = label(page, config.Description or "Configure your options below.", 11, C.muted, Enum.Font.Gotham, {
        Position = UDim2.fromOffset(23, 45),
        Size = UDim2.new(1, -46, 0, 18),
    })
    if config.Kicker then
        pageTitle.TextTransparency = 0.08
        pageDescription.Visible = false
    end

    local scrollY = config.FreeLayout and (config.Kicker and 55 or 58) or 76
    local scroll = make("ScrollingFrame", {
        Name = "PageContent",
        Position = UDim2.fromOffset(20, scrollY),
        Size = UDim2.new(1, -40, 1, -(scrollY + 15)),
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

    if config.FreeLayout then
        layout:Destroy()
    else
        self:_Connect(layout:GetPropertyChangedSignal("AbsoluteContentSize"), function()
            scroll.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y + 18)
        end)
    end

    local tab = setmetatable({
        Window = self,
        Name = name,
        Button = tabButton,
        SelectedBar = selectedBar,
        Page = page,
        Scroll = scroll,
        Layout = not config.FreeLayout and layout or nil,
        Group = group,
        Sections = {},
        CurrentSection = nil,
    }, TabMethods)

    table.insert(self.Tabs, tab)
    self:_Connect(tabButton.MouseButton1Click, function() self:SelectTab(tab) end)
    if not self.SelectedTab then self:SelectTab(tab) end
    return tab
end


function WindowMethods:_BuildDashboard()
    local dashboardConfig = self.Config.Dashboard or {}
    local profileConfig = dashboardConfig.Profile or self.Config.Profile or {}
    local player = self.Services.Players.LocalPlayer

    local tab = self:CreateTab({
        Name = "Dashboard",
        Icon = "⌂",
        Group = "OVERVIEW",
        Kicker = "YOUR GAMES, AT A GLANCE",
        FreeLayout = true,
        Description = "Your games and current session.",
    })

    local scroll = tab.Scroll
    local displayName = tostring(profileConfig.DisplayName or (player and player.DisplayName) or "Player")
    local username = tostring(profileConfig.Username or (player and player.Name) or "local player")
    local userId = tonumber(profileConfig.UserId or (player and player.UserId))
    local avatar = profileConfig.Avatar

    local profile = make("Frame", {
        Name = "ProfileCard",
        Position = UDim2.fromOffset(0, 0),
        Size = UDim2.new(1, 0, 0, 104),
        BackgroundColor3 = C.surface,
        BorderSizePixel = 0,
        ZIndex = 2,
    }, scroll)
    addCorner(profile, 13)
    addStroke(profile, C.border, 0.15)

    local profileAvatar = make("ImageLabel", {
        Position = UDim2.fromOffset(16, 15),
        Size = UDim2.fromOffset(72, 72),
        BackgroundColor3 = C.raised,
        BorderSizePixel = 0,
        Image = avatar or (userId and ("rbxthumb://type=AvatarHeadShot&id=" .. tostring(userId) .. "&w=150&h=150") or ""),
        ScaleType = Enum.ScaleType.Crop,
        ZIndex = 3,
    }, profile)
    addCorner(profileAvatar, 36)
    addStroke(profileAvatar, C.accent, 0.35)
    local profileStatus = make("Frame", {
        AnchorPoint = Vector2.new(1, 1),
        Position = UDim2.new(0, 91, 1, -16),
        Size = UDim2.fromOffset(13, 13),
        BackgroundColor3 = C.success,
        BorderSizePixel = 0,
        ZIndex = 5,
    }, profile)
    addCorner(profileStatus, 7)
    addStroke(profileStatus, C.surface, 0, 2)

    local hour = tonumber(os.date("%H")) or 12
    local greeting = profileConfig.Greeting or (hour < 12 and "Good morning," or (hour < 18 and "Good afternoon," or "Good evening,"))
    label(profile, greeting, 11, C.muted, Enum.Font.Gotham, {
        Position = UDim2.fromOffset(104, 18),
        Size = UDim2.new(0.48, -104, 0, 17),
        ZIndex = 3,
    })
    label(profile, displayName, 19, C.text, Enum.Font.GothamBold, {
        Position = UDim2.fromOffset(104, 37),
        Size = UDim2.new(0.48, -104, 0, 27),
        ZIndex = 3,
    })
    label(profile, "@" .. username, 10, C.muted, Enum.Font.Gotham, {
        Position = UDim2.fromOffset(105, 66),
        Size = UDim2.new(0.48, -105, 0, 16),
        ZIndex = 3,
    })

    local timeLabel = label(profile, os.date("%H:%M"), 23, C.text, Enum.Font.GothamBold, {
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -20, 0, 18),
        Size = UDim2.new(0, 150, 0, 28),
        TextXAlignment = Enum.TextXAlignment.Right,
        ZIndex = 3,
    })
    local dateLabel = label(profile, os.date("%A, %d %B"), 10, C.muted, Enum.Font.Gotham, {
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -20, 0, 51),
        Size = UDim2.new(0, 190, 0, 18),
        TextXAlignment = Enum.TextXAlignment.Right,
        ZIndex = 3,
    })

    task.spawn(function()
        while timeLabel.Parent and not self.Destroyed do
            timeLabel.Text = os.date("%H:%M")
            dateLabel.Text = os.date("%A, %d %B")
            task.wait(1)
        end
    end)

    label(scroll, "⌖  THIS SERVER", 10, C.muted, Enum.Font.GothamBold, {
        Position = UDim2.fromOffset(2, 119),
        Size = UDim2.new(1, -4, 0, 18),
        ZIndex = 2,
    })

    local gameCard = make("Frame", {
        Name = "CurrentGameCard",
        Position = UDim2.fromOffset(0, 144),
        Size = UDim2.new(1, 0, 0, 128),
        BackgroundColor3 = C.surface,
        BorderSizePixel = 0,
        ZIndex = 2,
    }, scroll)
    addCorner(gameCard, 13)
    addStroke(gameCard, C.border, 0.15)

    local iconHolder = make("Frame", {
        Position = UDim2.fromOffset(16, 15),
        Size = UDim2.fromOffset(96, 98),
        BackgroundColor3 = C.raised,
        BorderSizePixel = 0,
        ZIndex = 3,
    }, gameCard)
    addCorner(iconHolder, 12)
    addGradient(iconHolder, Color3.fromRGB(39, 54, 93), Color3.fromRGB(47, 31, 74), 40)

    local gameIcon = dashboardConfig.GameIcon
        or ("rbxthumb://type=GameIcon&id=" .. tostring(game.PlaceId) .. "&w=150&h=150")

    make("ImageLabel", {
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        Image = tostring(gameIcon),
        ScaleType = Enum.ScaleType.Crop,
        ZIndex = 4,
    }, iconHolder)

    label(gameCard, dashboardConfig.GameName or "Current experience", 17, C.text, Enum.Font.GothamBold, {
        Position = UDim2.fromOffset(128, 27),
        Size = UDim2.new(1, -300, 0, 27),
        TextTruncate = Enum.TextTruncate.AtEnd,
        ZIndex = 3,
    })
    label(gameCard, dashboardConfig.Description or ("Place ID  ·  " .. tostring(game.PlaceId)), 10, C.muted, Enum.Font.Gotham, {
        Position = UDim2.fromOffset(129, 58),
        Size = UDim2.new(1, -300, 0, 20),
        TextTruncate = Enum.TextTruncate.AtEnd,
        ZIndex = 3,
    })

    local status = make("Frame", {
        Position = UDim2.fromOffset(129, 84),
        Size = UDim2.fromOffset(76, 19),
        BackgroundColor3 = Color3.fromRGB(15, 51, 43),
        BorderSizePixel = 0,
        ZIndex = 3,
    }, gameCard)
    addCorner(status, 6)
    label(status, dashboardConfig.Status or "CONNECTED", 8, C.success, Enum.Font.GothamBold, {
        Size = UDim2.fromScale(1, 1),
        TextXAlignment = Enum.TextXAlignment.Center,
        ZIndex = 4,
    })

    local loadCallback = dashboardConfig.OnLoad or dashboardConfig.Callback
    local loadButton = button(gameCard, dashboardConfig.ButtonText or "LOAD SCRIPT", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -17, 0.5, 0),
        Size = UDim2.fromOffset(148, 38),
        BackgroundColor3 = Color3.fromRGB(35, 22, 31),
        TextColor3 = Color3.fromRGB(255, 216, 226),
        TextSize = 10,
        Font = Enum.Font.GothamBold,
        ZIndex = 4,
    })
    addCorner(loadButton, 8)
    addStroke(loadButton, Color3.fromRGB(190, 49, 82), 0.22)
    self:_Connect(loadButton.MouseEnter, function()
        self:_Tween(loadButton, {BackgroundColor3 = Color3.fromRGB(69, 32, 48)}, 0.12)
    end)
    self:_Connect(loadButton.MouseLeave, function()
        self:_Tween(loadButton, {BackgroundColor3 = Color3.fromRGB(35, 22, 31)}, 0.12)
    end)
    self:_Connect(loadButton.MouseButton1Click, function()
        if type(loadCallback) == "function" then
            self:_Call(loadCallback, self)
        else
            self:Notify({
                Title = "No action configured",
                Content = "Set Dashboard.OnLoad in CreateWindow to connect this button.",
                Duration = 3,
            })
        end
    end)

    local community = self.Config.Community or dashboardConfig.Community or {}
    if #community > 0 then
        label(scroll, "↗  COMMUNITY", 10, C.muted, Enum.Font.GothamBold, {
            Position = UDim2.fromOffset(2, 291),
            Size = UDim2.new(1, -4, 0, 18),
            ZIndex = 2,
        })

        local count = math.min(#community, 2)
        for index = 1, count do
            local item = community[index]
            local isRight = index == 2
            local card = make("Frame", {
                Name = "CommunityCard",
                Position = isRight and UDim2.new(0.5, 6, 0, 316) or UDim2.fromOffset(0, 316),
                Size = UDim2.new(0.5, -6, 0, 148),
                BackgroundColor3 = item.Accent and Color3.fromRGB(49, 43, 111) or Color3.fromRGB(38, 48, 96),
                BorderSizePixel = 0,
                ZIndex = 2,
            }, scroll)
            addCorner(card, 12)
            addGradient(card,
                item.Accent and Color3.fromRGB(95, 72, 191) or Color3.fromRGB(90, 112, 220),
                item.Accent and Color3.fromRGB(56, 35, 112) or Color3.fromRGB(52, 62, 153),
                25
            )
            addStroke(card, Color3.fromRGB(135, 148, 255), 0.7)

            label(card, tostring(item.Icon or "◈"), 24, Color3.new(1, 1, 1), Enum.Font.GothamBold, {
                Position = UDim2.fromOffset(15, 13),
                Size = UDim2.fromOffset(34, 34),
                ZIndex = 3,
            })
            label(card, item.Title or "Community", 14, Color3.new(1, 1, 1), Enum.Font.GothamBold, {
                Position = UDim2.fromOffset(55, 13),
                Size = UDim2.new(1, -68, 0, 22),
                ZIndex = 3,
            })
            label(card, item.Description or "", 9, Color3.fromRGB(224, 228, 255), Enum.Font.Gotham, {
                Position = UDim2.fromOffset(16, 53),
                Size = UDim2.new(1, -32, 0, 25),
                TextWrapped = true,
                TextYAlignment = Enum.TextYAlignment.Top,
                ZIndex = 3,
            })

            local action = button(card, item.ButtonText or "OPEN", {
                Position = UDim2.fromOffset(15, 104),
                Size = UDim2.fromOffset(124, 29),
                BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                BackgroundTransparency = 0.82,
                TextColor3 = Color3.new(1, 1, 1),
                TextSize = 9,
                Font = Enum.Font.GothamBold,
                ZIndex = 4,
            })
            addCorner(action, 15)
            self:_Connect(action.MouseButton1Click, function()
                self:_Call(item.Callback, self, item)
            end)
        end
    end

    scroll.CanvasSize = UDim2.new(0, 0, 0, #community > 0 and 480 or 286)
    return tab
end

function WindowMethods:_BuildSupportedGames()
    local tab = self:CreateTab({
        Name = "Supported Games",
        Icon = "▦",
        Group = "LIBRARY",
        Description = "Games and experiences supported by this script.",
    })

    local section = tab:CreateSection("GAME LIBRARY")
    local games = self.Config.SupportedGames or {}

    if #games == 0 then
        section:CreateParagraph({
            Title = "No games added yet",
            Content = "Pass a SupportedGames array to CreateWindow to populate this page.",
        })
    else
        for _, gameItem in ipairs(games) do
            local item = gameItem
            section:CreateButton({
                Name = item.Name or "Supported game",
                Description = item.Description or "Supported experience",
                ButtonText = item.ButtonText or "SELECT",
                Callback = function()
                    if type(item.Callback) == "function" then
                        self:_Call(item.Callback, self, item)
                    else
                        self:Notify({
                            Title = item.Name or "Game selected",
                            Content = "No callback was configured for this game.",
                        })
                    end
                end,
            })
        end
    end

    return tab
end

function WindowMethods:_BuildSettings()
    local tab = self:CreateTab({
        Name = "Settings",
        Icon = "⚙",
        Group = "TOOLS",
        Description = "Customize the interface and window behaviour.",
    })

    local interface = tab:CreateSection("INTERFACE")
    interface:CreateKeybind({
        Name = "Toggle window",
        Description = "Choose the key used to show or hide Cosmos.",
        Default = self.ToggleKey,
        Callback = function(keyCode)
            self.ToggleKey = keyCode
            self:Notify({
                Title = "Toggle key updated",
                Content = "Cosmos now opens with " .. tostring(keyCode.Name) .. ".",
                Duration = 2.5,
            })
        end,
    })

    interface:CreateToggle({
        Name = "Ambient background",
        Description = "Show the subtle background particles.",
        Default = true,
        Callback = function(enabled)
            if self.Ambient then self.Ambient.Visible = enabled end
        end,
    })

    interface:CreateButton({
        Name = "Center window",
        Description = "Move the interface back to the middle of the screen.",
        ButtonText = "CENTER",
        Callback = function()
            self.Root.Position = UDim2.fromScale(0.5, 0.5)
        end,
    })

    local about = tab:CreateSection("ABOUT COSMOS")
    about:CreateParagraph({
        Title = "Cosmos UI  " .. Cosmos.Version,
        Content = "Executor-aware UI framework. Potassium uses UNC gethui and getgenv when available; the visible controls use Roblox UI instances.",
    })

    return tab
end

function WindowMethods:_BuildDefaultTabs()
    self:_BuildDashboard()
    self:_BuildSupportedGames()
    self:_BuildSettings()
    self:SelectTab("Dashboard")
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

function WindowMethods:GetEnvironment()
    return {
        Executor = Cosmos.Environment.Executor,
        IsPotassium = Cosmos.Environment.IsPotassium,
        HasGetHui = Cosmos.Environment.HasGetHui,
        HasGetGenv = Cosmos.Environment.HasGetGenv,
        HasDrawing = Cosmos.Environment.HasDrawing,
    }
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

    if self.SharedWindows and self.SharedKey then
        if self.SharedWindows[self.SharedKey] == self then
            self.SharedWindows[self.SharedKey] = nil
        end
    end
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
    local config = configuration or {}
    local sharedEnvironment = Cosmos.Environment.SharedEnvironment
    local sharedWindows = nil
    local sharedKey = tostring(config.Id or config.Title or "Cosmos")

    if sharedEnvironment then
        if type(sharedEnvironment.__COSMOS_WINDOWS) ~= "table" then
            sharedEnvironment.__COSMOS_WINDOWS = {}
        end
        sharedWindows = sharedEnvironment.__COSMOS_WINDOWS

        local previous = sharedWindows[sharedKey]
        if previous and type(previous.Destroy) == "function" then
            pcall(function() previous:Destroy() end)
        end
    end

    local window = setmetatable({
        Config = config,
        Services = services(),
        Connections = {},
        Tabs = {},
        SelectedTab = nil,
        OpenDropdown = nil,
        SharedWindows = sharedWindows,
        SharedKey = sharedKey,
        Destroyed = false,
    }, WindowMethods)

    window:_Build()

    if sharedWindows then sharedWindows[sharedKey] = window end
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
