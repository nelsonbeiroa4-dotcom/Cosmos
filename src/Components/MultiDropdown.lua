local Util = require("Core.Util")
local Base = require("Components.ControlBase")

local MultiDropdown = {}
MultiDropdown.__index = MultiDropdown

function MultiDropdown.new(section, configuration)
    local self = setmetatable({}, MultiDropdown)
    self.Base = Base.new(section, "MultiDropdown", configuration, 68)
    self.Frame = self.Base.Frame
    self.Context = self.Base.Context
    self.Config = self.Base.Config
    self.Options = self.Config.Options or {}
    self.SelectedValues = {}
    self.Destroyed = false

    for _, value in ipairs(self.Config.Default or {}) do
        self.SelectedValues[value] = true
    end

    self.Base.ControlHolder.Size = UDim2.fromOffset(self.Config.Width or 150, 33)

    self.Button = Util.Button(self.Base.ControlHolder, "", {
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = self.Context.Theme:Get("Surface2"),
        BackgroundTransparency = 0.1,
        Text = "",
        ZIndex = 15,
    })
    Util.Corner(self.Button, 7)
    self.Border = Util.Stroke(self.Button, self.Context.Theme:Get("Border"), 0.48)

    self.SelectedText = Util.Label(self.Button, "", 9,
        self.Context.Theme:Get("Text"), self.Context.Theme.Typography.Medium, {
            Position = UDim2.fromOffset(10, 0),
            Size = UDim2.new(1, -34, 1, 0),
            TextTruncate = Enum.TextTruncate.AtEnd,
            ZIndex = 16,
        })

    self.Chevron = self.Context.Icon:Create(self.Button, "chevron-down", 13,
        self.Context.Theme:Get("Muted"), {
            Position = UDim2.new(1, -22, 0, 10),
            ZIndex = 16,
        })

    self.Base:Connect(self.Button.MouseButton1Click, function()
        if not self.Base.Disabled then self:Open() end
    end)

    self:_RefreshText()
    return self
end

function MultiDropdown:_Option(option)
    if type(option) == "table" then
        return option.Value, tostring(option.Name or option.Label or option.Value)
    end
    return option, tostring(option)
end

function MultiDropdown:_RefreshText()
    local values = {}

    for _, option in ipairs(self.Options) do
        local value, label = self:_Option(option)
        if self.SelectedValues[value] then table.insert(values, label) end
    end

    if #values == 0 then
        self.SelectedText.Text = self.Config.Placeholder or "Select options"
    elseif #values <= 2 then
        self.SelectedText.Text = table.concat(values, ", ")
    else
        self.SelectedText.Text = tostring(#values) .. " selected"
    end
end

function MultiDropdown:Open()
    if self.Destroyed then return end

    local width = self.Config.Width or self.Button.AbsoluteSize.X
    local height = math.min(self.Config.MaxHeight or 240, #self.Options * 34 + 42)

    local popup = self.Window.Popup:Create({
        Width = width,
        Height = height,
        Position = self.Window.Popup:PlaceNear(self.Button, width, height),
    })

    local search = Util.Create("TextBox", {
        Size = UDim2.new(1, 0, 0, 30),
        BackgroundColor3 = self.Context.Theme:Get("Surface2"),
        BackgroundTransparency = 0.05,
        BorderSizePixel = 0,
        Text = "",
        PlaceholderText = "Search options...",
        PlaceholderColor3 = self.Context.Theme:Get("Muted"),
        TextColor3 = self.Context.Theme:Get("Text"),
        TextSize = 9,
        Font = self.Context.Theme.Typography.Body,
        ClearTextOnFocus = false,
        ZIndex = 205,
    }, popup.Content)

    Util.Corner(search, 6)
    Util.Padding(search, 9, 8, 0, 0)

    local list = Util.Create("ScrollingFrame", {
        Position = UDim2.fromOffset(0, 36),
        Size = UDim2.new(1, 0, 1, -36),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 2,
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        ZIndex = 205,
    }, popup.Content)

    Util.List(list, {Padding = UDim.new(0, 3)})

    local function build(filter)
        for _, child in ipairs(list:GetChildren()) do
            if child:IsA("GuiObject") and not child:IsA("UIListLayout") then
                child:Destroy()
            end
        end

        local query = string.lower(filter or "")

        for index, option in ipairs(self.Options) do
            local value, label = self:_Option(option)
            local matches = query == "" or string.find(string.lower(label), query, 1, true) ~= nil

            if matches then
                local item = Util.Button(list, "", {
                    Size = UDim2.new(1, -2, 0, 30),
                    BackgroundColor3 = self.Context.Theme:Get("Surface2"),
                    BackgroundTransparency = 1,
                    Text = "",
                    LayoutOrder = index,
                    ZIndex = 206,
                })

                Util.Corner(item, 6)

                local selected = self.SelectedValues[value] == true
                self.Context.Icon:Create(item, selected and "check" or "circle", 13,
                    selected and self.Context.Theme:Get("Accent") or self.Context.Theme:Get("Muted"), {
                        Position = UDim2.fromOffset(9, 8),
                        ZIndex = 207,
                    })

                Util.Label(item, label, 10, self.Context.Theme:Get("Text"),
                    self.Context.Theme.Typography.Medium, {
                        Position = UDim2.fromOffset(31, 0),
                        Size = UDim2.new(1, -40, 1, 0),
                        ZIndex = 207,
                    })

                item.MouseEnter:Connect(function() item.BackgroundTransparency = 0 end)
                item.MouseLeave:Connect(function() item.BackgroundTransparency = 1 end)

                item.MouseButton1Click:Connect(function()
                    self.SelectedValues[value] = not self.SelectedValues[value]
                    self:_RefreshText()
                    build(search.Text)
                    self.Base:Fire(self:GetValue())
                end)
            end
        end
    end

    build("")
    search:GetPropertyChangedSignal("Text"):Connect(function() build(search.Text) end)
end

function MultiDropdown:GetValue()
    local result = {}

    for _, option in ipairs(self.Options) do
        local value = self:_Option(option)
        if self.SelectedValues[value] then
            table.insert(result, value)
        end
    end

    return result
end

function MultiDropdown:SetValue(values, silent)
    self.SelectedValues = {}
    for _, value in ipairs(values or {}) do self.SelectedValues[value] = true end
    self:_RefreshText()
    if not silent then self.Base:Fire(self:GetValue()) end
end

function MultiDropdown:SetOptions(options)
    self.Options = options or {}
    self.Config.Options = self.Options
    self:_RefreshText()
end

function MultiDropdown:RefreshTheme()
    self.SelectedText.TextColor3 = self.Context.Theme:Get("Text")
    self.Border.Color = self.Context.Theme:Get("Border")
end

function MultiDropdown:Destroy()
    if self.Destroyed then return end
    self.Destroyed = true
    if self.Chevron then self.Chevron:Destroy() end
    self.Base:Destroy()
end

return MultiDropdown
