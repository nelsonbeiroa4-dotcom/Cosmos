-- Cosmos UI v0.3.0
-- Potassium-first example using the raw GitHub loader.

local Cosmos = loadstring(game:HttpGet(
    "https://raw.githubusercontent.com/nelsonbeiroa4-dotcom/Cosmos/main/src/Cosmos.lua?v=0.3.0"
))()

local Window

local function info(title, content)
    if Window then
        Window:Notify({
            Title = title,
            Content = content,
            Duration = 3,
        })
    end
end

Window = Cosmos:CreateWindow({
    Title = "COSMOS",
    Subtitle = "FLING THINGS AND PEOPLE",
    Size = UDim2.fromOffset(740, 620),
    ToggleKey = Enum.KeyCode.RightControl,

    HeaderActions = {
        {
            Name = "Fling Things and People",
            Image = "rbxthumb://type=GameIcon&id=" .. tostring(game.PlaceId) .. "&w=100&h=100",
            Width = 174,
            Callback = function()
                Window:SelectTab("Dashboard")
            end,
        },
        {
            Name = "244 games",
            Icon = "▦",
            Width = 108,
            Callback = function()
                Window:SelectTab("Supported Games")
            end,
        },
        {
            Name = "Discord",
            Icon = "●",
            Width = 94,
            Accent = true,
            Callback = function()
                info("Discord", "Connect your invite or link action here.")
            end,
        },
    },

    Dashboard = {
        GameName = "Fling Things and People",
        Description = "Current experience  ·  Place ID " .. tostring(game.PlaceId),
        Status = "SUPPORTED",
        ButtonText = "LOAD SCRIPT",
        OnLoad = function(window)
            window:Notify({
                Title = "Load script",
                Content = "Connect your game-specific script here.",
                Duration = 3,
            })
        end,
    },

    SupportedGames = {
        {
            Name = "Fling Things and People",
            Description = "Main supported experience.",
            ButtonText = "SELECT",
            Callback = function(window)
                window:SelectTab("Main")
            end,
        },
    },

    Community = {
        {
            Icon = "●",
            Title = "Discord",
            Description = "Announcements, updates and community support.",
            ButtonText = "JOIN SERVER",
            Callback = function()
                info("Discord", "Set your Discord invite action here.")
            end,
        },
        {
            Icon = "✦",
            Title = "ScriptBlox",
            Description = "Follow releases and discover community scripts.",
            ButtonText = "OPEN PROFILE",
            Accent = true,
            Callback = function()
                info("ScriptBlox", "Set your ScriptBlox profile action here.")
            end,
        },
    },
})

local Main = Window:CreateTab({
    Name = "Main",
    Icon = "⌂",
    Group = "CUSTOM",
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
        info("Cosmos", "The notification system is working.")
    end,
})

local environment = Window:GetEnvironment()
Window:Notify({
    Title = "Cosmos 0.3.0",
    Content = "Executor: " .. tostring(environment.Executor),
    Duration = 4,
})
