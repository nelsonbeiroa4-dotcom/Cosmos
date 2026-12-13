local Util = require("Core.Util")
local Janitor = require("Core.Janitor")
local Motion = require("Core.Motion")
local Blur = require("Core.Blur")
local Glass = require("Core.Glass")
local Navigation = require("Core.Navigation")
local Tooltip = require("Core.Tooltip")
local Popup = require("Core.Popup")
local Notifications = require("Core.Notifications")
local Dialog = require("Core.Dialog")
local Tab = require("Components.Tab")
local Store = require("Core.Store")
local Search = require("Core.Search")
local Hotkeys = require("Core.Hotkeys")
local Responsive = require("Core.Responsive")
local ShaderGlass = require("Core.ShaderGlass")

local Window = {}
Window.__index = Window

function Window.new(configuration, library)
    local self = setmetatable({}, Window)

    self.Config = configuration or {}
    self.Library = library
    self.Destroyed = false
    self.Visible = true
    self.Maximized = false
    self.Connections = Janitor.new()
    self.Tabs = {}
    self.SelectedTab = nil
    self.ToggleKey = self.Config.ToggleKey or Enum.KeyCode.RightControl
    self.NormalSize = self.Config.Size
    self.HeaderActions = {}
    self.State = {}
    self.Events = {}
    self.GlassTransparency = self.Config.Transparency or 0.10

    local Signal = require("Core.Signal")
    self.Events.ControlChanged = Signal.new()
    self.Events.TabChanged = Signal.new()
    self.Events.Destroying = Signal.new()

    self.Context = {
        Theme = library.Theme.new(self.Config.Theme or "Midnight"),
        Motion = Motion.new(),
        Icon = library.Icon,
    }

    self.Context.Glass = Glass.new(self.Context.Theme, self.Context.Motion)
    self.Context.Blur = Blur.new(self.Config.Blur or {})
    self.Context.Assets = library.Assets.new()
    self.Context.ShaderGlass = ShaderGlass.new(self)
    self:_Build()

    return self
end

function Window:_Connect(signal, callback, key)
    local connection = signal:Connect(callback)
    self.Connections:AddConnection(connection, key)
    return connection
end

function Window:_Tween(object, properties, duration)
    return self.Context.Motion:Create(object, properties, duration)
end

