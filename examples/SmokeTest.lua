-- Cosmos runtime smoke test
-- Intended to be run in a client/executor after the library has loaded.

local URL = "https://raw.githubusercontent.com/nelsonbeiroa4-dotcom/Cosmos/main/src/Cosmos.lua"
local ok, result = pcall(function()
    local source = game:HttpGet(URL)
    local chunk, compileError = loadstring(source)
    assert(chunk, compileError or "loadstring returned nil")
    return chunk()
end)

assert(ok, "Cosmos load failed: " .. tostring(result))
assert(type(result) == "table", "Cosmos did not return a library table")
assert(type(result.CreateWindow) == "function", "Missing CreateWindow")

local window = result:CreateWindow({
    Title = "COSMOS TEST",
    Subtitle = "RUNTIME SMOKE TEST",
    Size = UDim2.fromOffset(740, 500),
})

assert(window and type(window.CreateTab) == "function", "Window creation failed")
assert(type(window.Notify) == "function", "Notify method missing")
assert(type(window.Destroy) == "function", "Destroy method missing")

local tab = window:CreateTab({Name = "Test", Icon = "✓"})
assert(tab and type(tab.CreateSection) == "function", "Tab creation failed")

local section = tab:CreateSection("CONTROL TEST")
assert(type(section.CreateButton) == "function", "CreateButton missing")
assert(type(section.CreateToggle) == "function", "CreateToggle missing")
assert(type(section.CreateSlider) == "function", "CreateSlider missing")
assert(type(section.CreateDropdown) == "function", "CreateDropdown missing")
assert(type(section.CreateInput) == "function", "CreateInput missing")
assert(type(section.CreateKeybind) == "function", "CreateKeybind missing")

local toggle = section:CreateToggle({Name = "Toggle test", Default = false})
local slider = section:CreateSlider({Name = "Slider test", Min = 0, Max = 10, Default = 5})
local dropdown = section:CreateDropdown({Name = "Dropdown test", Options = {"A", "B"}, Default = "A"})
local input = section:CreateInput({Name = "Input test", Default = "ok"})
assert(type(toggle.SetValue) == "function", "Toggle SetValue missing")
assert(type(slider.SetValue) == "function", "Slider SetValue missing")
assert(type(dropdown.SetValue) == "function", "Dropdown SetValue missing")
assert(type(input.SetValue) == "function", "Input SetValue missing")

toggle:SetValue(true, true)
slider:SetValue(7, true)
dropdown:SetValue("B", true)
input:SetValue("tested", true)

window:Notify({Title = "Smoke test", Content = "Core controls created."})
window:Destroy()

print("[Cosmos] Runtime smoke test passed.")
