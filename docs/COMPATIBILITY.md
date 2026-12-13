# Potassium / UNC compatibility — Cosmos 0.5.0

## Loader

Always use the dist entry point:

~~~lua
local Cosmos = loadstring(game:HttpGet(
    "https://raw.githubusercontent.com/nelsonbeiroa4-dotcom/Cosmos/main/dist/Cosmos.lua?v=0.5.0"
))()
~~~

Do not execute src/Cosmos.lua directly with loadstring. That file is a module and contains internal project imports. The dist loader downloads source modules lazily and rewrites each import to __cosmosRequire before compiling it. This prevents Roblox native require(ModuleScript) from receiving a string.

## Runtime integration

| API | Use |
|---|---|
| gethui() | Preferred ScreenGui parent. |
| get_hidden_gui() | Alternative hidden GUI parent. |
| getgenv() | Shared registry for replacing duplicate windows. |
| identifyexecutor() | Executor name and version diagnostics. |
| UNC file APIs | Optional configuration persistence. |
| getcustomasset() | Optional local asset loading. |
| request() | Optional transport for cached assets. |

The default glass is made from regular Roblox GUI layers and Lighting.BlurEffect. The Drawing Shader path is experimental and disabled by default.

## Validation checklist

1. Run examples/SmokeTest.lua inside Potassium.
2. Confirm Cosmos.Version equals 0.5.0.
3. Check Window:GetEnvironment().ParentMode and the gethui diagnostic.
4. Verify Dashboard, Supported Games and Settings render.
5. Test top-bar dragging, shortcut buttons, sidebar navigation and toggle hotkey.
6. Test toggles, slider drag, dropdowns, inputs, textarea, key capture and color picker.
7. Open the command palette with its registered hotkey.
8. Test blur, transparency, notifications and dialogs.
9. Re-run the loader with the same Id and verify the previous window is replaced.
10. Call Window:Destroy() and confirm the GUI disappears.

The smoke test checks construction and callback wiring. It does not replace live visual and input testing in the executor.
