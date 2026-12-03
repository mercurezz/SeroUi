--[[
	SeroUi
	A minimal, square Roblox UI library with a neon-teal accent.

	Client-side only. Load it with loadstring:

	local SeroUi = loadstring(game:HttpGet("https://raw.githubusercontent.com/mercurezz/SeroUi/main/SeroUi.lua"))()

	Licensed under the MIT License.
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")

local LocalPlayer = Players.LocalPlayer
if not LocalPlayer then
	error("[SeroUi] This library can only be loaded from the client.")
end
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

local SeroUi = {}
-- Kept for scripts that read it; never rendered by the library.
SeroUi.Version = "1.0.0"

-- Layout constants. They mirror the tall, two-column reference layout.
local TOPBAR_HEIGHT = 40
local TAB_HEIGHT = 44
local TABBAR_HEIGHT = TAB_HEIGHT + 2
local CONTENT_OFFSET = TOPBAR_HEIGHT + TABBAR_HEIGHT
local MIN_TAB_WIDTH = 90
local MINIMIZED_HEIGHT = TOPBAR_HEIGHT
local DEFAULT_WIDTH = 780
local DEFAULT_HEIGHT = 600

local DefaultTheme = {
	Accent = Color3.fromRGB(77, 216, 208),
	Background = Color3.fromRGB(18, 18, 20),
	Surface = Color3.fromRGB(27, 27, 30),
	SurfaceAlt = Color3.fromRGB(37, 37, 41),
	Header = Color3.fromRGB(22, 22, 24),
	Border = Color3.fromRGB(52, 52, 58),
	Text = Color3.fromRGB(238, 238, 242),
	TextMuted = Color3.fromRGB(158, 158, 168),
	TextDim = Color3.fromRGB(104, 104, 114),
	Track = Color3.fromRGB(46, 46, 52),
	Danger = Color3.fromRGB(235, 96, 96),
	Font = Enum.Font.Gotham,
	FontMedium = Enum.Font.GothamMedium,
	FontBold = Enum.Font.GothamBold,
	Corner = UDim.new(0, 0),
	CornerSmall = UDim.new(0, 0),
}

SeroUi.Theme = DefaultTheme

-- Convenience accent palettes. Pass one as the Theme option, or combine it
-- with your own keys by copying the values into a new table.
SeroUi.Palettes = {
	Neon = { Accent = Color3.fromRGB(77, 216, 208) },
	Teal = { Accent = Color3.fromRGB(58, 224, 200) },
	Cyan = { Accent = Color3.fromRGB(80, 200, 255) },
	Mint = { Accent = Color3.fromRGB(120, 235, 170) },
	Violet = { Accent = Color3.fromRGB(160, 130, 255) },
	Amber = { Accent = Color3.fromRGB(245, 190, 90) },
	Rose = { Accent = Color3.fromRGB(245, 120, 150) },
}

--------------------------------------------------------------------------------
-- Helpers
--------------------------------------------------------------------------------

local function create(className, properties)
	local instance = Instance.new(className)
	for property, value in pairs(properties or {}) do
		instance[property] = value
	end
	return instance
end

local function corner(parent, radius)
	local instance = Instance.new("UICorner")
	instance.CornerRadius = radius or UDim.new(0, 6)
	instance.Parent = parent
	return instance
end

local function addPadding(parent, left, right, top, bottom)
	local instance = Instance.new("UIPadding")
	instance.PaddingLeft = UDim.new(0, left or 0)
	instance.PaddingRight = UDim.new(0, right or left or 0)
	instance.PaddingTop = UDim.new(0, top or 0)
	instance.PaddingBottom = UDim.new(0, bottom or top or 0)
	instance.Parent = parent
	return instance
end

local function tween(instance, properties, duration)
	local info = TweenInfo.new(duration or 0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	return TweenService:Create(instance, info, properties)
end

local function makeLabel(theme, properties)
	local props = {
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Font = theme.Font,
		TextSize = 13,
		TextColor3 = theme.Text,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
	}
	for property, value in pairs(properties or {}) do
		props[property] = value
	end
	return create("TextLabel", props)
end

local function newSignal()
	local handlers = {}
	local signal = {}

	function signal:Connect(callback)
		table.insert(handlers, callback)
		return {
			Connected = true,
			Disconnect = function(self)
				self.Connected = false
				for index, handler in ipairs(handlers) do
					if handler == callback then
						table.remove(handlers, index)
						break
					end
				end
			end,
		}
	end

	function signal:Fire(...)
		for _, handler in ipairs(handlers) do
			task.spawn(handler, ...)
		end
	end

	return signal
end

local function formatNumber(value)
	if value == math.floor(value) then
		return tostring(math.floor(value))
	end
	local text = string.format("%.2f", value)
	text = text:gsub("0+$", "")
	text = text:gsub("%.$", "")
	return text
end

-- A small programmatic brain mark, drawn with frames so no asset is required.
local function createBrainIcon(theme, parent)
	local container = create("Frame", {
		Name = "BrainIcon",
		Position = UDim2.fromOffset(14, 11),
		Size = UDim2.fromOffset(18, 18),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Parent = parent,
	})

	local function blob(x, y, width, height)
		local part = create("Frame", {
			Position = UDim2.fromOffset(x, y),
			Size = UDim2.fromOffset(width, height),
			BackgroundColor3 = theme.Accent,
			BorderSizePixel = 0,
			Parent = container,
		})
		corner(part, UDim.new(1, 0))
		return part
	end

	-- Two hemispheres with soft outer lobes.
	blob(0, 4, 8, 10)
	blob(10, 4, 8, 10)
	blob(0, 0, 7, 7)
	blob(11, 0, 7, 7)
	blob(0, 11, 6, 7)
	blob(12, 11, 6, 7)

	-- Fold lines use the topbar color to separate the lobes.
	local function fold(x, y, rotation)
		create("Frame", {
			Position = UDim2.fromOffset(x, y),
			Size = UDim2.fromOffset(5, 1),
			Rotation = rotation,
			BackgroundColor3 = theme.Header,
			BorderSizePixel = 0,
			Parent = container,
		})
	end

	fold(1, 8, 25)
	fold(2, 12, -20)
	fold(12, 8, -25)
	fold(11, 12, 20)
end

--------------------------------------------------------------------------------
-- Components
--------------------------------------------------------------------------------

local KEYBIND_MENU_WIDTH = 168
local KEYBIND_ROW_HEIGHT = 24

-- Right-click menu that binds a key to a button or toggle. Each binding lives
-- on the window so key presses stay active while the window is hidden.
local function attachKeybind(ctx, instances, options)
	local theme = ctx.theme
	local key
	local listening = false
	local isOpen = false
	local popup
	local overlay
	local menuX
	local menuY
	local lastMenuToggle = -1
	local rebuildMenu

	local function refreshBadge()
		if options.OnUpdate then
			options.OnUpdate(key, listening)
		end
	end

	local function closeMenu()
		if not isOpen then
			return
		end
		isOpen = false
		listening = false
		ctx.setKeyListening(false)
		if overlay then
			overlay:Destroy()
			overlay = nil
		end
		if popup then
			popup:Destroy()
			popup = nil
		end
		ctx.unregisterPopup(closeMenu)
		refreshBadge()
	end

	local binding = {}
	binding.activate = function()
		if options.Activate then
			options.Activate()
		end
	end
	binding.clear = function()
		if key then
			ctx.removeKeybind(key, binding)
			key = nil
		end
		listening = false
		ctx.setKeyListening(false)
		refreshBadge()
		if isOpen then
			rebuildMenu()
		end
	end

	local function setKey(newKey)
		if key then
			ctx.removeKeybind(key, binding)
		end
		key = newKey
		if key then
			ctx.addKeybind(key, binding)
		end
		refreshBadge()
		if isOpen then
			rebuildMenu()
		end
	end

	binding.set = setKey
	binding.get = function()
		return key
	end

	rebuildMenu = function()
		if not isOpen then
			return
		end
		if popup then
			popup:Destroy()
		end

		local rows = 2
		if key then
			rows += 1
		end
		if listening then
			rows += 1
		end
		local height = 8 + rows * KEYBIND_ROW_HEIGHT + (rows - 1)

		local viewport = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
		local x = math.clamp(menuX, 4, math.max(4, viewport.X - KEYBIND_MENU_WIDTH - 4))
		local y = math.clamp(menuY, 4, math.max(4, viewport.Y - height - 4))

		popup = create("Frame", {
			Position = UDim2.fromOffset(x, y),
			Size = UDim2.fromOffset(KEYBIND_MENU_WIDTH, height),
			BackgroundColor3 = theme.Surface,
			BorderSizePixel = 0,
			ZIndex = 120,
			Parent = ctx.gui,
		})
		corner(popup, theme.CornerSmall)
		addPadding(popup, 4, 4, 4, 4)

		local layout = create("UIListLayout", {
			FillDirection = Enum.FillDirection.Vertical,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, 1),
		})
		layout.Parent = popup

		makeLabel(theme, {
			Text = listening and "Press a key..." or (key and ("Keybind: " .. key.Name) or "No keybind"),
			Size = UDim2.new(1, 0, 0, KEYBIND_ROW_HEIGHT),
			TextSize = 11,
			TextColor3 = listening and theme.Accent or theme.TextMuted,
			TextXAlignment = Enum.TextXAlignment.Left,
			Parent = popup,
		})

		local function row(text, color, callback)
			local button = create("TextButton", {
				Size = UDim2.new(1, 0, 0, KEYBIND_ROW_HEIGHT),
				BackgroundColor3 = theme.SurfaceAlt,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Text = "",
				AutoButtonColor = false,
				ZIndex = 121,
				Parent = popup,
			})
			local label = makeLabel(theme, {
				Text = text,
				Position = UDim2.fromOffset(8, 0),
				Size = UDim2.new(1, -12, 1, 0),
				TextSize = 12,
				TextColor3 = color,
				Parent = button,
			})
			button.MouseEnter:Connect(function()
				tween(button, { BackgroundTransparency = 0 }, 0.1):Play()
				label.TextColor3 = theme.Text
			end)
			button.MouseLeave:Connect(function()
				tween(button, { BackgroundTransparency = 1 }, 0.1):Play()
				label.TextColor3 = color
			end)
			button.Activated:Connect(callback)
		end

		row(listening and "Waiting for input..." or (key and "Change keybind..." or "Set keybind..."), theme.Text, function()
			if listening then
				return
			end
			listening = true
			ctx.setKeyListening(true)
			refreshBadge()
			rebuildMenu()
		end)

		if key then
			row("Clear keybind", theme.Danger, function()
				setKey(nil)
				closeMenu()
			end)
		end
		if listening then
			row("Cancel", theme.TextMuted, function()
				listening = false
				ctx.setKeyListening(false)
				refreshBadge()
				rebuildMenu()
			end)
		end
	end

	local function openMenu()
		local now = os.clock()
		if now - lastMenuToggle < 0.15 then
			return
		end
		lastMenuToggle = now

		if isOpen then
			closeMenu()
			return
		end
		ctx.closePopups()
		isOpen = true
		ctx.registerPopup(closeMenu)

		local mouse = UserInputService:GetMouseLocation()
		menuX = mouse.X + 4
		menuY = mouse.Y + 4

		overlay = create("TextButton", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Text = "",
			AutoButtonColor = false,
			ZIndex = 119,
			Parent = ctx.gui,
		})
		overlay.Activated:Connect(closeMenu)

		rebuildMenu()
	end

	for _, instance in ipairs(instances) do
		if instance.MouseButton2Click then
			instance.MouseButton2Click:Connect(openMenu)
		end
	end

	ctx.connect(UserInputService.InputBegan, function(input)
		if input.UserInputType ~= Enum.UserInputType.Keyboard then
			return
		end
		if isOpen and not listening and input.KeyCode == Enum.KeyCode.Escape then
			closeMenu()
			return
		end
		if not listening then
			return
		end
		if input.KeyCode == Enum.KeyCode.Escape then
			listening = false
			ctx.setKeyListening(false)
			refreshBadge()
			rebuildMenu()
			return
		end
		listening = false
		ctx.setKeyListening(false)
		if input.KeyCode == Enum.KeyCode.Backspace then
			setKey(nil)
		else
			setKey(input.KeyCode)
		end
		closeMenu()
	end)

	refreshBadge()
	return binding
end

local function buildToggle(ctx, parent, config)
	local theme = ctx.theme
	local value = config.Default == true
	local changed = newSignal()
	local keybindEnabled = config.Keybind == true

	local row = create("TextButton", {
		Size = UDim2.new(1, 0, 0, 24),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Text = "",
		AutoButtonColor = false,
		LayoutOrder = config.LayoutOrder or 0,
		Parent = parent,
	})

	local boxBorder = create("Frame", {
		Size = UDim2.fromOffset(18, 18),
		Position = UDim2.fromOffset(0, 3),
		BackgroundColor3 = theme.Border,
		BorderSizePixel = 0,
		Parent = row,
	})

	local box = create("Frame", {
		Position = UDim2.fromOffset(1, 1),
		Size = UDim2.new(1, -2, 1, -2),
		BackgroundColor3 = theme.SurfaceAlt,
		BorderSizePixel = 0,
		Parent = boxBorder,
	})

	makeLabel(theme, {
		Text = config.Text or "Toggle",
		Position = UDim2.fromOffset(28, 0),
		Size = keybindEnabled and UDim2.new(1, -78, 1, 0) or UDim2.new(1, -28, 1, 0),
		TextColor3 = theme.Text,
		Parent = row,
	})

	local keyBadge
	local keyText
	if keybindEnabled then
		keyBadge = create("TextButton", {
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, 0, 0, 0),
			Size = UDim2.fromOffset(46, 24),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Text = "",
			AutoButtonColor = false,
			Parent = row,
		})
		keyText = makeLabel(theme, {
			Text = "",
			Size = UDim2.fromScale(1, 1),
			TextSize = 11,
			TextColor3 = theme.TextDim,
			TextXAlignment = Enum.TextXAlignment.Right,
			TextTruncate = Enum.TextTruncate.AtEnd,
			Parent = keyBadge,
		})
	end

	local flag = ctx.registerFlag(config, value)

	local function render(animated)
		local info = TweenInfo.new(animated and 0.15 or 0, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		TweenService:Create(box, info, {
			BackgroundColor3 = value and theme.Accent or theme.SurfaceAlt,
		}):Play()
	end

	local function set(newValue)
		newValue = newValue == true
		if newValue == value then
			return
		end
		value = newValue
		render(true)
		if flag then
			ctx.setFlag(flag, value)
		end
		changed:Fire(value)
		if config.Callback then
			task.spawn(config.Callback, value)
		end
	end

	row.Activated:Connect(function()
		set(not value)
	end)
	if keyBadge then
		keyBadge.Activated:Connect(function()
			set(not value)
		end)
	end
	row.MouseEnter:Connect(function()
		if not value then
			tween(box, { BackgroundColor3 = theme.Track }, 0.12):Play()
		end
	end)
	row.MouseLeave:Connect(function()
		if not value then
			tween(box, { BackgroundColor3 = theme.SurfaceAlt }, 0.12):Play()
		end
	end)

	render(false)

	local keybind
	if keybindEnabled then
		keybind = attachKeybind(ctx, { row, keyBadge }, {
			Title = config.Text or "Toggle",
			Activate = function()
				set(not value)
			end,
			OnUpdate = function(key, listening)
				if listening then
					keyText.Text = "..."
					keyText.TextColor3 = theme.Accent
				elseif key then
					keyText.Text = key.Name
					keyText.TextColor3 = theme.Accent
				else
					keyText.Text = ""
					keyText.TextColor3 = theme.TextDim
				end
			end,
		})
	end

	local control = {
		Instance = row,
		Get = function()
			return value
		end,
		Changed = changed,
	}
	control.Set = function(selfOrValue, maybeValue)
		if selfOrValue == control then
			set(maybeValue)
		else
			set(selfOrValue)
		end
	end
	if keybind then
		control.SetKeybind = function(selfOrKey, maybeKey)
			if selfOrKey == control then
				keybind.set(maybeKey)
			else
				keybind.set(selfOrKey)
			end
		end
		control.GetKeybind = function()
			return keybind.get()
		end
		control.ClearKeybind = function()
			keybind.clear()
		end
	end
	return control
end

local function buildSlider(ctx, parent, config)
	local theme = ctx.theme
	local minValue = config.Min or 0
	local maxValue = config.Max or 100
	local step = config.Step
	local suffix = config.Suffix or ""
	local value = math.clamp(config.Default or minValue, minValue, maxValue)
	local changed = newSignal()

	local frame = create("Frame", {
		Size = UDim2.new(1, 0, 0, 48),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = config.LayoutOrder or 0,
		Parent = parent,
	})

	makeLabel(theme, {
		Text = config.Text or "Slider",
		Size = UDim2.new(1, -90, 0, 16),
		TextSize = 13,
		TextColor3 = theme.Text,
		Parent = frame,
	})

	local valueLabel = makeLabel(theme, {
		Text = "",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, 0, 0, 0),
		Size = UDim2.new(0, 90, 0, 16),
		TextSize = 12,
		TextColor3 = theme.TextMuted,
		TextXAlignment = Enum.TextXAlignment.Right,
		Parent = frame,
	})

	local track = create("Frame", {
		Position = UDim2.fromOffset(0, 29),
		Size = UDim2.new(1, 0, 0, 8),
		BackgroundColor3 = theme.Track,
		BorderSizePixel = 0,
		Parent = frame,
	})
	corner(track, theme.CornerSmall)

	local fill = create("Frame", {
		Size = UDim2.new(0, 0, 1, 0),
		BackgroundColor3 = theme.Accent,
		BorderSizePixel = 0,
		Parent = track,
	})
	corner(fill, theme.CornerSmall)

	local hitbox = create("TextButton", {
		Position = UDim2.fromOffset(0, 20),
		Size = UDim2.new(1, 0, 0, 26),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Text = "",
		AutoButtonColor = false,
		Parent = frame,
	})

	local flag = ctx.registerFlag(config, value)

	local function displayText()
		if config.Format then
			return config.Format(value)
		end
		return formatNumber(value) .. suffix
	end

	local function applyValue(newValue, silent)
		newValue = math.clamp(newValue, minValue, maxValue)
		if step and step > 0 then
			local steps = math.floor((newValue - minValue) / step + 0.5)
			newValue = minValue + steps * step
			newValue = math.floor(newValue * 1000 + 0.5) / 1000
		end
		if newValue == value and not silent then
			return
		end
		value = newValue
		local alpha = 0
		if maxValue ~= minValue then
			alpha = (value - minValue) / (maxValue - minValue)
		end
		fill.Size = UDim2.new(alpha, 0, 1, 0)
		valueLabel.Text = displayText()
		if flag then
			ctx.setFlag(flag, value)
		end
		if not silent then
			changed:Fire(value)
			if config.Callback then
				task.spawn(config.Callback, value)
			end
		end
	end

	local function setFromMouse()
		local mouseX = UserInputService:GetMouseLocation().X
		local alpha = (mouseX - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1)
		alpha = math.clamp(alpha, 0, 1)
		applyValue(minValue + (maxValue - minValue) * alpha)
	end

	local dragging = false
	hitbox.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			setFromMouse()
		end
	end)
	ctx.connect(UserInputService.InputChanged, function(input)
		if not dragging then
			return
		end
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			setFromMouse()
		end
	end)
	ctx.connect(UserInputService.InputEnded, function(input)
		if not dragging then
			return
		end
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end)
	hitbox.MouseEnter:Connect(function()
		tween(track, { BackgroundColor3 = theme.Border }, 0.12):Play()
	end)
	hitbox.MouseLeave:Connect(function()
		tween(track, { BackgroundColor3 = theme.Track }, 0.12):Play()
	end)

	-- Initial render without firing callbacks.
	local initialAlpha = 0
	if maxValue ~= minValue then
		initialAlpha = (value - minValue) / (maxValue - minValue)
	end
	fill.Size = UDim2.new(initialAlpha, 0, 1, 0)
	valueLabel.Text = displayText()

	local control = {
		Instance = frame,
		Get = function()
			return value
		end,
		Changed = changed,
	}
	control.Set = function(selfOrValue, maybeValue)
		if selfOrValue == control then
			applyValue(maybeValue)
		else
			applyValue(selfOrValue)
		end
	end
	return control
