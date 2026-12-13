# Compatibility notes

## Design goals

Cosmos is written against standard Roblox/Luau UI and input APIs. The UI itself does not require an executor's Drawing library, hook functions, filesystem, custom environment, or custom signal implementation.

The optional gethui() function is checked only when choosing a parent for the ScreenGui. If it is unavailable or errors, Cosmos tries CoreGui and then the local player's PlayerGui.

## Test targets

| Target | Status |
|---|---|
| Roblox client / LocalScript context | Designed for standard UI APIs; not yet runtime-verified here. |
| Potassium | Target requested by the project owner; not yet runtime-verified. |
| Other executors | Intended to work when they expose normal Roblox UI/services; not yet individually verified. |

Do not label a target as confirmed until the runtime smoke test and manual interaction test have passed on that target.

## Known requirements

- The script must execute in a client context where Roblox UI instances can be created.
- The environment must provide Instance, game:GetService, UDim2, Color3, Enum, and standard Luau libraries.
- The loader example uses game:HttpGet and loadstring; those are loader/runtime capabilities and are not used by the UI implementation itself.
- If an environment blocks parenting to CoreGui, the library will try PlayerGui. If all GUI parents are blocked, it raises a clear error.

## Manual test checklist

1. Load src/Cosmos.lua and confirm the Dashboard appears.
2. Drag the title bar without accidentally activating controls.
3. Switch between Dashboard, Main and Settings.
4. Toggle each control and verify callbacks.
5. Drag the slider with both mouse and touch input where available.
6. Open a dropdown near the top and bottom of the window and confirm it stays on-screen.
7. Rebind a key and confirm it fires once per press.
8. Focus an input and confirm the visibility hotkey does not steal text input.
9. Hide and reopen the window with the configured hotkey.
10. Call Window:Destroy() and confirm the UI disappears and input handlers stop.

Run examples/SmokeTest.lua for a basic construction/setter test. It does not replace the manual checklist.

## Compatibility policy

Do not add executor-specific functions unless a concrete compatibility issue requires them. Keep any optional executor adapter isolated, protected with pcall, and backed by a standard Roblox fallback.
