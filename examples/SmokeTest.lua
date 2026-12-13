-- Cosmos UI v0.3.0 runtime smoke test
-- Run this inside a live Potassium client.

local URL = "https://raw.githubusercontent.com/nelsonbeiroa4-dotcom/Cosmos/main/src/Cosmos.lua?v=0.3.0"

local ok, Cosmos = pcall(function()
    local source = game:HttpGet(URL)
    local chunk, compileError = loadstring(source)
    assert(chunk, compileError or "loadstring returned nil")
    return chunk()
end)

assert(ok, "Cosmos load failed: " .. tostring(Cosmos))
assert(type(Cosmos) == "table", "Cosmos did not return a library table")
assert(type(Cosmos.CreateWindow) == "function", "Missing CreateWindow")

local callbackCount = 0
local function markCallback()
    callbackCount = callbackCount + 1
end

local window = Cosmos:CreateWindow({
    Title = "COSMOS POTASSIUM TEST",
    Subtitle = "RUNTIME SMOKE TEST",
    Size = UDim2.fromOffset(760, 620),
    HeaderActions = {
        {Name = "Smoke test", Icon = "✓", Width = 120},
    },
    Dashboard = {
        GameName = "Potassium test",
        Description = "Testing UI construction",
        Status = "TEST",
    },
    Community = {
        {Title = "Test card", Description = "Dashboard community card."},
    },
})

assert(window and type(window.CreateTab) == "function", "Window creation failed")
assert(type(window.Notify) == "function", "Notify method missing")
assert(type(window.Destroy) == "function", "Destroy method missing")
assert(type(window.AddHeaderAction) == "function", "AddHeaderAction missing")
assert(type(window.GetEnvironment) == "function", "GetEnvironment missing")

assert(window:GetTab("Dashboard"), "Built-in Dashboard missing")
assert(window:GetTab("Supported Games"), "Built-in Supported Games missing")
assert(window:GetTab("Settings"), "Built-in Settings missing")

local environment = window:GetEnvironment()
assert(type(environment.Executor) == "string", "Executor name diagnostic missing")
assert(type(environment.HasGetHui) == "boolean", "gethui diagnostic missing")
assert(type(environment.HasGetGenv) == "boolean", "getgenv diagnostic missing")

if environment.IsPotassium then
    assert(environment.HasGetHui, "Potassium was detected but gethui is unavailable")
end

local tab = window:CreateTab({Name = "Test", Icon = "✓", Group = "TEST"})
assert(tab and type(tab.CreateSection) == "function", "Tab creation failed")

local section = tab:CreateSection("CONTROL TEST")
assert(type(section.CreateButton) == "function", "CreateButton missing")
assert(type(section.CreateToggle) == "function", "CreateToggle missing")
assert(type(section.CreateSlider) == "function", "CreateSlider missing")
assert(type(section.CreateDropdown) == "function", "CreateDropdown missing")
assert(type(section.CreateInput) == "function", "CreateInput missing")
assert(type(section.CreateKeybind) == "function", "CreateKeybind missing")

local toggle = section:CreateToggle({
    Name = "Toggle test",
    Default = false,
    Callback = markCallback,
})
local slider = section:CreateSlider({
    Name = "Slider test",
    Min = 0,
    Max = 10,
    Default = 5,
    Callback = markCallback,
})
local dropdown = section:CreateDropdown({
    Name = "Dropdown test",
    Options = {"A", "B"},
    Default = "A",
    Callback = markCallback,
})
local input = section:CreateInput({
    Name = "Input test",
    Default = "ok",
    Callback = markCallback,
})

assert(type(toggle.SetValue) == "function", "Toggle SetValue missing")
assert(type(slider.SetValue) == "function", "Slider SetValue missing")
assert(type(dropdown.SetValue) == "function", "Dropdown SetValue missing")
assert(type(input.SetValue) == "function", "Input SetValue missing")

toggle:SetValue(true)
slider:SetValue(7)
dropdown:SetValue("B")
input:SetValue("tested")

assert(callbackCount == 4, "Expected four callbacks, got " .. tostring(callbackCount))

window:Notify({
    Title = "Smoke test",
    Content = "Built-in pages, controls and callbacks were created.",
})

window:Destroy()
assert(window.Destroyed == true, "Destroy did not set the Destroyed flag")

print("[Cosmos] Runtime smoke test passed.")