end

local function buildDropdown(ctx, parent, config)
	local theme = ctx.theme
	local options = config.Options or {}
	if #options == 0 then
		options = { "None" }
	end
	local value = config.Default or options[1]
	local changed = newSignal()

	local frame = create("Frame", {
		Size = UDim2.new(1, 0, 0, 52),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = config.LayoutOrder or 0,
		Parent = parent,
	})

	makeLabel(theme, {
		Text = config.Text or "Dropdown",
		Size = UDim2.new(1, 0, 0, 16),
		TextSize = 13,
		TextColor3 = theme.Text,
		Parent = frame,
	})

	local button = create("TextButton", {
		Position = UDim2.fromOffset(0, 22),
		Size = UDim2.new(1, 0, 0, 30),
		BackgroundColor3 = theme.SurfaceAlt,
		BorderSizePixel = 0,
		Text = "",
		AutoButtonColor = false,
		Parent = frame,
	})
	corner(button, theme.CornerSmall)

	local selectedLabel = makeLabel(theme, {
		Text = tostring(value),
		Position = UDim2.fromOffset(10, 0),
		Size = UDim2.new(1, -34, 1, 0),
		TextSize = 13,
		TextColor3 = theme.Text,
		Parent = button,
	})

	makeLabel(theme, {
		Text = "v",
		Font = theme.FontBold,
		TextSize = 9,
		TextColor3 = theme.TextMuted,
		TextXAlignment = Enum.TextXAlignment.Center,
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -10, 0.5, 0),
		Size = UDim2.fromOffset(10, 10),
		Parent = button,
	})

	local flag = ctx.registerFlag(config, value)
	local isOpen = false
	local popup
	local overlay

	local function closePopup()
		if not isOpen then
			return
		end
		isOpen = false
		if overlay then
			overlay:Destroy()
			overlay = nil
		end
		if popup then
			popup:Destroy()
			popup = nil
		end
		ctx.unregisterPopup(closePopup)
	end

	ctx.connect(UserInputService.InputBegan, function(input)
		if isOpen and input.KeyCode == Enum.KeyCode.Escape then
			closePopup()
		end
	end)

	local function setValue(newValue)
		if newValue == nil then
			return
		end
		value = newValue
		selectedLabel.Text = tostring(value)
		if flag then
			ctx.setFlag(flag, value)
		end
		changed:Fire(value)
		if config.Callback then
			task.spawn(config.Callback, value)
		end
	end

	local function openPopup()
		if isOpen then
			return
		end
		ctx.closePopups()
		isOpen = true
		ctx.registerPopup(closePopup)

		local optionHeight = 26
		local paddingSize = 4
		local contentHeight = #options * optionHeight + paddingSize * 2
		local height = math.min(contentHeight, 210)
		local viewport = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
		local anchor = button.AbsolutePosition
		local buttonSize = button.AbsoluteSize
		local x = math.clamp(anchor.X, 4, math.max(4, viewport.X - buttonSize.X - 4))
		local y = anchor.Y + buttonSize.Y + 4
		if y + height > viewport.Y - 4 then
			y = math.max(4, anchor.Y - height - 4)
		end

		popup = create("ScrollingFrame", {
			Position = UDim2.fromOffset(x, y),
			Size = UDim2.fromOffset(buttonSize.X, height),
			BackgroundColor3 = theme.Surface,
			BorderSizePixel = 0,
			ScrollBarThickness = 3,
			ScrollBarImageColor3 = theme.Border,
			CanvasSize = UDim2.new(0, 0, 0, contentHeight),
			ScrollingDirection = Enum.ScrollingDirection.Y,
			ClipsDescendants = true,
			Parent = ctx.gui,
			ZIndex = 100,
		})
		corner(popup, theme.CornerSmall)
		addPadding(popup, 4, 4, 4, 4)

		-- A full-screen invisible button under the popup closes it on any
		-- outside click, without relying on absolute mouse coordinates.
		overlay = create("TextButton", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Text = "",
			AutoButtonColor = false,
			ZIndex = 99,
			Parent = ctx.gui,
		})
		overlay.Activated:Connect(closePopup)

		local layout = create("UIListLayout", {
			FillDirection = Enum.FillDirection.Vertical,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, 1),
		})
		layout.Parent = popup

		for index, option in ipairs(options) do
			local isSelected = option == value
			local optionButton = create("TextButton", {
				Size = UDim2.new(1, -3, 0, optionHeight),
				BackgroundColor3 = theme.SurfaceAlt,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Text = "",
				AutoButtonColor = false,
				LayoutOrder = index,
				ZIndex = 101,
				Parent = popup,
			})
			local optionLabel = makeLabel(theme, {
				Text = tostring(option),
				Position = UDim2.fromOffset(8, 0),
				Size = UDim2.new(1, -16, 1, 0),
				TextSize = 12,
				TextColor3 = isSelected and theme.Accent or theme.TextMuted,
				Parent = optionButton,
			})
			optionButton.MouseEnter:Connect(function()
				tween(optionButton, { BackgroundTransparency = 0 }, 0.1):Play()
				optionLabel.TextColor3 = theme.Text
			end)
			optionButton.MouseLeave:Connect(function()
				tween(optionButton, { BackgroundTransparency = 1 }, 0.1):Play()
				optionLabel.TextColor3 = isSelected and theme.Accent or theme.TextMuted
			end)
			optionButton.Activated:Connect(function()
				setValue(option)
				closePopup()
			end)
		end

	end

	button.Activated:Connect(function()
		if isOpen then
			closePopup()
		else
			openPopup()
		end
	end)
	button.MouseEnter:Connect(function()
		tween(button, { BackgroundColor3 = theme.Surface }, 0.12):Play()
	end)
	button.MouseLeave:Connect(function()
		tween(button, { BackgroundColor3 = theme.SurfaceAlt }, 0.12):Play()
	end)

	local control = {
		Instance = frame,
		Get = function()
			return value
		end,
		Changed = changed,
	}
	control.Set = function(selfOrValue, maybeValue)
		if selfOrValue == control then
			setValue(maybeValue)
		else
			setValue(selfOrValue)
		end
	end
	return control
