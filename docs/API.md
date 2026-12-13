# Cosmos API — 0.1.0

## Create a window

~~~lua
local Cosmos = loadstring(game:HttpGet("RAW_URL"))()

local Window = Cosmos:CreateWindow({
    Title = "COSMOS",
    Subtitle = "MY SCRIPT",
    Size = UDim2.fromOffset(780, 520),
    ToggleKey = Enum.KeyCode.RightControl,
})
~~~

CreateWindow returns a Window. The library also supports the callable form Cosmos({...}).

## Window methods

| Method | Description |
|---|---|
| Window:CreateTab(config) | Creates a sidebar tab and its page. |
| Window:SelectTab(tabOrName) | Selects a tab by object or name. |
| Window:GetTab(name) | Returns a tab with that name. |
| Window:SetTitle(title, subtitle) | Updates the top-bar text. |
| Window:SetVisible(boolean) | Shows or hides the window. |
| Window:Toggle() | Toggles visibility. |
| Window:Notify(config) | Shows a notification toast. |
| Window:Destroy() | Disconnects library connections and removes the UI. |

CreateTab accepts a string or a table:

~~~lua
local Tab = Window:CreateTab({
    Name = "Main",
    Icon = "⌂",
    Description = "Main options.",
})
~~~

## Tabs and sections

Tab:CreateSection("PLAYER") creates a control group.

Controls can be added to the tab directly; Cosmos creates a GENERAL section automatically when needed. A section object can also be used directly.

Tab:Select() selects that tab. Cosmos opens its built-in Dashboard by default, so call Main:Select() after creating your own tab when you want that page to be shown first.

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

Toggle:SetValue(true) -- second argument true suppresses callback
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

Options can also be tables with Name and Value fields:

~~~lua
Options = {
    {Name = "Low", Value = 1},
    {Name = "High", Value = 2},
}
~~~

The current version supports single selection.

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

Set Numeric = true to parse the submitted value as a number. Invalid numeric text is rejected and the previous value is restored.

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

## Lifecycle

Always destroy the window when the script is unloading or replacing the UI:

~~~lua
Window:Destroy()
~~~

This disconnects the library's tracked input and UI event connections and removes the ScreenGui.
