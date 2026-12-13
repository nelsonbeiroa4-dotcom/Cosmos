local Util = require("Core.Util")
local Theme = require("Core.Theme")
local Icon = require("Core.Icon")
local Assets = require("Core.Assets")
local Store = require("Core.Store")
local Signal = require("Core.Signal")
local Window = require("Core.Window")

local Cosmos = {}
Cosmos.__index = Cosmos

Cosmos.Name = "Cosmos UI"
Cosmos.Version = "0.5.0"
Cosmos.Theme = Theme
Cosmos.Icon = Icon
Cosmos.Assets = Assets
Cosmos.Store = Store
Cosmos.Signal = Signal
Cosmos.Util = Util
Cosmos._Windows = {}
Cosmos._WindowCounter = 0

local function getSharedRegistry()
    local environment = Util.GetEnvironment()
    local shared = environment.Shared

    if not shared then return nil end

    if type(shared.__COSMOS_WINDOWS) ~= "table" then
        shared.__COSMOS_WINDOWS = {}
    end

    return shared.__COSMOS_WINDOWS
end

function Cosmos:CreateWindow(configuration)
    local config = configuration or {}
    local key = tostring(config.Id or config.Title or "Cosmos")
    local registry = getSharedRegistry()

    if registry then
        local previous = registry[key]
        if previous and type(previous.Destroy) == "function" then
            pcall(function() previous:Destroy() end)
        end
    elseif self._Windows[key] and type(self._Windows[key].Destroy) == "function" then
        pcall(function() self._Windows[key]:Destroy() end)
    end

    self._WindowCounter = self._WindowCounter + 1
    config.Id = config.Id or key

    local window = Window.new(config, self)
    window.RegistryKey = key
    window.Library = self

    self._Windows[key] = window
    if registry then registry[key] = window end

    return window
end

function Cosmos:CreateStore(name, defaults)
    return Store.new(name, defaults)
end

function Cosmos:CreateSignal()
    return Signal.new()
end

function Cosmos:Notify(window, configuration)
    if window and type(window.Notify) == "function" then
        return window:Notify(configuration)
    end

    return nil
end

function Cosmos:GetEnvironment()
    local environment = Util.GetEnvironment()
    environment.Library = self.Name
    environment.LibraryVersion = self.Version
    environment.ActiveWindows = 0

    for _, window in pairs(self._Windows) do
        if window and not window.Destroyed then
            environment.ActiveWindows = environment.ActiveWindows + 1
        end
    end

    return environment
end

function Cosmos:GetVersion()
    return self.Version
end

function Cosmos:GetThemes()
    local theme = Theme.new()
    local names = theme:GetPaletteNames()
    theme:Destroy()
    return names
end

function Cosmos:GetIcons()
    return Icon:Names()
end

function Cosmos:GetWindow(name)
    return self._Windows[tostring(name)]
end

function Cosmos:DestroyAll()
    local windows = {}

    for _, window in pairs(self._Windows) do
        table.insert(windows, window)
    end

    for _, window in ipairs(windows) do
        if window and type(window.Destroy) == "function" then
            pcall(function() window:Destroy() end)
        end
    end

    table.clear(self._Windows)
end

function Cosmos:Unload()
    self:DestroyAll()
end

return setmetatable(Cosmos, {
    __call = function(self, configuration)
        return self:CreateWindow(configuration)
    end,
})