end

local function buildButton(ctx, parent, config)
	local theme = ctx.theme
	local keybindEnabled = config.Keybind == true
	local button = create("TextButton", {
		Size = UDim2.new(1, 0, 0, 32),
		BackgroundColor3 = theme.SurfaceAlt,
		BorderSizePixel = 0,
		Text = "",
		AutoButtonColor = false,
		LayoutOrder = config.LayoutOrder or 0,
		Parent = parent,
	})
	corner(button, theme.CornerSmall)

	local label = makeLabel(theme, {
		Text = config.Text or "Button",
		Size = keybindEnabled and UDim2.new(1, -40, 1, 0) or UDim2.fromScale(1, 1),
		TextSize = 13,
		TextColor3 = theme.Text,
		TextXAlignment = Enum.TextXAlignment.Center,
		Parent = button,
	})

	local keyBadge
	local keyText
	if keybindEnabled then
		keyBadge = create("TextButton", {
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -8, 0.5, 0),
			Size = UDim2.fromOffset(32, 20),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Text = "",
			AutoButtonColor = false,
			Parent = button,
		})
		keyText = makeLabel(theme, {
			Text = "",
			Size = UDim2.fromScale(1, 1),
			TextSize = 11,
			TextColor3 = theme.TextDim,
			TextXAlignment = Enum.TextXAlignment.Right,
			TextTruncate = Enum.TextTruncate.AtEnd,
			Parent = keyBadge,
		})
	end

	local function activate()
		if config.Callback then
			task.spawn(config.Callback)
		end
	end

	button.MouseEnter:Connect(function()
		tween(button, { BackgroundColor3 = theme.Surface }, 0.12):Play()
		label.TextColor3 = theme.Accent
	end)
	button.MouseLeave:Connect(function()
		tween(button, { BackgroundColor3 = theme.SurfaceAlt }, 0.12):Play()
		label.TextColor3 = theme.Text
	end)
	button.Activated:Connect(activate)
	if keyBadge then
		keyBadge.Activated:Connect(activate)
	end

	local keybind
	if keybindEnabled then
		keybind = attachKeybind(ctx, { button, keyBadge }, {
			Title = config.Text or "Button",
			Activate = activate,
			OnUpdate = function(key, listening)
				if listening then
					keyText.Text = "..."
					keyText.TextColor3 = theme.Accent
				elseif key then
					keyText.Text = key.Name
					keyText.TextColor3 = theme.Accent
				else
					keyText.Text = ""
					keyText.TextColor3 = theme.TextDim
				end
			end,
		})
	end

	local control = { Instance = button }
	if keybind then
		control.SetKeybind = function(selfOrKey, maybeKey)
			if selfOrKey == control then
				keybind.set(maybeKey)
			else
				keybind.set(selfOrKey)
			end
		end
		control.GetKeybind = function()
			return keybind.get()
		end
		control.ClearKeybind = function()
			keybind.clear()
		end
	end
	function control.SetText(selfOrText, maybeText)
		if selfOrText == control then
			label.Text = tostring(maybeText)
		else
			label.Text = tostring(selfOrText)
		end
	end
	return control
