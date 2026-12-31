-- KurooUI V3 | Layout/MobileToggle.lua
-- Draggable floating icon button for Mobile (and PC when UI is hidden)

local MobileToggle = {}
MobileToggle.__index = MobileToggle

function MobileToggle.new(window, config)
	config = config or {}
	local util = window.Utility
	local theme = window.Theme
	local anim = window.Animator
	local icons = window.Icons
	local signals = window.Signals

	local self = setmetatable({
		Window = window,
		Enabled = config.Enabled ~= false,
	}, MobileToggle)

	local btn = util.Create("Frame", {
		Name = "FloatingToggle",
		Size = UDim2.fromOffset(44, 44),
		Position = UDim2.new(0, 16, 0, 56),
		BackgroundColor3 = theme:Get("SurfacePrimary"),
		BackgroundTransparency = 0.10,
		Visible = false, -- shown automatically when UI is hidden
		ZIndex = 50,
		Parent = window.ScreenGui,
	})
	util.AddCorner(btn, 12)
	local stroke = util.AddStroke(btn, theme:Get("Accent"), 1.5, 0.35)
	util.AddGlassSheen(btn, 135)

	local iconObj = icons:Create(btn, config.Icon or "menu", 20, theme:Get("AccentSoft"))
	iconObj.AnchorPoint = Vector2.new(0.5, 0.5)
	iconObj.Position = UDim2.new(0.5, 0, 0.5, 0)
	iconObj.ZIndex = 51

	theme:Bind(btn, "BackgroundColor3", "SurfacePrimary")
	theme:Bind(stroke, "Color", "Accent")
	theme:OnChanged(function(_, pal)
		icons:SetColor(iconObj, pal.AccentSoft, anim)
	end)

	util.MakeDraggable(btn, btn, signals, function()
		window:Toggle()
	end)

	self.Button = btn
	return self
end

function MobileToggle:SetVisible(isVisible)
	if not self.Enabled then
		self.Button.Visible = false
		return
	end
	self.Button.Visible = isVisible
end

return MobileToggle
