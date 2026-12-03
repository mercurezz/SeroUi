# Getting Started

SeroUi is a single-file Roblox UI library. It is client-side only and creates its window inside `PlayerGui`.

## Requirements

- A Roblox client or executor with `loadstring` and `game:HttpGet` enabled
- Nothing else: no Rojo, no ModuleScript, no external assets

## Installation

```lua
local SeroUi = loadstring(game:HttpGet("https://raw.githubusercontent.com/mercurezz/SeroUi/main/SeroUi.lua"))()
```

That is the entire install. The URL always serves the latest `main` build.

> **Note:** Running SeroUi on the server raises an error, because the library needs `Players.LocalPlayer` and `PlayerGui`.

### Using a ModuleScript instead

1. Create a `ModuleScript` named `SeroUi` in `ReplicatedStorage`.
2. Paste [`SeroUi.lua`](../SeroUi.lua) into it.
3. Require it:

```lua
local SeroUi = require(game:GetService("ReplicatedStorage"):WaitForChild("SeroUi"))
```

## Your first window

```lua
local SeroUi = loadstring(game:HttpGet("https://raw.githubusercontent.com/mercurezz/SeroUi/main/SeroUi.lua"))()

local window = SeroUi.CreateWindow({
	Title = "SeroUi",
	Size = Vector2.new(780, 600),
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
├── Topbar          title, minimize and close buttons
├── Tabbar          one button per tab
└── Tab content     scrolling area with two card columns
    ├── Column 1
    │   └── Card
    │       ├── Header
    │       └── Body (controls)
    ├── Column 2
    │   └── Card
    └── Panels
        └── Panel
            ├── Header
            └── Body (controls, scrolls when resized short)
```

`tab:Card` creates a section. The alias `tab:Section(title)` does the same thing. Cards are automatically placed in the shorter column. To pin a card to a specific column, pass `Column`:

```lua
tab:Card({ Title = "Left", Column = 1 })
tab:Card({ Title = "Right", Column = 2 })
```

## Mini panels

A panel is a separate boxed area with its own set of controls. Panels appear full-width below the cards by default.

```lua
local combat = general:Panel({
	Title = "Combat",
	Height = 220,
})

combat:Toggle({ Text = "Aim Assist", Default = true })
combat:Slider({ Text = "Smoothing", Min = 0, Max = 100, Default = 45, Suffix = "%" })
combat:TextBox({ Text = "Target", Placeholder = "Player name" })
combat:Button({
	Text = "Apply",
	Callback = function()
		window:Notify({ Title = "Applied" })
	end,
})
```

Grab the arrow in the panel's bottom-right corner and drag to resize it. If the panel becomes shorter than its contents, the body scrolls. Pass `Column = 1` or `Column = 2` to nest a panel inside a card column instead:

```lua
local nested = general:Panel({ Title = "Nested", Column = 2, Height = 150 })
nested:Toggle({ Text = "Enabled" })
```

Panels support every card control: `Toggle`, `Slider`, `Dropdown`, `TextBox`, `Button`, `Keybind`, `Label`, `Divider`, and `Space`. They also have `SetTitle`, `SetSize`, and `ResetSize`.

### Detached panels

`window:DetachedPanel(config)` floats a panel outside the window instead of inside a tab. It is parented to the window's `ScreenGui`, so it stays on screen and keeps its keybinds working while the window is minimized. The header is draggable and the close button hides the panel.

```lua
local hud = window:DetachedPanel({
	Title = "Quick Actions",
	Width = 260,
	Height = 200,
	Position = Vector2.new(40, 120),
})

hud:Toggle({ Text = "Aim Assist", Default = true })
hud:Slider({ Text = "Smoothing", Min = 0, Max = 100, Default = 45, Suffix = "%" })
hud:Button({
	Text = "Reset",
	Callback = function()
		window:Notify({ Title = "Reset" })
	end,
})
```

Detached panels take the same controls and resize arrow as tab panels. Drag the header, or the two short grip lines at its left edge, to move the panel. `window:FloatingPanel` and `window:MiniPanel` are aliases. Use `hud:SetPosition(x, y)`, `hud:SetDraggable(bool)`, `hud:SetVisible(bool)`, `hud:IsVisible()`, and `hud:Destroy()` to manage one from code. Pass `Draggable = false` or `Closable = false` to remove the header drag or close button.

### Right-click keybinds

Right-click a toggle or button inside a panel to open the keybind menu, choose **Set keybind**, then press a key. The key is displayed on the control. Bindings work even while the window is hidden:

```lua
local toggle = combat:Toggle({ Text = "Aim Assist" })

toggle:SetKeybind(Enum.KeyCode.F)
print(toggle:GetKeybind()) -- Enum.KeyCode.F
toggle:ClearKeybind()
```

Key binds are skipped while a TextBox has focus. Card toggles and buttons can opt in with `Keybind = true`.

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
- Confirm the library is loaded from the client.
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