end

local function buildTextBox(ctx, parent, config)
	local theme = ctx.theme
	local changed = newSignal()
	local hasLabel = config.Text ~= nil
	local frame = create("Frame", {
		Size = UDim2.new(1, 0, 0, hasLabel and 52 or 30),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = config.LayoutOrder or 0,
		Parent = parent,
	})

	if hasLabel then
		makeLabel(theme, {
			Text = config.Text,
			Size = UDim2.new(1, 0, 0, 16),
			TextSize = 13,
			TextColor3 = theme.Text,
			Parent = frame,
		})
	end

	local box = create("TextBox", {
		Position = UDim2.fromOffset(0, hasLabel and 22 or 0),
		Size = UDim2.new(1, 0, 0, 30),
		BackgroundColor3 = theme.SurfaceAlt,
		BorderSizePixel = 0,
		Text = tostring(config.Default or ""),
		PlaceholderText = config.Placeholder or "Type here...",
		PlaceholderColor3 = theme.TextDim,
		TextColor3 = theme.Text,
		TextSize = 13,
		Font = theme.Font,
		TextXAlignment = Enum.TextXAlignment.Left,
		ClearTextOnFocus = false,
		Parent = frame,
	})
	corner(box, theme.CornerSmall)
	addPadding(box, 10, 10, 0, 0)

	local flag = ctx.registerFlag(config, tostring(config.Default or ""))

	local function commit()
		local text = box.Text
		if config.NumericOnly then
			local number = tonumber(text)
			if not number then
				box.Text = tostring(config.Default or "")
				return
			end
			text = tostring(number)
			box.Text = text
		end
		if flag then
			ctx.setFlag(flag, text)
		end
		changed:Fire(text)
		if config.Callback then
			task.spawn(config.Callback, text)
		end
	end

	box.Focused:Connect(function()
		tween(box, { BackgroundColor3 = theme.Surface }, 0.12):Play()
	end)
	box.FocusLost:Connect(function()
		tween(box, { BackgroundColor3 = theme.SurfaceAlt }, 0.12):Play()
		commit()
	end)

	local control = {
		Instance = box,
		Get = function()
			return box.Text
		end,
		Changed = changed,
	}
	control.Set = function(selfOrText, maybeText)
		if selfOrText == control then
			box.Text = tostring(maybeText or "")
		else
			box.Text = tostring(selfOrText or "")
		end
	end
	return control
end

local function buildKeybind(ctx, parent, config)
	local theme = ctx.theme
	local key = config.Default
	local listening = false
	local changed = newSignal()

	local row = create("Frame", {
		Size = UDim2.new(1, 0, 0, 24),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = config.LayoutOrder or 0,
		Parent = parent,
	})

	makeLabel(theme, {
		Text = config.Text or "Keybind",
		Size = UDim2.new(1, -130, 1, 0),
		TextSize = 13,
		TextColor3 = theme.Text,
		Parent = row,
	})

	local button = create("TextButton", {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, 0, 0, 0),
		Size = UDim2.fromOffset(120, 24),
		BackgroundColor3 = theme.SurfaceAlt,
		BorderSizePixel = 0,
		Text = "",
		AutoButtonColor = false,
		Parent = row,
	})
	corner(button, theme.CornerSmall)

	local keyLabel = makeLabel(theme, {
		Text = "",
		Size = UDim2.fromScale(1, 1),
		TextSize = 12,
		TextColor3 = theme.TextMuted,
		TextXAlignment = Enum.TextXAlignment.Center,
		Parent = button,
	})

	local flag = ctx.registerFlag(config, key and key.Name or "None")

	local function render()
		if listening then
			keyLabel.Text = "Press a key..."
			keyLabel.TextColor3 = theme.Accent
		else
			keyLabel.Text = key and key.Name or "None"
			keyLabel.TextColor3 = key and theme.Text or theme.TextDim
		end
	end

	local function setKey(newKey, silent)
		key = newKey
		render()
		if flag then
			ctx.setFlag(flag, key and key.Name or "None")
		end
		if not silent then
			changed:Fire(key)
			if config.Callback then
				task.spawn(config.Callback, key)
			end
		end
	end

	button.Activated:Connect(function()
		listening = true
		render()
	end)
	button.MouseEnter:Connect(function()
		tween(button, { BackgroundColor3 = theme.Surface }, 0.12):Play()
	end)
	button.MouseLeave:Connect(function()
		tween(button, { BackgroundColor3 = theme.SurfaceAlt }, 0.12):Play()
	end)

	ctx.connect(UserInputService.InputBegan, function(input)
		if not listening then
			return
		end
		if input.UserInputType ~= Enum.UserInputType.Keyboard then
			return
		end
		if input.KeyCode == Enum.KeyCode.Escape then
			listening = false
			render()
			return
		end
		listening = false
		if input.KeyCode == Enum.KeyCode.Backspace then
			setKey(nil)
		else
			setKey(input.KeyCode)
		end
	end)

	render()

	local control = {
		Instance = row,
		Get = function()
			return key
		end,
		Changed = changed,
	}
	control.Set = function(selfOrKey, maybeKey)
		if selfOrKey == control then
			setKey(maybeKey)
		else
			setKey(selfOrKey)
		end
	end
	return control
end

local function buildLabel(ctx, parent, config)
	local theme = ctx.theme
	local label = makeLabel(theme, {
		Text = config.Text or "",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		TextSize = config.TextSize or 12,
		TextColor3 = config.Color or theme.TextMuted,
		TextWrapped = true,
		TextYAlignment = Enum.TextYAlignment.Top,
		LayoutOrder = config.LayoutOrder or 0,
		Parent = parent,
	})
	local control = { Instance = label }
	function control.SetText(selfOrText, maybeText)
		if selfOrText == control then
			label.Text = tostring(maybeText)
		else
			label.Text = tostring(selfOrText)
		end
	end
	return control
end

local function buildDivider(ctx, parent, config)
	local theme = ctx.theme
	return {
		Instance = create("Frame", {
			Size = UDim2.new(1, 0, 0, 1),
			BackgroundColor3 = theme.Border,
			BackgroundTransparency = 0.35,
			BorderSizePixel = 0,
			LayoutOrder = config.LayoutOrder or 0,
			Parent = parent,
		}),
	}
end

local function buildSpacer(ctx, parent, config)
	return {
		Instance = create("Frame", {
			Size = UDim2.new(1, 0, 0, config.Height or 4),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			LayoutOrder = config.LayoutOrder or 0,
			Parent = parent,
		}),
	}
end

--------------------------------------------------------------------------------
-- Cards
--------------------------------------------------------------------------------

local Card = {}
Card.__index = Card

local function createCard(ctx, parent, title)
	local theme = ctx.theme
	local frame = create("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = theme.Surface,
		BorderSizePixel = 0,
		Parent = parent,
	})
	corner(frame, theme.Corner)

	local rootLayout = create("UIListLayout", {
		FillDirection = Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 0),
	})
	rootLayout.Parent = frame

	local header = create("Frame", {
		Size = UDim2.new(1, 0, 0, 30),
		BackgroundColor3 = theme.SurfaceAlt,
		BorderSizePixel = 0,
		LayoutOrder = 1,
		Parent = frame,
	})
	corner(header, theme.Corner)

	local headerLine = create("Frame", {
		Size = UDim2.new(1, 0, 0, 1),
		Position = UDim2.new(0, 0, 1, -1),
		BackgroundColor3 = theme.Accent,
		BackgroundTransparency = 0.35,
		BorderSizePixel = 0,
		Parent = header,
	})

	local titleLabel = makeLabel(theme, {
		Text = title or "Section",
		Position = UDim2.fromOffset(12, 0),
		Size = UDim2.new(1, -24, 1, 0),
		TextSize = 13,
		Font = theme.FontMedium,
		TextColor3 = theme.Text,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = header,
	})

	local body = create("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = 2,
		Parent = frame,
	})
	local bodyLayout = create("UIListLayout", {
		FillDirection = Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 10),
	})
	bodyLayout.Parent = body
	addPadding(body, 12, 12, 12, 12)

	return setmetatable({
		Instance = frame,
		Header = header,
		Body = body,
		TitleLabel = titleLabel,
		_ctx = ctx,
		_order = 0,
		_headerLine = headerLine,
	}, Card)