function Window:_Build()
    local parent, parentMode = Util.GetGuiParent()
    self.ParentMode = parentMode

    self.Gui = Util.Create("ScreenGui", {
        Name = "CosmosUI_" .. tostring(self.Config.Id or self.Config.Title or "Window"),
        ResetOnSpawn = false,
        IgnoreGuiInset = true,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        DisplayOrder = 1000000,
    }, parent)

    self.Scale = Util.Create("UIScale", {Scale = 1}, self.Gui)

    local viewport = Util.GetViewport()
    local size = self.Config.Size

    if not size then
        local width = Util.Clamp(viewport.X * 0.62, 700, 760)
        local height = Util.Clamp(viewport.Y * 0.68, 590, 640)
        size = UDim2.fromOffset(width, height)
    end

    self.NormalSize = size

    self.Shadow = self.Context.Glass:Shadow(
        self.Gui,
        size,
        self.Context.Theme.Metrics.RadiusWindow + 2,
        0.38
    )

    self.Shadow.AnchorPoint = Vector2.new(0.5, 0.5)
    self.Shadow.Position = UDim2.fromScale(0.5, 0.5)

    self.Root, self.RootLayers = self.Context.Glass:Panel(self.Gui, {
        Name = "CosmosWindow",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = size,
        Radius = self.Context.Theme.Metrics.RadiusWindow,
        Color = self.Context.Theme:Get("Background"),
        Transparency = self.GlassTransparency,
        BorderTransparency = 0.12,
        BorderThickness = 1,
        Shadow = false,
        ZIndex = 5,
        GradientTop = self.Context.Theme:Get("Surface2"),
        GradientBottom = self.Context.Theme:Get("Background"),
        GradientTopAlpha = 0.38,
        GradientBottomAlpha = 0.68,
        HighlightHeight = 2,
        HighlightTransparency = 0.84,
    })

    self.Root.ClipsDescendants = true
    self.Root.Active = true

    self.Context.Blur:Set(self.Config.Blur or 12, self.Config.BlurEnabled ~= false)

    self.Topbar = Util.Create("Frame", {
        Name = "Topbar",
        Position = UDim2.fromOffset(0, 0),
        Size = UDim2.new(1, 0, 0, self.Context.Theme.Metrics.HeaderHeight),
        BackgroundColor3 = Color3.fromRGB(9, 13, 21),
        BackgroundTransparency = 0.04,
        BorderSizePixel = 0,
        Active = true,
        ZIndex = 10,
    }, self.Root)

    self.Topbar:SetAttribute("CosmosGlass", true)
    self.Topbar:SetAttribute("CosmosBaseTransparency", 0.04)

    Util.Gradient(
        self.Topbar,
        Color3.fromRGB(34, 39, 55),
        Color3.fromRGB(9, 13, 22),
        90,
        NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.12),
            NumberSequenceKeypoint.new(1, 0.35),
        })
    )

    Util.Create("Frame", {
        Position = UDim2.new(0, 0, 1, -1),
        Size = UDim2.new(1, 0, 0, 1),
        BackgroundColor3 = self.Context.Theme:Get("Border"),
        BackgroundTransparency = 0.6,
        BorderSizePixel = 0,
        ZIndex = 11,
    }, self.Topbar)

    self.DragArea = Util.Create("Frame", {
        Name = "DragArea",
        Position = UDim2.fromOffset(190, 0),
        Size = UDim2.new(1, -300, 1, 0),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Active = true,
        ZIndex = 11,
    }, self.Topbar)

    self:_BuildBrand()
    self:_BuildHeaderActions()
    self:_BuildWindowButtons()
    self:_BuildSidebar()
    self:_BuildContent()
    self:_BuildFooter()

    self.Navigation = Navigation.new(self, self.Context, self.Sidebar)
    self.Tooltip = Tooltip.new(self.Gui, self.Context)
    self.Popup = Popup.new(self, self.Context)
    self.Notifications = Notifications.new(self, self.Context, self.Gui)
    self.Dialog = Dialog.new(self, self.Context)
    self.Search = Search.new(self, self.Context)
    self.Hotkeys = Hotkeys.new(self)
    self.Responsive = Responsive.new(self)

    self.Context.Tooltip = self.Tooltip
    self.Context.Popup = self.Popup
    self.Context.Notifications = self.Notifications
    self.Context.Dialog = self.Dialog
    self.Context.Search = self.Search

    self.Store = Store.new(self.Config.Id or self.Config.Title or "Cosmos", self.Config.DefaultConfig or {})
    local storedConfigLoaded = self.Store:Load()

    if storedConfigLoaded then
        local storedTheme = self.Store:Get("theme")
        if type(storedTheme) == "string" then
            self:SetTheme(storedTheme)
        end

        local storedBlur = self.Store:Get("blur")
        if storedBlur ~= nil then
            self.Context.Blur:Set(tonumber(storedBlur) or 0, self.Config.BlurEnabled ~= false)
        end

        local storedKey = self.Store:Get("toggleKey")
        if type(storedKey) == "string" and Enum.KeyCode[storedKey] then
            self:SetToggleKey(Enum.KeyCode[storedKey])
        end
    end

    self:_BindWindow()
    self:_BuildDefaultPages()
    self:SelectTab("Dashboard")

    if self.Config.EnableShaderGlass == true then
        self.Context.ShaderGlass:SetEnabled(true)
    end

    self:Notify({
        Title = self.Config.Title or "Cosmos UI",
        Content = "Interface initialized successfully.",
        Icon = "sparkles",
        Duration = 2.2,
    })
end

