local Signal = require("Core.Signal")
local Util = require("Core.Util")

local Theme = {}
Theme.__index = Theme

Theme.Palettes = {
    Midnight = {
        Background = Color3.fromRGB(8, 10, 17),
        BackgroundSoft = Color3.fromRGB(15, 14, 24),
        Sidebar = Color3.fromRGB(8, 12, 19),
        Surface = Color3.fromRGB(14, 19, 29),
        Surface2 = Color3.fromRGB(21, 27, 40),
        Surface3 = Color3.fromRGB(30, 39, 57),
        Card = Color3.fromRGB(12, 17, 27),
        CardTop = Color3.fromRGB(31, 29, 47),
        Border = Color3.fromRGB(67, 76, 101),
        BorderSoft = Color3.fromRGB(46, 54, 76),
        Text = Color3.fromRGB(241, 243, 250),
        TextSoft = Color3.fromRGB(196, 202, 220),
        Muted = Color3.fromRGB(151, 160, 181),
        Muted2 = Color3.fromRGB(111, 122, 147),
        Accent = Color3.fromRGB(105, 139, 255),
        Accent2 = Color3.fromRGB(153, 125, 255),
        AccentDark = Color3.fromRGB(49, 65, 132),
        Success = Color3.fromRGB(67, 207, 155),
        Warning = Color3.fromRGB(239, 185, 87),
        Danger = Color3.fromRGB(230, 91, 116),
        Info = Color3.fromRGB(95, 169, 240),
        Discord = Color3.fromRGB(100, 116, 245),
        Purple = Color3.fromRGB(103, 73, 185),
        Glass = 0.10,
        GlassCard = 0.09,
        GlassStrong = 0.07,
        Overlay = 0.38,
    },

    Graphite = {
        Background = Color3.fromRGB(12, 13, 16),
        BackgroundSoft = Color3.fromRGB(17, 19, 23),
        Sidebar = Color3.fromRGB(11, 13, 16),
        Surface = Color3.fromRGB(22, 24, 29),
        Surface2 = Color3.fromRGB(29, 32, 38),
        Surface3 = Color3.fromRGB(38, 42, 49),
        Card = Color3.fromRGB(18, 20, 25),
        CardTop = Color3.fromRGB(31, 34, 41),
        Border = Color3.fromRGB(63, 68, 78),
        BorderSoft = Color3.fromRGB(47, 52, 61),
        Text = Color3.fromRGB(244, 245, 248),
        TextSoft = Color3.fromRGB(194, 198, 207),
        Muted = Color3.fromRGB(139, 145, 158),
        Muted2 = Color3.fromRGB(104, 111, 124),
        Accent = Color3.fromRGB(114, 151, 255),
        Accent2 = Color3.fromRGB(159, 133, 255),
        AccentDark = Color3.fromRGB(52, 68, 112),
        Success = Color3.fromRGB(68, 207, 149),
        Warning = Color3.fromRGB(242, 184, 82),
        Danger = Color3.fromRGB(234, 91, 111),
        Info = Color3.fromRGB(95, 169, 240),
        Discord = Color3.fromRGB(100, 116, 245),
        Purple = Color3.fromRGB(102, 72, 179),
        Glass = 0.22,
        GlassCard = 0.22,
        GlassStrong = 0.14,
        Overlay = 0.44,
    },

    Frost = {
        Background = Color3.fromRGB(17, 24, 38),
        BackgroundSoft = Color3.fromRGB(24, 33, 50),
        Sidebar = Color3.fromRGB(15, 23, 37),
        Surface = Color3.fromRGB(26, 39, 59),
        Surface2 = Color3.fromRGB(36, 53, 77),
        Surface3 = Color3.fromRGB(49, 69, 97),
        Card = Color3.fromRGB(23, 35, 54),
        CardTop = Color3.fromRGB(46, 63, 87),
        Border = Color3.fromRGB(89, 113, 145),
        BorderSoft = Color3.fromRGB(66, 91, 123),
        Text = Color3.fromRGB(241, 247, 255),
        TextSoft = Color3.fromRGB(203, 218, 237),
        Muted = Color3.fromRGB(150, 174, 202),
        Muted2 = Color3.fromRGB(117, 146, 178),
        Accent = Color3.fromRGB(102, 174, 255),
        Accent2 = Color3.fromRGB(164, 151, 255),
        AccentDark = Color3.fromRGB(50, 88, 142),
        Success = Color3.fromRGB(85, 215, 171),
        Warning = Color3.fromRGB(246, 194, 107),
        Danger = Color3.fromRGB(244, 112, 137),
        Info = Color3.fromRGB(114, 191, 255),
        Discord = Color3.fromRGB(111, 130, 255),
        Purple = Color3.fromRGB(113, 90, 196),
        Glass = 0.3,
        GlassCard = 0.27,
        GlassStrong = 0.2,
        Overlay = 0.3,
    },
}

Theme.Typography = {
    Brand = Enum.Font.GothamBold,
    Heading = Enum.Font.GothamBold,
    Title = Enum.Font.GothamSemibold,
    Body = Enum.Font.Gotham,
    Medium = Enum.Font.GothamMedium,
    Small = Enum.Font.Gotham,
    Mono = Enum.Font.Code,
}

Theme.Metrics = {
    RadiusWindow = 16,
    RadiusCard = 12,
    RadiusControl = 8,
    RadiusPill = 18,
    HeaderHeight = 60,
    SidebarWidth = 190,
    SidebarPadding = 12,
    ControlHeight = 62,
    SectionGap = 16,
    ControlGap = 8,
    PagePadding = 20,
    Border = 1,
    IconSmall = 14,
    IconMedium = 18,
    IconLarge = 24,
}

function Theme.new(name)
    local self = setmetatable({}, Theme)
    self.Name = name or "Midnight"
    self.Current = Util.DeepCopy(Theme.Palettes[self.Name] or Theme.Palettes.Midnight)
    self.Changed = Signal.new()
    self.Custom = {}
    return self
end

function Theme:Get(key, fallback)
    local value = self.Custom[key]
    if value == nil then value = self.Current[key] end
    return value == nil and fallback or value
end

function Theme:Set(name)
    local palette = Theme.Palettes[name]
    if not palette then return false, "Unknown theme: " .. tostring(name) end
    self.Name = name
    self.Current = Util.DeepCopy(palette)
    table.clear(self.Custom)
    self.Changed:Fire("Palette", name, self.Current)
    return true
end

function Theme:SetToken(key, value)
    self.Custom[key] = value
    self.Changed:Fire("Token", key, value)
end

function Theme:SetTokens(values)
    for key, value in pairs(values or {}) do self.Custom[key] = value end
    self.Changed:Fire("Tokens", values)
end

function Theme:ResetToken(key)
    self.Custom[key] = nil
    self.Changed:Fire("TokenReset", key)
end

function Theme:OnChanged(callback)
    return self.Changed:Connect(callback)
end

function Theme:WithAlpha(key, alpha)
    return self:Get(key, Color3.new(1, 1, 1)), alpha or 0
end

function Theme:GetPalette()
    return Util.DeepCopy(self.Current)
end

function Theme:GetPaletteNames()
    local names = {}
    for name in pairs(Theme.Palettes) do table.insert(names, name) end
    table.sort(names)
    return names
end

function Theme:Destroy()
    self.Changed:Destroy()
end

return Theme