end

function Card:_build(builder, config)
	config = config or {}
	self._order += 1
	config.LayoutOrder = self._order
	return builder(self._ctx, self.Body, config)
end

function Card:Toggle(config)
	return self:_build(buildToggle, config)
end

function Card:Slider(config)
	return self:_build(buildSlider, config)
end

function Card:Dropdown(config)
	return self:_build(buildDropdown, config)
end

function Card:Button(config)
	return self:_build(buildButton, config)
end

function Card:TextBox(config)
	return self:_build(buildTextBox, config)
end

function Card:Keybind(config)
	return self:_build(buildKeybind, config)
end

function Card:Label(config)
	return self:_build(buildLabel, config)
end

function Card:Divider()
	return self:_build(buildDivider, {})
end

function Card:Space(height)
	return self:_build(buildSpacer, { Height = height })
end

function Card:SetTitle(title)
	self.TitleLabel.Text = tostring(title)
end

--------------------------------------------------------------------------------
-- Panels
--------------------------------------------------------------------------------

local Panel = {}
Panel.__index = Panel

local PANEL_HEADER_HEIGHT = 28

local function createPanel(ctx, parent, config, options)
	options = options or {}
	local theme = ctx.theme
	local floating = options.floating == true

	local function getScale()
		if options.scale then
			return options.scale
		end
		return ctx.getScale and ctx.getScale() or 1
	end

	local height = type(config.Height) == "number" and math.max(config.Height, 80) or (floating and 220 or 170)
	local width = type(config.Width) == "number" and math.max(config.Width, 120) or nil
	local position = options.position
	if position and typeof(position) == "UDim2" then
		position = Vector2.new(position.X.Offset, position.Y.Offset)
	end

	local frame = create("Frame", {
		Size = floating and UDim2.fromOffset(width or 280, height)
			or (width and UDim2.fromOffset(width, height) or UDim2.new(1, 0, 0, height)),
		Position = position and UDim2.fromOffset(position.X, position.Y) or nil,
		BackgroundColor3 = theme.Surface,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		LayoutOrder = floating and 0 or (config.LayoutOrder or 0),
		ZIndex = options.zIndex,
		Parent = parent,
	})
	corner(frame, theme.Corner)

	local draggable = options.draggable == true
	local closable = options.closable == true

	local header = create("Frame", {
		Size = UDim2.new(1, 0, 0, PANEL_HEADER_HEIGHT),
		BackgroundColor3 = theme.SurfaceAlt,
		BorderSizePixel = 0,
		Parent = frame,
	})
	corner(header, theme.Corner)

	create("Frame", {
		Size = UDim2.new(1, 0, 0, 1),
		Position = UDim2.new(0, 0, 1, -1),
		BackgroundColor3 = theme.Accent,
		BackgroundTransparency = 0.35,
		BorderSizePixel = 0,
		Parent = header,
	})

	local dragArea = create("TextButton", {
		Size = UDim2.new(1, closable and -28 or 0, 1, 0),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Text = "",
		AutoButtonColor = false,
		Parent = header,
	})
	local titleParent = dragArea

	local grip
	local gripLines = {}
	if draggable then
		grip = create("Frame", {
			Position = UDim2.fromOffset(9, 0),
			Size = UDim2.fromOffset(8, PANEL_HEADER_HEIGHT),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Parent = header,
		})
		for _, y in ipairs({ 11, 15 }) do
			gripLines[#gripLines + 1] = create("Frame", {
				Position = UDim2.fromOffset(0, y),
				Size = UDim2.fromOffset(8, 1),
				BackgroundColor3 = theme.TextDim,
				BorderSizePixel = 0,
				Parent = grip,
			})
		end
		dragArea.MouseEnter:Connect(function()
			for _, line in ipairs(gripLines) do
				tween(line, { BackgroundColor3 = theme.Accent }, 0.12):Play()
			end
		end)
		dragArea.MouseLeave:Connect(function()
			for _, line in ipairs(gripLines) do
				tween(line, { BackgroundColor3 = theme.TextDim }, 0.12):Play()
			end
		end)
	end

	local titleLabel = makeLabel(theme, {
		Text = config.Title or config.Text or "Panel",
		Position = UDim2.fromOffset(draggable and 22 or 10, 0),
		Size = UDim2.new(1, draggable and -24 or (closable and -34 or -20), 1, 0),
		TextSize = 12,
		Font = theme.FontMedium,
		TextColor3 = theme.Text,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = titleParent,
	})

	if closable then
		local closeButton = create("TextButton", {
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, 0, 0, 0),
			Size = UDim2.fromOffset(28, PANEL_HEADER_HEIGHT),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Text = "",
			AutoButtonColor = false,
			Parent = header,
		})
		local closeLabel = makeLabel(theme, {
			Text = "x",
			Size = UDim2.fromScale(1, 1),
			TextSize = 12,
			TextColor3 = theme.TextMuted,
			TextXAlignment = Enum.TextXAlignment.Center,
			Parent = closeButton,
		})
		closeButton.MouseEnter:Connect(function()
			closeLabel.TextColor3 = theme.Danger
		end)
		closeButton.MouseLeave:Connect(function()
			closeLabel.TextColor3 = theme.TextMuted
		end)
		closeButton.Activated:Connect(function()
			if options.OnClose then
				task.spawn(options.OnClose)
			else
				frame.Visible = false
			end
		end)
	end

	local body = create("ScrollingFrame", {
		Position = UDim2.fromOffset(0, PANEL_HEADER_HEIGHT),
		Size = UDim2.new(1, 0, 1, -PANEL_HEADER_HEIGHT),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ScrollBarThickness = 2,
		ScrollBarImageColor3 = theme.Border,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		Parent = frame,
	})
	local bodyLayout = create("UIListLayout", {
		FillDirection = Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 8),
	})
	bodyLayout.Parent = body
	addPadding(body, 10, 10, 8, 20)

	local panel = setmetatable({
		Instance = frame,
		Header = header,
		Body = body,
		TitleLabel = titleLabel,
		DragArea = dragArea,
		Grip = grip,
		_ctx = ctx,
		_order = 0,
		_config = config,
		_floating = floating,
		_draggable = draggable,
		_resetSize = frame.Size,
	}, Panel)

	if dragArea then
		local dragging = false
		local dragStart
		local startPosition

		dragArea.InputBegan:Connect(function(input)
			if not panel._draggable then
				return
			end
			if input.UserInputType == Enum.UserInputType.MouseButton1
				or input.UserInputType == Enum.UserInputType.Touch
			then
				dragging = true
				dragStart = UserInputService:GetMouseLocation()
				startPosition = Vector2.new(frame.Position.X.Offset, frame.Position.Y.Offset)
				if floating then
					frame.ZIndex = 30
				end
			end
		end)

		ctx.connect(UserInputService.InputChanged, function(input)
			if not dragging then
				return
			end
			if input.UserInputType ~= Enum.UserInputType.MouseMovement
				and input.UserInputType ~= Enum.UserInputType.Touch
			then
				return
			end
			local mouse = UserInputService:GetMouseLocation()
			local viewport = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
			local width = frame.AbsoluteSize.X
			local height = frame.AbsoluteSize.Y
			local x = math.clamp(startPosition.X + (mouse.X - dragStart.X), 0, math.max(0, viewport.X - width))
			local y = math.clamp(startPosition.Y + (mouse.Y - dragStart.Y), 0, math.max(0, viewport.Y - height))
			frame.Position = UDim2.fromOffset(x, y)
		end)

		ctx.connect(UserInputService.InputEnded, function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1
				or input.UserInputType == Enum.UserInputType.Touch
			then
				dragging = false
			end
		end)
	end

	-- Bottom-right arrow. Drag it to resize this panel independently.
	if config.Resizable ~= false then
		local grip = create("TextButton", {
			AnchorPoint = Vector2.new(1, 1),
			Position = UDim2.new(1, 0, 1, 0),
			Size = UDim2.fromOffset(18, 18),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Text = "",
			AutoButtonColor = false,
			Parent = frame,
		})

		local arrow = makeLabel(theme, {
			Text = ">",
			Size = UDim2.fromScale(1, 1),
			TextSize = 14,
			Font = theme.FontBold,
			Rotation = 45,
			TextColor3 = theme.TextDim,
			TextXAlignment = Enum.TextXAlignment.Center,
			TextYAlignment = Enum.TextYAlignment.Center,
			Parent = grip,
		})

		local resizing = false
		local startMouse
		local startSize

		grip.MouseEnter:Connect(function()
			tween(arrow, { TextColor3 = theme.Accent }, 0.12):Play()
		end)
		grip.MouseLeave:Connect(function()
			if not resizing then
				tween(arrow, { TextColor3 = theme.TextDim }, 0.12):Play()
			end
		end)

		grip.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1
				or input.UserInputType == Enum.UserInputType.Touch
			then
				resizing = true
				startMouse = UserInputService:GetMouseLocation()
				startSize = frame.AbsoluteSize
				arrow.TextColor3 = theme.Accent
			end
		end)

		ctx.connect(UserInputService.InputChanged, function(input)
			if not resizing then
				return
			end
			if input.UserInputType ~= Enum.UserInputType.MouseMovement
				and input.UserInputType ~= Enum.UserInputType.Touch
			then
				return
			end

			local scale = math.max(getScale(), 0.01)
			local viewport = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)

			local mouse = UserInputService:GetMouseLocation()
			local deltaX = (mouse.X - startMouse.X) / scale
			local deltaY = (mouse.Y - startMouse.Y) / scale

			local minWidth = config.MinWidth or 160
			local minHeight = config.MinHeight or 80
			local maxWidth
			if config.MaxWidth then
				maxWidth = config.MaxWidth
			elseif floating then
				maxWidth = viewport.X - 8
			else
				maxWidth = parent.AbsoluteSize.X / scale
			end
			local maxHeight = config.MaxHeight or (floating and (viewport.Y - 8) or 900)

			local width = math.clamp(startSize.X / scale + deltaX, minWidth, math.max(minWidth, maxWidth))
			local newHeight = math.clamp(startSize.Y / scale + deltaY, minHeight, maxHeight)
			frame.Size = UDim2.fromOffset(width, newHeight)

			if floating then
				local x = math.clamp(frame.Position.X.Offset, 0, math.max(0, viewport.X - width))
				local y = math.clamp(frame.Position.Y.Offset, 0, math.max(0, viewport.Y - newHeight))
				frame.Position = UDim2.fromOffset(x, y)
			end
		end)

		ctx.connect(UserInputService.InputEnded, function(input)
			if not resizing then
				return
			end
			if input.UserInputType == Enum.UserInputType.MouseButton1
				or input.UserInputType == Enum.UserInputType.Touch
			then
				resizing = false
				arrow.TextColor3 = theme.TextDim
			end
		end)
	end

	return panel
