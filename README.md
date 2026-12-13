# Cosmos UI

A modular Roblox/Luau UI library with a dark dashboard aesthetic, soft blue-violet accents, sidebar navigation and compact control cards.

Cosmos is inspired by the overall layout language of modern Roblox hubs, but uses its own name, visual identity and implementation.

## Current status

**Version:** 0.1.0 — initial public foundation.

The first version includes:
- Draggable window with show/hide hotkey.
- Sidebar tabs and scrollable pages.
- Sections, labels and paragraphs.
- Buttons, toggles, sliders, dropdowns, text inputs and keybinds.
- Toast notifications.
- Control setters and cleanup through Window:Destroy().
- Standard Roblox UI services, with optional gethui() parenting.

This is an initial implementation, not a claim of verified compatibility with every executor. It needs real client testing on Potassium and other targets before compatibility can be marked as confirmed.

## Load

~~~lua
local Cosmos = loadstring(game:HttpGet(
    "https://raw.githubusercontent.com/nelsonbeiroa4-dotcom/Cosmos/main/src/Cosmos.lua"
))()
~~~

## Quick example

~~~lua
local Window = Cosmos:CreateWindow({
    Title = "COSMOS",
    Subtitle = "MY SCRIPT",
    Size = UDim2.fromOffset(780, 520),
    ToggleKey = Enum.KeyCode.RightControl,
})

local Main = Window:CreateTab({
    Name = "Main",
    Icon = "⌂",
    Description = "Main script options.",
})

local Section = Main:CreateSection("PLAYER")
Main:Select()

Section:CreateToggle({
    Name = "Example toggle",
    Default = false,
    Callback = function(value)
        print("Enabled:", value)
    end,
})

Section:CreateButton({
    Name = "Example action",
    ButtonText = "RUN",
    Callback = function()
        Window:Notify({
            Title = "Cosmos",
            Content = "Button clicked.",
        })
    end,
})
~~~

A full example is available in **examples/Basic.lua**. API details are in **docs/API.md**.

## Repository layout

~~~text
Cosmos/
├── src/
│   └── Cosmos.lua
├── examples/
│   ├── Basic.lua
│   └── SmokeTest.lua
├── docs/
│   ├── API.md
│   └── COMPATIBILITY.md
├── LICENSE
└── README.md
~~~

## Compatibility approach

Cosmos does not depend on executor-only drawing, hook, filesystem or environment functions for its UI. It uses standard Roblox instances and services. gethui() is optional and is only tried as a possible parent for the ScreenGui; CoreGui and PlayerGui are fallback candidates.

See **docs/COMPATIBILITY.md** for what has and has not been verified.

## Development

The canonical source is **src/Cosmos.lua**. Keep changes modular, test the controls in a live client and update the version/changelog when publishing a release.

## License

MIT. See **LICENSE**.
