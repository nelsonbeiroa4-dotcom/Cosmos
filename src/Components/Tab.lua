local Util = require("Core.Util")
local Section = require("Components.Section")

local Tab = {}
Tab.__index = Tab

function Tab.new(window, configuration)
    local self = setmetatable({}, Tab)

    self.Window = window
    self.Context = window.Context
    self.Configuration = configuration or {}
    self.Name = tostring(self.Configuration.Name or ("Tab " .. tostring(#window.Tabs + 1)))
    self.Icon = tostring(self.Configuration.Icon or "circle")
    self.Group = tostring(self.Configuration.Group or "CUSTOM")
    self.Description = self.Configuration.Description or ""
    self.Sections = {}
    self.SectionOrder = 0
    self.Destroyed = false

    self.Page = Util.Create("Frame", {
        Name = "Page_" .. self.Name:gsub("%W", ""),
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        Visible = false,
        ZIndex = 8,
    }, window.Content)

    self.Header = Util.Create("Frame", {
        Name = "PageHeader",
        Position = UDim2.fromOffset(20, 14),
        Size = UDim2.new(1, -40, 0, 45),
        BackgroundTransparency = 1,
        ZIndex = 9,
    }, self.Page)

    self.Title = Util.Label(self.Header, self.Name, 19,
        self.Context.Theme:Get("Text"), self.Context.Theme.Typography.Heading, {
            Position = UDim2.fromOffset(0, 0),
            Size = UDim2.new(1, 0, 0, 25),
            ZIndex = 10,
        })

    self.DescriptionLabel = Util.Label(self.Header, self.Description, 10,
        self.Context.Theme:Get("Muted"), self.Context.Theme.Typography.Body, {
            Position = UDim2.fromOffset(1, 27),
            Size = UDim2.new(1, -2, 0, 15),
            TextTruncate = Enum.TextTruncate.AtEnd,
            ZIndex = 10,
        })

    self.Scroll = Util.Create("ScrollingFrame", {
        Name = "PageScroll",
        Position = UDim2.fromOffset(20, 70),
        Size = UDim2.new(1, -40, 1, -84),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = self.Context.Theme:Get("Accent"),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        ZIndex = 9,
    }, self.Page)

    self.Content = Util.Create("Frame", {
        Name = "PageContent",
        Size = UDim2.new(1, -4, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        ZIndex = 9,
    }, self.Scroll)

    self.Layout = Util.List(self.Content, {
        Padding = UDim.new(0, 12),
    })

    return self
end

function Tab:NextSectionOrder()
    self.SectionOrder = self.SectionOrder + 1
    return self.SectionOrder
end

function Tab:CreateSection(title, configuration)
    local section = Section.new(self, title, configuration)
    table.insert(self.Sections, section)
    return section
end

function Tab:_DefaultSection()
    if not self.CurrentSection or self.CurrentSection.Destroyed then
        self.CurrentSection = self:CreateSection("GENERAL")
    end
    return self.CurrentSection
end

function Tab:CreateButton(configuration) return self:_DefaultSection():CreateButton(configuration) end
function Tab:CreateToggle(configuration) return self:_DefaultSection():CreateToggle(configuration) end
function Tab:CreateSlider(configuration) return self:_DefaultSection():CreateSlider(configuration) end
function Tab:CreateDropdown(configuration) return self:_DefaultSection():CreateDropdown(configuration) end
function Tab:CreateMultiDropdown(configuration) return self:_DefaultSection():CreateMultiDropdown(configuration) end
function Tab:CreateInput(configuration) return self:_DefaultSection():CreateInput(configuration) end
function Tab:CreateTextArea(configuration) return self:_DefaultSection():CreateTextArea(configuration) end
function Tab:CreateKeybind(configuration) return self:_DefaultSection():CreateKeybind(configuration) end
function Tab:CreateColorPicker(configuration) return self:_DefaultSection():CreateColorPicker(configuration) end
function Tab:CreateCheckbox(configuration) return self:_DefaultSection():CreateCheckbox(configuration) end
function Tab:CreateParagraph(configuration) return self:_DefaultSection():CreateParagraph(configuration) end
function Tab:CreateLabel(configuration) return self:_DefaultSection():CreateLabel(configuration) end
function Tab:CreateDivider(configuration) return self:_DefaultSection():CreateDivider(configuration) end
function Tab:CreateProgressBar(configuration) return self:_DefaultSection():CreateProgressBar(configuration) end
function Tab:CreateButtonGroup(configuration) return self:_DefaultSection():CreateButtonGroup(configuration) end

function Tab:FindSection(name)
    for _, section in ipairs(self.Sections) do
        if section.Title == name then return section end
    end
    return nil
end

function Tab:RemoveSection(name)
    for index = #self.Sections, 1, -1 do
        local section = self.Sections[index]
        if section.Title == name then
            section:Destroy()
            table.remove(self.Sections, index)
            if self.CurrentSection == section then self.CurrentSection = nil end
            return true
        end
    end
    return false
end

function Tab:Select()
    return self.Window:SelectTab(self)
end

function Tab:SetDescription(value)
    self.Description = tostring(value)
    self.DescriptionLabel.Text = self.Description
end

function Tab:RefreshTheme()
    self.Title.TextColor3 = self.Context.Theme:Get("Text")
    self.DescriptionLabel.TextColor3 = self.Context.Theme:Get("Muted")
    self.Scroll.ScrollBarImageColor3 = self.Context.Theme:Get("Accent")
    for _, section in ipairs(self.Sections) do section:RefreshTheme() end
end

function Tab:Destroy()
    if self.Destroyed then return end
    self.Destroyed = true
    for _, section in ipairs(self.Sections) do section:Destroy() end
    table.clear(self.Sections)
    Util.Destroy(self.Page)
end

return Tab
