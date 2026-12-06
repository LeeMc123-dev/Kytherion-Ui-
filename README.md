# Kytherion UI v1.4.1 — Settings Organized / Open Extension Edition

**Original creator:** Moizrgi  
**License:** MIT

This release keeps the dark dashboard/red accent design and organizes all built-in menu customization under **Configuraciones**.

## Page layout

- **Dashboard:** kept open for extensions; the live player profile remains.
- **Visuals:** kept open for extensions.
- **Utilities:** kept open for extensions.
- **Configuraciones:** contains window position/scale/size, interface appearance, panel borders, transitions, and accent color.
- **About:** retains original creator attribution.

Extension authors can create their own tabs and controls through `_G.KytherionUI`.

## Add an extension tab

```lua
local UI = _G.KytherionUI
if not UI then return end

UI:RegisterExtension({
    Name = "My Extension",
    Creator = "YourName",
    Version = "1.0.0",

    Load = function(UI)
        local tab = UI:CreateTab({
            Name = "My Options",
            Id = "MyOptions",
            Icon = "✦"
        })

        local card = UI:CreateCard(tab, "My module", "Options added by my extension")

        UI:AddToggle(card, "Enable option", false, function(value)
            print("Enabled:", value)
        end)

        UI:AddSlider(card, "Amount", 25, 0, 100, function(value)
            print("Amount:", value)
        end)

        UI:AddDropdown(card, "Mode", {"Low", "Medium", "High"}, function(value)
            print("Mode:", value)
        end)

        UI:AddButton(card, "Run", function()
            print("Extension action")
        end)
    end
})
```

## Branding and icons

```lua
local UI = _G.KytherionUI
if UI then
    UI:SetBranding({
        Name = "My Project",
        Creator = "YourName",
        Version = "1.0.0",
        Subtitle = "MY CUSTOM INTERFACE",
        Logo = "M",
        Accent = Color3.fromRGB(220, 45, 65)
    })

    UI:RegisterIcon("myIcon", "rbxassetid://123456")
end
```

## API

- `SetBranding(options)`
- `RegisterIcon(name, image)` / `GetIcon(name)`
- `CreateTab(options)`
- `CreateCard(tab, title, subtitle, manualLayout)`
- `AddToggle(parent, label, default, callback)`
- `AddSlider(parent, label, initial, minimum, maximum, callback)`
- `AddDropdown(parent, label, options, callback)`
- `AddButton(parent, label, callback)`
- `RegisterExtension({Name, Creator, Version?, Load})`

## Installation

Use as a `LocalScript` in a Roblox Studio experience you own or are authorized to develop. Put extension LocalScripts in the same client context and run them after the framework initializes. Test in Roblox Studio before publishing.

## Credits and license

The original framework creator is **Moizrgi**. Keep this attribution in redistributed versions. Licensed under the MIT License.
