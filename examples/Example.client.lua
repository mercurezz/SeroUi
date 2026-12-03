--[[
	SeroUi example
	Paste this whole file into your executor, or run it as a LocalScript
	after loading SeroUi with loadstring.
]]

local SeroUi = loadstring(game:HttpGet("https://raw.githubusercontent.com/mercurezz/SeroUi/main/SeroUi.lua"))()

local window = SeroUi.CreateWindow({
	Title = "SeroUi",
	Size = Vector2.new(780, 600),
	ToggleKey = Enum.KeyCode.RightShift,
	-- Recolor any part of the interface with a partial theme:
	-- Theme = {
	--     Accent = Color3.fromRGB(122, 162, 247),
	--     Background = Color3.fromRGB(15, 17, 26),
	--     Surface = Color3.fromRGB(24, 26, 38),
	-- },
	OnClose = function()
		print("[SeroUi] window closed")
	end,
})

--------------------------------------------------------------------------------
-- Tabs
--------------------------------------------------------------------------------

local general = window:Tab("General")
local visuals = window:Tab("Visuals")
local interface = window:Tab("Interface")
local input = window:Tab("Input")
local about = window:Tab("About")

--------------------------------------------------------------------------------
-- General
--------------------------------------------------------------------------------

local profile = general:Card("Profile")

profile:Toggle({
	Text = "Enabled",
	Default = true,
	Callback = function(value)
		print("[Demo] enabled:", value)
	end,
})

profile:Slider({
	Text = "Volume",
	Min = 0,
	Max = 100,
	Default = 65,
	Suffix = "%",
	Callback = function(value)
		print("[Demo] volume:", value)
	end,
})

profile:Dropdown({
	Text = "Language",
	Options = { "English", "German", "French", "Japanese" },
	Default = "English",
	Callback = function(value)
		print("[Demo] language:", value)
	end,
})

profile:TextBox({
	Text = "Display Name",
	Placeholder = "Enter a name",
	Default = "Player",
	Callback = function(text)
		print("[Demo] display name:", text)
	end,
})

profile:Button({
	Text = "Apply Changes",
	Callback = function()
		window:Notify({
			Title = "Settings applied",
			Text = "Your preferences were updated.",
		})
	end,
})

profile:Divider()
profile:Label({
	Text = "Every control writes to window.Flags. Use OnFlagChanged to react to changes without callbacks.",
})

local startup = general:Card("Startup")

startup:Toggle({ Text = "Open on join", Default = true })
startup:Toggle({ Text = "Remember window position", Default = false })
startup:Slider({
	Text = "Fade In",
	Min = 0,
	Max = 1000,
	Default = 250,
	Step = 50,
	Suffix = " ms",
})
startup:Slider({
	Text = "Smoothing",
	Min = 0,
	Max = 100,
	Default = 75,
	Suffix = "%",
})
startup:Dropdown({
	Text = "Startup Tab",
	Options = { "General", "Visuals", "Interface", "Input" },
	Default = "General",
})

--------------------------------------------------------------------------------
-- Visuals
--------------------------------------------------------------------------------

local display = visuals:Card("Display")

display:Toggle({ Text = "Show FPS", Default = true })
display:Toggle({ Text = "Show Ping", Default = true })
display:Toggle({ Text = "Show Clock", Default = false })
display:Slider({
	Text = "HUD Scale",
	Min = 50,
	Max = 150,
	Default = 100,
	Suffix = "%",
})
display:Slider({
	Text = "Background Opacity",
	Min = 0,
	Max = 100,
	Default = 40,
	Suffix = "%",
})

local effects = visuals:Card("Effects")

effects:Toggle({ Text = "Blur", Default = true })
effects:Slider({
	Text = "Blur Strength",
	Min = 0,
	Max = 24,
	Default = 8,
})
effects:Dropdown({
	Text = "Color Mode",
	Options = { "Dark", "Darker", "Midnight" },
	Default = "Dark",
})
effects:Dropdown({
	Text = "Accent",
	Options = { "Teal", "Cyan", "Mint" },
	Default = "Teal",
})

local combatPanel = visuals:Panel({
	Title = "Combat",
	Height = 230,
})

combatPanel:Toggle({
	Text = "Aim Assist",
	Default = true,
	Flag = "panel_aim_assist",
})

combatPanel:Slider({
	Text = "Smoothing",
	Min = 0,
	Max = 100,
	Default = 45,
	Suffix = "%",
	Flag = "panel_smoothing",
})

