local Janitor = {}
Janitor.__index = Janitor

local function defaultCleanup(value)
    if value == nil then return end
    local valueType = typeof(value)

    if valueType == "RBXScriptConnection" then
        value:Disconnect()
        return
    end

    if valueType == "Instance" then
        value:Destroy()
        return
    end

    if type(value) == "function" then
        value()
        return
    end

    if type(value) == "table" then
        if type(value.Destroy) == "function" then
            value:Destroy()
        elseif type(value.Disconnect) == "function" then
            value:Disconnect()
        elseif type(value.Cleanup) == "function" then
            value:Cleanup()
        end
    end
end

function Janitor.new()
    return setmetatable({
        _Items = {},
        _Order = {},
        _Destroyed = false,
        _Cleaning = false,
    }, Janitor)
end

function Janitor:Add(value, method, index)
    assert(not self._Destroyed, "Cannot add to a destroyed Janitor")
    if value == nil then return nil end
    local key = index or value
    if self._Items[key] then self:Remove(key) end
    self._Items[key] = {Value = value, Method = method}
    table.insert(self._Order, key)
    return value
end

function Janitor:AddConnection(connection, index)
    return self:Add(connection, "Disconnect", index)
end

function Janitor:AddInstance(instance, index)
    return self:Add(instance, "Destroy", index)
end

function Janitor:AddFunction(callback, index)
    return self:Add(callback, true, index)
end

function Janitor:Get(index)
    local record = self._Items[index]
    return record and record.Value or nil
end

function Janitor:Remove(index)
    local record = self._Items[index]
    if not record then return false end
    self._Items[index] = nil

    for position = #self._Order, 1, -1 do
        if self._Order[position] == index then
            table.remove(self._Order, position)
            break
        end
    end

    local value = record.Value
    local method = record.Method

    if method == true then
        pcall(value)
    elseif type(method) == "string" then
        pcall(function() value[method](value) end)
    else
        pcall(defaultCleanup, value)
    end

    return true
end

function Janitor:Cleanup()
    if self._Cleaning then return end
    self._Cleaning = true

    for position = #self._Order, 1, -1 do
        self:Remove(self._Order[position])
    end

    table.clear(self._Order)
    self._Cleaning = false
end

function Janitor:LinkToInstance(instance)
    local connection = instance.Destroying:Connect(function()
        self:Destroy()
    end)
    self:AddConnection(connection, "InstanceLink")
    return connection
end

function Janitor:Extend()
    local child = Janitor.new()
    self:Add(child, "Destroy")
    return child
end

function Janitor:Count()
    local count = 0
    for _ in pairs(self._Items) do count = count + 1 end
    return count
end

function Janitor:IsDestroyed()
    return self._Destroyed
end

function Janitor:Destroy()
    if self._Destroyed then return end
    self:Cleanup()
    self._Destroyed = true
end

return Janitor
