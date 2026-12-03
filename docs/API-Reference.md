# API Reference

All functions are called on the client. `SeroUi.CreateWindow` uses a dot, while object methods use a colon.

```lua
local SeroUi = loadstring(game:HttpGet("https://raw.githubusercontent.com/mercurezz/SeroUi/main/SeroUi.lua"))()

local window = SeroUi.CreateWindow({ ... })
local tab = window:Tab("General")
local card = tab:Card("Settings")
```

## SeroUi

| Member | Type | Description |
| --- | --- | --- |
| `SeroUi.Version` | `string` | Library version string. Not rendered anywhere in the UI. |
| `SeroUi.Theme` | `table` | The default theme table. Treat it as read-only. |
| `SeroUi.Palettes` | `table` | Accent presets: `Neon`, `Teal`, `Cyan`, `Mint`, `Violet`, `Amber`, `Rose`. |
| `SeroUi.CreateWindow(config)` | `function` | Creates a window. Returns a `Window`. |

### `SeroUi.CreateWindow(config)`

| Key | Type | Default | Description |
| --- | --- | --- | --- |
| `Title` | `string` | `"SeroUi"` | Text in the title bar. |
| `Size` | `Vector2` or `UDim2` | `(780, 600)` | Window size before scaling. Offset values only for `UDim2`. |
| `Theme` | `table?` | `nil` | Partial theme override merged over the default theme. |
| `Scale` | `number` or `false` | automatic | Fixed UI scale, or `false` to disable scaling. |
| `ToggleKey` | `Enum.KeyCode?` | `nil` | Key that shows or hides the window. |
| `DisplayOrder` | `number` | `50` | The `ScreenGui.DisplayOrder`. |
| `OnClose` | `function?` | `nil` | Called when the window is destroyed. |

Automatic scale is `clamp(min(viewportWidth / 1000, viewportHeight / 680), 0.7, 1)`.

## Window

### Properties

| Property | Type | Description |
| --- | --- | --- |
| `Flags` | `table` | Current value of every registered control flag. |
| `Theme` | `table` | The resolved theme for this window. |

### Methods

#### `window:Tab(name)`

Creates a tab and its button. Returns a `Tab`. The first tab is selected automatically.

#### `window:DetachedPanel(config)`

Creates a mini panel that floats outside the window, parented to the window's `ScreenGui` instead of a tab. It stays visible while the window is minimized, and its keybinds keep working even while the window is hidden. Drag the header or its two-line grip to move it. Aliases: `window:FloatingPanel` and `window:MiniPanel`.

```lua
local hud = window:DetachedPanel({
	Title = "Quick Actions",
	Width = 260,
	Height = 200,
	Position = Vector2.new(40, 120),
})

hud:Toggle({ Text = "Aim Assist", Default = true })
hud:Button({ Text = "Reset", Callback = function() end })
```

| Key | Type | Default | Description |
| --- | --- | --- | --- |
| `Title` | `string` | `"Panel"` | Header text. |
| `Width` | `number` | `280` | Initial width in pixels. |
| `Height` | `number` | `220` | Initial height in pixels. |
| `Position` | `Vector2` or `UDim2?` | beside the window | Initial screen position. Clamped to the viewport. |
| `Draggable` | `boolean` | `true` | Drag the header to move the panel. |
| `Closable` | `boolean` | `true` | Show a close button in the header. |
| `OnClose` | `function?` | hides panel | Called when the close button is pressed. |
| `ZIndex` | `number` | `8` | Draw order inside the screen GUI. |

Detached panels return the same `Panel` object as `tab:Panel`, including all control builders, `SetSize`, `ResetSize`, the resize arrow, and right-click keybinds. Drag the header (or its two-line grip) to move the panel. `SetPosition`, `SetVisible`, `IsVisible`, `SetDraggable`, `IsDraggable`, and `Destroy` manage it from code.

#### `window:SelectTab(target)`

Selects a tab by name (`string`) or by tab object. Does nothing for unknown tabs.

#### `window:GetActiveTab()`

Returns the active `Tab` or `nil` if no tab exists.

#### `window:SetMinimized(minimized)`

Collapses the window to its title bar. `minimized` is coerced to a boolean.

#### `window:IsMinimized()`

Returns `true` when the window is collapsed.

#### `window:SetVisible(visible)`

Shows or hides the whole `ScreenGui`. Hiding the window also closes any open dropdown.

#### `window:IsVisible()`

Returns the `ScreenGui.Enabled` state.

#### `window:Notify(notification)`

Shows a toast in the top-right corner.

