-- Cosmos UI v0.5.0 runtime smoke test
-- Run inside a live Potassium client.

local URL = "https://raw.githubusercontent.com/nelsonbeiroa4-dotcom/Cosmos/main/dist/Cosmos.lua?v=0.5.0"

local ok, Cosmos = pcall(function()
    local source = game:HttpGet(URL)
    assert(type(source) == "string" and #source > 1000, "Downloaded loader is empty or too short.")

    local chunk, compileError = loadstring(source)
    assert(chunk, compileError or "loadstring returned nil")
    return chunk()
end)

assert(ok, "Cosmos load failed: " .. tostring(Cosmos))
assert(type(Cosmos) == "table", "Cosmos did not return a library table")
assert(Cosmos.Version == "0.5.0", "Unexpected Cosmos version")
assert(type(Cosmos.CreateWindow) == "function", "Missing CreateWindow")

for _, icon in ipairs({"users", "settings", "images", "flag", "circle-help", "gamepad-2", "orbit"}) do
    assert(Cosmos.Icon:Has(icon), "Missing vector icon: " .. icon)
end

local callbackCount = 0
local function markCallback()
    callbackCount = callbackCount + 1
end

local window = Cosmos:CreateWindow({
    Id = "CosmosSmokeTest",
    Title = "COSMOS SMOKE TEST",
    Subtitle = "RUNTIME CHECK",
    Size = UDim2.fromOffset(740, 620),
    HeaderActions = {
        {Name = "Test game", Icon = "gamepad-2", Width = 112},
        {Name = "Discord", Icon = "discord", Width = 88, Accent = true},
    },
    Dashboard = {
        GameName = "Smoke test experience",
        Description = "Checking the dashboard",
        Status = "TEST",
        OnLoad = markCallback,
    },
    SupportedGames = {
        {
            Name = "Smoke test game",
            Description = "A test entry.",
            Callback = markCallback,
        },
    },
    Community = {
        {Title = "Community one", Icon = "discord", Description = "Test card one."},
        {Title = "Community two", Icon = "link", Description = "Test card two.", Accent = true},
    },
})

assert(window and type(window.CreateTab) == "function", "Window creation failed")
assert(type(window.Notify) == "function", "Notify method missing")
assert(type(window.DialogBox) == "function", "DialogBox method missing")
assert(type(window.Confirm) == "function", "Confirm method missing")
assert(type(window.SetTheme) == "function", "SetTheme method missing")
assert(type(window.SetBlur) == "function", "SetBlur method missing")
assert(type(window.SetTransparency) == "function", "SetTransparency method missing")
assert(type(window.GetEnvironment) == "function", "GetEnvironment method missing")
assert(type(window.Destroy) == "function", "Destroy method missing")

for _, name in ipairs({"Dashboard", "Supported Games", "Settings"}) do
    assert(window:GetTab(name), "Missing built-in page: " .. name)
end

local environment = window:GetEnvironment()
assert(type(environment.Executor) == "string", "Executor diagnostic missing")
assert(type(environment.HasGetHui) == "boolean", "gethui diagnostic missing")
assert(type(environment.GuiCreated) == "boolean", "GUI diagnostic missing")

local tab = window:CreateTab({
    Name = "Test",
    Icon = "gamepad-2",
    Group = "TEST",
    Description = "Control construction tests.",
})

local section = tab:CreateSection("CONTROL TEST")

local toggle = section:CreateToggle({Name = "Toggle", Default = false, Callback = markCallback})
local slider = section:CreateSlider({Name = "Slider", Min = 0, Max = 10, Default = 4, Callback = markCallback})
local dropdown = section:CreateDropdown({Name = "Dropdown", Options = {"A", "B"}, Default = "A", Callback = markCallback})
local multi = section:CreateMultiDropdown({Name = "Multi", Options = {"One", "Two"}, Default = {"One"}, Callback = markCallback})
local input = section:CreateInput({Name = "Input", Default = "ready", Callback = markCallback})
local textArea = section:CreateTextArea({Name = "Text area", Default = "text", Callback = markCallback})
local keybind = section:CreateKeybind({Name = "Keybind", Default = Enum.KeyCode.G, Callback = markCallback})
local checkbox = section:CreateCheckbox({Name = "Checkbox", Default = false, Callback = markCallback})
local color = section:CreateColorPicker({Name = "Color", Default = Color3.fromRGB(100, 139, 255), Callback = markCallback})
local progress = section:CreateProgressBar({Name = "Progress", Min = 0, Max = 100, Default = 30})
local group = section:CreateButtonGroup({Name = "Group", Options = {"A", "B"}, Default = "A", Callback = markCallback})

section:CreateParagraph({Title = "Paragraph", Content = "A paragraph test."})
section:CreateLabel("A label test")
section:CreateDivider()

toggle:SetValue(true)
slider:SetValue(7)
dropdown:SetValue("B")
multi:SetValue({"One", "Two"})
input:SetValue("changed")
textArea:SetValue("changed text")
keybind:SetValue(Enum.KeyCode.H, true)
checkbox:SetValue(true)
color:SetValue(Color3.fromRGB(255, 120, 120))
progress:SetValue(75)
group:SetValue("B")

assert(callbackCount == 9, "Expected nine callbacks, got " .. tostring(callbackCount))

window:Notify({
    Title = "Smoke test",
    Content = "Loader, built-in pages and control callbacks were created.",
    Icon = "check",
})

window:Destroy()
assert(window.Destroyed == true, "Destroy did not set the Destroyed flag")

print("[Cosmos] Runtime smoke test passed. Executor:", environment.Executor)
