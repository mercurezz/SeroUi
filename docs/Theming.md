# Theming

SeroUi ships with one dark theme and a teal accent. Every color, font, and corner radius comes from a theme table, and each window can override any subset of it.

## Default theme

| Key | Default | Used for |
| --- | --- | --- |
| `Accent` | `#3AE0C8` | Slider fill, active tab underline, enabled toggles, focus states |
| `Background` | `#0D0D0D` | Window background |
| `Surface` | `#181818` | Cards and the active tab |
| `SurfaceAlt` | `#1F1F1F` | Card headers, inputs, buttons |
| `Header` | `#121212` | Title bar and tab bar |
| `Border` | `#282828` | Window, card, and input outlines |
| `Text` | `#E8E8E8` | Primary text |
| `TextMuted` | `#969696` | Values, inactive tabs, descriptions |
| `TextDim` | `#696969` | Placeholder text, unbound keys |
| `Track` | `#2D2D2D` | Slider rails |
| `Danger` | `#EB6060` | Available for custom use |
| `Font` | `Gotham` | Regular text |
| `FontMedium` | `GothamMedium` | Titles and tabs |
| `FontBold` | `GothamBold` | Dropdown chevron |
| `Corner` | `UDim.new(0, 6)` | Cards and window |
| `CornerSmall` | `UDim.new(0, 4)` | Inputs, buttons, tab buttons |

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
| `Teal` (default) | `Color3.fromRGB(58, 224, 200)` |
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

```lua
Theme = {
	Corner = UDim.new(0, 0),       -- sharp cards
	CornerSmall = UDim.new(0, 0),  -- sharp inputs
}
```

The window itself uses a fixed radius of `8`, and pills such as the slider fill use a full radius.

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
