# Cosmos API — 0.3.0

## Load and create a window

~~~lua
local Cosmos = loadstring(game:HttpGet("RAW_URL"))()

local Window = Cosmos:CreateWindow({
    Title = "COSMOS",
    Subtitle = "MY SCRIPT",
    Size = UDim2.fromOffset(760, 620),
    ToggleKey = Enum.KeyCode.RightControl,
})
~~~

CreateWindow returns a Window. The library also supports the callable form Cosmos({...}). When Size is omitted, Cosmos uses compact reference-matched proportions, clamped to the current camera viewport.

## Window configuration

| Option | Type | Purpose |
|---|---|---|
| Title | string | Brand/title in the top bar. |
| Subtitle | string | Small subtitle under the title. |
| Size | UDim2 | Optional window size. |
| ToggleKey | Enum.KeyCode | Default key to show/hide the window. |
| HeaderActions | array | Small top-bar action pills. |
| Dashboard | table | Profile and current-game card configuration. |
| Community | array | Up to two community cards on the Dashboard. |
| SupportedGames | array | Items shown on the built-in Supported Games page. |
| Id | string | Optional shared-window registry key; defaults to Title. |

### HeaderActions

~~~lua
HeaderActions = {
    {
        Name = "Current game",
        Icon = "◈",
        Width = 150,
        Accent = false,
        Callback = function(window, action)
            window:Notify({Title = action.Name, Content = "Header action clicked."})
        end,
    },
}
~~~

Width is optional. Accent = true uses the brighter accent style.

### Dashboard

~~~lua
Dashboard = {
    Profile = {
        DisplayName = "Player",
        Username = "player",
        UserId = 123456,
        Avatar = "rbxassetid://0",
        Greeting = "Good evening,",
    },

    GameName = "Current experience",
    GameIcon = "rbxassetid://0",
    Description = "Current server",
    Status = "SUPPORTED",
    ButtonText = "LOAD SCRIPT",

    OnLoad = function(window)
        window:Notify({Title = "Load", Content = "Connect your script here."})
    end,
}
~~~

When profile fields are omitted, Cosmos uses the local player's display name, username and Roblox avatar thumbnail. When GameIcon is omitted, the Dashboard requests the current experience's Roblox game thumbnail. When the game description is omitted, the current place ID is shown.

### Community cards

~~~lua
Community = {
    {
        Icon = "●",
        Title = "Discord",
        Description = "News, updates and support.",
        ButtonText = "JOIN SERVER",
        Accent = false,
        Callback = function(window, item)
            window:Notify({Title = item.Title, Content = "Connect your link action here."})
        end,
    },
    {
        Icon = "✦",
        Title = "Documentation",
        Description = "Guides and release notes.",
        ButtonText = "OPEN",
        Accent = true,
        Callback = function(window, item)
            window:Notify({Title = item.Title, Content = "Connect your documentation action here."})
        end,
    },
}
~~~

Only the first two items are displayed. Callbacks are optional; no destination URL is invented by Cosmos.

### SupportedGames

~~~lua
SupportedGames = {
    {
        Name = "My game",
        Description = "Supported experience",
        ButtonText = "SELECT",
        Callback = function(window, item)
            window:Notify({Title = item.Name, Content = "Selected."})
        end,
    },
}
~~~

## Window methods

| Method | Description |
|---|---|
| Window:CreateTab(config) | Creates a sidebar tab and its page. |
| Window:SelectTab(tabOrName) | Selects a tab by object or name. |
| Window:GetTab(name) | Returns a tab with that name. |
| Window:AddHeaderAction(config) | Adds a top-bar pill after window creation. |
| Window:SetTitle(title, subtitle) | Updates the top-bar text. |
| Window:SetVisible(boolean) | Shows or hides the window. |
| Window:Toggle() | Toggles visibility. |
| Window:Notify(config) | Shows a notification toast. |
| Window:GetEnvironment() | Returns executor and UNC capability diagnostics. |
| Window:Destroy() | Disconnects library connections and removes the UI. |

