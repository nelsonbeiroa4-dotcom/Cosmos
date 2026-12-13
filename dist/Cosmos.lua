--[[
    COSMOS UI v0.4.1
    Potassium single-entry loader for the modular source tree.
    Internal imports use __cosmosRequire, not Roblox's native require(ModuleScript).
]]

local BASE_URL = "https://raw.githubusercontent.com/nelsonbeiroa4-dotcom/Cosmos/main/src/"
local VERSION = "0.4.1"

local MODULE_PATHS = {
    ["Cosmos"] = "Cosmos.lua",

    ["Core.Assets"] = "Core/Assets.lua",
    ["Core.Blur"] = "Core/Blur.lua",
    ["Core.Dialog"] = "Core/Dialog.lua",
    ["Core.Glass"] = "Core/Glass.lua",
    ["Core.Hotkeys"] = "Core/Hotkeys.lua",
    ["Core.Icon"] = "Core/Icon.lua",
    ["Core.Janitor"] = "Core/Janitor.lua",
    ["Core.Motion"] = "Core/Motion.lua",
    ["Core.Navigation"] = "Core/Navigation.lua",
    ["Core.Notifications"] = "Core/Notifications.lua",
    ["Core.Popup"] = "Core/Popup.lua",
    ["Core.Responsive"] = "Core/Responsive.lua",
    ["Core.Search"] = "Core/Search.lua",
    ["Core.ShaderGlass"] = "Core/ShaderGlass.lua",
    ["Core.Signal"] = "Core/Signal.lua",
    ["Core.Store"] = "Core/Store.lua",
    ["Core.Theme"] = "Core/Theme.lua",
    ["Core.Tooltip"] = "Core/Tooltip.lua",
    ["Core.Util"] = "Core/Util.lua",
    ["Core.Window"] = "Core/Window.lua",

    ["Components.Button"] = "Components/Button.lua",
    ["Components.ButtonGroup"] = "Components/ButtonGroup.lua",
    ["Components.Checkbox"] = "Components/Checkbox.lua",
    ["Components.ColorPicker"] = "Components/ColorPicker.lua",
    ["Components.ControlBase"] = "Components/ControlBase.lua",
    ["Components.Divider"] = "Components/Divider.lua",
    ["Components.Dropdown"] = "Components/Dropdown.lua",
    ["Components.Input"] = "Components/Input.lua",
    ["Components.Keybind"] = "Components/Keybind.lua",
    ["Components.Label"] = "Components/Label.lua",
    ["Components.MultiDropdown"] = "Components/MultiDropdown.lua",
    ["Components.Paragraph"] = "Components/Paragraph.lua",
    ["Components.ProgressBar"] = "Components/ProgressBar.lua",
    ["Components.Section"] = "Components/Section.lua",
    ["Components.Slider"] = "Components/Slider.lua",
    ["Components.Tab"] = "Components/Tab.lua",
    ["Components.TextArea"] = "Components/TextArea.lua",
    ["Components.Toggle"] = "Components/Toggle.lua",

    ["Pages.Dashboard"] = "Pages/Dashboard.lua",
    ["Pages.Settings"] = "Pages/Settings.lua",
    ["Pages.SupportedGames"] = "Pages/SupportedGames.lua",
}

local moduleCache = {}
local moduleLoading = {}

local function __cosmosRequire(moduleName)
    if moduleCache[moduleName] ~= nil then
        return moduleCache[moduleName]
    end

    local relativePath = MODULE_PATHS[moduleName]
    assert(relativePath, "[Cosmos] Unknown module: " .. tostring(moduleName))
    assert(not moduleLoading[moduleName],
        "[Cosmos] Circular module dependency: " .. tostring(moduleName))

    moduleLoading[moduleName] = true

    local ok, result = pcall(function()
        local url = BASE_URL .. relativePath .. "?v=" .. VERSION
        local source = game:HttpGet(url)

        assert(type(source) == "string" and #source > 10,
            "[Cosmos] Empty source received for " .. moduleName)

        -- Rewrite internal imports. This avoids require("Core.Util") reaching Roblox's native require.
        local rewritten = source:gsub("require%s*%(", "__cosmosRequire(")
        local wrapper = "return function(__cosmosRequire)\n" .. rewritten .. "\nend"

        local compile, compileError = loadstring(wrapper, "@Cosmos/" .. moduleName)
        assert(compile, compileError or ("Unable to compile " .. moduleName))

        local factory = compile()
        assert(type(factory) == "function",
            "[Cosmos] Module factory was not created for " .. moduleName)

        return factory(__cosmosRequire)
    end)

    moduleLoading[moduleName] = nil
    assert(ok, "[Cosmos] Failed loading " .. moduleName .. ": " .. tostring(result))

    if result == nil then result = true end
    moduleCache[moduleName] = result
    return result
end

return __cosmosRequire("Cosmos")