combatPanel:TextBox({
	Text = "Target",
	Placeholder = "Player name",
	Flag = "panel_target",
})

combatPanel:Dropdown({
	Text = "Mode",
	Options = { "Hold", "Toggle" },
	Default = "Hold",
	Flag = "panel_mode",
})

combatPanel:Button({
	Text = "Apply Combat",
	Callback = function()
		window:Notify({
			Title = "Combat applied",
			Text = "Right-click this button or the toggle to bind a key.",
		})
	end,
})

combatPanel:Label({
	Text = "Drag the arrow in the bottom-right corner to resize this panel. Right-click the toggle or button to bind a key.",
})

-------------------------------------------------------------------------------
-- Detached panel
-------------------------------------------------------------------------------

-- Detached panels float outside the window. They stay on screen when the
-- window is minimized and their keybinds keep working.
local quickPanel = window:DetachedPanel({
	Title = "Quick Actions",
	Width = 250,
	Height = 200,
	Position = Vector2.new(40, 140),
})

quickPanel:Toggle({
	Text = "Aim Assist",
	Default = true,
	Flag = "detached_aim",
})

quickPanel:Slider({
	Text = "Smoothing",
	Min = 0,
	Max = 100,
	Default = 45,
	Suffix = "%",
	Flag = "detached_smoothing",
})

quickPanel:Button({
	Text = "Notify",
	Callback = function()
		window:Notify({
			Title = "Detached panel",
			Text = "Drag the header to move me, or the corner arrow to resize.",
		})
	end,
})

quickPanel:Label({
	Text = "This panel lives outside the window. Close it with the x, or call :SetVisible(false).",
})

--------------------------------------------------------------------------------
-- Interface
--------------------------------------------------------------------------------

local layout = interface:Card("Layout")

layout:Dropdown({
	Text = "Density",
	Options = { "Compact", "Comfortable", "Spacious" },
	Default = "Comfortable",
})
layout:Toggle({ Text = "Two columns", Default = true })
layout:Toggle({ Text = "Show descriptions", Default = false })

local feedback = interface:Section("Feedback")

feedback:Toggle({ Text = "Notifications", Default = true })
feedback:Slider({
	Text = "Notification Duration",
	Min = 1,
	Max = 10,
	Default = 4,
	Step = 0.5,
	Suffix = " s",
})
feedback:Button({
	Text = "Preview Notification",
	Callback = function()
		window:Notify({
			Title = "Preview",
			Text = "This is what a notification looks like.",
			Duration = 3,
		})
	end,
})

--------------------------------------------------------------------------------
-- Input
--------------------------------------------------------------------------------

local keys = input:Card("Keybinds")

keys:Keybind({ Text = "Toggle Menu", Default = Enum.KeyCode.RightShift })
keys:Keybind({ Text = "Quick Save", Default = Enum.KeyCode.F5 })
keys:Keybind({ Text = "Quick Load", Default = Enum.KeyCode.F9 })

local mouse = input:Card("Mouse")

mouse:Slider({
	Text = "Sensitivity",
	Min = 0,
	Max = 100,
	Default = 50,
	Suffix = "%",
})
mouse:Toggle({ Text = "Invert Y", Default = false })

--------------------------------------------------------------------------------
-- About
--------------------------------------------------------------------------------

local aboutCard = about:Card("SeroUi")

aboutCard:Label({
	Text = "A minimal, dark UI library for Roblox with tabs, cards, toggles, sliders, dropdowns, inputs, and notifications.",
})
aboutCard:Divider()
aboutCard:Button({
	Text = "Print Flags",
	Callback = function()
		for key, value in pairs(window.Flags) do
			print(("[Flags] %s = %s"):format(key, tostring(value)))
		end
		window:Notify({
			Title = "Flags printed",
			Text = "Check the output window.",
		})
	end,
})
aboutCard:Button({
	Text = "Close Window",
	Callback = function()
		window:Destroy()
	end,
})

local tips = about:Card("Tips")

tips:Label({
	Text = "Drag the title bar to move the window. Press Right Shift to hide or show it. Click a dropdown to open it, then press Escape to close it.",
})
tips:Divider()
tips:Label({
	Text = "Call window:SelectTab(\"Visuals\") at any time to switch tabs from code.",
})

--------------------------------------------------------------------------------
-- Flags
--------------------------------------------------------------------------------

window:OnFlagChanged("enabled", function(value)
	print("[Flags] enabled changed to", value)
end)

window:Notify({
	Title = "SeroUi loaded",
	Text = "Press Right Shift to toggle the window.",
	Duration = 5,
})
