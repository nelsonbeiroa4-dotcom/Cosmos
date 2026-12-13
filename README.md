# Cosmos UI 0.4.1

Cosmos is a modular Roblox/Luau UI library with a glass-focused dashboard, grouped sidebar navigation, vector outline icons, reusable controls, notifications, dialogs, command search and configurable themes.

## Potassium loader

Use the distribution entry point. Do not execute src/Cosmos.lua directly with loadstring.

~~~lua
local Cosmos = loadstring(game:HttpGet(
    "https://raw.githubusercontent.com/nelsonbeiroa4-dotcom/Cosmos/main/dist/Cosmos.lua?v=0.4.1"
))()
~~~

The distribution is a lazy module bootstrap. It downloads the source modules when needed and rewrites internal imports to its private __cosmosRequire resolver. Roblox native require(ModuleScript) is not called with string paths.

## Examples

- examples/Basic.lua — complete interface example.
- examples/SmokeTest.lua — construction and callback runtime checks.

## Structure

- src/Core/ — window system, themes, glass, icons, blur, navigation, search, popups, dialogs, notifications, storage and executor support.
- src/Components/ — reusable UI controls.
- src/Pages/ — Dashboard, Supported Games and Settings.
- dist/Cosmos.lua — single loader entry point.

The default glass effect uses regular Roblox GUI layers and Lighting.BlurEffect. UNC filesystem functions are optional and used only for configuration persistence and asset caching. Live Potassium visual/input testing is still required.
