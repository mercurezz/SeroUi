# Theming

SeroUi ships with one square dark-grey theme and a neon-teal accent. Every color, font, and corner radius comes from a theme table, and each window can override any subset of it.

## Default theme

| Key | Default | Used for |
| --- | --- | --- |
| `Accent` | `#4DD8D0` | Slider fill, active tab underline, card and panel header lines, enabled checkboxes, bound-key badges, focus states |
| `Background` | `#121214` | Window background |
| `Surface` | `#1B1B1E` | Cards and panel bodies |
| `SurfaceAlt` | `#252529` | Card and panel headers, inputs, buttons |
| `Header` | `#161618` | Title bar and tab bar |
| `Border` | `#34343A` | Checkbox outlines, hover colors, and window separator lines |
| `Text` | `#EEEEF2` | Primary text |
| `TextMuted` | `#9E9EA8` | Values, inactive tabs, descriptions |
| `TextDim` | `#686872` | Placeholder text, unbound keys, resize arrows |
| `Track` | `#2E2E34` | Slider rails and unchecked boxes |
| `Danger` | `#EB6060` | Clear-keybind menu item; available for custom use |
| `Font` | `Gotham` | Regular text |
| `FontMedium` | `GothamMedium` | Titles and tabs |
| `FontBold` | `GothamBold` | Dropdown chevron and panel resize arrow |
| `Corner` | `UDim.new(0, 0)` | Cards, panels, window, and notifications |
| `CornerSmall` | `UDim.new(0, 0)` | Inputs, buttons, tabs, keybind menus, and slider ends |

`SeroUi.Theme` exposes the default table so you can inspect it, but the recommended path is a per-window override:

```lua
local window = SeroUi.CreateWindow({
	Title = "SeroUi",
	Theme = {
		Accent = Color3.fromRGB(120, 140, 255),
	},
})
```

Only the keys you pass are replaced; everything else comes from the default theme.

## Full custom theme

```lua
local SeroUi = loadstring(game:HttpGet("https://raw.githubusercontent.com/mercurezz/SeroUi/main/SeroUi.lua"))()

local window = SeroUi.CreateWindow({
	Title = "Midnight",
	Theme = {
		Accent = Color3.fromRGB(122, 162, 247),
		Background = Color3.fromRGB(15, 17, 26),
		Surface = Color3.fromRGB(24, 26, 38),
		SurfaceAlt = Color3.fromRGB(31, 34, 49),
		Header = Color3.fromRGB(18, 20, 30),
		Border = Color3.fromRGB(42, 46, 66),
		Text = Color3.fromRGB(224, 230, 245),
		TextMuted = Color3.fromRGB(150, 158, 180),
		TextDim = Color3.fromRGB(100, 108, 130),
		Track = Color3.fromRGB(46, 50, 72),
	},
})
```

## Accent ideas

SeroUi ships with named accent palettes:

```lua
local window = SeroUi.CreateWindow({
	Title = "SeroUi",
	Theme = SeroUi.Palettes.Violet,
})
```

| Name | Color |
| --- | --- |
| `Neon` (default) | `Color3.fromRGB(77, 216, 208)` |
| `Teal` | `Color3.fromRGB(58, 224, 200)` |
| `Cyan` | `Color3.fromRGB(80, 200, 255)` |
| `Mint` | `Color3.fromRGB(120, 235, 170)` |
| `Violet` | `Color3.fromRGB(160, 130, 255)` |
| `Amber` | `Color3.fromRGB(245, 190, 90)` |
| `Rose` | `Color3.fromRGB(245, 120, 150)` |

To combine a palette with other overrides, copy its key into your own table:

```lua
Theme = {
	Accent = SeroUi.Palettes.Violet.Accent,
	Background = Color3.fromRGB(15, 17, 26),
}
```

## Fonts

Theme fonts take any `Enum.Font` value:

```lua
Theme = {
	Font = Enum.Font.Code,
	FontMedium = Enum.Font.Code,
	FontBold = Enum.Font.Code,
}
```

Using a monospace font for every slot gives the interface a terminal look. Keep `FontMedium` distinct if you want titles to stand out.

## Corner radius

SeroUi is square by default: the window, cards, tabs, inputs, buttons, checkboxes, dropdowns, and slider ends all use `UDim.new(0, 0)`. To soften the whole interface, raise both corner values:

```lua
Theme = {
	Corner = UDim.new(0, 4),
	CornerSmall = UDim.new(0, 3),
}
```

`Corner` affects cards, panels, the window, and notifications. `CornerSmall` affects inputs, buttons, tabs, keybind menus, dropdown popups, and slider ends.

## Notifications

Notifications use the window theme. Override a single toast's title color with `Color`:

```lua
window:Notify({
	Title = "Warning",
	Text = "This action cannot be undone.",
	Color = Color3.fromRGB(245, 190, 90),
})
```

## Per-window vs global

Each window copies the theme at creation time. That means:

- Two windows can use two different themes.
- Changing `window.Theme.Accent` later has no effect on already-built controls.
- To restyle at runtime, destroy the window and create a new one with the new theme.

If you want a project-wide default, define your palette once and pass it to every `CreateWindow` call:

```lua
local Palette = {
	Accent = Color3.fromRGB(160, 130, 255),
	Background = Color3.fromRGB(12, 12, 16),
}

local window = SeroUi.CreateWindow({
	Title = "App",
	Theme = Palette,
})
```
