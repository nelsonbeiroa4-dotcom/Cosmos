local Util = {}
Util.Services = {}
Util.Enums = Enum

function Util.Service(name)
    if Util.Services[name] then return Util.Services[name] end
    local ok, service = pcall(function() return game:GetService(name) end)
    if ok then Util.Services[name] = service return service end
    return nil
end

function Util.Create(className, properties, parent)
    local object = Instance.new(className)
    for property, value in pairs(properties or {}) do
        pcall(function() object[property] = value end)
    end
    if parent then object.Parent = parent end
    return object
end

function Util.Set(object, properties)
    if not object then return false end
    for property, value in pairs(properties or {}) do
        pcall(function() object[property] = value end)
    end
    return true
end

function Util.Corner(object, radius)
    return Util.Create("UICorner", {CornerRadius = UDim.new(0, radius or 8)}, object)
end

function Util.Stroke(object, color, transparency, thickness)
    return Util.Create("UIStroke", {
        Color = color or Color3.new(1, 1, 1),
        Transparency = transparency or 0,
        Thickness = thickness or 1,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    }, object)
end

function Util.Gradient(object, first, second, rotation, transparency)
    local gradient = Util.Create("UIGradient", {
        Color = ColorSequence.new(first, second),
        Rotation = rotation or 0,
    }, object)
    if transparency then gradient.Transparency = transparency end
    return gradient
end

function Util.Padding(object, left, right, top, bottom)
    return Util.Create("UIPadding", {
        PaddingLeft = UDim.new(0, left or 0),
        PaddingRight = UDim.new(0, right or 0),
        PaddingTop = UDim.new(0, top or 0),
        PaddingBottom = UDim.new(0, bottom or 0),
    }, object)
end

function Util.List(parent, properties)
    local settings = {
        Padding = UDim.new(0, 7),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }
    for key, value in pairs(properties or {}) do settings[key] = value end
    return Util.Create("UIListLayout", settings, parent)
end

function Util.Grid(parent, columns, cellSize, padding)
    return Util.Create("UIGridLayout", {
        CellSize = cellSize or UDim2.fromOffset(120, 80),
        CellPadding = padding or UDim2.fromOffset(8, 8),
        FillDirection = Enum.FillDirection.Horizontal,
        FillDirectionMaxCells = columns or 2,
        SortOrder = Enum.SortOrder.LayoutOrder,
        HorizontalAlignment = Enum.HorizontalAlignment.Left,
        VerticalAlignment = Enum.VerticalAlignment.Top,
    }, parent)
end

function Util.Label(parent, text, size, color, font, properties)
    local settings = {
        BackgroundTransparency = 1,
        Text = tostring(text or ""),
        TextSize = size or 13,
        TextColor3 = color or Color3.fromRGB(230, 235, 245),
        Font = font or Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        BorderSizePixel = 0,
    }
    for key, value in pairs(properties or {}) do settings[key] = value end
    return Util.Create("TextLabel", settings, parent)
end

function Util.Button(parent, text, properties)
    local settings = {
        AutoButtonColor = false,
        BackgroundColor3 = Color3.fromRGB(24, 31, 45),
        BorderSizePixel = 0,
        Text = tostring(text or ""),
        TextSize = 12,
        TextColor3 = Color3.fromRGB(235, 240, 248),
        Font = Enum.Font.GothamMedium,
        Selectable = true,
    }
    for key, value in pairs(properties or {}) do settings[key] = value end
    return Util.Create("TextButton", settings, parent)
end

function Util.Image(parent, image, properties)
    local settings = {
        BackgroundTransparency = 1,
        Image = tostring(image or ""),
        ScaleType = Enum.ScaleType.Fit,
        BorderSizePixel = 0,
    }
    for key, value in pairs(properties or {}) do settings[key] = value end
    return Util.Create("ImageLabel", settings, parent)
end

function Util.Clamp(value, minimum, maximum)
    return math.max(minimum, math.min(maximum, value))
