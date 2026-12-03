# SeroUi

A minimal, square Roblox UI library with a neon-teal accent, two-column cards, resizable mini panels, and a floating dropdown system.

SeroUi is a pure interface library: it gives you the window, tabs, cards, mini panels, and controls. It contains no game-specific features, exploits, or cheats.

## Load

```lua
local SeroUi = loadstring(game:HttpGet("https://raw.githubusercontent.com/mercurezz/SeroUi/main/SeroUi.lua"))()
```

One raw URL. No Rojo, no ModuleScript, no assets.

<details>
<summary>Prefer a ModuleScript?</summary>

Create a `ModuleScript` named `SeroUi` inside `ReplicatedStorage`, paste [`SeroUi.lua`](SeroUi.lua) into it, then require it:

```lua
local SeroUi = require(game:GetService("ReplicatedStorage"):WaitForChild("SeroUi"))
```

</details>

## Preview

```
┌──────────────────────────────────────────────────────────┐
│  ◉  SeroUi                                          - x │
├──────────────────────────────────────────────────────────┤
│ [General]  Visuals  Interface  Input  About              │
├────────────────────────────┬─────────────────────────────┤
│  Profile                   │  Startup                    │
│  ▢ Enabled                 │  ▢ Open on join             │
│  Volume               65%  │  Fade In            250 ms  │
│  ███████████░░░░░░░░       │  ██████████░░░░░░░░░        │
│  Language                  │  Startup Tab                │
│  English                 v │  General                  v │
└────────────────────────────┴─────────────────────────────┘
```

## Features

- Equal-width square tabs with an accent underline that scroll horizontally once they stop fitting; add as many tabs and sections as you need
- Two-column card layout that sizes itself to its contents
- Separate mini panels with their own toggles, sliders, text boxes, dropdowns, buttons, and labels, a scrollable body, and a bottom-right resize arrow
- Right-click a toggle or button inside a panel to bind a key; the bound key appears on the control and works while the window is hidden
- Detached mini panels that float outside the window with their own drag handle, close button, controls, and resize arrow
- Seven ready-made accent palettes plus full per-window theme overrides
- Programmatic brain mark in the title bar, drawn without external assets
- Toggle, slider, dropdown, text box, button, keybind, label, divider, and spacer
- Floating dropdowns that render above the window and stay inside the viewport
- Draggable and minimizable window, automatic viewport scaling, optional toggle key
- Stacking toast notifications with fade in/out
- Automatic `Flags` table plus `OnFlagChanged` signals
- One raw URL and one line of loadstring; no Rojo, no ModuleScript, no dependencies

## Quick start

```lua
local SeroUi = loadstring(game:HttpGet("https://raw.githubusercontent.com/mercurezz/SeroUi/main/SeroUi.lua"))()

local window = SeroUi.CreateWindow({
	Title = "SeroUi",
	Size = Vector2.new(780, 600),
	ToggleKey = Enum.KeyCode.RightShift,
})

local general = window:Tab("General")
local profile = general:Card("Profile")

profile:Toggle({
	Text = "Enabled",
	Default = true,
	Callback = function(value)
		print("Enabled:", value)
	end,
})

profile:Slider({
	Text = "Volume",
	Min = 0,
	Max = 100,
	Default = 65,
	Suffix = "%",
})

profile:Dropdown({
	Text = "Language",
	Options = { "English", "German", "French" },
	Default = "English",
})

profile:Button({
	Text = "Save",
	Callback = function()
		window:Notify({ Title = "Saved", Text = "Your settings were saved." })
	end,
})

-- Add any number of tabs and sections. Section is an alias for Card.
local visuals = window:Tab("Visuals")
local display = visuals:Section("Display")

display:Toggle({ Text = "Show FPS", Default = true })
display:Slider({ Text = "Opacity", Min = 0, Max = 100, Default = 80, Suffix = "%" })

-- Mini panels are separate boxes with their own controls. Drag the arrow in
-- the bottom-right corner to resize one.
local combat = visuals:Panel({ Title = "Combat", Height = 220 })
combat:Toggle({ Text = "Aim Assist", Default = true })
combat:Slider({ Text = "Smoothing", Min = 0, Max = 100, Default = 45, Suffix = "%" })
combat:TextBox({ Text = "Target", Placeholder = "Player name" })
combat:Button({
	Text = "Apply",
	Callback = function()
		window:Notify({ Title = "Combat updated" })
	end,
})

-- Right-click any toggle or button in a panel to assign a key to it.

-- Detached panels float outside the window, so they keep working while the
-- window is minimized or hidden. They are draggable and closable by default.
local hud = window:DetachedPanel({ Title = "Quick Actions", Width = 260, Height = 200 })
hud:Toggle({ Text = "Aim Assist", Default = true })
hud:Slider({ Text = "Smoothing", Min = 0, Max = 100, Default = 45, Suffix = "%" })
hud:Button({
	Text = "Reset",
	Callback = function()
		window:Notify({ Title = "Reset" })
	end,
})
```

