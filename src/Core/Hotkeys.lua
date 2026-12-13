local Util = require("Core.Util")

local Hotkeys = {}
Hotkeys.__index = Hotkeys

function Hotkeys.new(window)
    local self = setmetatable({}, Hotkeys)
    self.Window = window
    self.Input = Util.Service("UserInputService")
    self.Bindings = {}
    self.Enabled = true
    self.Connection = self.Input.InputBegan:Connect(function(input, processed)
        self:_Handle(input, processed)
    end)
    return self
end

function Hotkeys:Register(name, keyCode, callback, configuration)
    local config = configuration or {}
    local binding = {
        Name = tostring(name),
        KeyCode = keyCode,
        Callback = callback,
        AllowProcessed = config.AllowProcessed == true,
        RequireNoTextBox = config.RequireNoTextBox ~= false,
        IgnoreGameProcessed = config.IgnoreGameProcessed ~= false,
        Enabled = config.Enabled ~= false,
    }
    self.Bindings[binding.Name] = binding
    return binding
end

function Hotkeys:Unregister(name)
    self.Bindings[name] = nil
end

function Hotkeys:SetKey(name, keyCode)
    local binding = self.Bindings[name]
    if not binding then return false end
    binding.KeyCode = keyCode
    return true
end

function Hotkeys:SetEnabled(name, enabled)
    local binding = self.Bindings[name]
    if not binding then return false end
    binding.Enabled = enabled == true
    return true
end

function Hotkeys:_Handle(input, processed)
    if not self.Enabled or self.Window.Destroyed then return end
    local focused = self.Input:GetFocusedTextBox()

    for _, binding in pairs(self.Bindings) do
        if binding.Enabled and input.KeyCode == binding.KeyCode then
            local allowed = true
            if processed and binding.IgnoreGameProcessed and not binding.AllowProcessed then
                allowed = false
            end
            if focused and binding.RequireNoTextBox then
                allowed = false
            end
            if allowed then
                Util.Safe(binding.Callback, input, binding)
            end
        end
    end
end

function Hotkeys:Get(name)
    return self.Bindings[name]
end

function Hotkeys:List()
    local result = {}
    for name, binding in pairs(self.Bindings) do
        table.insert(result, {
            Name = name,
            KeyCode = binding.KeyCode,
            Enabled = binding.Enabled,
        })
    end
    table.sort(result, function(a, b) return a.Name < b.Name end)
    return result
end

function Hotkeys:Destroy()
    Util.Disconnect(self.Connection)
    self.Connection = nil
    table.clear(self.Bindings)
end

return Hotkeys