end

function Panel:_build(builder, config)
	config = config or {}
	if config.Keybind == nil then
		config.Keybind = true
	end
	self._order += 1
	config.LayoutOrder = self._order
	return builder(self._ctx, self.Body, config)
end

function Panel:Toggle(config)
	return self:_build(buildToggle, config)
end

function Panel:Slider(config)
	return self:_build(buildSlider, config)
end

function Panel:Dropdown(config)
	return self:_build(buildDropdown, config)
end

function Panel:Button(config)
	return self:_build(buildButton, config)
end

function Panel:TextBox(config)
	return self:_build(buildTextBox, config)
end

function Panel:Keybind(config)
	return self:_build(buildKeybind, config)
end

function Panel:Label(config)
	return self:_build(buildLabel, config)
end

function Panel:Divider()
	return self:_build(buildDivider, {})
end

function Panel:Space(height)
	return self:_build(buildSpacer, { Height = height })
end

function Panel:SetTitle(title)
	self.TitleLabel.Text = tostring(title)
end

function Panel:SetSize(width, height)
	local current = self.Instance.Size
	local x = width and UDim.new(0, math.max(width, 120)) or current.X
	local y = height and UDim.new(0, math.max(height, 80)) or current.Y
	self.Instance.Size = UDim2.new(x.Scale, x.Offset, y.Scale, y.Offset)
end

function Panel:ResetSize()
	if self._resetSize then
		self.Instance.Size = self._resetSize
	else
		self.Instance.Size = UDim2.new(1, 0, 0, math.max(self._config.Height or 170, 80))
	end
end

function Panel:SetPosition(x, y)
	if typeof(x) == "Vector2" then
		self.Instance.Position = UDim2.fromOffset(x.X, x.Y)
	elseif typeof(x) == "UDim2" then
		self.Instance.Position = x
	else
		self.Instance.Position = UDim2.fromOffset(x or 0, y or 0)
	end
end

function Panel:SetVisible(visible)
	self.Instance.Visible = visible ~= false
end

function Panel:IsVisible()
	return self.Instance.Visible
end

function Panel:SetDraggable(enabled)
	if not self._floating then
		return
	end
	self._draggable = enabled ~= false
	if self.Grip then
		self.Grip.Visible = self._draggable
	end
end

function Panel:IsDraggable()
	return self._draggable == true
end

function Panel:Destroy()
	if self.Instance then
		self.Instance:Destroy()
	end
end

--------------------------------------------------------------------------------
-- Tabs
--------------------------------------------------------------------------------

local Tab = {}
Tab.__index = Tab

function Tab:Card(config)
	if type(config) == "string" then
		config = { Title = config }
	end
	config = config or {}

	local column = config.Column
	if column ~= 1 and column ~= 2 then
		column = self._columnCounts[1] <= self._columnCounts[2] and 1 or 2
	end
	self._columnCounts[column] += 1
	return createCard(self._ctx, self._columns[column], config.Title or "Section")
end

function Tab:_ensurePanelArea()
	if self._panelArea then
		return self._panelArea
	end
	local area = create("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = 2,
		Parent = self._layout,
	})
	local layout = create("UIListLayout", {
		FillDirection = Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 10),
	})
	layout.Parent = area
	self._panelArea = area
	return area
end

-- A separate miniature panel with its own controls and a bottom-right
-- resize arrow. Pass Column = 1 or 2 to nest it inside a card column.
function Tab:Panel(config)
	if type(config) == "string" then
		config = { Title = config }
	end
	config = config or {}
	self._panelOrder += 1
	config.LayoutOrder = self._panelOrder

	local column = config.Column
	local parent
	if column == 1 or column == 2 then
		parent = self._columns[column]
		self._columnCounts[column] += 1
	else
		parent = self:_ensurePanelArea()
	end
	return createPanel(self._ctx, parent, config)
end

function Tab:GetName()
	return self.Name
end

-- Alias for people who prefer calling cards "sections".
Tab.Section = Tab.Card

--------------------------------------------------------------------------------
-- Window
--------------------------------------------------------------------------------

local Window = {}
Window.__index = Window

function Window:_closePopups()
	local pending = {}
	for closeFunction in pairs(self._popups) do
		table.insert(pending, closeFunction)
	end
	for _, closeFunction in ipairs(pending) do
		pcall(closeFunction)
	end
	self._popups = {}
end

function Window:_registerFlag(config, initial)
	if config.Flag == false then
		return nil
	end
	local key = config.Flag
	if key == nil then
		key = tostring(config.Text or config.Title or "flag")
		key = string.lower(key)
		key = key:gsub("[^%w]+", "_")
		key = key:gsub("^_+", "")
		key = key:gsub("_+$", "")
	end
	key = tostring(key)
	if key == "" then
		key = "flag"
	end

	local candidate = key
	local index = 2
	while self.Flags[candidate] ~= nil do
		candidate = key .. "_" .. index
		index += 1
	end
	self.Flags[candidate] = initial
	return candidate
end

function Window:_setFlag(key, value)
	self.Flags[key] = value
	local signal = self._flagSignals[key]
	if signal then
		signal:Fire(value)
	end
end

function Window:GetFlag(key)
	return self.Flags[key]
end

function Window:SetFlag(key, value)
	self:_setFlag(key, value)
end

function Window:OnFlagChanged(key, callback)
	local signal = self._flagSignals[key]
	if not signal then
		signal = newSignal()
		self._flagSignals[key] = signal
	end
	return signal:Connect(callback)
end