end

function Util.Lerp(a, b, alpha)
    return a + (b - a) * alpha
end

function Util.Round(value, decimals)
    local factor = 10 ^ (decimals or 0)
    return math.floor(value * factor + 0.5) / factor
end

function Util.Sign(value)
    return value < 0 and -1 or 1
end

function Util.IsFinite(value)
    return type(value) == "number" and value == value and value ~= math.huge and value ~= -math.huge
end

function Util.ShallowCopy(source)
    local result = {}
    for key, value in pairs(source or {}) do result[key] = value end
    return result
end

function Util.DeepCopy(source, seen)
    if type(source) ~= "table" then return source end
    seen = seen or {}
    if seen[source] then return seen[source] end
    local result = {}
    seen[source] = result
    for key, value in pairs(source) do
        result[Util.DeepCopy(key, seen)] = Util.DeepCopy(value, seen)
    end
    return result
end

function Util.Merge(base, override)
    local result = Util.DeepCopy(base or {})
    for key, value in pairs(override or {}) do
        if type(value) == "table" and type(result[key]) == "table" then
            result[key] = Util.Merge(result[key], value)
        else
            result[key] = value
        end
    end
    return result
end

function Util.Keys(source)
    local result = {}
    for key in pairs(source or {}) do table.insert(result, key) end
    table.sort(result, function(a, b) return tostring(a) < tostring(b) end)
    return result
end

function Util.IndexOf(source, value)
    for index, item in ipairs(source or {}) do
        if item == value then return index end
    end
    return nil
end

function Util.Contains(source, value)
    return Util.IndexOf(source, value) ~= nil
end

function Util.RemoveValue(source, value)
    for index = #source, 1, -1 do
        if source[index] == value then
            table.remove(source, index)
            return true
        end
    end
    return false
end

function Util.Trim(value)
    return tostring(value or ""):gsub("^%s+", ""):gsub("%s+$", "")
end

function Util.Truncate(value, maximum)
    local text = tostring(value or "")
    local limit = maximum or 32
    if #text <= limit then return text end
    return string.sub(text, 1, math.max(1, limit - 1)) .. "…"
end

function Util.FormatNumber(value, decimals)
    if not Util.IsFinite(value) then return "0" end
    return string.format("%." .. tostring(decimals or 0) .. "f", value)
end

function Util.FormatClock(timestamp)
    return os.date("%H:%M", timestamp or os.time())
end

function Util.FormatDate(timestamp)
    return os.date("%A, %d %B", timestamp or os.time())
end

function Util.Safe(callback, ...)
    if type(callback) ~= "function" then return true, nil end
    local results = table.pack(pcall(callback, ...))
    if not results[1] then
        warn("[Cosmos] " .. tostring(results[2]))
        return false, results[2]
    end
    return true, table.unpack(results, 2, results.n)
end

function Util.Disconnect(connection)
    if connection then pcall(function() connection:Disconnect() end) end
end

function Util.Destroy(object)
    if object then pcall(function() object:Destroy() end) end
end

function Util.GetViewport()
    local workspaceService = Util.Service("Workspace")
    local camera = workspaceService and workspaceService.CurrentCamera
    return camera and camera.ViewportSize or Vector2.new(1280, 720)
end

function Util.GetGuiParent()
    if type(gethui) == "function" then
        local ok, parent = pcall(gethui)
        if ok and typeof(parent) == "Instance" then return parent, "gethui" end
    end

    if type(get_hidden_gui) == "function" then
        local ok, parent = pcall(get_hidden_gui)
        if ok and typeof(parent) == "Instance" then return parent, "get_hidden_gui" end
    end

    local coreGui = Util.Service("CoreGui")
    if coreGui then
        local ok, result = pcall(function()
            local probe = Instance.new("Folder")
            probe.Name = "CosmosParentProbe"
            probe.Parent = coreGui
            probe:Destroy()
            return coreGui
        end)
        if ok and result then return result, "CoreGui" end
    end

    local players = Util.Service("Players")
    local player = players and players.LocalPlayer
    if player then
        local ok, playerGui = pcall(function()
            return player:WaitForChild("PlayerGui", 5)
        end)
        if ok and playerGui then return playerGui, "PlayerGui" end
    end

    error("[Cosmos] No supported ScreenGui parent was found.")