| Key | Type | Default | Description |
| --- | --- | --- | --- |
| `Title` | `string` | `"Notice"` | Bold heading. |
| `Text` | `string?` | `nil` | Muted body text. |
| `Duration` | `number` | `4` | Seconds before the toast fades out. |
| `Color` | `Color3?` | theme accent | Title color. |

```lua
window:Notify({
	Title = "Saved",
	Text = "Config saved to memory.",
	Duration = 3,
})
```

#### `window:GetFlag(key)`

Returns the value of a flag, or `nil`.

#### `window:SetFlag(key, value)`

Writes a flag and fires `OnFlagChanged` listeners for that key.

#### `window:OnFlagChanged(key, callback)`

Calls `callback(value)` whenever the flag changes. Returns a connection with `:Disconnect()`.

```lua
local connection = window:OnFlagChanged("volume", function(value)
	print(value)
end)

connection:Disconnect()
```

#### `window:Destroy()`

Closes dropdowns, disconnects input handling, calls `OnClose`, and destroys the `ScreenGui`. Calling it twice is safe.

## Tab

| Method | Returns | Description |
| --- | --- | --- |
| `tab:Card(config)` | `Card` | Creates a card. Accepts a title string or a config table. |
| `tab:Section(config)` | `Card` | Alias for `tab:Card`. |
| `tab:Panel(config)` | `Panel` | Creates a separate mini panel with its own controls and resize arrow. |
| `tab:GetName()` | `string` | The tab name. |

Card config:

| Key | Type | Description |
| --- | --- | --- |
| `Title` | `string?` | Header text. Defaults to `"Section"`. |
| `Column` | `1` or `2` | Pins the card to a column. Omit to place it in the shorter column. |

```lua
local card = tab:Card({ Title = "Mouse", Column = 2 })
```

## Card

| Method | Returns | Description |
| --- | --- | --- |
| `card:Toggle(config)` | `Control` | Boolean checkbox. |
| `card:Slider(config)` | `Control` | Numeric slider. |
| `card:Dropdown(config)` | `Control` | Single-select dropdown. |
| `card:TextBox(config)` | `Control` | Text input. |
| `card:Button(config)` | `Button` | Action button. |
| `card:Keybind(config)` | `Control` | Keyboard binding. |
| `card:Label(config)` | `Label` | Wrapped text. |
| `card:Divider()` | `Divider` | One-pixel line. |
| `card:Space(height)` | `Spacer` | Blank vertical space. |
| `card:SetTitle(title)` | `nil` | Updates the card header. |

## Panel

`tab:Panel(config)` creates a separate, boxed mini panel. Panels sit full-width below the card columns by default, or inside a card column when `Column` is set. Each panel has its own scrolling body, so it can hold toggles, sliders, text boxes, dropdowns, buttons, keybinds, labels, dividers, and spacers.

```lua
local combat = tab:Panel({
	Title = "Combat",
	Height = 220,
})

combat:Toggle({ Text = "Aim Assist", Default = true })
combat:Slider({ Text = "Smoothing", Min = 0, Max = 100, Default = 45, Suffix = "%" })
combat:TextBox({ Text = "Target", Placeholder = "Player name" })
combat:Dropdown({ Text = "Mode", Options = { "Hold", "Toggle" }, Default = "Hold" })
combat:Button({ Text = "Apply", Callback = function() print("applied") end })
```

Drag the arrow in the panel's bottom-right corner to resize it. A panel that becomes too short scrolls its body instead of clipping controls.

### Panel config

| Key | Type | Default | Description |
| --- | --- | --- | --- |
| `Title` | `string` | `"Panel"` | Header text. |
| `Height` | `number` | `170` | Initial height in pixels. |
| `Width` | `number?` | full width | Optional initial width in pixels. |
| `Column` | `1` or `2` | `nil` | Nests the panel inside a card column instead of the full-width panel area. |
| `MinWidth` | `number` | `160` | Smallest width allowed while dragging. |
| `MinHeight` | `number` | `80` | Smallest height allowed while dragging. |
| `MaxWidth` | `number?` | parent width | Largest width allowed while dragging. |
| `MaxHeight` | `number` | `900` | Largest height allowed while dragging. |
| `Resizable` | `boolean` | `true` | Set to `false` to hide the resize arrow. |

### Panel methods

Panels expose the same control builders as cards:

| Method | Returns |
| --- | --- |
| `panel:Toggle(config)` | `Control` |
| `panel:Slider(config)` | `Control` |
| `panel:Dropdown(config)` | `Control` |
| `panel:TextBox(config)` | `Control` |
| `panel:Button(config)` | `Button` |
| `panel:Keybind(config)` | `Control` |
| `panel:Label(config)` | `Label` |
| `panel:Divider()` | `Divider` |
| `panel:Space(height)` | `Spacer` |
| `panel:SetTitle(title)` | `nil` |
| `panel:SetSize(width, height)` | `nil` |
| `panel:ResetSize()` | `nil` |
| `panel:SetPosition(x, y)` | `nil` |
| `panel:SetVisible(visible)` | `nil` |
| `panel:IsVisible()` | `boolean` |
| `panel:SetDraggable(enabled)` | `nil` |
| `panel:IsDraggable()` | `boolean` |
| `panel:Destroy()` | `nil` |

`SetSize` accepts either value; pass `nil` to leave a dimension unchanged. `ResetSize` restores the initial size. `SetPosition` accepts a `Vector2`, a `UDim2`, or an `x, y` pair. These methods are mainly useful on detached panels.

### Keybinds on panel controls

Toggles and buttons inside a panel are keybind-ready by default. Right-click one to open a small menu, choose **Set keybind**, then press a key. The bound key appears on the control. Choose **Clear keybind** to remove it, or press `Backspace` while the menu is waiting for input. `Escape` cancels.

Bindings work while the window is hidden, but do not fire while a TextBox is focused. They can also be controlled from code:

```lua
local toggle = combat:Toggle({ Text = "Aim Assist" })

toggle:SetKeybind(Enum.KeyCode.F)
print(toggle:GetKeybind()) -- Enum.KeyCode.F
toggle:ClearKeybind()
```

Card controls support the same feature by passing `Keybind = true` in the component config.

## Shared control fields

Toggles, sliders, dropdowns, text boxes, and keybinds return an object with:

| Field | Type | Description |
| --- | --- | --- |
| `Instance` | `GuiObject` | The root instance of the control. |
| `Set(value)` | `function` | Updates the control programmatically. |
| `Get()` | `function` | Returns the current value. |
| `Changed` | `Signal` | Fires with the new value. `Changed:Connect(fn)`. |

Programmatic `Set` updates the flag and fires `Changed`. Toggles and sliders ignore setting the value they already have. Both call styles work: `control:Set(value)` and `control.Set(value)`.

Toggles and buttons created with keybind support also expose `SetKeybind(key)`, `GetKeybind()`, and `ClearKeybind()`. Pass an `Enum.KeyCode` or `nil`.

```lua
local toggle = panel:Toggle({ Text = "Enabled" })
toggle:SetKeybind(Enum.KeyCode.F)
toggle:GetKeybind() --> Enum.KeyCode.F
toggle:ClearKeybind()
```

## Toggle

```lua
local toggle = card:Toggle({
	Text = "Enabled",
	Default = false,
	Flag = "enabled",
	Callback = function(value)
		print(value)
	end,
})
```

| Key | Type | Default | Description |
| --- | --- | --- | --- |
| `Text` | `string` | `"Toggle"` | Row label and default flag name. |
| `Default` | `boolean` | `false` | Initial state. |
| `Callback` | `function?` | `nil` | Receives the new boolean. |
| `Flag` | `string` or `false` | generated | Flag key, or `false` to disable. |
| `Keybind` | `boolean` | `false` inside cards, `true` inside panels | Enables right-click key binding. |

`Get()` returns a `boolean`.

## Slider

```lua
local slider = card:Slider({
	Text = "Reaction Time",
	Min = 0,
	Max = 1000,
	Default = 250,
	Step = 50,
	Suffix = " ms",
	Callback = function(value)
		print(value)
	end,
})
```

| Key | Type | Default | Description |
| --- | --- | --- | --- |
| `Text` | `string` | `"Slider"` | Label and default flag name. |
| `Min` | `number` | `0` | Lowest value. |
| `Max` | `number` | `100` | Highest value. |
| `Default` | `number` | `Min` | Initial value. Clamped to the range. |
| `Step` | `number?` | `nil` | Snap interval. Values are rounded to three decimals. |
| `Suffix` | `string?` | `""` | Appended to the displayed value. Include a leading space if needed. |
| `Format` | `function?` | `nil` | Custom formatter: `Format(value) -> string`. Overrides the default display. |
| `Callback` | `function?` | `nil` | Receives the new number. Fires continuously while dragging. |
| `Flag` | `string` or `false` | generated | Flag key, or `false` to disable. |

`Get()` returns a `number`. Values without a fractional part display as integers.

## Dropdown