function Window:SelectTab(target)
	local tab = target
	if type(target) == "string" then
		for _, candidate in ipairs(self._tabs) do
			if candidate.Name == target then
				tab = candidate
				break
			end
		end
	end
	if not tab or tab.Window ~= self then
		return
	end

	self._activeTab = tab
	self:_closePopups()
	for _, candidate in ipairs(self._tabs) do
		local active = candidate == tab
		candidate.Content.Visible = active and not self._minimized
		candidate._tabFrame.BackgroundTransparency = active and 0 or 1
		candidate._underline.Visible = active
		candidate._label.TextColor3 = active and self.Theme.Text or self.Theme.TextMuted
	end
	tab.Content.CanvasPosition = Vector2.new(0, 0)

	if self._tabsOverflow and self._tabbar then
		local index = 1
		for position, candidate in ipairs(self._tabs) do
			if candidate == tab then
				index = position
				break
			end
		end
		local viewWidth = self._size.X
		local maxScroll = math.max(0, (#self._tabs * MIN_TAB_WIDTH) - viewWidth)
		local left = (index - 1) * MIN_TAB_WIDTH
		local right = left + MIN_TAB_WIDTH
		local current = self._tabbar.CanvasPosition.X
		if left < current then
			self._tabbar.CanvasPosition = Vector2.new(left, 0)
		elseif right > current + viewWidth then
			self._tabbar.CanvasPosition = Vector2.new(math.clamp(right - viewWidth, 0, maxScroll), 0)
		end
	end
end

function Window:GetActiveTab()
	return self._activeTab
end

function Window:_layoutTabs()
	local count = #self._tabs
	if count == 0 then
		return
	end

	local available = self._size and self._size.X or 0
	if available <= 0 then
		available = self._tabbar and self._tabbar.AbsoluteSize.X or MIN_TAB_WIDTH * count
	end

	-- Fill the row when the tabs fit. Once they stop fitting, keep every tab
	-- at a readable width and let the tab bar scroll horizontally.
	local fillWidth = available / count
	local overflowing = fillWidth < MIN_TAB_WIDTH
	self._tabsOverflow = overflowing

	if not overflowing then
		self._tabbar.CanvasPosition = Vector2.new(0, 0)
	end

	for _, candidate in ipairs(self._tabs) do
		if overflowing then
			candidate._tabFrame.Size = UDim2.fromOffset(MIN_TAB_WIDTH, TAB_HEIGHT)
		else
			candidate._tabFrame.Size = UDim2.new(1 / count, 0, 0, TAB_HEIGHT)
		end
	end
end

function Window:DetachedPanel(config)
	if type(config) == "string" then
		config = { Title = config }
	end
	config = config or {}

	local width = type(config.Width) == "number" and math.max(config.Width, 120) or 280
	local height = type(config.Height) == "number" and math.max(config.Height, 80) or 220

	local viewport = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
	local rootPosition = self._root.AbsolutePosition
	local rootSize = self._root.AbsoluteSize

	local position = config.Position
	if typeof(position) == "UDim2" then
		position = Vector2.new(position.X.Offset, position.Y.Offset)
	elseif typeof(position) ~= "Vector2" then
		position = nil
	end

	if not position then
		local x = rootPosition.X + rootSize.X + 12
		if x + width > viewport.X - 8 then
			x = rootPosition.X + 12
		end
		if x + width > viewport.X - 8 then
			x = math.max(8, viewport.X - width - 8)
		end
		local y = math.clamp(rootPosition.Y + 20, 8, math.max(8, viewport.Y - height - 8))
		position = Vector2.new(x, y)
	end

	position = Vector2.new(
		math.clamp(position.X, 0, math.max(0, viewport.X - width)),
		math.clamp(position.Y, 0, math.max(0, viewport.Y - height))
	)

	return createPanel(self._ctx, self._gui, config, {
		floating = true,
		draggable = config.Draggable ~= false,
		closable = config.Closable ~= false,
		scale = 1,
		position = position,
		zIndex = config.ZIndex or 8,
		OnClose = config.OnClose,
	})
end

Window.FloatingPanel = Window.DetachedPanel
Window.MiniPanel = Window.DetachedPanel

function Window:Tab(name)
	name = tostring(name or ("Tab " .. (#self._tabs + 1)))
	local tabIndex = #self._tabs + 1
	local theme = self.Theme

	local content = create("ScrollingFrame", {
		Name = "Tab_" .. name,
		Position = UDim2.new(0, 0, 0, CONTENT_OFFSET),
		Size = UDim2.new(1, 0, 1, -CONTENT_OFFSET),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 4,
		ScrollBarImageColor3 = theme.Border,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		Visible = false,
		Parent = self._root,
	})

	local layout = create("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Parent = content,
	})
	addPadding(layout, 12, 12, 10, 10)

	local layoutStack = create("UIListLayout", {
		FillDirection = Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 10),
	})
	layoutStack.Parent = layout

	local columns = create("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = 1,
		Parent = layout,
	})

	local columnsLayout = create("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 10),
		VerticalAlignment = Enum.VerticalAlignment.Top,
	})
	columnsLayout.Parent = columns

	local columnFrames = {}
	for index = 1, 2 do
		local column = create("Frame", {
			Size = UDim2.new(0.5, -6, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			LayoutOrder = index,
			Parent = columns,
		})
		local columnLayout = create("UIListLayout", {
			FillDirection = Enum.FillDirection.Vertical,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, 10),
		})
		columnLayout.Parent = column
		columnFrames[index] = column
	end

	local function updateCanvas()
		content.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteSize.Y)
	end
	self._ctx.connect(layout:GetPropertyChangedSignal("AbsoluteSize"), updateCanvas)
	task.defer(updateCanvas)

	local tabFrame = create("Frame", {
		Name = "TabButton",
		Size = UDim2.new(0, MIN_TAB_WIDTH, 0, TAB_HEIGHT),
		BackgroundColor3 = theme.Surface,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = tabIndex,
		Parent = self._tabbar,
	})
	corner(tabFrame, theme.CornerSmall)

	local button = create("TextButton", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Text = "",
		AutoButtonColor = false,
		Parent = tabFrame,
	})

	local label = makeLabel(theme, {
		Text = name,
		Size = UDim2.fromScale(1, 1),
		TextSize = 13,
		Font = theme.FontMedium,
		TextColor3 = theme.TextMuted,
		TextXAlignment = Enum.TextXAlignment.Center,
		Parent = button,
	})

	local underline = create("Frame", {
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 0, 1, -1),
		Size = UDim2.new(1, 0, 0, 2),
		BackgroundColor3 = theme.Accent,
		BorderSizePixel = 0,
		Visible = false,
		Parent = button,
	})

	local tab = setmetatable({
		Name = name,
		Window = self,
		Content = content,
		_columns = columnFrames,
		_columnCounts = { 0, 0 },
		_layout = layout,
		_panelArea = nil,
		_panelOrder = 0,
		_ctx = self._ctx,
		_tabFrame = tabFrame,
		_button = button,
		_label = label,
		_underline = underline,
	}, Tab)

	button.Activated:Connect(function()
		self:SelectTab(tab)
	end)
	button.MouseEnter:Connect(function()
		if self._activeTab ~= tab then
			label.TextColor3 = theme.Text
		end
	end)
	button.MouseLeave:Connect(function()
		if self._activeTab ~= tab then
			label.TextColor3 = theme.TextMuted
		end
	end)

	table.insert(self._tabs, tab)
	self:_layoutTabs()
	if #self._tabs == 1 then
		self:SelectTab(tab)
	end
	return tab
end

function Window:SetMinimized(minimized)
	minimized = minimized == true
	if minimized == self._minimized then
		return
	end
	self._minimized = minimized
	self._tabbar.Visible = not minimized
	self._tabbarLine.Visible = not minimized
	if minimized then
		self:_closePopups()
	end
	for _, tab in ipairs(self._tabs) do
		tab.Content.Visible = (not minimized) and tab == self._activeTab
	end
	tween(self._root, {
		Size = UDim2.fromOffset(self._size.X, minimized and MINIMIZED_HEIGHT or self._size.Y),
	}, 0.2):Play()
end

function Window:IsMinimized()
	return self._minimized
end

function Window:SetVisible(visible)
	visible = visible == true
	self._gui.Enabled = visible
	if not visible then
		self:_closePopups()
	end
end

function Window:IsVisible()
	return self._gui.Enabled
end

function Window:Notify(notification)
	notification = notification or {}
	local theme = self.Theme

	if not self._notificationHolder then
		local holder = create("Frame", {
			Name = "Notifications",
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -16, 0, GuiService:GetGuiInset().Y + 12),
			Size = UDim2.new(0, 300, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ZIndex = 10,
			Parent = self._gui,
		})
		local layout = create("UIListLayout", {
			FillDirection = Enum.FillDirection.Vertical,
			SortOrder = Enum.SortOrder.LayoutOrder,
			HorizontalAlignment = Enum.HorizontalAlignment.Right,
			Padding = UDim.new(0, 8),
		})
		layout.Parent = holder
		self._notificationHolder = holder
	end

	local duration = notification.Duration or 4
	local accent = notification.Color or theme.Accent
	local card = create("CanvasGroup", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = theme.Surface,
		BorderSizePixel = 0,
		GroupTransparency = 1,
		ZIndex = 11,
		Parent = self._notificationHolder,
	})
	corner(card, theme.Corner)
	addPadding(card, 14, 12, 12, 12)
	local layout = create("UIListLayout", {
		FillDirection = Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 3),
	})
	layout.Parent = card

	makeLabel(theme, {
		Text = notification.Title or "Notice",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		TextSize = 13,
		Font = theme.FontMedium,
		TextColor3 = accent,
		TextWrapped = true,
		LayoutOrder = 1,
		Parent = card,
	})
	if notification.Text then
		makeLabel(theme, {
			Text = notification.Text,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			TextSize = 12,
			TextColor3 = theme.TextMuted,
			TextWrapped = true,
			TextYAlignment = Enum.TextYAlignment.Top,
			LayoutOrder = 2,
			Parent = card,
		})
	end

	TweenService:Create(card, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		GroupTransparency = 0,
	}):Play()

	task.delay(duration, function()
		if not card.Parent then
			return
		end
		local fading = tween(card, { GroupTransparency = 1 }, 0.2)
		fading:Play()
		fading.Completed:Connect(function()
			card:Destroy()
		end)
	end)
end

function Window:Destroy()
	if self._destroyed then
		return
	end
	self._destroyed = true
	self:_closePopups()
	for _, connection in ipairs(self._connections) do
		pcall(function()
			connection:Disconnect()
		end)
	end
	table.clear(self._connections)
	if type(self._config.OnClose) == "function" then
		task.spawn(self._config.OnClose)
	end
	if self._gui then
		self._gui:Destroy()
	end
end

--------------------------------------------------------------------------------
-- Factory
--------------------------------------------------------------------------------

