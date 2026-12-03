--[[
	Custom theme example.
	Shows a violet-on-navy palette built from a partial theme table.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SeroUi = require(ReplicatedStorage:WaitForChild("SeroUi"))

local window = SeroUi.CreateWindow({
	Title = "Midnight",
	Subtitle = "custom theme",
	Size = Vector2.new(850, 680),
	ToggleKey = Enum.KeyCode.RightShift,
	Theme = {
		Accent = Color3.fromRGB(160, 130, 255),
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

local appearance = window:Tab("Appearance")
local palette = appearance:Card("Palette")

palette:Dropdown({
	Text = "Accent",
	Options = { "Violet", "Teal", "Cyan", "Amber" },
	Default = "Violet",
})

palette:Slider({
	Text = "Surface brightness",
	Min = 10,
	Max = 60,
	Default = 24,
	Suffix = "%",
})

palette:Toggle({ Text = "Rounded corners", Default = true })

appearance:Card("Preview"):Label({
	Text = "Every window copies its theme at creation time. Create another window with a different Theme table to preview a second palette.",
})

window:Notify({
	Title = "Midnight theme",
	Text = "A custom palette is applied to this window.",
	Color = Color3.fromRGB(160, 130, 255),
})
