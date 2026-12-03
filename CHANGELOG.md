# Changelog

All notable changes to SeroUi are documented here.

The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and the project uses [Semantic Versioning](https://semver.org/).

## [Unreleased]

### Added

- Mini panels via `tab:Panel` with their own toggles, sliders, text boxes, dropdowns, buttons, keybinds, labels, dividers, and spacers
- Bottom-right resize arrow on panels, with scrollable panel bodies and optional column nesting
- Right-click keybind menu for panel toggles and buttons, plus `SetKeybind`, `GetKeybind`, and `ClearKeybind`
- Bound keys appear on the control and stay active while the window is hidden
- Detached panels via `window:DetachedPanel` that float outside the window, stay visible when the window is minimized, and can be dragged, closed, and resized
- Detached panel header drag with a two-line grip, click-to-front ordering, and `SetDraggable`/`IsDraggable`

### Changed

- Installation is now loadstring-first: `loadstring(game:HttpGet("https://raw.githubusercontent.com/mercurezz/SeroUi/main/SeroUi.lua"))()`
- Moved the library to the repository root as a single `SeroUi.lua` file
- Removed the Rojo project file and Rojo-specific setup
- Toggles are now square checkboxes filled with the accent color, with no check mark
- Square corners across the window, cards, tabs, inputs, and sliders
- New default neon-teal accent on a dark-grey palette
- Equal-width tab bar with an accent underline that scrolls horizontally when tabs overflow
- Smaller default window (780x600) and tighter card spacing
- Removed the `Subtitle` option and all rendered version text
- Restored `SeroUi.Version` as a non-rendered API value for script compatibility

## [1.0.0] - 2026-12-03

### Added

- Draggable window with minimize and close controls
- Automatic viewport scaling and optional toggle key
- Tabs with animated underline and horizontal scrolling
- Two-column card layout with automatic balancing and manual column pinning
- Toggle, slider, dropdown, text box, button, keybind, label, divider, and spacer components
- Floating dropdown layer with viewport clamping, scrolling, and outside-click dismissal
- Stacking toast notifications with fade in and fade out
- Automatic `Flags` registry and `OnFlagChanged` signals
- Per-window theme overrides
- Programmatic brain mark in the title bar
- Example script covering every component
- Getting started, API reference, theming, and examples documentation
- Editor config, StyLua config, issue templates, and PR template
