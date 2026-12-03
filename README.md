# SeroUi

A minimal, dark Roblox UI library with a teal accent, two-column cards, and a floating dropdown system.

SeroUi is a pure interface library: it gives you the window, tabs, cards, and controls. It contains no game-specific features, exploits, or cheats.

```
┌──────────────────────────────────────────────────────────┐
│  ◉  SeroUi                                   play    - x │
├──────────────────────────────────────────────────────────┤
│  General   Visuals   Interface   Input   About           │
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

- Tabs with an animated accent underline and horizontal scrolling; add as many tabs and sections as you need
- Two-column card layout that sizes itself to its contents
- Six ready-made accent palettes plus full per-window theme overrides
- Programmatic brain mark in the title bar, drawn without external assets
- Toggle, slider, dropdown, text box, button, keybind, label, divider, and spacer
- Floating dropdowns that render above the window and stay inside the viewport
- Draggable and minimizable window, automatic viewport scaling, optional toggle key
- Stacking toast notifications with fade in/out
- Automatic `Flags` table plus `OnFlagChanged` signals
- One file, no dependencies, client-side only

## Installation

### Manual

1. Create a `ModuleScript` named `SeroUi` inside `ReplicatedStorage`.
2. Paste the contents of [`src/SeroUi.lua`](src/SeroUi.lua) into it.
3. Create a `LocalScript` in `StarterPlayer > StarterPlayerScripts`.
4. Require the module and create a window.

### Rojo

The included `default.project.json` syncs the library into `ReplicatedStorage` as a `ModuleScript` named `SeroUi`.

```bash
rojo serve
```

### Wally

SeroUi is not published to Wally yet. Use the manual or Rojo method for now.

## Quick start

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
```

Run [`examples/Example.client.lua`](examples/Example.client.lua) for a full showcase of every component, including custom keybinds and themes. See [`examples/CustomTheme.client.lua`](examples/CustomTheme.client.lua) for a violet-on-navy palette.

## Components

| Method | Returns | Description |
| --- | --- | --- |
| `window:Tab(name)` | `Tab` | Creates a tab and its tab button. |
| `tab:Card(title)` | `Card` | Creates a card. Pass `{ Title = "...", Column = 1 }` for manual placement. |
| `tab:Section(title)` | `Card` | Alias for `tab:Card`. |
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
├── src/
│   └── SeroUi.lua          -- the library
├── examples/
│   ├── Example.client.lua   -- full component showcase
│   └── CustomTheme.client.lua -- custom palette example
├── docs/                    -- guides and API reference
├── default.project.json     -- Rojo project
├── CHANGELOG.md
└── LICENSE
```

## Notes

- SeroUi is client-side only. Requiring it from a server script raises an error.
- Every callback runs in its own thread with `task.spawn`, so a bad callback will not freeze the interface.
- Dropdown lists render in a separate layer above the window, which keeps them usable inside scrolling tabs.
- The library is designed for 16:9 and scales down on smaller viewports.

## License

[MIT](LICENSE)
