local Util = require("Core.Util")

local Motion = {}
Motion.__index = Motion

function Motion.new(tweenService)
    return setmetatable({
        TweenService = tweenService or Util.Service("TweenService"),
        Active = {},
        Reduced = false,
        DefaultDuration = 0.16,
    }, Motion)
end

function Motion:Create(object, properties, duration, style, direction, key)
    if not object or not object.Parent then return nil end
    local tweenKey = key or object

    if self.Active[tweenKey] then
        pcall(function() self.Active[tweenKey]:Cancel() end)
        self.Active[tweenKey] = nil
    end

    local tweenInfo = Util.MakeTweenInfo(
        self.Reduced and 0 or duration or self.DefaultDuration,
        style or Enum.EasingStyle.Quart,
        direction or Enum.EasingDirection.Out
    )

    local ok, tween = pcall(function()
        return self.TweenService:Create(object, tweenInfo, properties)
    end)

    if not ok then
        Util.Set(object, properties)
        return nil
    end

    self.Active[tweenKey] = tween
    tween.Completed:Connect(function()
        if self.Active[tweenKey] == tween then self.Active[tweenKey] = nil end
    end)
    tween:Play()
    return tween
end

function Motion:FadeIn(object, duration)
    if not object then return nil end
    local properties = {}

    if object:IsA("GuiObject") then properties.BackgroundTransparency = 0 end

    for _, child in ipairs(object:GetDescendants()) do
        if child:IsA("TextLabel") or child:IsA("TextButton") or child:IsA("TextBox") then
            child.TextTransparency = 1
        elseif child:IsA("ImageLabel") or child:IsA("ImageButton") then
            child.ImageTransparency = 1
        elseif child:IsA("UIStroke") then
            child.Transparency = 1
        end
    end

    for _, child in ipairs(object:GetDescendants()) do
        if child:IsA("TextLabel") or child:IsA("TextButton") or child:IsA("TextBox") then
            self:Create(child, {TextTransparency = 0}, duration)
        elseif child:IsA("ImageLabel") or child:IsA("ImageButton") then
            self:Create(child, {ImageTransparency = 0}, duration)
        elseif child:IsA("UIStroke") then
            self:Create(child, {Transparency = 0.25}, duration)
        end
    end

    if next(properties) then self:Create(object, properties, duration) end
end

function Motion:FadeOut(object, duration)
    if not object then return nil end

    for _, child in ipairs(object:GetDescendants()) do
        if child:IsA("TextLabel") or child:IsA("TextButton") or child:IsA("TextBox") then
            self:Create(child, {TextTransparency = 1}, duration)
        elseif child:IsA("ImageLabel") or child:IsA("ImageButton") then
            self:Create(child, {ImageTransparency = 1}, duration)
        elseif child:IsA("UIStroke") then
            self:Create(child, {Transparency = 1}, duration)
        end
    end

    if object:IsA("GuiObject") then
        return self:Create(object, {BackgroundTransparency = 1}, duration)
    end
end

function Motion:Hover(button, baseColor, hoverColor)
    local enter = button.MouseEnter:Connect(function()
        self:Create(button, {BackgroundColor3 = hoverColor}, 0.12)
    end)
    local leave = button.MouseLeave:Connect(function()
        self:Create(button, {BackgroundColor3 = baseColor}, 0.12)
    end)
    return {
        Disconnect = function()
            enter:Disconnect()
            leave:Disconnect()
        end,
    }
end

function Motion:Press(button, baseSize, pressedSize)
    local down = button.InputBegan:Connect(function(input)
        if Util.IsPrimaryInput(input) then
            self:Create(button, {Size = pressedSize}, 0.08, Enum.EasingStyle.Quad)
        end
    end)
    local up = button.InputEnded:Connect(function(input)
        if Util.IsPrimaryInput(input) then
            self:Create(button, {Size = baseSize}, 0.12)
        end
    end)
    return {
        Disconnect = function()
            down:Disconnect()
            up:Disconnect()
        end,
    }
end

function Motion:Pulse(object, property, first, second, duration, repeats)
    if not object then return nil end
    local tween = self:Create(object, {[property] = second}, duration or 0.6)
    if not tween then return nil end
    task.spawn(function()
        for _ = 1, repeats or 1 do
            if not object.Parent then break end
            tween.Completed:Wait()
            self:Create(object, {[property] = first}, duration or 0.6)
        end
    end)
    return tween
end

function Motion:Shake(object, amplitude, duration)
    if not object then return end
    local original = object.Position
    local strength = amplitude or 4
    local steps = 6
    local waitTime = (duration or 0.25) / steps
    task.spawn(function()
        for index = 1, steps do
            if not object.Parent then return end
            local direction = index % 2 == 0 and -1 or 1
            object.Position = original + UDim2.fromOffset(direction * strength, 0)
            task.wait(waitTime)
        end
        if object.Parent then object.Position = original end
    end)
end

function Motion:Slide(object, targetPosition, duration)
    if not object then return nil end
    return self:Create(object, {Position = targetPosition}, duration or 0.2)
end

function Motion:Scale(object, targetScale, duration)
    if not object then return nil end
    local scale = object:FindFirstChildOfClass("UIScale")
    if not scale then scale = Util.Create("UIScale", {Scale = 1}, object) end
    return self:Create(scale, {Scale = targetScale}, duration or 0.16)
end

function Motion:SetReduced(reduced)
    self.Reduced = reduced == true
end

function Motion:Cancel(objectOrKey)
    local tween = self.Active[objectOrKey]
    if tween then
        pcall(function() tween:Cancel() end)
        self.Active[objectOrKey] = nil
    end
end

function Motion:CancelAll()
    for key, tween in pairs(self.Active) do
        pcall(function() tween:Cancel() end)
        self.Active[key] = nil
    end
end

function Motion:Destroy()
    self:CancelAll()
    self.TweenService = nil
end

return Motion
