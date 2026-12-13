-- Cosmos basic example
-- Run this after loading Cosmos.lua from the raw GitHub URL.

local Cosmos = loadstring(game:HttpGet(
    "https://raw.githubusercontent.com/nelsonbeiroa4-dotcom/Cosmos/main/src/Cosmos.lua"
))()

local Window = Cosmos:CreateWindow({
    Title = "COSMOS",
    Subtitle = "FLING THINGS AND PEOPLE",
    Size = UDim2.fromOffset(780, 520),
    ToggleKey = Enum.KeyCode.RightControl,
})

local Main = Window:CreateTab({
    Name = "Main",
    Icon = "⌂",
    Description = "Core options and quick actions.",
})

local Player = Main:CreateSection("PLAYER")

Player:CreateToggle({
    Name = "Example toggle",
    Description = "A basic on/off control.",
    Default = false,
    Callback = function(enabled)
        print("Toggle:", enabled)
    end,
})

Player:CreateSlider({
    Name = "Walk speed",
    Description = "Example slider, 0 to 100.",
    Min = 0,
    Max = 100,
    Default = 16,
    Step = 1,
    Callback = function(value)
        print("Slider:", value)
    end,
})

Player:CreateDropdown({
    Name = "Preset",
    Description = "Choose one option.",
    Options = {"Default", "Balanced", "Fast"},
    Default = "Default",
    Callback = function(value)
        print("Preset:", value)
    end,
})

Player:CreateInput({
    Name = "Player name",
    Description = "Text input example.",
    Placeholder = "Type here...",
    Default = "",
    Callback = function(value)
        print("Input:", value)
    end,
})

Player:CreateKeybind({
    Name = "Action key",
    Description = "Click the key and press a new one.",
    Default = Enum.KeyCode.G,
    Callback = function(input)
        print("Keybind pressed:", input.KeyCode.Name)
    end,
})

local Actions = Main:CreateSection("ACTIONS")
Actions:CreateButton({
    Name = "Show notification",
    Description = "Checks the toast notification component.",
    ButtonText = "NOTIFY",
    Callback = function()
        Window:Notify({
            Title = "Cosmos",
            Content = "The notification system is working.",
            Duration = 3,
        })
    end,
})

local Settings = Window:CreateTab({
    Name = "Settings",
    Icon = "⚙",
    Description = "Window and interface settings.",
})

local Interface = Settings:CreateSection("INTERFACE")
Interface:CreateButton({
    Name = "Hide window",
    Description = "The window can also be reopened with RightControl.",
    ButtonText = "HIDE",
    Callback = function()
        Window:SetVisible(false)
    end,
})

Main:Select()

Window:Notify({
    Title = "Cosmos loaded",
    Content = "The example interface was created successfully.",
    Duration = 4,
})
