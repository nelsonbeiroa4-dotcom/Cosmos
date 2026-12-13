local Util = require("Core.Util")

local Settings = {}

function Settings.Build(window)
    local tab = window:CreateTab({
        Name = "Settings",
        Icon = "settings",
        Group = "TOOLS",
        Description = "Customize the interface and behaviour of Cosmos.",
    })

    local appearance = tab:CreateSection("APPEARANCE")

    appearance:CreateDropdown({
        Name = "Theme",
        Description = "Choose a visual palette for the interface.",
        Options = window.Context.Theme:GetPaletteNames(),
        Default = window.Context.Theme.Name,
        Callback = function(value)
            window:SetTheme(value)
            window:Notify({
                Title = "Theme changed",
                Content = "Applied " .. tostring(value) .. " theme.",
                Icon = "palette",
                Duration = 2,
            })
        end,
    })

    appearance:CreateSlider({
        Name = "Background blur",
        Description = "Blur the game behind the glass window.",
        Min = 0,
        Max = 18,
        Default = window.Context.Blur.Size or 7,
        Step = 1,
        Callback = function(value)
            window:SetBlur(true, value)
        end,
    })

    appearance:CreateSlider({
        Name = "Glass opacity",
        Description = "Adjust the transparency of the main glass panel.",
        Min = 10,
        Max = 55,
        Default = math.floor(window.GlassTransparency * 100),
        Step = 1,
        Suffix = "%",
        Callback = function(value)
            window:SetTransparency(value / 100)
        end,
    })

    appearance:CreateToggle({
        Name = "Ambient particles",
        Description = "Show subtle background details.",
        Default = true,
        Callback = function(enabled)
            if window.Ambient then window.Ambient.Visible = enabled end
        end,
    })

    appearance:CreateToggle({
        Name = "Reduced motion",
        Description = "Use shorter, less noticeable animations.",
        Default = false,
        Callback = function(enabled)
            window.Context.Motion:SetReduced(enabled)
        end,
    })

    local behaviour = tab:CreateSection("BEHAVIOUR")

    behaviour:CreateKeybind({
        Name = "Toggle window",
        Description = "Change the key used to show or hide Cosmos.",
        Default = window.ToggleKey,
        Callback = function(keyCode)
            window:SetToggleKey(keyCode)
            window:Notify({
                Title = "Toggle key updated",
                Content = "New key: " .. tostring(keyCode.Name),
                Icon = "keyboard",
                Duration = 2.5,
            })
        end,
    })

    behaviour:CreateButton({
        Name = "Center window",
        Description = "Reset the window to the middle of the screen.",
        ButtonText = "CENTER",
        Icon = "maximize",
        Callback = function()
            window.Root.Position = UDim2.fromScale(0.5, 0.5)
            window.Root.Size = window.NormalSize
            window.Shadow.Position = window.Root.Position
            window.Shadow.Size = window.Root.Size
            window.Maximized = false
        end,
    })

    behaviour:CreateButton({
        Name = "Save settings",
        Description = "Save current Cosmos preferences to the executor workspace.",
        ButtonText = "SAVE",
        Icon = "save",
        Callback = function()
            local ok, err = window:SaveConfiguration()
            window:Notify({
                Title = ok and "Settings saved" or "Unable to save",
                Content = ok and "Preferences were written to the workspace." or tostring(err),
                Icon = ok and "check" or "alert-circle",
                Duration = 3,
            })
        end,
    })

    local about = tab:CreateSection("ABOUT")

    about:CreateParagraph({
        Title = "Cosmos UI  " .. window.Library.Version,
        Content = "A glass-focused Roblox interface library. Visible controls use standard Roblox UI instances; Potassium UNC adds hidden GUI parenting, executor diagnostics and optional workspace-backed resources.",
    })

    return tab
end

return Settings
