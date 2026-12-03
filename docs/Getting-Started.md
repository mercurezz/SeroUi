# Getting Started

SeroUi is a single-module Roblox UI library. It is client-side only and creates its window inside `PlayerGui`.

## Requirements

- Roblox Studio
- A `LocalScript` (or a `ModuleScript` required by one)
- No external assets, packages, or frameworks

## Installation

### Manual

1. Open **ReplicatedStorage**.
2. Insert a `ModuleScript` and rename it to `SeroUi`.
3. Paste [`src/SeroUi.lua`](../src/SeroUi.lua) into the module.
4. Insert a `LocalScript` in **StarterPlayer > StarterPlayerScripts**.
5. Require the module:

```lua
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SeroUi = require(ReplicatedStorage:WaitForChild("SeroUi"))
```

### Rojo

The repository includes a `default.project.json`. Run `rojo serve` from the repository root and sync. The library ends up as `ReplicatedStorage.SeroUi`.

> **Note:** Requiring SeroUi from a server `Script` intentionally raises an error, because the library needs `Players.LocalPlayer` and `PlayerGui`.

## Your first window

```lua
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SeroUi = require(ReplicatedStorage:WaitForChild("SeroUi"))

local window = SeroUi.CreateWindow({
	Title = "SeroUi",
	Subtitle = "v" .. SeroUi.Version,
	Size = Vector2.new(850, 680),
	ToggleKey = Enum.KeyCode.RightShift,
})

local general = window:Tab("General")
local settings = general:Card("Settings")

settings:Toggle({
	Text = "Enabled",
	Default = true,
})

settings:Slider({
	Text = "Volume",
	Min = 0,
	Max = 100,
	Default = 65,
	Suffix = "%",
})

settings:Button({
	Text = "Save",
	Callback = function()
		window:Notify({
			Title = "Saved",
			Text = "Your settings were saved.",
		})
	end,
})
```

The first tab is selected automatically. The window can be dragged from its title bar and minimized with the `-` button.

## Window anatomy

```
Window
├── Topbar          title, subtitle, minimize and close buttons
├── Tabbar          one button per tab
└── Tab content     scrolling area with two card columns
    ├── Column 1
    │   └── Card
    │       ├── Header
    │       └── Body (controls)
    └── Column 2
        └── Card
```

`tab:Card` creates a section. The alias `tab:Section(title)` does the same thing. Cards are automatically placed in the shorter column. To pin a card to a specific column, pass `Column`:

```lua
tab:Card({ Title = "Left", Column = 1 })
tab:Card({ Title = "Right", Column = 2 })
```

## Switching tabs

```lua
window:SelectTab("Visuals")     -- by name
window:SelectTab(window:GetActiveTab())
```

## Showing, hiding, and closing

```lua
window:SetVisible(false)
window:IsVisible()              --> false

window:SetMinimized(true)
window:IsMinimized()             --> true

window:Destroy()                 -- removes the ScreenGui permanently
```

`ToggleKey` toggles visibility from anywhere. Pressing it while a text box is focused does nothing.

## Reading state with flags

Every stateful control writes to `window.Flags`. Flags are keyed by the control's text, lowercased and snake-cased, unless you pass `Flag`.

```lua
local enabled = window:GetFlag("enabled")
local volume = window:GetFlag("volume")

window:OnFlagChanged("enabled", function(value)
	print("enabled is now", value)
end)
```

Pass `Flag = false` to keep a control out of the flags table:

```lua
card:Toggle({ Text = "Temporary", Flag = false })
```

You can also create or overwrite flags manually:

```lua
window:SetFlag("custom_flag", 42)
```

## Callbacks

`Callback` receives the new value and runs in a separate thread:

```lua
slider:Slider({
	Text = "FOV",
	Min = 60,
	Max = 120,
	Default = 70,
	Callback = function(value)
		workspace.CurrentCamera.FieldOfView = value
	end,
})
```

Because callbacks run with `task.spawn`, an error inside a callback is printed to the output but does not break the interface.

## Common issues

**The window does not appear**
- Confirm the library is required from the client.
- Check that the `LocalScript` is enabled and inside `StarterPlayerScripts` or `PlayerGui`.
- Look for errors in the Output window.

**Text boxes swallow the toggle key**
- This is intentional. `ToggleKey` is ignored while a `TextBox` is focused so you can type freely.

**The window is too large on mobile**
- Pass `Scale = 0.8` (or any number) in the window config.
- Pass `Scale = false` to disable scaling entirely.

**A control is missing from `Flags`**
- Duplicate keys are suffixed (`enabled`, `enabled_2`, ...). Use `Flag = "my_key"` for a stable name.

Next: [API reference](API-Reference.md) or [theming](Theming.md).
