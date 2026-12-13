# Cosmos UI API 0.5.0

## Load

~~~lua
local Cosmos = loadstring(game:HttpGet(
    "https://raw.githubusercontent.com/nelsonbeiroa4-dotcom/Cosmos/main/dist/Cosmos.lua?v=0.5.0"
))()
~~~

Use dist/Cosmos.lua in Potassium. The source modules under src/ are not standalone loadstring scripts.

## Create a window

~~~lua
local Window = Cosmos:CreateWindow({
    Id = "MyHub",
    Title = "COSMOS",
    Subtitle = "ROBLOX UI LIBRARY",
    Size = UDim2.fromOffset(740, 620),
    ToggleKey = Enum.KeyCode.RightControl,
    Blur = 7,
    Transparency = 0.22,
})
~~~

Dashboard is selected by default.

## Tabs and controls

~~~lua
local Main = Window:CreateTab({
    Name = "Main",
    Icon = "house",
    Group = "CUSTOM",
})

local Player = Main:CreateSection("PLAYER")

Player:CreateToggle({
    Name = "Enabled",
    Default = false,
    Callback = function(value) print(value) end,
})

Player:CreateSlider({
    Name = "Speed",
    Min = 0,
    Max = 100,
    Default = 16,
    Step = 1,
    Callback = function(value) print(value) end,
})
~~~

Available controls: CreateButton, CreateToggle, CreateSlider, CreateDropdown, CreateMultiDropdown, CreateInput, CreateTextArea, CreateKeybind, CreateColorPicker, CreateCheckbox, CreateParagraph, CreateLabel, CreateDivider, CreateProgressBar and CreateButtonGroup.

## Window methods

- CreateTab, GetTab, SelectTab
- AddHeaderAction, SetTitle
- SetVisible, Toggle, Maximize
- SetTheme, SetBlur, SetTransparency, SetToggleKey
- Notify, DialogBox, Confirm
- AddSearchItem, GetEnvironment
- SaveConfiguration, LoadConfiguration, Destroy

Built-in themes are Midnight, Graphite and Frost. Vector icons are exposed through Cosmos.Icon.