function SeroUi.CreateWindow(config)
	config = config or {}

	local theme = {}
	for key, value in pairs(DefaultTheme) do
		theme[key] = value
	end
	for key, value in pairs(config.Theme or {}) do
		theme[key] = value
	end

	local size = config.Size or Vector2.new(DEFAULT_WIDTH, DEFAULT_HEIGHT)
	if typeof(size) == "UDim2" then
		size = Vector2.new(size.X.Offset, size.Y.Offset)
	elseif typeof(size) ~= "Vector2" then
		size = Vector2.new(DEFAULT_WIDTH, DEFAULT_HEIGHT)
	end
	size = Vector2.new(math.max(size.X, 320), math.max(size.Y, 220))

	local camera = workspace.CurrentCamera
	local function getViewport()
		return (camera and camera.ViewportSize) or Vector2.new(1280, 720)
	end

	local function computeScale()
		if config.Scale == false then
			return 1
		end
		if type(config.Scale) == "number" then
			return config.Scale
		end
		local viewport = getViewport()
		return math.clamp(math.min(viewport.X / 1000, viewport.Y / 680), 0.7, 1)
	end

	local self = setmetatable({
		Flags = {},
		Theme = theme,
		_tabs = {},
		_popups = {},
		_connections = {},
		_flagSignals = {},
		_keybinds = {},
		_keybindListening = false,
		_destroyed = false,
		_minimized = false,
		_size = size,
		_config = config,
	}, Window)

	local initialScale = computeScale()
	local viewport = getViewport()
	local renderedWidth = size.X * initialScale
	local renderedHeight = size.Y * initialScale

	local screenGui = create("ScreenGui", {
		Name = "SeroUi",
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		DisplayOrder = config.DisplayOrder or 50,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		Parent = PlayerGui,
	})

	local root = create("Frame", {
		Name = "Window",
		AnchorPoint = Vector2.new(0, 0),
		Position = UDim2.fromOffset(
			math.max(0, (viewport.X - renderedWidth) / 2),
			math.max(0, (viewport.Y - renderedHeight) / 2)
		),
		Size = UDim2.fromOffset(size.X, size.Y),
		BackgroundColor3 = theme.Background,
		BorderSizePixel = 0,
		Parent = screenGui,
	})
	corner(root, theme.Corner)
	local uiScale = create("UIScale", {
		Scale = initialScale,
		Parent = root,
	})

	local ctx = {
		theme = theme,
		gui = screenGui,
		registerFlag = function(flagConfig, initial)
			return self:_registerFlag(flagConfig, initial)
		end,
		setFlag = function(key, value)
			self:_setFlag(key, value)
		end,
		registerPopup = function(closeFunction)
			self._popups[closeFunction] = true
		end,
		unregisterPopup = function(closeFunction)
			self._popups[closeFunction] = nil
		end,
		closePopups = function()
			self:_closePopups()
		end,
		connect = function(signal, callback)
			local connection = signal:Connect(callback)
			table.insert(self._connections, connection)
			return connection
		end,
		getScale = function()
			return uiScale.Scale
		end,
		addKeybind = function(key, binding)
			local existing = self._keybinds[key]
			if existing and existing ~= binding and existing.clear then
				existing.clear()
			end
			self._keybinds[key] = binding
		end,
		removeKeybind = function(key, binding)
			if key and self._keybinds[key] == binding then
				self._keybinds[key] = nil
			end
		end,
		setKeyListening = function(value)
			self._keybindListening = value == true
		end,
	}

	self._ctx = ctx
	self._gui = screenGui
	self._root = root

	ctx.connect(UserInputService.InputBegan, function(input)
		if input.UserInputType ~= Enum.UserInputType.Keyboard or self._keybindListening then
			return
		end
		if UserInputService:GetFocusedTextBox() then
			return
		end
		local binding = self._keybinds[input.KeyCode]
		if binding then
			binding.activate()
		end
	end)

	local topbar = create("Frame", {
		Name = "Topbar",
		Size = UDim2.new(1, 0, 0, TOPBAR_HEIGHT),
		BackgroundColor3 = theme.Header,
		BorderSizePixel = 0,
		Parent = root,
	})
	corner(topbar, theme.Corner)
	create("Frame", {
		Size = UDim2.new(1, 0, 0, 1),
		Position = UDim2.new(0, 0, 1, -1),
		BackgroundColor3 = theme.Border,
		BorderSizePixel = 0,
		Parent = topbar,
	})

	local dragArea = create("TextButton", {
		Size = UDim2.new(1, -74, 1, 0),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Text = "",
		AutoButtonColor = false,
		Parent = topbar,
	})

	createBrainIcon(theme, dragArea)

	makeLabel(theme, {
		Text = config.Title or "SeroUi",
		Position = UDim2.fromOffset(42, 0),
		Size = UDim2.new(0, 260, 1, 0),
		TextSize = 13,
		Font = theme.FontMedium,
		TextColor3 = theme.Text,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = dragArea,
	})

	local function makeControlButton(text, xOffset, callback)
		local button = create("TextButton", {
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(1, xOffset, 0.5, 0),
			Size = UDim2.fromOffset(24, 24),
			BackgroundColor3 = theme.Surface,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Text = text,
			Font = theme.FontMedium,
			TextSize = 13,
			TextColor3 = theme.TextMuted,
			AutoButtonColor = false,
			Parent = topbar,
		})
		corner(button, theme.CornerSmall)
		button.MouseEnter:Connect(function()
			tween(button, { BackgroundTransparency = 0 }, 0.12):Play()
			button.TextColor3 = theme.Text
		end)
		button.MouseLeave:Connect(function()
			tween(button, { BackgroundTransparency = 1 }, 0.12):Play()
			button.TextColor3 = theme.TextMuted
		end)
		button.Activated:Connect(callback)
		return button
	end

	makeControlButton("-", -62, function()
		self:SetMinimized(not self._minimized)
	end)
	makeControlButton("x", -34, function()
		self:Destroy()
	end)

	local tabbar = create("ScrollingFrame", {
		Name = "Tabbar",
		Position = UDim2.new(0, 0, 0, TOPBAR_HEIGHT),
		Size = UDim2.new(1, 0, 0, TABBAR_HEIGHT),
		BackgroundColor3 = theme.Header,
		BorderSizePixel = 0,
		ScrollBarThickness = 2,
		ScrollBarImageColor3 = theme.Border,
		ScrollBarImageTransparency = 0.1,
		ScrollingDirection = Enum.ScrollingDirection.X,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.X,
		ClipsDescendants = true,
		Parent = root,
	})
	local tabLayout = create("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 0),
		VerticalAlignment = Enum.VerticalAlignment.Center,
	})
	tabLayout.Parent = tabbar
	addPadding(tabbar, 0, 0, 0, 0)

	local tabbarLine = create("Frame", {
		Position = UDim2.new(0, 0, 0, CONTENT_OFFSET),
		Size = UDim2.new(1, 0, 0, 1),
		BackgroundColor3 = theme.Border,
		BorderSizePixel = 0,
		Parent = root,
	})

	self._tabbar = tabbar
	self._tabbarLine = tabbarLine

	ctx.connect(tabbar:GetPropertyChangedSignal("AbsoluteSize"), function()
		self:_layoutTabs()
	end)

	-- Mouse wheel scrolls the tab row when it overflows its width.
	ctx.connect(UserInputService.InputChanged, function(input)
		if input.UserInputType ~= Enum.UserInputType.MouseWheel or not self._tabsOverflow then
			return
		end
		local mouse = UserInputService:GetMouseLocation()
		local origin = tabbar.AbsolutePosition
		local extent = tabbar.AbsoluteSize
		if mouse.X < origin.X or mouse.X > origin.X + extent.X or mouse.Y < origin.Y or mouse.Y > origin.Y + extent.Y then
			return
		end
		local maxScroll = math.max(0, (#self._tabs * MIN_TAB_WIDTH) - self._size.X)
		local nextX = math.clamp(tabbar.CanvasPosition.X - input.Position.Z * 50, 0, maxScroll)
		tabbar.CanvasPosition = Vector2.new(nextX, 0)
	end)

	local dragging = false
	local dragStart
	local startX, startY

	local function clampPosition(x, y)
		local currentViewport = getViewport()
		local width = size.X * uiScale.Scale
		local height = (self._minimized and MINIMIZED_HEIGHT or size.Y) * uiScale.Scale
		return math.clamp(x, 0, math.max(0, currentViewport.X - width)),
			math.clamp(y, 0, math.max(0, currentViewport.Y - height))
	end

	dragArea.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch
		then
			self:_closePopups()
			dragging = true
			dragStart = input.Position
			startX = root.Position.X.Offset
			startY = root.Position.Y.Offset
		end
	end)
	ctx.connect(UserInputService.InputEnded, function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch
		then
			dragging = false
		end
	end)
	ctx.connect(UserInputService.InputChanged, function(input)
		if not dragging then
			return
		end
		if input.UserInputType == Enum.UserInputType.MouseMovement
			or input.UserInputType == Enum.UserInputType.Touch
		then
			local delta = input.Position - dragStart
			local x, y = clampPosition(startX + delta.X, startY + delta.Y)
			root.Position = UDim2.fromOffset(x, y)
		end
	end)

	if camera then
		ctx.connect(camera:GetPropertyChangedSignal("ViewportSize"), function()
			uiScale.Scale = computeScale()
			local currentViewport = getViewport()
			local width = size.X * uiScale.Scale
			local height = (self._minimized and MINIMIZED_HEIGHT or size.Y) * uiScale.Scale
			root.Position = UDim2.fromOffset(
				math.clamp(root.Position.X.Offset, 0, math.max(0, currentViewport.X - width)),
				math.clamp(root.Position.Y.Offset, 0, math.max(0, currentViewport.Y - height))
			)
		end)
	end

	if config.ToggleKey then
		ctx.connect(UserInputService.InputBegan, function(input)
			if UserInputService:GetFocusedTextBox() then
				return
			end
			if input.KeyCode == config.ToggleKey then
				self:SetVisible(not self:IsVisible())
			end
		end)
	end

	return self
end

return SeroUi
