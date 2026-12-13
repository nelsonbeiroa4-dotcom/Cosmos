local Util = require("Core.Util")

local Search = {}
Search.__index = Search

local function score(query, candidate)
    query = string.lower(tostring(query or ""))
    candidate = string.lower(tostring(candidate or ""))
    if query == "" or candidate == "" then return 0 end
    if candidate == query then return 1000 end
    if string.sub(candidate, 1, #query) == query then return 800 - (#candidate - #query) end

    local direct = string.find(candidate, query, 1, true)
    if direct then return 600 - direct end

    local queryIndex, firstIndex, lastIndex = 1, nil, nil
    for index = 1, #candidate do
        if candidate:sub(index, index) == query:sub(queryIndex, queryIndex) then
            firstIndex = firstIndex or index
            lastIndex = index
            queryIndex = queryIndex + 1
            if queryIndex > #query then break end
        end
    end

    if queryIndex > #query then return 300 - ((lastIndex or 0) - (firstIndex or 0)) end
    return 0
end

function Search.new(window, context)
    return setmetatable({
        Window = window,
        Context = context,
        Items = {},
        Results = {},
        Visible = false,
        QueryText = "",
        SelectedIndex = 1,
        MaximumResults = 8,
        CommandsBuilt = false,
        KeyConnection = nil,
    }, Search)
end

function Search:Register(name, kind, callback, description, icon, data)
    local record = {
        Name = tostring(name or "Action"),
        Kind = tostring(kind or "Action"),
        Callback = callback,
        Description = tostring(description or ""),
        Icon = tostring(icon or "search"),
        Data = data,
    }
    table.insert(self.Items, record)
    return record
end

function Search:RegisterWindowCommands()
    if self.CommandsBuilt then return end
    self.CommandsBuilt = true

    for _, tab in ipairs(self.Window.Tabs) do
        local currentTab = tab
        self:Register(currentTab.Name, "Page", function()
            self.Window:SelectTab(currentTab)
        end, currentTab.Description, currentTab.Icon, currentTab)

        for _, section in ipairs(currentTab.Sections) do
            for _, control in ipairs(section.Controls) do
                local currentControl = control
                local name = currentControl.Config and currentControl.Config.Name

                if name then
                    self:Register(name, "Control", function()
                        self.Window:SelectTab(currentTab)
                        if currentControl.Frame and currentControl.Frame.Parent then
                            local relativeY = currentControl.Frame.AbsolutePosition.Y
                                - currentTab.Scroll.AbsolutePosition.Y
                            currentTab.Scroll.CanvasPosition =
                                Vector2.new(0, math.max(0, relativeY - 12))
                        end
                    end, section.Title .. " · " .. currentTab.Name, "sliders-horizontal", currentControl)
                end
            end
        end
    end

    for _, item in ipairs(self.Window.Config.SearchItems or {}) do
        self:Register(item.Name, item.Kind or "Action", item.Callback,
            item.Description, item.Icon, item.Data)
    end
end

function Search:Query(query)
    self.QueryText = tostring(query or "")
    local results = {}

    if self.QueryText == "" then
        self.Results = {}
        self.SelectedIndex = 1
        return results
    end

    for _, item in ipairs(self.Items) do
        local nameScore = score(self.QueryText, item.Name)
        local descriptionScore = score(self.QueryText, item.Description)
        local kindScore = score(self.QueryText, item.Kind) * 0.2
        local finalScore = math.max(nameScore, descriptionScore * 0.55, kindScore)

        if finalScore > 0 then
            table.insert(results, {Item = item, Score = finalScore})
        end
    end

    table.sort(results, function(a, b)
        if a.Score == b.Score then return a.Item.Name < b.Item.Name end
        return a.Score > b.Score
    end)

    self.Results = results
    self.SelectedIndex = 1
    return results
end

function Search:RenderResults()
    if not self.ResultHolder then return end

    for _, child in ipairs(self.ResultHolder:GetChildren()) do
        if child:IsA("GuiObject") and not child:IsA("UIListLayout") then
            child:Destroy()
        end
    end

    if #self.Results == 0 then
        local empty = Util.Create("Frame", {
            Size = UDim2.new(1, 0, 0, 54),
            BackgroundTransparency = 1,
            ZIndex = 1204,
        }, self.ResultHolder)

        self.Context.Icon:Create(empty, "search", 18, self.Context.Theme:Get("Muted"), {
            Position = UDim2.fromOffset(10, 7),
            ZIndex = 1205,
        })

        Util.Label(empty,
            self.QueryText == "" and "Start typing to search..." or "No matching results",
            10, self.Context.Theme:Get("Muted"), self.Context.Theme.Typography.Body, {
                Position = UDim2.fromOffset(40, 0),
                Size = UDim2.new(1, -50, 1, 0),
                ZIndex = 1205,
            })
        return
    end

    for index = 1, math.min(#self.Results, self.MaximumResults) do
        local item = self.Results[index].Item
        local button = Util.Button(self.ResultHolder, "", {
            Size = UDim2.new(1, -2, 0, 42),
            BackgroundColor3 = self.Context.Theme:Get("Surface2"),
            BackgroundTransparency = index == self.SelectedIndex and 0 or 1,
            Text = "",
            LayoutOrder = index,
            ZIndex = 1204,
        })
        Util.Corner(button, 7)

        self.Context.Icon:Create(button, item.Icon, 15, self.Context.Theme:Get("Muted"), {
            Position = UDim2.fromOffset(11, 13),
            ZIndex = 1205,
        })

        Util.Label(button, item.Name, 10, self.Context.Theme:Get("Text"),
            self.Context.Theme.Typography.Medium, {
                Position = UDim2.fromOffset(39, 5),
                Size = UDim2.new(1, -55, 0, 15),
                ZIndex = 1205,
            })

        Util.Label(button, item.Kind .. "  ·  " .. item.Description, 8,
            self.Context.Theme:Get("Muted"), self.Context.Theme.Typography.Body, {
                Position = UDim2.fromOffset(39, 21),
                Size = UDim2.new(1, -55, 0, 13),
                TextTruncate = Enum.TextTruncate.AtEnd,
                ZIndex = 1205,
            })

        button.MouseEnter:Connect(function()
            self.SelectedIndex = index
            self:RenderSelection()
        end)
        button.MouseButton1Click:Connect(function()
            self.SelectedIndex = index
            self:ActivateSelected()
        end)
    end
end

function Search:RenderSelection()
    if not self.ResultHolder then return end
    local index = 0

    for _, child in ipairs(self.ResultHolder:GetChildren()) do
        if child:IsA("TextButton") then
            index = index + 1
            child.BackgroundTransparency = index == self.SelectedIndex and 0 or 1
        end
    end
end

function Search:ActivateSelected()
    local result = self.Results[self.SelectedIndex]
    if not result then return false end

    local callback = result.Item.Callback
    self:Close()

    if type(callback) == "function" then
        Util.Safe(callback, result.Item)
    end
    return true
end

function Search:Open()
    if self.Visible then
        if self.Input then self.Input:CaptureFocus() end
        return
    end

    self.Visible = true
    self:RegisterWindowCommands()

    self.Overlay = Util.Create("Frame", {
        Name = "CosmosSearchOverlay",
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = Color3.fromRGB(0, 0, 0),
        BackgroundTransparency = 0.44,
        BorderSizePixel = 0,
        ZIndex = 1200,
    }, self.Window.Gui)

    self.Panel = self.Context.Glass:Panel(self.Overlay, {
        Name = "SearchPalette",
        AnchorPoint = Vector2.new(0.5, 0),
        Position = UDim2.new(0.5, 0, 0, 112),
        Size = UDim2.fromOffset(490, 360),
        Radius = 13,
        Transparency = self.Context.Theme:Get("GlassStrong"),
        ShadowTransparency = 0.25,
        ZIndex = 1201,
    })
    self.Panel.AnchorPoint = Vector2.new(0.5, 0)
    self.Panel.Position = UDim2.new(0.5, 0, 0, 112)

    self.Input = Util.Create("TextBox", {
        Position = UDim2.fromOffset(14, 14),
        Size = UDim2.new(1, -28, 0, 42),
        BackgroundColor3 = self.Context.Theme:Get("Surface2"),
        BackgroundTransparency = 0.05,
        BorderSizePixel = 0,
        Text = "",
        PlaceholderText = "Search pages, controls and actions...",
        PlaceholderColor3 = self.Context.Theme:Get("Muted"),
        TextColor3 = self.Context.Theme:Get("Text"),
        TextSize = 12,
        Font = self.Context.Theme.Typography.Body,
        ClearTextOnFocus = false,
        ZIndex = 1203,
    }, self.Panel)
    Util.Corner(self.Input, 8)
    Util.Stroke(self.Input, self.Context.Theme:Get("Border"), 0.35)
    Util.Padding(self.Input, 12, 12, 0, 0)

    self.ResultHolder = Util.Create("ScrollingFrame", {
        Position = UDim2.fromOffset(14, 68),
        Size = UDim2.new(1, -28, 1, -82),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 2,
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        ZIndex = 1202,
    }, self.Panel)
    Util.List(self.ResultHolder, {Padding = UDim.new(0, 5)})

    self.Input:GetPropertyChangedSignal("Text"):Connect(function()
        self:Query(self.Input.Text)
        self:RenderResults()
    end)
    self.Input:CaptureFocus()

    local inputService = Util.Service("UserInputService")
    self.KeyConnection = inputService.InputBegan:Connect(function(input)
        if not self.Visible then return end
        if input.KeyCode == Enum.KeyCode.Escape then
            self:Close()
        elseif input.KeyCode == Enum.KeyCode.Down then
            self.SelectedIndex = math.min(math.max(1, #self.Results), self.SelectedIndex + 1)
            self:RenderSelection()
        elseif input.KeyCode == Enum.KeyCode.Up then
            self.SelectedIndex = math.max(1, self.SelectedIndex - 1)
            self:RenderSelection()
        elseif input.KeyCode == Enum.KeyCode.Return then
            self:ActivateSelected()
        end
    end)

    self.Context.Motion:Scale(self.Panel, 1, 0.16)
end

function Search:Close()
    if not self.Visible then return end
    self.Visible = false
    Util.Disconnect(self.KeyConnection)
    self.KeyConnection = nil
    Util.Destroy(self.Overlay)
    self.Overlay = nil
    self.Panel = nil
    self.Input = nil
    self.ResultHolder = nil
    self.Items = {}
    self.Results = {}
    self.CommandsBuilt = false
end

function Search:Destroy()
    self:Close()
    table.clear(self.Items)
end

return Search
