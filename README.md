# Cosmos UI

**Cosmos UI 0.3.0** is a modular Roblox/Luau interface library built around a dark game-hub dashboard: compact top-bar action pills, grouped sidebar navigation, a player card, a current-game card, community cards and a purple-blue ambient background.

The layout follows the supplied Nely Hub reference more closely while keeping Cosmos branding and API.

## Version 0.2.0

- Rebuilt the first page to use a real dashboard layout instead of placeholder paragraphs.
- Added the Nely-style structure: top-bar pills, grouped navigation, profile/session card, current-server card and optional community cards.
- Added built-in Dashboard, Supported Games and Settings pages.
- Added a larger responsive window and more atmospheric background.
- Added a Potassium-first UNC compatibility layer: gethui() is preferred for the GUI parent; getgenv() stores the active window registry to prevent duplicate windows after re-execution.
- Added optional executor detection and Window:GetEnvironment() diagnostics.
- Kept visible controls on standard Roblox UI instances and input services; no Drawing or hook dependency is required.

## Quick load

~~~lua
local Cosmos = loadstring(game:HttpGet(
    "https://raw.githubusercontent.com/nelsonbeiroa4-dotcom/Cosmos/main/src/Cosmos.lua?v=0.3.0"
))()
~~~

## Basic setup

~~~lua
local Window = Cosmos:CreateWindow({
    Title = "COSMOS",
    Subtitle = "MY SCRIPT",
    ToggleKey = Enum.KeyCode.RightControl,

    HeaderActions = {
        {Name = "Current game", Icon = "◈", Width = 150},
        {Name = "Discord", Icon = "●", Width = 100, Accent = true},
    },

    Dashboard = {
        GameName = "My Roblox game",
        Description = "Current server",
        Status = "SUPPORTED",
        OnLoad = function(window)
            window:Notify({
                Title = "Loaded",
                Content = "Your script action ran.",
            })
        end,
    },

    Community = {
        {
            Icon = "●",
            Title = "Discord",
            Description = "News, updates and support.",
            ButtonText = "JOIN SERVER",
            Callback = function(window)
                window:Notify({Title = "Discord", Content = "Configure your invite action here."})
            end,
        },
    },
})

local Main = Window:CreateTab({
    Name = "Main",
    Icon = "⌂",
    Group = "CUSTOM",
    Description = "Your script controls.",
})

local Player = Main:CreateSection("PLAYER")
Player:CreateToggle({
    Name = "Example toggle",
    Default = false,
    Callback = function(enabled)
        print(enabled)
    end,
})

Main:Select()
~~~

The full runnable sample is in **examples/Basic.lua**. The runtime smoke test is in **examples/SmokeTest.lua**. API details are in **docs/API.md**.

## Default navigation

Cosmos creates these pages automatically:

- **Overview:** Dashboard.
- **Library:** Supported Games.
- **Tools:** Settings.

The Supported Games page is populated from the SupportedGames option. Add script-specific tabs with Window:CreateTab().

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

## Potassium compatibility

Potassium documents UNC support and exposes gethui() and getgenv(). Cosmos prefers gethui() for the ScreenGui parent and uses getgenv() only for its window registry. The library does not use Drawing, hooks, getconnections() or filesystem APIs for rendering its interface.

This is a Potassium-first implementation, not a claim that the current build has already been executed inside your Potassium client. The target still needs the supplied smoke test and manual input checks to be confirmed.

## License

MIT. See **LICENSE**.