```lua
local dropdown = card:Dropdown({
	Text = "Aim Method",
	Options = { "None", "Camera", "Mouse" },
	Default = "Camera",
	Callback = function(value)
		print(value)
	end,
})
```

| Key | Type | Default | Description |
| --- | --- | --- | --- |
| `Text` | `string` | `"Dropdown"` | Label and default flag name. |
| `Options` | `{ string }` | `{ "None" }` | Selectable strings. |
| `Default` | `string?` | `Options[1]` | Initial selection. |
| `Callback` | `function?` | `nil` | Receives the selected string. |
| `Flag` | `string` or `false` | generated | Flag key, or `false` to disable. |

The option list opens in a floating layer above the window, scrolls after roughly eight entries, flips above the button when there is no room below, and closes on outside click or `Escape`.

`Get()` returns the selected `string`. `Set(value)` accepts any value, so validate it yourself if the list is dynamic.

## TextBox

```lua
local textBox = card:TextBox({
	Text = "Display Name",
	Placeholder = "Enter a name",
	Default = "Player",
	NumericOnly = false,
	Callback = function(text)
		print(text)
	end,
})
```

| Key | Type | Default | Description |
| --- | --- | --- | --- |
| `Text` | `string?` | `nil` | Optional label above the box. |
| `Placeholder` | `string` | `"Type here..."` | Placeholder text. |
| `Default` | `string` | `""` | Initial text. |
| `NumericOnly` | `boolean` | `false` | Rejects non-numeric input on commit. |
| `Callback` | `function?` | `nil` | Receives the committed text. |
| `Flag` | `string` or `false` | generated | Flag key, or `false` to disable. |

The callback and `Changed` fire when the box loses focus (including pressing Enter). `Set(text)` updates the text without committing or firing.

## Button

```lua
local button = card:Button({
	Text = "Save Config",
	Callback = function()
		window:Notify({ Title = "Saved" })
	end,
})
```

| Key | Type | Default | Description |
| --- | --- | --- | --- |
| `Text` | `string` | `"Button"` | Button label. |
| `Callback` | `function?` | `nil` | Called on click. |
| `Keybind` | `boolean` | `false` inside cards, `true` inside panels | Enables right-click key binding. |

`button:SetText(text)` updates the label.

## Keybind

```lua
local keybind = card:Keybind({
	Text = "Toggle Menu",
	Default = Enum.KeyCode.RightShift,
	Callback = function(key)
		print(key and key.Name or "Unbound")
	end,
})
```

| Key | Type | Default | Description |
| --- | --- | --- | --- |
| `Text` | `string` | `"Keybind"` | Row label and default flag name. |
| `Default` | `Enum.KeyCode?` | `nil` | Initial key. |
| `Callback` | `function?` | `nil` | Receives an `Enum.KeyCode`, or `nil` when cleared. |
| `Flag` | `string` or `false` | generated | Flag key, or `false` to disable. |

Click the key box, then press a key. `Backspace` clears the bind. `Escape` cancels listening. The flag stores the key name as a string (`"RightShift"`), or `"None"` when unbound. `Get()` returns the `Enum.KeyCode` or `nil`.

## Label

```lua
card:Label({
	Text = "Changes are applied immediately.",
	TextSize = 12,
	Color = Color3.fromRGB(150, 150, 150),
})
```

| Key | Type | Default | Description |
| --- | --- | --- | --- |
| `Text` | `string` | `""` | Label text. Wraps automatically. |
| `TextSize` | `number` | `12` | Font size. |
| `Color` | `Color3?` | theme muted | Text color. |

`label:SetText(text)` updates the text.

## Divider and Spacer

```lua
card:Divider()
card:Space(8)
```

`Divider` draws a subtle one-pixel line. `Space(height)` inserts a transparent gap.

## Flag naming

When `Flag` is omitted, the key is derived from `Text`:

```
"Reaction Time"  ->  "reaction_time"
"Show FPS"       ->  "show_fps"
```

Keys are lowercased and non-alphanumeric characters become underscores. Duplicate keys receive a numeric suffix (`enabled_2`). Set `Flag = "stable_name"` when you need a predictable key.

## Notes

- Signals fire callbacks with `task.spawn`; callback errors are printed but do not stop the UI.
- `ScreenGui.IgnoreGuiInset` is enabled, so the window is positioned in full-screen coordinates.
- Dropdowns and notifications are siblings of the window in the `ScreenGui`, which is why they stay visible above card content.
- Changing `window.Theme` after creation does not recolor existing controls. Pass the theme at creation time instead.
