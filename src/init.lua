-- KurooUI V3 | init.lua
-- Entry point when required as a module tree (also bundled by tools/build.ps1 into dist/KurooUI_V3.lua)

local Core = script:WaitForChild("Core")
local Layout = script:WaitForChild("Layout")
local Components = script:WaitForChild("Components")
local Systems = script:WaitForChild("Systems")

local Deps = {
	Signals = require(Core:WaitForChild("Signals")),
	Utility = require(Core:WaitForChild("Utility")),
	Animator = require(Core:WaitForChild("Animator")),
	Theme = require(Core:WaitForChild("Theme")),
	Icons = require(Core:WaitForChild("Icons")),
	Sound = require(Core:WaitForChild("Sound")),
	CMatrix = require(Core:WaitForChild("CMatrix")),
	NewYearFX = require(Core:WaitForChild("NewYearFX")),
	Window = require(Layout:WaitForChild("Window")),
	Tab = require(Layout:WaitForChild("Tab")),
	Section = require(Layout:WaitForChild("Section")),
	BottomBar = require(Layout:WaitForChild("BottomBar")),
	MobileToggle = require(Layout:WaitForChild("MobileToggle")),
	Components = {
		Button = require(Components:WaitForChild("Button")),
		Toggle = require(Components:WaitForChild("Toggle")),
		Slider = require(Components:WaitForChild("Slider")),
		Dropdown = require(Components:WaitForChild("Dropdown")),
		Input = require(Components:WaitForChild("Input")),
		Keybind = require(Components:WaitForChild("Keybind")),
		ColorPicker = require(Components:WaitForChild("ColorPicker")),
		Paragraph = require(Components:WaitForChild("Paragraph")),
		Divider = require(Components:WaitForChild("Divider")),
		IconGrid = require(Components:WaitForChild("IconGrid")),
	},
	Systems = {
		Notification = require(Systems:WaitForChild("Notification")),
		Watermark = require(Systems:WaitForChild("Watermark")),
		ConfigManager = require(Systems:WaitForChild("ConfigManager")),
		SearchPanel = require(Systems:WaitForChild("SearchPanel")),
		SettingsPanel = require(Systems:WaitForChild("SettingsPanel")),
	},
}

local KurooUI = {
	Version = "3.0.0",
	ActiveWindow = nil,
}

function KurooUI:CreateWindow(config)
	local win = Deps.Window.new(Deps, config)
	self.ActiveWindow = win
	return win
end

function KurooUI:Notify(config)
	if self.ActiveWindow then
		return self.ActiveWindow:Notify(config)
	end
	return nil
end

return KurooUI
