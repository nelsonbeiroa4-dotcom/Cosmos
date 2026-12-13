-- Cosmos UI v0.5.0
-- Potassium-first example. Dashboard opens by default.

local Cosmos = loadstring(game:HttpGet(
    "https://raw.githubusercontent.com/nelsonbeiroa4-dotcom/Cosmos/main/dist/Cosmos.lua?v=0.5.0"
))()

local Window

local function info(title, content)
    if Window and not Window.Destroyed then
        Window:Notify({Title = title, Content = content, Duration = 3})
    end
end

Window = Cosmos:CreateWindow({
    Id = "CosmosDemo",
    Title = "COSMOS",
    Subtitle = "ROBLOX UI LIBRARY",
    Size = UDim2.fromOffset(740, 620),
    ToggleKey = Enum.KeyCode.RightControl,
    Blur = 12,
    Transparency = 0.10,

    HeaderActions = {
        {
            Name = "Fling Things and People",
            Icon = "gamepad-2",
            Width = 184,
            Callback = function(window)
                window:SelectTab("Dashboard")
            end,
        },
        {
            Name = "244 games",
            Icon = "layout-grid",
            Width = 108,
            Callback = function(window)
                window:SelectTab("Supported Games")
            end,
        },
        {
            Name = "Discord",
            Icon = "discord",
            Width = 96,
            Accent = true,
            Callback = function()
                info("Discord", "Connect your Discord invite action here.")
            end,
        },
    },

    Dashboard = {
        GameName = "Fling Things and People",
        Description = "Current experience · Place ID " .. tostring(game.PlaceId),
        Status = "SUPPORTED",
        ButtonText = "LOAD SCRIPT",
        OnLoad = function(window)
            window:Notify({
                Title = "Load script",
                Content = "Connect your game-specific script here.",
                Icon = "play",
                Duration = 3,
            })
        end,
    },

    SupportedGames = {
        {
            Name = "Fling Things and People",
            Description = "Main supported experience.",
            Status = "SUPPORTED",
            Callback = function(window)
                window:SelectTab("Main")
            end,
        },
    },

    Community = {
        {
            Icon = "discord",
            Title = "Discord",
            Description = "Announcements, updates and community support.",
            ButtonText = "JOIN SERVER",
            Callback = function()
                info("Discord", "Set your Discord invite action here.")
            end,
        },
        {
            Icon = "book-open",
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
    Icon = "house",
    Group = "CUSTOM",
    Description = "Core options and quick actions.",
})

local Player = Main:CreateSection("PLAYER")

Player:CreateToggle({
    Name = "Example toggle",
    Description = "A standard on/off control.",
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

Player:CreateMultiDropdown({
    Name = "Features",
    Description = "Choose multiple options.",
    Options = {"Visuals", "Movement", "Utility", "Extras"},
    Default = {"Visuals"},
    Callback = function(values)
        print("Features:", table.concat(values, ", "))
    end,
})

Player:CreateInput({
    Name = "Player name",
    Description = "Text input example.",
    Placeholder = "Type here...",
    Default = "",
    MaxLength = 24,
    Callback = function(value)
        print("Input:", value)
    end,
})

Player:CreateTextArea({
    Name = "Notes",
    Description = "A multiline text field.",
    Placeholder = "Write a note...",
    Default = "",
    Height = 122,
    Callback = function(value)
        print("Notes:", value)
    end,
})

Player:CreateKeybind({
    Name = "Action key",
    Description = "Click the key and press another one.",
    Default = Enum.KeyCode.G,
    Callback = function(input)
        print("Keybind:", input.KeyCode.Name)
    end,
})

Player:CreateCheckbox({
    Name = "Checkbox example",
    Description = "A compact check control.",
    Default = false,
    Callback = function(value)
        print("Checkbox:", value)
    end,
})

Player:CreateColorPicker({
    Name = "Accent colour",
    Description = "Pick a colour using HSV or HEX.",
    Default = Color3.fromRGB(100, 139, 255),
    Callback = function(color, metadata)
        print("Colour:", metadata and metadata.Hex)
    end,
})

local Actions = Main:CreateSection("ACTIONS")

Actions:CreateButton({
    Name = "Show notification",
    Description = "Checks the toast notification system.",
    ButtonText = "NOTIFY",
    Icon = "bell",
    Callback = function()
        info("Cosmos", "The notification system is working.")
    end,
})

Actions:CreateButtonGroup({
    Name = "Mode",
    Description = "Choose the current mode.",
    Options = {"Quiet", "Normal", "Fast"},
    Default = "Normal",
    Callback = function(value)
        print("Mode:", value)
    end,
})

Actions:CreateProgressBar({
    Name = "Example progress",
    Description = "A non-interactive progress indicator.",
    Min = 0,
    Max = 100,
    Default = 64,
})

local environment = Window:GetEnvironment()
Window:Notify({
    Title = "Cosmos 0.5.0",
    Content = "Executor: " .. tostring(environment.Executor),
    Icon = "sparkles",
    Duration = 4,
})
