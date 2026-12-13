local Util = require("Core.Util")
local Base = require("Components.ControlBase")

local ColorPicker = {}
ColorPicker.__index = ColorPicker

function ColorPicker.new(section, configuration)
    local self = setmetatable({}, ColorPicker)
    self.Base = Base.new(section, "ColorPicker", configuration, 64)
    self.Frame = self.Base.Frame
    self.Context = self.Base.Context
    self.Config = self.Base.Config
    self.Value = self.Config.Default or Color3.fromRGB(110, 142, 255)
    self.Hue, self.Saturation, self.Brightness = self.Value:ToHSV()
    self.Destroyed = false

    self.Base.ControlHolder.Size = UDim2.fromOffset(42, 30)

    self.Swatch = Util.Button(self.Base.ControlHolder, "", {
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = self.Value,
        Text = "",
        ZIndex = 15,
    })

    Util.Corner(self.Swatch, 7)
    self.Border = Util.Stroke(self.Swatch, self.Context.Theme:Get("Border"), 0.3)

    self.Base:Connect(self.Swatch.MouseButton1Click, function()
        self:Open()
    end)

    return self
end

function ColorPicker:_SetHSV(hue, saturation, brightness, silent)
    self.Hue = Util.Clamp(hue, 0, 1)
    self.Saturation = Util.Clamp(saturation, 0, 1)
    self.Brightness = Util.Clamp(brightness, 0, 1)
    self:SetValue(Color3.fromHSV(self.Hue, self.Saturation, self.Brightness), silent)
end

function ColorPicker:SetValue(color, silent)
    self.Value = color
    self.Hue, self.Saturation, self.Brightness = color:ToHSV()
    self.Swatch.BackgroundColor3 = color

    if not silent then
        self.Base:Fire(color, {
            Hex = self:ToHex(),
            HSV = {self.Hue, self.Saturation, self.Brightness},
        })
    end
end

function ColorPicker:GetValue()
    return self.Value
end

function ColorPicker:ToHex()
    local r = math.floor(self.Value.R * 255 + 0.5)
    local g = math.floor(self.Value.G * 255 + 0.5)
    local b = math.floor(self.Value.B * 255 + 0.5)
    return string.format("#%02X%02X%02X", r, g, b)
end

