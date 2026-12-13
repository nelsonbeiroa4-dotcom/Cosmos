local Util = require("Core.Util")

local Section = {}
Section.__index = Section

function Section.new(tab, title, configuration)
    local self = setmetatable({}, Section)

    self.Tab = tab
    self.Window = tab.Window
    self.Context = tab.Context
    self.Title = tostring(title or "SECTION")
    self.Configuration = configuration or {}
    self.Controls = {}
    self.Order = 0
    self.Destroyed = false

    local heading = Util.Create("Frame", {
        Name = "SectionHeading",
        Size = UDim2.new(1, 0, 0, 21),
        BackgroundTransparency = 1,
        LayoutOrder = tab:NextSectionOrder(),
        ZIndex = 9,
    }, tab.Content)

    self.Heading = Util.Label(heading, string.upper(self.Title), 9,
        self.Context.Theme:Get("Muted"), self.Context.Theme.Typography.Heading, {
            Position = UDim2.fromOffset(1, 0),
            Size = UDim2.new(1, -2, 1, 0),
            ZIndex = 10,
        })

    self.HeadingFrame = heading

    self.Frame = Util.Create("Frame", {
        Name = "Section_" .. self.Title:gsub("%W", ""),
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        LayoutOrder = tab:NextSectionOrder(),
        ZIndex = 9,
    }, tab.Content)

    self.Content = Util.Create("Frame", {
        Name = "SectionControls",
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        ZIndex = 9,
    }, self.Frame)

    self.Layout = Util.List(self.Content, {
        Padding = UDim.new(0, self.Context.Theme.Metrics.ControlGap),
    })

    return self
end

function Section:NextOrder()
    self.Order = self.Order + 1
    return self.Order
end

function Section:AddControl(kind, configuration)
    if self.Destroyed then return nil end
    local component = require("Components." .. kind)
    local control = component.new(self, configuration or {})
    table.insert(self.Controls, control)
    return control
end

function Section:CreateButton(configuration) return self:AddControl("Button", configuration) end
function Section:CreateToggle(configuration) return self:AddControl("Toggle", configuration) end
function Section:CreateSlider(configuration) return self:AddControl("Slider", configuration) end
function Section:CreateDropdown(configuration) return self:AddControl("Dropdown", configuration) end
function Section:CreateMultiDropdown(configuration) return self:AddControl("MultiDropdown", configuration) end
function Section:CreateInput(configuration) return self:AddControl("Input", configuration) end
function Section:CreateTextArea(configuration) return self:AddControl("TextArea", configuration) end
function Section:CreateKeybind(configuration) return self:AddControl("Keybind", configuration) end
function Section:CreateColorPicker(configuration) return self:AddControl("ColorPicker", configuration) end
function Section:CreateCheckbox(configuration) return self:AddControl("Checkbox", configuration) end
function Section:CreateParagraph(configuration) return self:AddControl("Paragraph", configuration) end
function Section:CreateLabel(configuration) return self:AddControl("Label", configuration) end
function Section:CreateDivider(configuration) return self:AddControl("Divider", configuration) end
function Section:CreateProgressBar(configuration) return self:AddControl("ProgressBar", configuration) end
function Section:CreateButtonGroup(configuration) return self:AddControl("ButtonGroup", configuration) end

function Section:FindControl(name)
    for _, control in ipairs(self.Controls) do
        if control.Config and control.Config.Name == name then return control end
    end
    return nil
end

function Section:RemoveControl(name)
    for index = #self.Controls, 1, -1 do
        local control = self.Controls[index]
        if control.Config and control.Config.Name == name then
            control:Destroy()
            table.remove(self.Controls, index)
            return true
        end
    end
    return false
end

function Section:SetTitle(value)
    self.Title = tostring(value)
    self.Heading.Text = string.upper(self.Title)
end

function Section:SetVisible(visible)
    self.HeadingFrame.Visible = visible == true
    self.Frame.Visible = visible == true
end

function Section:RefreshTheme()
    self.Heading.TextColor3 = self.Context.Theme:Get("Muted")
    for _, control in ipairs(self.Controls) do
        if type(control.RefreshTheme) == "function" then
            control:RefreshTheme()
        end
    end
end

function Section:Destroy()
    if self.Destroyed then return end
    self.Destroyed = true

    for _, control in ipairs(self.Controls) do
        control:Destroy()
    end

    table.clear(self.Controls)
    Util.Destroy(self.HeadingFrame)
    Util.Destroy(self.Frame)
end

return Section