function Window:_BuildBrand()
    local brand = Util.Create("Frame", {
        Name = "Brand",
        Position = UDim2.fromOffset(15, 9),
        Size = UDim2.fromOffset(174, 43),
        BackgroundTransparency = 1,
        ZIndex = 12,
    }, self.Topbar)

    local mark = Util.Create("Frame", {
        Position = UDim2.fromOffset(0, 1),
        Size = UDim2.fromOffset(39, 39),
        BackgroundColor3 = self.Context.Theme:Get("AccentDark"),
        BackgroundTransparency = 0,
        BorderSizePixel = 0,
        ZIndex = 13,
    }, brand)

    Util.Corner(mark, 12)
    Util.Gradient(mark, self.Context.Theme:Get("Accent"), self.Context.Theme:Get("Accent2"), 35)
    Util.Stroke(mark, Color3.fromRGB(193, 199, 255), 0.72, 1)

    self.Context.Icon:Create(mark, "orbit", 23, Color3.new(1, 1, 1), {
        Position = UDim2.fromOffset(8, 8),
        ZIndex = 14,
        Stroke = 1.55,
    })

    self.TitleLabel = Util.Label(brand, self.Config.Title or "COSMOS", 17,
        self.Context.Theme:Get("Text"), self.Context.Theme.Typography.Brand, {
            Position = UDim2.fromOffset(49, 1),
            Size = UDim2.fromOffset(124, 21),
            ZIndex = 14,
            TextTruncate = Enum.TextTruncate.AtEnd,
        })

    self.SubtitleLabel = Util.Label(brand, self.Config.Subtitle or "ROBLOX UI LIBRARY", 8,
        self.Context.Theme:Get("Muted"), self.Context.Theme.Typography.Heading, {
            Position = UDim2.fromOffset(50, 23),
            Size = UDim2.fromOffset(123, 12),
            ZIndex = 14,
            TextTruncate = Enum.TextTruncate.AtEnd,
        })

    self.Brand = brand
end

function Window:_BuildHeaderActions()
function Window:_BuildHeaderActions()
    local holder = Util.Create("Frame", {
        Name = "HeaderActions",
        Position = UDim2.fromOffset(202, 11),
        Size = UDim2.new(1, -330, 0, 40),
        BackgroundTransparency = 1,
        ZIndex = 12,
    }, self.Topbar)

    Util.List(holder, {
        FillDirection = Enum.FillDirection.Horizontal,
        HorizontalAlignment = Enum.HorizontalAlignment.Left,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        Padding = UDim.new(0, 7),
    })

    self.HeaderActionHolder = holder

    local defaults = self.Config.HeaderActions

    if defaults == nil then
        defaults = {
            {
                Name = self.Config.GameName or "Current experience",
                Icon = "gamepad-2",
                Width = 184,
                Callback = function()
                    self:SelectTab("Dashboard")
                end,
            },
            {
                Name = tostring(self.Config.GameCount or 244) .. " games",
                Icon = "layout-grid",
                Width = 108,
                Callback = function()
                    self:SelectTab("Supported Games")
                end,
            },
            {
                Name = "Discord",
                Icon = "discord",
                Width = 96,
                Accent = true,
                Callback = function()
                    if self.Config.DiscordCallback then
                        Util.Safe(self.Config.DiscordCallback, self)
                    else
                        self:Notify({
                            Title = "Discord",
                            Content = "Configure DiscordCallback in CreateWindow.",
                        })
                    end
                end,
            },
        }
    end

    for index, action in ipairs(defaults) do
        self:AddHeaderAction(action, index)
    end
end

