# Compatibility notes — 0.3.0

## Potassium-first approach

Potassium's official documentation describes its environment as following UNC. It documents:

- gethui() — returns a hidden GUI container. Cosmos tries it first when parenting the ScreenGui.
- getgenv() — returns the environment shared by Potassium-created threads. Cosmos uses it for a namespaced active-window registry so re-executing the library does not stack duplicate windows.
- identifyexecutor() — optional executor identification when the function is available. It is not required for rendering.

The visible UI uses Roblox Instance objects, TweenService, UserInputService and standard GUI events. Drawing, hooks, getconnections() and filesystem APIs are deliberately not required for buttons, input boxes or scrolling controls.

## Parent fallback order

1. gethui() (or its get_hidden_gui alias).
2. CoreGui.
3. The local player's PlayerGui.

Each executor-specific lookup is protected. If all GUI parents fail, Cosmos raises an error rather than silently pretending the window was created.

## Test status

| Target | Status |
|---|---|
| Potassium | Primary target. UNC integration is implemented; still requires a live Potassium run to confirm rendering and input behaviour. |
| Other UNC executors | Designed to fall back to their available GUI parent; not individually tested. |
| Standard Roblox LocalScript | Uses Roblox UI APIs, but CoreGui access restrictions may differ from executor context. |

Do not label any executor as fully verified until its runtime smoke test and manual input checklist pass.

## Manual test checklist in Potassium

1. Run examples/SmokeTest.lua in a live Potassium client.
2. Confirm Window:GetEnvironment().IsPotassium is true and HasGetHui is true.
3. Confirm the Dashboard appears above the game UI and is not clipped by the Roblox pause menu. The built-in Dashboard is the default selected page; do not call Main:Select() in the example if you want to compare the Nely-style home screen.
4. Drag the top bar; confirm header pills still receive clicks.
5. Switch between Dashboard, Supported Games, Settings and a custom tab.
6. Verify avatar thumbnail, current game card, header actions and community cards.
7. Test toggle, slider drag, dropdown selection, text input and keybind capture.
8. Change the Settings toggle key and confirm the new key hides/shows Cosmos.
9. Re-run the loader with the same Title/Id and confirm the previous window is replaced, not duplicated.
10. Call Window:Destroy() and confirm the GUI and tracked input connections are removed.

The smoke test checks construction, core methods and callback setters. It cannot replace this visual and input test inside Potassium.

## Known loader requirements

The example loader uses game:HttpGet and loadstring. These are loader/runtime capabilities rather than dependencies of the window renderer itself. Cosmos' GUI code does not perform its own remote requests.

## Compatibility policy

Keep Potassium-only integrations isolated and optional where possible. Do not add a UNC function merely because it exists; use it only when it solves a real GUI or runtime compatibility problem.
