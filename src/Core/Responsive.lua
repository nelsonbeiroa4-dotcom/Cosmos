local Util = require("Core.Util")

local Responsive = {}
Responsive.__index = Responsive

function Responsive.new(window)
    local self = setmetatable({}, Responsive)
    self.Window = window
    self.Viewport = Util.GetViewport()
    self.Breakpoint = "Desktop"
    self.Scale = 1
    self:_Update()

    local workspaceService = Util.Service("Workspace")
    self.CameraConnection = nil

    if workspaceService and workspaceService.CurrentCamera then
        self.CameraConnection = workspaceService.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
            self:_Update()
        end)
    end

    return self
end

function Responsive:_Classify(viewport)
    if viewport.X < 600 then return "Mobile" end
    if viewport.X < 900 then return "Compact" end
    if viewport.X < 1280 then return "Desktop" end
    return "Wide"
end

function Responsive:_Update()
    local viewport = Util.GetViewport()
    self.Viewport = viewport
    self.Breakpoint = self:_Classify(viewport)

    local scale = 1
    if self.Breakpoint == "Mobile" then
        scale = 0.7
    elseif self.Breakpoint == "Compact" then
        scale = 0.86
    elseif self.Breakpoint == "Wide" then
        scale = 1.02
    end

    self.Scale = scale
    if self.Window.Scale then self.Window.Scale.Scale = scale end

    if self.Window.Root and not self.Window.Maximized then
        local maxWidth = math.max(320, viewport.X - 28)
        local maxHeight = math.max(420, viewport.Y - 28)
        self.Window.Root.Size = UDim2.fromOffset(
            math.min(self.Window.NormalSize.X.Offset, maxWidth),
            math.min(self.Window.NormalSize.Y.Offset, maxHeight)
        )
    end
end

function Responsive:GetBreakpoint()
    return self.Breakpoint
end

function Responsive:IsMobile()
    return self.Breakpoint == "Mobile"
end

function Responsive:IsCompact()
    return self.Breakpoint == "Compact" or self.Breakpoint == "Mobile"
end

function Responsive:GetViewport()
    return self.Viewport
end

function Responsive:Refresh()
    self:_Update()
end

function Responsive:Destroy()
    Util.Disconnect(self.CameraConnection)
    self.CameraConnection = nil
end

return Responsive