function ColorPicker:Open()
    if self.Destroyed then return end
    local width, height = 218, 276
    local popup = self.Window.Popup:Create({
        Width = width,
        Height = height,
        Position = self.Window.Popup:PlaceNear(self.Swatch, width, height),
    })

    self.SV = Util.Create("Frame", {
        Position = UDim2.fromOffset(0, 0),
        Size = UDim2.new(1, 0, 0, 145),
        BackgroundColor3 = Color3.fromHSV(self.Hue, 1, 1),
        BorderSizePixel = 0,
        ZIndex = 205,
    }, popup.Content)
    Util.Corner(self.SV, 8)

    Util.Gradient(self.SV, Color3.new(1, 1, 1), Color3.fromHSV(self.Hue, 1, 1), 0,
        NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0),
            NumberSequenceKeypoint.new(1, 1),
        }))

    self.BlackGradient = Util.Create("Frame", {
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = Color3.new(0, 0, 0),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ZIndex = 206,
    }, self.SV)

    Util.Corner(self.BlackGradient, 8)
    Util.Gradient(self.BlackGradient, Color3.new(0, 0, 0), Color3.new(0, 0, 0), 90,
        NumberSequence.new({
            NumberSequenceKeypoint.new(0, 1),
            NumberSequenceKeypoint.new(1, 0),
        }))

    self.Marker = Util.Create("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(self.Saturation, 0, 1 - self.Brightness, 0),
        Size = UDim2.fromOffset(11, 11),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ZIndex = 208,
    }, self.SV)

    Util.Corner(self.Marker, 7)
    Util.Stroke(self.Marker, Color3.new(1, 1, 1), 0, 2)

    local inputService = Util.Service("UserInputService")
    local draggingSV = false

    local function updateSV(position)
        local x = Util.Clamp((position.X - self.SV.AbsolutePosition.X) / self.SV.AbsoluteSize.X, 0, 1)
        local y = Util.Clamp((position.Y - self.SV.AbsolutePosition.Y) / self.SV.AbsoluteSize.Y, 0, 1)
        self.Marker.Position = UDim2.new(x, 0, y, 0)
        self:_SetHSV(self.Hue, x, 1 - y)
        self.Preview.BackgroundColor3 = self.Value
        self.HexBox.Text = self:ToHex()
    end

    self.Base:Connect(self.SV.InputBegan, function(input)
        if Util.IsPrimaryInput(input) then
            draggingSV = true
            updateSV(input.Position)
        end
    end)

    self.Base:Connect(inputService.InputChanged, function(input)
        if draggingSV and Util.IsMovementInput(input) then updateSV(input.Position) end
    end)

    self.Base:Connect(inputService.InputEnded, function(input)
        if Util.IsPrimaryInput(input) then draggingSV = false end
    end)

    self.HueBar = Util.Create("Frame", {
        Position = UDim2.fromOffset(0, 154),
        Size = UDim2.new(1, 0, 0, 13),
        BackgroundColor3 = Color3.new(1, 1, 1),
        BorderSizePixel = 0,
        ZIndex = 205,
    }, popup.Content)

    Util.Corner(self.HueBar, 6)

    Util.Create("UIGradient", {
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 0, 0)),
            ColorSequenceKeypoint.new(0.16, Color3.fromRGB(255, 255, 0)),
            ColorSequenceKeypoint.new(0.33, Color3.fromRGB(0, 255, 0)),
            ColorSequenceKeypoint.new(0.5, Color3.fromRGB(0, 255, 255)),
            ColorSequenceKeypoint.new(0.66, Color3.fromRGB(0, 0, 255)),
            ColorSequenceKeypoint.new(0.83, Color3.fromRGB(255, 0, 255)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 0, 0)),
        }),
    }, self.HueBar)

    self.HueMarker = Util.Create("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(self.Hue, 0, 0.5, 0),
        Size = UDim2.fromOffset(5, 17),
        BackgroundColor3 = Color3.new(1, 1, 1),
        BorderSizePixel = 0,
        ZIndex = 207,
    }, self.HueBar)

    Util.Corner(self.HueMarker, 3)
    Util.Stroke(self.HueMarker, Color3.fromRGB(35, 38, 48), 0.15)

    local draggingHue = false

    local function updateHue(position)
        local ratio = Util.Clamp((position.X - self.HueBar.AbsolutePosition.X) / self.HueBar.AbsoluteSize.X, 0, 1)
        self.HueMarker.Position = UDim2.new(ratio, 0, 0.5, 0)
        self:_SetHSV(ratio, self.Saturation, self.Brightness)
        self.SV.BackgroundColor3 = Color3.fromHSV(ratio, 1, 1)
        self.Preview.BackgroundColor3 = self.Value
        self.HexBox.Text = self:ToHex()
    end

    self.Base:Connect(self.HueBar.InputBegan, function(input)
        if Util.IsPrimaryInput(input) then
            draggingHue = true
            updateHue(input.Position)
        end
    end)

    self.Base:Connect(inputService.InputChanged, function(input)
        if draggingHue and Util.IsMovementInput(input) then updateHue(input.Position) end
    end)

    self.Base:Connect(inputService.InputEnded, function(input)
        if Util.IsPrimaryInput(input) then draggingHue = false end
    end)

    self.Preview = Util.Create("Frame", {
        Position = UDim2.fromOffset(0, 178),
        Size = UDim2.fromOffset(38, 30),
        BackgroundColor3 = self.Value,
        BorderSizePixel = 0,
        ZIndex = 205,
    }, popup.Content)
    Util.Corner(self.Preview, 7)

    self.HexBox = Util.Create("TextBox", {
        Position = UDim2.fromOffset(48, 178),
        Size = UDim2.new(1, -48, 0, 30),
        BackgroundColor3 = self.Context.Theme:Get("Surface2"),
        BackgroundTransparency = 0.05,
        BorderSizePixel = 0,
        Text = self:ToHex(),
        TextColor3 = self.Context.Theme:Get("Text"),
        PlaceholderText = "#RRGGBB",
        TextSize = 10,
        Font = self.Context.Theme.Typography.Mono,
        ClearTextOnFocus = false,
        ZIndex = 205,
    }, popup.Content)
    Util.Corner(self.HexBox, 6)
    Util.Padding(self.HexBox, 9, 9, 0, 0)

    self.Base:Connect(self.HexBox.FocusLost, function()
        local hex = self.HexBox.Text:gsub("#", "")
        if #hex == 6 and string.match(hex, "^[%x]+$") then
            local r = tonumber(string.sub(hex, 1, 2), 16) / 255
            local g = tonumber(string.sub(hex, 3, 4), 16) / 255
            local b = tonumber(string.sub(hex, 5, 6), 16) / 255
            self:SetValue(Color3.new(r, g, b))
            self.Preview.BackgroundColor3 = self.Value
            self.SV.BackgroundColor3 = Color3.fromHSV(self.Hue, 1, 1)
        else
            self.HexBox.Text = self:ToHex()
        end
    end)

    local apply = Util.Button(popup.Content, "APPLY", {
        Position = UDim2.fromOffset(0, 218),
        Size = UDim2.new(1, 0, 0, 29),
        BackgroundColor3 = self.Context.Theme:Get("AccentDark"),
        TextColor3 = self.Context.Theme:Get("Text"),
        TextSize = 9,
        Font = self.Context.Theme.Typography.Heading,
        ZIndex = 205,
    })
    Util.Corner(apply, 7)
    self.Base:Connect(apply.MouseButton1Click, function()
        self:SetValue(self.Value)
        self.Window.Popup:Close()
    end)
end

function ColorPicker:RefreshTheme()
    self.Border.Color = self.Context.Theme:Get("Border")
end

function ColorPicker:Destroy()
    if self.Destroyed then return end
    self.Destroyed = true
    self.Base:Destroy()
end

return ColorPicker