## Tabs and sections

~~~lua
local Main = Window:CreateTab({
    Name = "Main",
    Icon = "⌂",
    Group = "CUSTOM",
    Description = "Main script options.",
})

local Player = Main:CreateSection("PLAYER")
~~~

Group controls the uppercase heading above a group of sidebar tabs. Built-in groups are OVERVIEW, LIBRARY and TOOLS; custom tabs default to CUSTOM.

Kicker and FreeLayout are advanced tab options used by the built-in Dashboard. For normal script pages, omit them and use sections.

Controls can be added to the tab directly; Cosmos creates a GENERAL section automatically when needed. A section object can also be used directly.

Tab:Select() selects that tab. Cosmos opens its built-in Dashboard by default, so call Main:Select() after creating your own tab when you want it shown first.

## Controls

### Button

~~~lua
Section:CreateButton({
    Name = "Teleport",
    Description = "Button description.",
    ButtonText = "RUN",
    Callback = function()
        print("Clicked")
    end,
})
~~~

### Toggle

~~~lua
local Toggle = Section:CreateToggle({
    Name = "Enabled",
    Description = "Turns an option on or off.",
    Default = false,
    Callback = function(value)
        print(value)
    end,
})

Toggle:SetValue(true)
Toggle:SetValue(false, true) -- second argument suppresses callback
~~~

### Slider

~~~lua
local Slider = Section:CreateSlider({
    Name = "Speed",
    Min = 0,
    Max = 100,
    Default = 16,
    Step = 1,
    Suffix = "%",
    Callback = function(value)
        print(value)
    end,
})

Slider:SetValue(40)
~~~

### Dropdown

~~~lua
local Dropdown = Section:CreateDropdown({
    Name = "Mode",
    Options = {"Default", "Balanced", "Fast"},
    Default = "Default",
    Callback = function(value)
        print(value)
    end,
})

Dropdown:SetValue("Fast")
~~~

Options may also be tables with Name and Value fields. The current version supports single selection.

### Input

~~~lua
local Input = Section:CreateInput({
    Name = "Target",
    Placeholder = "Player name...",
    Default = "",
    Numeric = false,
    Callback = function(value)
        print(value)
    end,
})
~~~

Set Numeric = true to parse submitted text as a number. Invalid numeric text is rejected and the previous value is restored.

### Keybind

~~~lua
local Keybind = Section:CreateKeybind({
    Name = "Action key",
    Default = Enum.KeyCode.G,
    Callback = function(input)
        print(input.KeyCode)
    end,
})
~~~

Click the key field and press a keyboard key to rebind it.

### Label and paragraph

~~~lua
local Label = Section:CreateLabel("A small line of text")
Label:SetText("Updated text")

local Paragraph = Section:CreateParagraph({
    Title = "Information",
    Content = "A short description.",
})
Paragraph:SetTitle("Updated title")
Paragraph:SetContent("Updated content")
~~~

### Divider

~~~lua
Section:CreateDivider()
~~~

## Notifications

~~~lua
Window:Notify({
    Title = "Saved",
    Content = "Your settings have been saved.",
    Duration = 3.5,
})
~~~

## Potassium environment diagnostics

~~~lua
local environment = Window:GetEnvironment()

print(environment.Executor)
print(environment.IsPotassium)
print(environment.HasGetHui)
print(environment.HasGetGenv)
~~~

The GUI parent prefers UNC gethui(). If it is unavailable or errors, Cosmos falls back to CoreGui and then PlayerGui. When getgenv() exists, Cosmos stores active windows there and destroys a previous window with the same Id or Title before creating another one.

## Lifecycle

~~~lua
Window:Destroy()
~~~

This disconnects the library's tracked input and UI event connections and removes the ScreenGui.