function Window:AddHeaderAction(configuration, order)
    if self.Destroyed then return nil end

    local config = configuration or {}
    local title = tostring(config.Name or config.Title or "Action")
    local iconName = tostring(config.Icon or "")
    local width = config.Width or math.max(80, 46 + #title * 6.1)

    local action = Util.Button(self.HeaderActionHolder, "", {
        Size = UDim2.fromOffset(width, 32),
        BackgroundColor3 = config.Accent
            and self.Context.Theme:Get("Discord")
            or self.Context.Theme:Get("Surface2"),
        BackgroundTransparency = config.Accent and 0 or 0.06,
        Text = "",
        LayoutOrder = order or #self.HeaderActions + 1,
        ZIndex = 13,
    })

    Util.Corner(action, 17)
    local border = Util.Stroke(
        action,
        config.Accent and self.Context.Theme:Get("Accent2") or self.Context.Theme:Get("Border"),
        config.Accent and 0.48 or 0.68
    )

    local icon = self.Context.Icon:Create(action, iconName ~= "" and iconName or "circle", 14,
        config.Accent and Color3.new(1, 1, 1) or self.Context.Theme:Get("Muted"), {
            Position = UDim2.fromOffset(10, 9),
            ZIndex = 15,
        })

    local text = Util.Label(action, title, 10,
        config.Accent and Color3.new(1, 1, 1) or self.Context.Theme:Get("Text"),
        self.Context.Theme.Typography.Medium, {
            Position = UDim2.fromOffset(31, 0),
            Size = UDim2.new(1, -38, 1, 0),
            ZIndex = 15,
            TextXAlignment = Enum.TextXAlignment.Center,
            TextTruncate = Enum.TextTruncate.AtEnd,
        })

    action.MouseEnter:Connect(function()
        self:_Tween(action, {BackgroundTransparency = config.Accent and 0.02 or 0}, 0.12)
        self:_Tween(border, {Transparency = 0.26}, 0.12)
    end)

    action.MouseLeave:Connect(function()
        self:_Tween(action, {BackgroundTransparency = config.Accent and 0 or 0.1}, 0.12)
        self:_Tween(border, {Transparency = config.Accent and 0.55 or 0.72}, 0.12)
    end)

    action.MouseButton1Click:Connect(function()
        Util.Safe(config.Callback, self, config)
    end)

    local record = {
        Button = action,
        Icon = icon,
        Label = text,
        Configuration = config,
        Border = border,
    }

    table.insert(self.HeaderActions, record)
    return record
end

function Window:_BuildWindowButtons()
    local holder = Util.Create("Frame", {
        Position = UDim2.new(1, -103, 0, 10),
        Size = UDim2.fromOffset(92, 40),
        BackgroundTransparency = 1,
        ZIndex = 12,
    }, self.Topbar)

    local function add(name, iconName, x, callback)
        local button = Util.Button(holder, "", {
            Position = UDim2.fromOffset(x, 0),
            Size = UDim2.fromOffset(27, 35),
            BackgroundTransparency = 1,
            Text = "",
            ZIndex = 13,
        })

        local icon = self.Context.Icon:Create(button, iconName, 13, self.Context.Theme:Get("Muted"), {
            Position = UDim2.fromOffset(7, 11),
            ZIndex = 14,
        })

        button.MouseEnter:Connect(function()
            button.BackgroundTransparency = 0
            button.BackgroundColor3 = self.Context.Theme:Get("Surface3")
            icon:SetColor(self.Context.Theme:Get("Text"))
        end)

        button.MouseLeave:Connect(function()
            button.BackgroundTransparency = 1
            icon:SetColor(self.Context.Theme:Get("Muted"))
        end)

        button.MouseButton1Click:Connect(callback)
        return button
    end

    self.MinimizeButton = add("Minimize", "minus", 0, function()
        self:SetVisible(false)
    end)

    self.MaximizeButton = add("Maximize", "maximize", 31, function()
        self:Maximize()
    end)

    self.CloseButton = add("Close", "x", 62, function()
        self:Destroy()
    end)
end

function Window:_BuildSidebar()
    local width = self.Config.SidebarWidth or self.Context.Theme.Metrics.SidebarWidth

    self.Sidebar = Util.Create("Frame", {
        Name = "Sidebar",
        Position = UDim2.fromOffset(0, self.Context.Theme.Metrics.HeaderHeight),
        Size = UDim2.new(0, width, 1, -self.Context.Theme.Metrics.HeaderHeight),
        BackgroundColor3 = self.Context.Theme:Get("Sidebar"),
        BackgroundTransparency = 0.04,
        BorderSizePixel = 0,
        ZIndex = 8,
    }, self.Root)

    self.Sidebar:SetAttribute("CosmosGlass", true)
    self.Sidebar:SetAttribute("CosmosBaseTransparency", 0.04)
    Util.Stroke(self.Sidebar, self.Context.Theme:Get("Border"), 0.88)

    Util.Label(self.Sidebar, "SELECT TAB", 9,
        self.Context.Theme:Get("Muted"), self.Context.Theme.Typography.Heading, {
            Position = UDim2.fromOffset(17, 15),
            Size = UDim2.new(1, -30, 0, 17),
            ZIndex = 10,
        })

    self.SidebarWidth = width
end

function Window:_BuildContent()
    self.Content = Util.Create("Frame", {
        Name = "Content",
        Position = UDim2.fromOffset(self.SidebarWidth, self.Context.Theme.Metrics.HeaderHeight),
        Size = UDim2.new(1, -self.SidebarWidth, 1, -self.Context.Theme.Metrics.HeaderHeight),
        BackgroundColor3 = Color3.fromRGB(17, 15, 25),
        BackgroundTransparency = 0.13,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        ZIndex = 7,
    }, self.Root)

    self.Content:SetAttribute("CosmosGlass", true)
    self.Content:SetAttribute("CosmosBaseTransparency", 0.13)

    Util.Gradient(
        self.Content,
        Color3.fromRGB(48, 37, 64),
        Color3.fromRGB(12, 13, 22),
        24,
        NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.18),
            NumberSequenceKeypoint.new(0.55, 0.44),
            NumberSequenceKeypoint.new(1, 0.68),
        })
    )

    local glow = Util.Create("Frame", {
        Name = "AmbientGlow",
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, 118, 0, -156),
        Size = UDim2.fromOffset(500, 390),
        BackgroundColor3 = Color3.fromRGB(139, 103, 207),
        BackgroundTransparency = 0.88,
        BorderSizePixel = 0,
        ZIndex = 7,
    }, self.Content)
    Util.Corner(glow, 300)
    Util.Gradient(glow, Color3.fromRGB(148, 112, 218), Color3.fromRGB(75, 67, 144), 35,
        NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.55),
            NumberSequenceKeypoint.new(1, 1),
        }))

    local lowerGlow = Util.Create("Frame", {
        Name = "AmbientGlowLower",
        AnchorPoint = Vector2.new(0, 1),
        Position = UDim2.new(0, -100, 1, 140),
        Size = UDim2.fromOffset(390, 310),
        BackgroundColor3 = Color3.fromRGB(89, 106, 194),
        BackgroundTransparency = 0.92,
        BorderSizePixel = 0,
        ZIndex = 7,
    }, self.Content)
    Util.Corner(lowerGlow, 300)
    Util.Gradient(lowerGlow, Color3.fromRGB(91, 112, 205), Color3.fromRGB(48, 48, 115), 25,
        NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.62),
            NumberSequenceKeypoint.new(1, 1),
        }))

    self.Ambient = Util.Create("Frame", {
        Name = "CosmosAmbient",
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        ZIndex = 7,
    }, self.Content)

    for index = 1, 58 do
        local bright = index % 9 == 0
        local dotSize = bright and math.random(2, 3) or math.random(1, 2)
        local dot = Util.Create("Frame", {
            Position = UDim2.new(math.random(3, 97) / 100, 0, math.random(4, 96) / 100, 0),
            Size = UDim2.fromOffset(dotSize, dotSize),
            BackgroundColor3 = bright and Color3.fromRGB(221, 216, 255)
                or (index % 4 == 0 and Color3.fromRGB(161, 143, 226)
                or Color3.fromRGB(198, 202, 221)),
            BackgroundTransparency = bright and 0.46 or math.random(55, 82) / 100,
            BorderSizePixel = 0,
            ZIndex = 7,
        }, self.Ambient)
        Util.Corner(dot, 5)
    end

    local flares = {
        {x = 0.16, y = 0.24, size = 21},
        {x = 0.40, y = 0.13, size = 28},
        {x = 0.72, y = 0.24, size = 18},
        {x = 0.83, y = 0.69, size = 15},
        {x = 0.30, y = 0.82, size = 13},
    }

    for index, flare in ipairs(flares) do
        local holder = Util.Create("Frame", {
            Name = "StarFlare",
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.new(flare.x, 0, flare.y, 0),
            Size = UDim2.fromOffset(flare.size, flare.size),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ZIndex = 7,
        }, self.Ambient)

        local vertical = Util.Create("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.new(0, 1, 1, 0),
            BackgroundColor3 = Color3.fromRGB(230, 228, 255),
            BackgroundTransparency = index == 2 and 0.52 or 0.66,
            BorderSizePixel = 0,
            ZIndex = 7,
        }, holder)
        Util.Gradient(vertical, Color3.fromRGB(255, 255, 255), Color3.fromRGB(174, 159, 236), 90,
            NumberSequence.new({
                NumberSequenceKeypoint.new(0, 1),
                NumberSequenceKeypoint.new(0.5, 0.14),
                NumberSequenceKeypoint.new(1, 1),
            }))

        local horizontal = Util.Create("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.new(1, 0, 0, 1),
            BackgroundColor3 = Color3.fromRGB(230, 228, 255),
            BackgroundTransparency = index == 2 and 0.52 or 0.66,
            BorderSizePixel = 0,
            ZIndex = 7,
        }, holder)
        Util.Gradient(horizontal, Color3.fromRGB(255, 255, 255), Color3.fromRGB(174, 159, 236), 0,
            NumberSequence.new({
                NumberSequenceKeypoint.new(0, 1),
                NumberSequenceKeypoint.new(0.5, 0.14),
                NumberSequenceKeypoint.new(1, 1),
            }))

        local center = Util.Create("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(3, 3),
            BackgroundColor3 = Color3.fromRGB(245, 242, 255),
            BackgroundTransparency = 0.24,
            BorderSizePixel = 0,
            ZIndex = 8,
        }, holder)
        Util.Corner(center, 3)
    end
