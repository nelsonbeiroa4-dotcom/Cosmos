local Util = require("Core.Util")

local SupportedGames = {}

local function gameCard(window, parent, item, order)
    local card = window.Context.Glass:Panel(parent, {
        Name = "SupportedGameCard",
        Size = UDim2.new(1, 0, 0, 83),
        Radius = 10,
        Transparency = 0.22,
        BorderTransparency = 0.42,
        Shadow = false,
        LayoutOrder = order,
        ZIndex = 11,
    })

    local thumb = Util.Create("Frame", {
        Position = UDim2.fromOffset(10, 10),
        Size = UDim2.fromOffset(62, 62),
        BackgroundColor3 = window.Context.Theme:Get("Surface2"),
        BorderSizePixel = 0,
        ZIndex = 14,
    }, card)

    Util.Corner(thumb, 8)
    Util.Stroke(thumb, window.Context.Theme:Get("Border"), 0.45)

    if item.Icon then
        local image = Util.Image(thumb, item.Icon, {
            Size = UDim2.fromScale(1, 1),
            ScaleType = Enum.ScaleType.Crop,
            ZIndex = 15,
        })
        Util.Corner(image, 8)
    else
        window.Context.Icon:Create(thumb, item.Symbol or "gamepad-2", 25,
            window.Context.Theme:Get("Accent"), {
                Position = UDim2.fromOffset(18, 18),
                ZIndex = 15,
            })
    end

    Util.Label(card, item.Name or "Supported game", 12,
        window.Context.Theme:Get("Text"), window.Context.Theme.Typography.Heading, {
            Position = UDim2.fromOffset(84, 15),
            Size = UDim2.new(1, -235, 0, 18),
            TextTruncate = Enum.TextTruncate.AtEnd,
            ZIndex = 15,
        })

    Util.Label(card, item.Description or "Supported experience", 9,
        window.Context.Theme:Get("Muted"), window.Context.Theme.Typography.Body, {
            Position = UDim2.fromOffset(85, 38),
            Size = UDim2.new(1, -235, 0, 16),
            TextTruncate = Enum.TextTruncate.AtEnd,
            ZIndex = 15,
        })

    local status = Util.Create("Frame", {
        Position = UDim2.fromOffset(85, 58),
        Size = UDim2.fromOffset(72, 16),
        BackgroundColor3 = window.Context.Theme:Get("Success"),
        BackgroundTransparency = 0.84,
        BorderSizePixel = 0,
        ZIndex = 15,
    }, card)

    Util.Corner(status, 5)
    Util.Label(status, item.Status or "SUPPORTED", 7,
        window.Context.Theme:Get("Success"), window.Context.Theme.Typography.Heading, {
            Size = UDim2.fromScale(1, 1),
            TextXAlignment = Enum.TextXAlignment.Center,
            ZIndex = 16,
        })

    local selectButton = Util.Button(card, "SELECT", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -13, 0.5, 0),
        Size = UDim2.fromOffset(94, 31),
        BackgroundColor3 = window.Context.Theme:Get("Surface3"),
        TextColor3 = window.Context.Theme:Get("Text"),
        TextSize = 9,
        Font = window.Context.Theme.Typography.Heading,
        ZIndex = 16,
    })

    Util.Corner(selectButton, 7)
    Util.Stroke(selectButton, window.Context.Theme:Get("Border"), 0.6)

    selectButton.MouseButton1Click:Connect(function()
        if type(item.Callback) == "function" then
            Util.Safe(item.Callback, window, item)
        elseif item.Tab then
            window:SelectTab(item.Tab)
        else
            window:Notify({
                Title = item.Name or "Game selected",
                Content = "No action was configured for this item.",
                Icon = "info",
            })
        end
    end)

    return card
end

function SupportedGames.Build(window)
    local tab = window:CreateTab({
        Name = "Supported Games",
        Icon = "gamepad-2",
        Group = "LIBRARY",
        Description = "Browse the experiences supported by this script.",
    })

    local configuredGames = window.Config.SupportedGames or {}
    local section = tab:CreateSection("GAME LIBRARY")

    if #configuredGames == 0 then
        section:CreateParagraph({
            Title = "No games configured",
            Content = "Pass a SupportedGames array to CreateWindow to show game cards here.",
        })
        return tab
    end

    local search = Util.Create("TextBox", {
        Size = UDim2.new(1, 0, 0, 34),
        BackgroundColor3 = window.Context.Theme:Get("Surface2"),
        BackgroundTransparency = 0.08,
        BorderSizePixel = 0,
        Text = "",
        PlaceholderText = "Search supported games...",
        PlaceholderColor3 = window.Context.Theme:Get("Muted"),
        TextColor3 = window.Context.Theme:Get("Text"),
        TextSize = 10,
        Font = window.Context.Theme.Typography.Body,
        ClearTextOnFocus = false,
        LayoutOrder = 1,
        ZIndex = 14,
    }, section.Content)

    Util.Corner(search, 7)
    Util.Stroke(search, window.Context.Theme:Get("Border"), 0.55)
    Util.Padding(search, 11, 10, 0, 0)

    local list = Util.Create("Frame", {
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        LayoutOrder = 2,
        ZIndex = 11,
    }, section.Content)

    local layout = Util.List(list, {Padding = UDim.new(0, 8)})
    local cards = {}

    for index, item in ipairs(configuredGames) do
        table.insert(cards, {
            Object = gameCard(window, list, item, index),
            Data = item,
        })
    end

    local function filter()
        local query = string.lower(search.Text)

        for _, record in ipairs(cards) do
            local name = string.lower(tostring(record.Data.Name or ""))
            local description = string.lower(tostring(record.Data.Description or ""))
            record.Object.Visible = query == ""
                or string.find(name, query, 1, true) ~= nil
                or string.find(description, query, 1, true) ~= nil
        end
    end

    search:GetPropertyChangedSignal("Text"):Connect(filter)
    list:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
        section.Content.Size = UDim2.new(1, 0, 0, list.AbsoluteSize.Y + 48)
    end)

    return tab
end

return SupportedGames
