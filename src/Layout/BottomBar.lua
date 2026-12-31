-- KurooUI V3 | Layout/BottomBar.lua
-- Tactile 3D Embossed Frosted Glass Capsule (pure icon-only, zero text/tooltips, raised/pressed bevel buttons)

local BottomBar = {}
BottomBar.__index = BottomBar

local CRIMSON_TOP = Color3.fromHex("#6E1726")
local CRIMSON_BOTTOM = Color3.fromHex("#1F060B")
local CRIMSON_HOVER_TOP = Color3.fromHex("#8A1D30")

function BottomBar.new(window, callbacks)
	callbacks = callbacks or {}
	local util = window.Utility
	local theme = window.Theme
	local anim = window.Animator
	local icons = window.Icons
	local signals = window.Signals

	local self = setmetatable({
		Window = window,
		Buttons = {},
		_buttonMeta = {},
	}, BottomBar)

	-- Outer wrapper holds floating shadow + raised 3D glass capsule cleanly (no UIListLayout conflict!)
	local container = util.Create("Frame", {
		Name = "BottomUtilityBar",
		AutomaticSize = Enum.AutomaticSize.X,
		Size = UDim2.new(0, 0, 0, 50),
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -14),
		BackgroundTransparency = 1,
		Parent = window.Root,
	})

	-- Floating Drop Shadow behind the capsule
	local shadow = util.AddDockShadow(container, 14)
	shadow.ZIndex = 0

	-- Raised 3D Glass Capsule Surface
	local glassBar = util.Create("Frame", {
		Name = "GlassCapsule",
		AutomaticSize = Enum.AutomaticSize.X,
		Size = UDim2.new(0, 0, 1, 0),
		BackgroundTransparency = theme:Get("GlassTransparency"),
		BorderSizePixel = 0,
		ZIndex = 2,
		Parent = container,
	})
	util.AddCorner(glassBar, 14)
	util.AddPadding(glassBar, 7, 9, 7, 9)

	local barBevel = util.AddGlassBevel(glassBar, {
		TopColor = theme:Get("SurfaceTop"),
		BottomColor = theme:Get("SurfaceBottom"),
		LightColor = theme:Get("BorderSubtle"),
		State = "raised",
		Thickness = 1.3,
		SkipInnerStrips = true, -- keep UIListLayout purely on the 4 icon buttons
	})

	util.Create("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 8),
		Parent = glassBar,
	})

	theme:OnChanged(function(_, pal)
		barBevel:SetGradient(pal.SurfaceTop, pal.SurfaceBottom)
		barBevel:SetState("raised", pal.BorderSubtle)
	end)

	local function createIconButton(order, id, iconName, isDanger, onClick)
		local btn = util.Create("TextButton", {
			Name = "Btn_" .. id,
			LayoutOrder = order,
			AutoButtonColor = false,
			Size = UDim2.fromOffset(36, 36),
			BackgroundTransparency = isDanger and 0.10 or 0.14,
			Text = "",
			ClipsDescendants = true,
			ZIndex = 3,
			Parent = glassBar,
		})
		util.AddCorner(btn, 9)

		local btnBevel = util.AddGlassBevel(btn, {
			TopColor = isDanger and CRIMSON_TOP or theme:Get("CardTop"),
			BottomColor = isDanger and CRIMSON_BOTTOM or theme:Get("CardBottom"),
			LightColor = isDanger and theme:Get("Danger") or theme:Get("BorderSubtle"),
			State = "raised",
			Thickness = 1.15,
			ZIndex = 6,
		})

		local iconColor = isDanger and theme:Get("Danger") or theme:Get("TextPrimary")
		local iconObj = icons:Create(btn, iconName, 17, iconColor)
		iconObj.AnchorPoint = Vector2.new(0.5, 0.5)
		iconObj.Position = UDim2.new(0.5, 0, 0.5, 0)
		iconObj.ZIndex = 4

		local meta = { Button = btn, Bevel = btnBevel, Icon = iconObj, IsDanger = isDanger, Active = false }
		self._buttonMeta[id] = meta

		signals:Connect(btn.MouseEnter, function()
			if not meta.Active then
				btnBevel:SetGradient(isDanger and CRIMSON_HOVER_TOP or theme:Get("SurfaceHover"), isDanger and CRIMSON_BOTTOM or theme:Get("CardBottom"))
				anim:Tween(btn, { BackgroundTransparency = 0.04 }, "Hover")
				if not isDanger then
					icons:SetColor(iconObj, theme:Get("AccentSoft"), anim)
				end
			end
		end)

		signals:Connect(btn.MouseLeave, function()
			if not meta.Active then
				btnBevel:SetGradient(isDanger and CRIMSON_TOP or theme:Get("CardTop"), isDanger and CRIMSON_BOTTOM or theme:Get("CardBottom"))
				btnBevel:SetState("raised", isDanger and theme:Get("Danger") or theme:Get("BorderSubtle"))
				anim:Tween(btn, { BackgroundTransparency = isDanger and 0.10 or 0.14 }, "Hover")
				icons:SetColor(iconObj, isDanger and theme:Get("Danger") or theme:Get("TextPrimary"), anim)
			end
		end)

		signals:Connect(btn.MouseButton1Down, function()
			if not meta.Active then
				btnBevel:SetState("pressed", isDanger and theme:Get("Danger") or theme:Get("AccentSoft"))
			end
		end)

		signals:Connect(btn.MouseButton1Up, function()
			if not meta.Active then
				btnBevel:SetState("raised", isDanger and theme:Get("Danger") or theme:Get("BorderSubtle"))
			end
		end)

		signals:Connect(btn.MouseButton1Click, function()
			if window.Sound then
				window.Sound:Play("Click")
			end
			if type(onClick) == "function" then
				onClick()
			end
		end)

		theme:OnChanged(function(_, pal)
			if meta.Active then
				btnBevel:SetGradient(pal.AccentTop, pal.AccentBottom)
				btnBevel:SetState("pressed", pal.AccentSoft)
				icons:SetColor(iconObj, pal.TextOnAccent, anim)
			else
				btnBevel:SetGradient(isDanger and CRIMSON_TOP or pal.CardTop, isDanger and CRIMSON_BOTTOM or pal.CardBottom)
				btnBevel:SetState("raised", isDanger and pal.Danger or pal.BorderSubtle)
				icons:SetColor(iconObj, isDanger and pal.Danger or pal.TextPrimary, anim)
			end
		end)

		self.Buttons[id] = btn
		return btn
	end

	createIconButton(1, "Settings", "settings", false, callbacks.OnSettings)
	createIconButton(2, "Theme", "palette", false, callbacks.OnTheme)
	createIconButton(3, "Search", "search", false, callbacks.OnSearch)
	createIconButton(4, "Hide", "eye-off", true, callbacks.OnHide)

	self.Container = container
	self.GlassBar = glassBar
	return self
end

function BottomBar:SetActive(id, isActive)
	local meta = self._buttonMeta[id]
	if not meta or meta.IsDanger then
		return
	end
	meta.Active = isActive == true
	local theme = self.Window.Theme
	local anim = self.Window.Animator
	local icons = self.Window.Icons

	if meta.Active then
		-- Active button sinks in (inverted pressed 3D glass bevel!)
		meta.Bevel:SetGradient(theme:Get("AccentTop"), theme:Get("AccentBottom"))
		meta.Bevel:SetState("pressed", theme:Get("AccentSoft"))
		anim:Tween(meta.Button, { BackgroundTransparency = 0.04 }, "Hover")
		icons:SetColor(meta.Icon, theme:Get("TextOnAccent"), anim)
	else
		meta.Bevel:SetGradient(theme:Get("CardTop"), theme:Get("CardBottom"))
		meta.Bevel:SetState("raised", theme:Get("BorderSubtle"))
		anim:Tween(meta.Button, { BackgroundTransparency = 0.14 }, "Hover")
		icons:SetColor(meta.Icon, theme:Get("TextPrimary"), anim)
	end
end

return BottomBar