end
function Window:_BuildFooter()
    self.Footer = Util.Create("Frame", {
        Name = "ProfileFooter",
        AnchorPoint = Vector2.new(0, 1),
        Position = UDim2.new(0, 10, 1, -10),
        Size = UDim2.new(1, -20, 0, 48),
        BackgroundColor3 = self.Context.Theme:Get("Surface"),
        BackgroundTransparency = 0.07,
        BorderSizePixel = 0,
        ZIndex = 15,
    }, self.Sidebar)

    Util.Corner(self.Footer, 9)
    self.Footer:SetAttribute("CosmosGlass", true)
    self.Footer:SetAttribute("CosmosBaseTransparency", 0.07)
    Util.Stroke(self.Footer, self.Context.Theme:Get("Border"), 0.5)

    local players = Util.Service("Players")
    local player = players and players.LocalPlayer

    local avatar = Util.Image(self.Footer,
        player and ("rbxthumb://type=AvatarHeadShot&id=" .. tostring(player.UserId) .. "&w=100&h=100") or "",
        {
            Position = UDim2.fromOffset(7, 6),
            Size = UDim2.fromOffset(36, 36),
            ScaleType = Enum.ScaleType.Crop,
            ZIndex = 16,
        })

    Util.Corner(avatar, 18)
    Util.Stroke(avatar, self.Context.Theme:Get("Accent"), 0.4)

    local status = Util.Create("Frame", {
        Position = UDim2.fromOffset(35, 33),
        Size = UDim2.fromOffset(10, 10),
        BackgroundColor3 = self.Context.Theme:Get("Success"),
        BorderSizePixel = 0,
        ZIndex = 18,
    }, self.Footer)

    Util.Corner(status, 6)
    Util.Stroke(status, self.Context.Theme:Get("Surface"), 0.1, 1.5)

    Util.Label(self.Footer, player and player.DisplayName or "Player", 11,
        self.Context.Theme:Get("Text"), self.Context.Theme.Typography.Medium, {
            Position = UDim2.fromOffset(50, 7),
            Size = UDim2.new(1, -58, 0, 15),
            TextTruncate = Enum.TextTruncate.AtEnd,
            ZIndex = 17,
        })

    self.FooterUsername = Util.Label(self.Footer, player and ("@" .. player.Name) or "Cosmos user", 9,
        self.Context.Theme:Get("Muted"), self.Context.Theme.Typography.Body, {
            Position = UDim2.fromOffset(50, 24),
            Size = UDim2.new(1, -58, 0, 13),
            TextTruncate = Enum.TextTruncate.AtEnd,
            ZIndex = 17,
        })

    self.FooterAvatar = avatar
    self.FooterDisplay = player and player.DisplayName or "Player"