Run [`examples/Example.client.lua`](examples/Example.client.lua) for a full showcase of every component, including custom keybinds and themes. See [`examples/CustomTheme.client.lua`](examples/CustomTheme.client.lua) for a violet-on-navy palette.

## Components

| Method | Returns | Description |
| --- | --- | --- |
| `window:Tab(name)` | `Tab` | Creates a tab and its tab button. |
| `tab:Card(title)` | `Card` | Creates a card. Pass `{ Title = "...", Column = 1 }` for manual placement. |
| `tab:Section(title)` | `Card` | Alias for `tab:Card`. |
| `tab:Panel(config)` | `Panel` | Creates a separate resizable mini panel that can hold its own controls. |
| `window:DetachedPanel(config)` | `Panel` | Creates a floating mini panel outside the window. Aliases: `FloatingPanel`, `MiniPanel`. |
| `panel:Toggle(config)` | `Control` | Toggle inside a mini panel. Keybind-ready by default. |
| `panel:Slider(config)` | `Control` | Slider inside a mini panel. |
| `panel:TextBox(config)` | `Control` | Text input inside a mini panel. |
| `panel:Dropdown(config)` | `Control` | Dropdown inside a mini panel. |
| `panel:Button(config)` | `Button` | Button inside a mini panel. Keybind-ready by default. |
| `panel:Keybind(config)` | `Control` | Dedicated keyboard-binding row. |
| `panel:Label(config)` | `Label` | Text inside a mini panel. |
| `panel:Divider()` | `Divider` | Separator inside a mini panel. |
| `panel:Space(height)` | `Spacer` | Vertical gap inside a mini panel. |
| `card:Toggle(config)` | `Control` | Checkbox toggle. |
| `card:Slider(config)` | `Control` | Track slider with optional step and suffix. |
| `card:Dropdown(config)` | `Control` | Dropdown with a floating, scrollable option list. |
| `card:TextBox(config)` | `Control` | Single-line text input. |
| `card:Button(config)` | `Button` | Clickable button. |
| `card:Keybind(config)` | `Control` | Click-to-bind keyboard input. |
| `card:Label(config)` | `Label` | Wrapped muted text. |
| `card:Divider()` | `Divider` | One-pixel separator. |
| `card:Space(height)` | `Spacer` | Vertical spacer. |

Stateful controls expose `Set`, `Get`, and a `Changed` signal; buttons and labels expose `SetText`. Use `window.Flags` to read the current state of every control.

## Documentation

- [Getting started](docs/Getting-Started.md)
- [API reference](docs/API-Reference.md)
- [Theming](docs/Theming.md)
- [Examples](docs/Examples.md)

## Project layout

```
.
├── SeroUi.lua               -- the library (loadstring this file)
├── examples/
│   ├── Example.client.lua   -- full component showcase
│   └── CustomTheme.client.lua -- custom palette example
├── docs/                    -- guides and API reference
├── CHANGELOG.md
└── LICENSE
```

## Notes

- SeroUi is client-side only. Running it on the server raises an error.
- The raw URL tracks `main`, so users always get the latest commit. Pin a tag or commit hash for a fixed version.
- Every callback runs in its own thread with `task.spawn`, so a bad callback will not freeze the interface.
- Dropdown lists render in a separate layer above the window, which keeps them usable inside scrolling tabs.
- Mini panels scroll their own body when resized smaller, and the bottom-right arrow resizes each panel independently.
- Right-click a toggle or button in a panel to bind a key. The binding stays active while the window is hidden and is shown on the control.
- The library is designed for 16:9 and scales down on smaller viewports.

## License

[MIT](LICENSE)
