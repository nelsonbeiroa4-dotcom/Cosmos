local Signal = {}
Signal.__index = Signal
local Connection = {}
Connection.__index = Connection

function Connection:Disconnect()
    if not self.Connected then return end
    self.Connected = false
    if self.Signal then self.Signal._Connections[self] = nil end
    self.Signal = nil
    self.Callback = nil
end

Connection.Destroy = Connection.Disconnect

function Signal.new()
    return setmetatable({
        _Connections = {},
        _Destroyed = false,
        _Waiting = {},
    }, Signal)
end

function Signal:Connect(callback)
    assert(type(callback) == "function", "Signal callback must be a function")
    if self._Destroyed then
        return setmetatable({Connected = false}, Connection)
    end

    local connection = setmetatable({
        Connected = true,
        Signal = self,
        Callback = callback,
        Once = false,
    }, Connection)

    self._Connections[connection] = true
    return connection
end

function Signal:Once(callback)
    local connection
    connection = self:Connect(function(...)
        connection:Disconnect()
        callback(...)
    end)
    connection.Once = true
    return connection
end

function Signal:Fire(...)
    if self._Destroyed then return end
    local arguments = table.pack(...)
    local pending = {}

    for connection in pairs(self._Connections) do
        if connection.Connected then table.insert(pending, connection) end
    end

    for _, connection in ipairs(pending) do
        if connection.Connected then
            local ok, err = pcall(connection.Callback, table.unpack(arguments, 1, arguments.n))
            if not ok then warn("[Cosmos Signal] " .. tostring(err)) end
        end
    end

    local waiters = self._Waiting
    self._Waiting = {}

    for _, thread in ipairs(waiters) do
        task.spawn(thread, table.unpack(arguments, 1, arguments.n))
    end
end

function Signal:Wait()
    assert(not self._Destroyed, "Cannot wait on a destroyed Signal")
    local thread = coroutine.running()
    table.insert(self._Waiting, thread)
    return coroutine.yield()
end

function Signal:DisconnectAll()
    local connections = {}
    for connection in pairs(self._Connections) do table.insert(connections, connection) end
    for _, connection in ipairs(connections) do connection:Disconnect() end
end

function Signal:Count()
    local count = 0
    for connection in pairs(self._Connections) do
        if connection.Connected then count = count + 1 end
    end
    return count
end

function Signal:Destroy()
    if self._Destroyed then return end
    self._Destroyed = true
    self:DisconnectAll()
    for _, thread in ipairs(self._Waiting) do task.spawn(thread, nil) end
    table.clear(self._Waiting)
end

return Signal