end

function Window:_BindWindow()
    local inputService = Util.Service("UserInputService")
    local dragging = false
    local dragStart = nil
    local startPosition = nil
    local root = self.Root

    self:_Connect(self.DragArea.InputBegan, function(input)
        if not Util.IsPrimaryInput(input) then return end
        dragging = true
        dragStart = input.Position
        startPosition = root.Position
    end, "TopbarDrag")

    self:_Connect(inputService.InputChanged, function(input)
        if not dragging or not Util.IsMovementInput(input) then return end
        local delta = input.Position - dragStart
        root.Position = UDim2.new(
            startPosition.X.Scale,
            startPosition.X.Offset + delta.X,
            startPosition.Y.Scale,
            startPosition.Y.Offset + delta.Y
        )
        self.Shadow.Position = root.Position
        self.Context.ShaderGlass:Update()
    end, "WindowDragMove")

    self:_Connect(inputService.InputEnded, function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end, "WindowDragEnd")

    self:_Connect(self.Root:GetPropertyChangedSignal("AbsoluteSize"), function()
        self:_UpdateScale()
        self.Context.ShaderGlass:Update()
    end, "WindowScale")

    self.Hotkeys:Register("ToggleWindow", self.ToggleKey, function()
        self:Toggle()
    end)

    self.Hotkeys:Register("Search", Enum.KeyCode.F, function()
        self.Search:Open()
    end, {IgnoreGameProcessed = true})
