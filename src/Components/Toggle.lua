-- KurooUI V3 | Components/Toggle.lua
-- Smooth animated ON/OFF switch with Flag & Config support

local Toggle = {}
Toggle.__index = Toggle

function Toggle.new(section, config)
	config = config or {}
	local window = section.Window
	local util = window.Utility
	local theme = section:GetTheme()
	local anim = window.Animator
	local signals = window.Signals

	local self = setmetatable({
		Section = section,
		Window = window,
		Type = "Toggle",
		Title = config.Title or "Toggle",
		Description = config.Description,
		Flag = config.Flag,
		Default = config.Default == true,
		Value = config.Default == true,
		Callback = config.Callback or function() end,
	}, Toggle)

	local hasDesc = type(self.Description) == "string" and #self.Description > 0

	local card = util.Create("TextButton", {
		Name = "Toggle_" .. self.Title,
		AutoButtonColor = false,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = theme:Get("CardTransparency"),
		Text = "",
		Parent = section.Content,
	})
	util.AddCorner(card, 9)
	util.AddPadding(card, 10, 12, 10, 12)
	local bevel = util.AddGlassBevel(card, {
		TopColor = theme:Get("CardTop"),
		BottomColor = theme:Get("CardBottom"),
		LightColor = theme:Get("BorderSubtle"),
		State = "raised",
		Thickness = 1.1,
		SkipInnerStrips = true,
	})

	local textWrap = util.Create("Frame", {
		Name = "TextWrap",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, -50, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Parent = card,
	})
	util.Create("UIListLayout", {
		FillDirection = Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 2),
		Parent = textWrap,
	})

	local titleLbl = util.Create("TextLabel", {
		Name = "Title",
		LayoutOrder = 1,
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 16),
		Text = self.Title,
		Font = Enum.Font.SpecialElite,
		TextSize = 13,
		TextColor3 = theme:Get("TextPrimary"),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = textWrap,
	})

	if hasDesc then
		local descLbl = util.Create("TextLabel", {
			Name = "Description",
			LayoutOrder = 2,
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			TextWrapped = true,
			Text = self.Description,
			Font = Enum.Font.SpecialElite,
			TextSize = 11,
			TextColor3 = theme:Get("TextSecondary"),
			TextXAlignment = Enum.TextXAlignment.Left,
			Parent = textWrap,
		})
		theme:Bind(descLbl, "TextColor3", "TextSecondary")
	end

	-- Switch Track + Knob (matches 03_Right_Panel_Detail.png glowing pill switch)
	local track = util.Create("Frame", {
		Name = "Track",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.fromOffset(40, 22),
		BackgroundColor3 = self.Value and Color3.fromRGB(255, 255, 255) or theme:Get("SurfaceHover"),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		Parent = card,
	})
	util.AddCorner(track, 99)
	local trackStroke = util.AddStroke(track, self.Value and theme:Get("AccentSoft") or theme:Get("BorderSubtle"), 1, self.Value and 0.30 or 0.84)
	local trackGrad = util.Create("UIGradient", {
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, theme:Get("AccentTop")),
			ColorSequenceKeypoint.new(1, theme:Get("AccentBottom")),
		}),
		Rotation = 90,
		Enabled = self.Value,
		Parent = track,
	})

	local knob = util.Create("Frame", {
		Name = "Knob",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = self.Value and UDim2.new(0, 21, 0.5, 0) or UDim2.new(0, 3, 0.5, 0),
		Size = UDim2.fromOffset(16, 16),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BorderSizePixel = 0,
		Parent = track,
	})
	util.AddCorner(knob, 99)

	self.Frame = card
	self.Track = track
	self.TrackStroke = trackStroke
	self.TrackGrad = trackGrad
	self.Knob = knob

	theme:Bind(titleLbl, "TextColor3", "TextPrimary")

	theme:OnChanged(function(_, pal)
		bevel:SetGradient(pal.CardTop, pal.CardBottom)
		bevel:SetState("raised", pal.BorderSubtle)
		trackGrad.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, pal.AccentTop),
			ColorSequenceKeypoint.new(1, pal.AccentBottom),
		})
		anim:Tween(track, { BackgroundColor3 = self.Value and Color3.fromRGB(255, 255, 255) or pal.SurfaceHover }, "TabSwitch")
		anim:Tween(trackStroke, { Color = self.Value and pal.AccentSoft or pal.BorderSubtle }, "TabSwitch")
	end)

	signals:Connect(card.MouseEnter, function()
		bevel:SetGradient(theme:Get("SurfaceHover"), theme:Get("CardBottom"))
		anim:Tween(card, { BackgroundTransparency = 0.08 }, "Hover")
	end)
	signals:Connect(card.MouseLeave, function()
		bevel:SetGradient(theme:Get("CardTop"), theme:Get("CardBottom"))
		anim:Tween(card, { BackgroundTransparency = theme:Get("CardTransparency") }, "Hover")
	end)
	signals:Connect(card.MouseButton1Click, function()
		self:Set(not self.Value)
	end)

	window:RegisterElement({
		Type = "Toggle",
		Title = self.Title,
		Flag = self.Flag,
		Tab = section.Tab,
		Section = section,
		Frame = card,
		Object = self,
	})

	if self.Flag then
		window.Flags[self.Flag] = self.Value
	end

	return self
end

function Toggle:Set(state, silent)
	local nextVal = state == true
	self.Value = nextVal

	local theme = self.Section:GetTheme()
	local anim = self.Window.Animator

	self.TrackGrad.Enabled = nextVal
	anim:Tween(self.Track, {
		BackgroundColor3 = nextVal and Color3.fromRGB(255, 255, 255) or theme:Get("SurfaceHover"),
	}, "Hover")
	anim:Tween(self.TrackStroke, {
		Color = nextVal and theme:Get("AccentSoft") or theme:Get("BorderSubtle"),
		Transparency = nextVal and 0.30 or 0.84,
	}, "Hover")
	anim:Tween(self.Knob, {
		Position = nextVal and UDim2.new(0, 21, 0.5, 0) or UDim2.new(0, 3, 0.5, 0),
	}, "Toggle")

	if self.Flag then
		self.Window.Flags[self.Flag] = nextVal
	end
	if not silent then
		if self.Window.Sound then
			self.Window.Sound:Play(nextVal and "ToggleOn" or "ToggleOff")
		end
		task.spawn(self.Callback, nextVal)
	end
end

function Toggle:Get()
	return self.Value
end

function Toggle:Reset(silent)
	self:Set(self.Default, silent)
end

function Toggle:Destroy()
	if self.Frame then
		self.Frame:Destroy()
	end
end

return Toggle
