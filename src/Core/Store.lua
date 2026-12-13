local Util = require("Core.Util")
local Signal = require("Core.Signal")

local Store = {}
Store.__index = Store

function Store.new(name, defaults)
    local self = setmetatable({}, Store)
    self.Name = tostring(name or "Cosmos")
    self.Path = "Cosmos/configs/" .. self.Name .. ".json"
    self.Values = Util.DeepCopy(defaults or {})
    self.Defaults = Util.DeepCopy(defaults or {})
    self.Changed = Signal.new()
    self.Loaded = false
    self.Dirty = false
    self.Destroyed = false
    return self
end

function Store:_CanRead()
    return type(readfile) == "function" and type(isfile) == "function"
end

function Store:_CanWrite()
    return type(writefile) == "function" and type(makefolder) == "function"
end

function Store:_EnsureDirectory()
    if type(makefolder) ~= "function" then return false end

    for _, folder in ipairs({"Cosmos", "Cosmos/configs"}) do
        local exists = false

        if type(isfolder) == "function" then
            local ok, value = pcall(isfolder, folder)
            exists = ok and value == true
        end

        if not exists then pcall(makefolder, folder) end
    end

    return true
end

function Store:Get(key, fallback)
    local value = Util.GetPath(self.Values, key)
    if value == nil then return fallback end
    return value
end

function Store:Set(key, value)
    if self.Destroyed then return false end
    local previous = Util.GetPath(self.Values, key)
    if previous == value then return false end
    Util.SetPath(self.Values, key, value)
    self.Dirty = true
    self.Changed:Fire(key, value, previous)
    return true
end

function Store:Update(values)
    for key, value in pairs(values or {}) do self:Set(key, value) end
end

function Store:Reset()
    self.Values = Util.DeepCopy(self.Defaults)
    self.Dirty = true
    self.Changed:Fire("*", self.Values)
end

function Store:Load()
    if self.Destroyed or not self:_CanRead() then
        return false, "Filesystem read functions are unavailable."
    end

    local okFile, exists = pcall(isfile, self.Path)
    if not okFile or not exists then
        self.Loaded = true
        return false, "Configuration file does not exist."
    end

    local okRead, content = pcall(readfile, self.Path)
    if not okRead or type(content) ~= "string" then
        return false, "Unable to read configuration file."
    end

    local httpService = Util.Service("HttpService")
    if not httpService then return false, "HttpService is unavailable." end

    local okDecode, decoded = pcall(function()
        return httpService:JSONDecode(content)
    end)

    if not okDecode or type(decoded) ~= "table" then
        return false, "Configuration JSON is invalid."
    end

    self.Values = Util.Merge(self.Defaults, decoded)
    self.Loaded = true
    self.Dirty = false
    self.Changed:Fire("*", self.Values)
    return true
end

function Store:Save()
    if self.Destroyed or not self:_CanWrite() then
        return false, "Filesystem write functions are unavailable."
    end

    self:_EnsureDirectory()

    local httpService = Util.Service("HttpService")
    if not httpService then return false, "HttpService is unavailable." end

    local okEncode, encoded = pcall(function()
        return httpService:JSONEncode(self.Values)
    end)

    if not okEncode then return false, "Unable to encode configuration." end

    local okWrite, err = pcall(writefile, self.Path, encoded)
    if not okWrite then return false, tostring(err) end

    self.Dirty = false
    return true
end

function Store:Export()
    local httpService = Util.Service("HttpService")
    if not httpService then return nil end
    local ok, encoded = pcall(function()
        return httpService:JSONEncode(self.Values)
    end)
    return ok and encoded or nil
end

function Store:Import(json)
    if type(json) ~= "string" then return false, "Import data must be a string." end
    local httpService = Util.Service("HttpService")
    if not httpService then return false, "HttpService is unavailable." end

    local ok, decoded = pcall(function()
        return httpService:JSONDecode(json)
    end)

    if not ok or type(decoded) ~= "table" then return false, "Invalid JSON data." end
    self.Values = Util.Merge(self.Defaults, decoded)
    self.Dirty = true
    self.Changed:Fire("*", self.Values)
    return true
end

function Store:Watch(key, callback)
    return self.Changed:Connect(function(changedKey, value, previous)
        if changedKey == "*" or changedKey == key then
            callback(value, previous, changedKey)
        end
    end)
end

function Store:Destroy()
    if self.Destroyed then return end
    self.Destroyed = true
    self.Changed:Destroy()
    table.clear(self.Values)
    table.clear(self.Defaults)
end

return Store