end

function Window:_UpdateScale()
    if not self.Scale then return end
    local viewport = Util.GetViewport()
    local widthScale = viewport.X / 920
    local heightScale = viewport.Y / 720
    local scale = Util.Clamp(math.min(widthScale, heightScale), 0.58, 1.08)
    self.Scale.Scale = scale
end

function Window:_BuildDefaultPages()
    local Dashboard = require("Pages.Dashboard")
    local SupportedGames = require("Pages.SupportedGames")
    local Settings = require("Pages.Settings")

    Dashboard.Build(self)
    SupportedGames.Build(self)
    Settings.Build(self)

    for _, customTab in ipairs(self.Config.Tabs or {}) do
        self:CreateTab(customTab)
    end
end

function Window:CreateTab(configuration)
    if self.Destroyed then return nil end

    local tab = Tab.new(self, configuration or {})
    table.insert(self.Tabs, tab)

    self.Navigation:Add(
        tab.Name,
        tab.Icon,
        tab.Group,
        function()
            self:SelectTab(tab)
        end,
        tab.Page
    )

    if not self.SelectedTab then self:SelectTab(tab) end
    return tab
end

function Window:SelectTab(tabOrName)
    local selected = nil

    for _, tab in ipairs(self.Tabs) do
        if tab == tabOrName or tab.Name == tabOrName then
            selected = tab
            break
        end
    end

    if not selected then return false end

    for _, tab in ipairs(self.Tabs) do
        tab.Page.Visible = tab == selected
    end

    self.SelectedTab = selected
    self.Navigation:Select(selected.Name, true)
    self.Events.TabChanged:Fire(selected)

    if self.Popup then self.Popup:Close() end
    if self.Tooltip then self.Tooltip:Hide() end

    if self.Search and self.Search.Visible then
        self.Search:Close()
    end

    return true
end

function Window:GetTab(name)
    for _, tab in ipairs(self.Tabs) do
        if tab.Name == name then return tab end
    end
    return nil
end

function Window:SetTitle(title, subtitle)
    if title ~= nil then self.TitleLabel.Text = tostring(title) end
    if subtitle ~= nil then self.SubtitleLabel.Text = tostring(subtitle) end
end

function Window:SetVisible(visible)
    if self.Destroyed then return end

    self.Visible = visible == true
    self.Root.Visible = self.Visible
    self.Shadow.Visible = self.Visible

    if self.Visible then
        self.Context.Blur:Enable()
    else
        self.Context.Blur:Disable()
        if self.Popup then self.Popup:Close() end
        if self.Tooltip then self.Tooltip:Hide() end
        if self.Search and self.Search.Visible then self.Search:Close() end
    end
end

function Window:Toggle()
    self:SetVisible(not self.Visible)
end

function Window:Maximize()
    if self.Destroyed then return end

    self.Maximized = not self.Maximized

    if self.Maximized then
        self.Root.Size = UDim2.new(1, -28, 1, -28)
        self.Root.Position = UDim2.fromScale(0.5, 0.5)
    else
        self.Root.Size = self.NormalSize
        self.Root.Position = UDim2.fromScale(0.5, 0.5)
    end

    self.Shadow.Size = self.Root.Size
    self.Shadow.Position = self.Root.Position
    self.Context.ShaderGlass:Update()
end

function Window:SetTheme(name)
    local ok, err = self.Context.Theme:Set(name)
    if not ok then return false, err end
    self:RefreshTheme()
    return true
end

function Window:RefreshTheme()
    for _, tab in ipairs(self.Tabs) do tab:RefreshTheme() end

    self.Sidebar.BackgroundColor3 = self.Context.Theme:Get("Sidebar")
    self.Content.BackgroundColor3 = self.Context.Theme:Get("BackgroundSoft")
    self.Root.BackgroundColor3 = self.Context.Theme:Get("Background")
    self.Topbar.BackgroundColor3 = self.Context.Theme:Get("Background")
    self.Footer.BackgroundColor3 = self.Context.Theme:Get("Surface")
end

function Window:SetBlur(enabled, amount)
    if amount then self.Context.Blur:SetStrength(amount) end
    if enabled then self.Context.Blur:Enable() else self.Context.Blur:Disable() end
end