end

function Util.GetExecutor()
    if type(identifyexecutor) == "function" then
        local ok, name, version = pcall(identifyexecutor)
        if ok then return tostring(name or "Unknown"), tostring(version or "") end
    end
    return "Unknown", ""
end

function Util.GetEnvironment()
    local executorName, version = Util.GetExecutor()
    local normalized = string.lower(executorName)
    local shared = nil

    if type(getgenv) == "function" then
        local ok, environment = pcall(getgenv)
        if ok and type(environment) == "table" then shared = environment end
    end

    return {
        Executor = executorName,
        Version = version,
        IsPotassium = string.find(normalized, "potassium", 1, true) ~= nil,
        HasGetHui = type(gethui) == "function" or type(get_hidden_gui) == "function",
        HasGetGenv = type(getgenv) == "function",
        HasDrawing = type(Drawing) == "table",
        HasGetCustomAsset = type(getcustomasset) == "function",
        HasWriteFile = type(writefile) == "function",
        HasRequest = type(request) == "function",
        Shared = shared,
    }
end

function Util.MeasureText(text, size, font, width)
    local textService = Util.Service("TextService")
    if not textService then return Vector2.new(0, size or 13) end
    local ok, bounds = pcall(function()
        return textService:GetTextSize(
            tostring(text or ""),
            size or 13,
            font or Enum.Font.Gotham,
            Vector2.new(width or 1000, 10000)
        )
    end)
    return ok and bounds or Vector2.new(0, size or 13)
end

function Util.MakeTweenInfo(duration, style, direction, repeats, reverses, delay)
    return TweenInfo.new(
        duration or 0.16,
        style or Enum.EasingStyle.Quart,
        direction or Enum.EasingDirection.Out,
        repeats or 0,
        reverses or false,
        delay or 0
    )
end

function Util.GetInputPosition(input)
    if input and input.Position then
        return Vector2.new(input.Position.X, input.Position.Y)
    end
    local service = Util.Service("UserInputService")
    return service and service:GetMouseLocation() or Vector2.zero
end

function Util.IsPrimaryInput(input)
    return input and (
        input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch
    )
end

function Util.IsMovementInput(input)
    return input and (
        input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch
    )
end

function Util.GetPath(root, path)
    local current = root
    for part in string.gmatch(path or "", "[^%.]+") do
        if type(current) ~= "table" then return nil end
        current = current[part]
    end
    return current
end

function Util.SetPath(root, path, value)
    local parts = {}
    for part in string.gmatch(path or "", "[^%.]+") do table.insert(parts, part) end
    local current = root
    for index = 1, #parts - 1 do
        local key = parts[index]
        current[key] = current[key] or {}
        current = current[key]
    end
    current[parts[#parts]] = value
    return value
end

function Util.GradientSequence(points)
    local converted = {}
    for _, point in ipairs(points or {}) do
        table.insert(converted, ColorSequenceKeypoint.new(point[1], point[2]))
    end
    return ColorSequence.new(converted)
end

function Util.TransparencySequence(points)
    local converted = {}
    for _, point in ipairs(points or {}) do
        table.insert(converted, NumberSequenceKeypoint.new(point[1], point[2]))
    end
    return NumberSequence.new(converted)
end

function Util.GetTextBounds(labelObject)
    if not labelObject then return Vector2.zero end
    return Util.MeasureText(
        labelObject.Text,
        labelObject.TextSize,
        labelObject.Font,
        labelObject.AbsoluteSize.X
    )
end

return Util
