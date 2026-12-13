local Util = require("Core.Util")

local Blur = {}
Blur.__index = Blur

function Blur.new(settings)
    local self = setmetatable({}, Blur)
    self.Settings = settings or {}
    self.Lighting = Util.Service("Lighting")
    self.Enabled = false
    self.Size = 0
    self.Effect = nil
    self.Original = nil
    self.Destroyed = false
    if self.Lighting then self:Create() end
    return self
end

function Blur:Create()
    if self.Effect or not self.Lighting then return self.Effect end
    local existing = self.Lighting:FindFirstChild("CosmosGlassBlur")

    if existing and existing:IsA("BlurEffect") then
        self.Effect = existing
        self.Original = existing.Size
        return existing
    end

    self.Effect = Instance.new("BlurEffect")
    self.Effect.Name = "CosmosGlassBlur"
    self.Effect.Size = 0
    self.Effect.Parent = self.Lighting
    return self.Effect
end

function Blur:Set(amount, enabled)
    if self.Destroyed then return end
    self.Size = math.clamp(tonumber(amount) or 0, 0, 24)
    self.Enabled = enabled ~= false
    if not self.Effect then self:Create() end
    if not self.Effect then return end

    local final = self.Enabled and self.Size or 0
    local tweenService = Util.Service("TweenService")

    if tweenService then
        local tween = tweenService:Create(
            self.Effect,
            TweenInfo.new(0.25, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
            {Size = final}
        )
        tween:Play()
    else
        self.Effect.Size = final
    end
end

function Blur:Enable()
    self:Set(self.Size > 0 and self.Size or 8, true)
end

function Blur:Disable()
    self:Set(self.Size, false)
end

function Blur:SetStrength(amount)
    self.Size = math.clamp(tonumber(amount) or 8, 0, 24)
    if self.Enabled then self:Set(self.Size, true) end
end

function Blur:IsAvailable()
    return self.Effect ~= nil
end

function Blur:Destroy()
    if self.Destroyed then return end
    self.Destroyed = true
    if self.Effect then
        pcall(function()
            if self.Original then
                self.Effect.Size = self.Original
            else
                self.Effect:Destroy()
            end
        end)
    end
    self.Effect = nil
end

return Blur