function Window:SetTransparency(value)
    self.GlassTransparency = Util.Clamp(tonumber(value) or self.GlassTransparency, 0.05, 0.55)
    self.Root.BackgroundTransparency = self.GlassTransparency
    self.RootLayers.Border.Transparency = Util.Clamp(self.GlassTransparency * 0.65, 0.08, 0.7)

    for _, object in ipairs(self.Gui:GetDescendants()) do
        if object:GetAttribute("CosmosGlass") then
            local base = object:GetAttribute("CosmosBaseTransparency")
            if base then
                object.BackgroundTransparency = Util.Clamp(base + (self.GlassTransparency - 0.10), 0.03, 0.68)
            end
        end
    end
end

function Window:GetEnvironment()
    local environment = Util.GetEnvironment()
    environment.ParentMode = self.ParentMode
    environment.Version = self.Library.Version
    environment.GuiCreated = self.Gui ~= nil and self.Gui.Parent ~= nil
    environment.BlurAvailable = self.Context.Blur:IsAvailable()
    environment.ShaderAvailable = self.Context.ShaderGlass.Available
    environment.ShaderEnabled = self.Context.ShaderGlass.Enabled
    return environment
end

function Window:Notify(configuration)
    return self.Notifications:Push(configuration)
end

function Window:DialogBox(configuration)
    return self.Dialog:Show(configuration)
end

function Window:Confirm(title, content, callback)
    return self.Dialog:Confirm(title, content, callback)
end

function Window:AddSearchItem(name, kind, callback, description, icon, data)
    return self.Search:Register(name, kind, callback, description, icon, data)
end

function Window:SaveConfiguration()
    self.Store:Set("theme", self.Context.Theme.Name)
    self.Store:Set("toggleKey", self.ToggleKey.Name)
    self.Store:Set("blur", self.Context.Blur.Size)
    return self.Store:Save()
end

function Window:LoadConfiguration()
    local ok, err = self.Store:Load()
    if not ok then return false, err end

    local theme = self.Store:Get("theme")
    if theme then self:SetTheme(theme) end

    local blur = self.Store:Get("blur")
    if blur ~= nil then self:SetBlur(true, tonumber(blur) or 0) end

    local toggleKey = self.Store:Get("toggleKey")
    if type(toggleKey) == "string" and Enum.KeyCode[toggleKey] then
        self:SetToggleKey(Enum.KeyCode[toggleKey])
    end

    return true
end

function Window:SetToggleKey(keyCode)
    self.ToggleKey = keyCode
    self.Hotkeys:SetKey("ToggleWindow", keyCode)
end

function Window:Destroy()
    if self.Destroyed then return end
    self.Events.Destroying:Fire(self)
    self.Destroyed = true

    if self.Search then self.Search:Destroy() end
    if self.Hotkeys then self.Hotkeys:Destroy() end
    if self.Responsive then self.Responsive:Destroy() end
    if self.Context.ShaderGlass then self.Context.ShaderGlass:Destroy() end
    if self.Popup then self.Popup:Destroy() end
    if self.Tooltip then self.Tooltip:Destroy() end
    if self.Notifications then self.Notifications:Destroy() end
    if self.Dialog then self.Dialog:Destroy() end

    for _, tab in ipairs(self.Tabs) do tab:Destroy() end
    table.clear(self.Tabs)

    if self.Navigation then self.Navigation:Destroy() end
    if self.Store then self.Store:Destroy() end

    self.Context.Blur:Destroy()
    self.Context.Assets:Destroy()
    self.Context.Motion:Destroy()
    self.Context.Theme:Destroy()
    self.Context.Glass:Destroy()
    self.Events.ControlChanged:Destroy()
    self.Events.TabChanged:Destroy()
    self.Events.Destroying:Destroy()
    self.Connections:Destroy()

    Util.Destroy(self.Gui)
    Util.Destroy(self.Shadow)

    local key = tostring(self.Config.Id or self.Config.Title or "Cosmos")

    local shared = Util.GetEnvironment().Shared
    if shared and type(shared.__COSMOS_WINDOWS) == "table" then
        if shared.__COSMOS_WINDOWS[key] == self then shared.__COSMOS_WINDOWS[key] = nil end
    end

    if self.Library and type(self.Library._Windows) == "table"
        and self.Library._Windows[key] == self then
        self.Library._Windows[key] = nil
    end

    if type(self.Config.OnDestroy) == "function" then
        Util.Safe(self.Config.OnDestroy)
    end
end

return Window
