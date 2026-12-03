# Examples

All snippets assume SeroUi is already loaded:

```lua
local SeroUi = loadstring(game:HttpGet("https://raw.githubusercontent.com/mercurezz/SeroUi/main/SeroUi.lua"))()
```

## Complete settings window

```lua
local window = SeroUi.CreateWindow({
	Title = "My App",
	Size = Vector2.new(780, 600),
	ToggleKey = Enum.KeyCode.RightShift,
})

local general = window:Tab("General")
local advanced = window:Tab("Advanced")

local main = general:Card("Main")

main:Toggle({ Text = "Enabled", Default = true })
main:Slider({
	Text = "Volume",
	Min = 0,
	Max = 100,
	Default = 65,
	Suffix = "%",
})
main:Dropdown({
	Text = "Mode",
	Options = { "Balanced", "Performance", "Quality" },
	Default = "Balanced",
})
main:Button({
	Text = "Apply",
	Callback = function()
		window:Notify({
			Title = "Applied",
			Text = "Settings updated.",
		})
	end,
})

local extras = advanced:Card("Extras")

extras:Toggle({ Text = "Show FPS", Default = true })
extras:Slider({
	Text = "Opacity",
	Min = 0,
	Max = 100,
	Default = 100,
	Suffix = "%",
})
```

## Resizable mini panels

Panels are separate boxes that can hold their own controls. Drag the arrow in the bottom-right corner to resize one.

```lua
local combat = window:Tab("Combat"):Panel({
	Title = "Combat",
	Height = 240,
})

local aim = combat:Toggle({ Text = "Aim Assist", Default = true })
combat:Slider({
	Text = "Smoothing",
	Min = 0,
	Max = 100,
	Default = 45,
	Suffix = "%",
})
combat:TextBox({ Text = "Target", Placeholder = "Player name" })
combat:Dropdown({
	Text = "Mode",
	Options = { "Hold", "Toggle" },
	Default = "Hold",
})
combat:Button({
	Text = "Apply",
	Callback = function()
		window:Notify({ Title = "Combat updated" })
	end,
})

-- Keybind the toggle from code, or right-click it in the UI.
aim:SetKeybind(Enum.KeyCode.F)
```

Right-clicking a panel toggle or button opens a keybind menu. Keys work while the window is hidden and are ignored while a TextBox is focused. Nested panels are available with `Column = 1` or `Column = 2`:

```lua
local extra = window:Tab("Combat"):Panel({
	Title = "Extras",
	Column = 2,
	Height = 160,
})

extra:Toggle({ Text = "Show FOV" })
extra:Slider({ Text = "FOV", Min = 50, Max = 120, Default = 70 })
```

## Detached panels outside the window

`window:DetachedPanel` creates a panel that floats on its own, separate from the window and its tabs. It stays visible when the window is minimized, and keybinds still fire.

```lua
local hud = window:DetachedPanel({
	Title = "Quick Actions",
	Width = 260,
	Height = 210,
	Position = Vector2.new(40, 120),
})

local aim = hud:Toggle({ Text = "Aim Assist", Default = true })
hud:Slider({ Text = "Smoothing", Min = 0, Max = 100, Default = 45, Suffix = "%" })
hud:Button({
	Text = "Reset",
	Callback = function()
		window:Notify({ Title = "Reset", Text = "Settings restored." })
	end,
})

aim:SetKeybind(Enum.KeyCode.F)

-- Hide, move, or remove it from code.
hud:SetVisible(false)
hud:SetPosition(Vector2.new(300, 80))
-- hud:Destroy()
```

Drag the header to move it and the bottom-right arrow to resize it. Pass `Closable = false` to keep the header but remove the close button, or `Draggable = false` to pin it in place. `window:FloatingPanel` and `window:MiniPanel` are aliases for the same method, and `hud:SetDraggable(bool)` toggles dragging at runtime.

## Live camera FOV

```lua
local camera = workspace.CurrentCamera

window:Tab("Camera"):Card("View"):Slider({
	Text = "Field of View",
	Min = 50,
	Max = 120,
	Default = 70,
	Callback = function(value)
		camera.FieldOfView = value
	end,
})
```

## Reacting to flags

```lua
window:Tab("General"):Card("Settings"):Toggle({
	Text = "Enabled",
	Flag = "enabled",
	Default = true,
})

window:OnFlagChanged("enabled", function(value)
	print("Enabled is now", value)

	if value then
		window:Notify({ Title = "Enabled" })
	else
		window:Notify({ Title = "Disabled" })
	end
end)
```

## Saving and loading settings

`window.Flags` contains booleans, numbers, and strings, so it is safe to serialize.

```lua
local HttpService = game:GetService("HttpService")
local controls = {}

local window = SeroUi.CreateWindow({
	Title = "Saved Settings",
})

local card = window:Tab("General"):Card("Preferences")

controls.enabled = card:Toggle({ Text = "Enabled", Flag = "enabled", Default = true })
controls.volume = card:Slider({
	Text = "Volume",
	Min = 0,
	Max = 100,
	Default = 50,
	Flag = "volume",
})
controls.name = card:TextBox({
	Text = "Name",
	Default = "Player",
	Flag = "name",
})

card:Button({
	Text = "Save",
	Callback = function()
		local json = HttpService:JSONEncode(window.Flags)
		print(json)
		window:Notify({ Title = "Saved", Text = json })
	end,
})
```

Loading requires calling `Set` on each control. Setting `window.Flags` alone does not move the UI:

```lua
local saved = HttpService:JSONDecode(json)

if saved.enabled ~= nil then
	controls.enabled:Set(saved.enabled)
end
if saved.volume ~= nil then
	controls.volume:Set(saved.volume)
end
if saved.name ~= nil then
	controls.name:Set(saved.name)
end
```

## Conditional inputs

Store a control and show or hide follow-up options based on another control.

```lua
local card = window:Tab("General"):Card("Network")

local autoConnect = card:Toggle({
	Text = "Auto Connect",
	Default = true,
})

local retries = card:Slider({
	Text = "Retries",
	Min = 1,
	Max = 10,
	Default = 3,
})

local function refresh()
	retries.Instance.Visible = autoConnect:Get()
end

autoConnect.Changed:Connect(refresh)
refresh()
```

Because card bodies size themselves, hiding a control closes the gap automatically.

## Keybind to toggle another flag

```lua
local card = window:Tab("Input"):Card("Shortcuts")

local overlay = card:Toggle({ Text = "Overlay", Flag = "overlay", Default = true })

card:Keybind({
	Text = "Toggle Overlay",
	Default = Enum.KeyCode.F2,
	Callback = function(key)
		if key == Enum.KeyCode.F2 then
			overlay:Set(not overlay:Get())
		end
	end,
})
```

## Custom notifications

```lua
window:Notify({
	Title = "Heads up",
	Text = "This is a longer message that wraps inside the toast.",
	Duration = 6,
	Color = Color3.fromRGB(245, 190, 90),
})
```

## Unbound controls

Set `Flag = false` for throwaway or preview controls:

```lua
card:Slider({ Text = "Preview Only", Default = 50, Flag = false })
```

## Two windows

Each `CreateWindow` call returns an independent window with its own `ScreenGui`, theme, tabs, and flags.

```lua
local first = SeroUi.CreateWindow({ Title = "Main", Size = Vector2.new(700, 480) })
local second = SeroUi.CreateWindow({
	Title = "Inspector",
	Size = Vector2.new(360, 420),
	Theme = { Accent = Color3.fromRGB(160, 130, 255) },
})

first:Tab("General"):Card("Main"):Toggle({ Text = "Inspect mode" })
second:Tab("Details"):Card("Widget"):Label({ Text = "Window two." })
```

Give each window a different `DisplayOrder` if stacking order matters.

## Destroying from a button

```lua
window:Tab("About"):Card("Session"):Button({
	Text = "Close",
	Callback = function()
		window:Destroy()
	end,
})
```
