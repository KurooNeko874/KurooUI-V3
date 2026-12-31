-- KurooUI V3 | Components/Button.lua
-- Action button with optional description, optional WindUI icon, and Emerald Shimmer active state

local Button = {}
Button.__index = Button

local EMERALD_STYLE = {
	Top = Color3.fromHex("#059669"),
	Bottom = Color3.fromHex("#022C22"),
	TopHover = Color3.fromHex("#10B981"),
	BottomHover = Color3.fromHex("#064E3B"),
	TopActive = Color3.fromHex("#047857"),
	BottomActive = Color3.fromHex("#022C22"),
	LightRim = Color3.fromHex("#6EE7B7"),
	IconColor = Color3.fromHex("#ECFDF5"),
	TextColor = Color3.fromHex("#FFFFFF"),
	DescColor = Color3.fromHex("#A7F3D0"),
	ShimmerColor = Color3.fromHex("#A7F3D0"),
}

function Button.new(section, config)
	config = config or {}
	local window = section.Window
	local util = window.Utility
	local theme = section:GetTheme()
	local anim = window.Animator
	local icons = window.Icons
	local signals = window.Signals

	local self = setmetatable({
		Section = section,
		Window = window,
		Type = "Button",
		Title = config.Title or "Button",
		Description = config.Description,
		Callback = config.Callback or function() end,
		_customStyle = nil,
		_shimmerFrame = nil,
		_shimmerConn = nil,
		_hasCustomIcon = (config.Icon and config.Icon ~= "") and true or false,
	}, Button)

	local hasDesc = type(self.Description) == "string" and #self.Description > 0

	local card = util.Create("TextButton", {
		Name = "Button_" .. self.Title,
		AutoButtonColor = false,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = theme:Get("CardTransparency"),
		Text = "",
		ClipsDescendants = true,
		Parent = section.Content,
	})
	util.AddCorner(card, 9)
	local bevel = util.AddGlassBevel(card, {
		TopColor = theme:Get("CardTop"),
		BottomColor = theme:Get("CardBottom"),
		LightColor = theme:Get("BorderSubtle"),
		State = "raised",
		Thickness = 1.15,
		SkipInnerStrips = true,
	})

	local inner = util.Create("Frame", {
		Name = "Inner",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		ZIndex = 3,
		Parent = card,
	})
	util.AddPadding(inner, 10, 12, 10, 12)

	local textWrap = util.Create("Frame", {
		Name = "TextWrap",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, -28, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		ZIndex = 4,
		Parent = inner,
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
		ZIndex = 4,
		Parent = textWrap,
	})

	local descLbl = nil
	if hasDesc then
		descLbl = util.Create("TextLabel", {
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
			ZIndex = 4,
			Parent = textWrap,
		})
		theme:Bind(descLbl, "TextColor3", "TextSecondary")
	end

	-- Right side: optional icon or crisp WindUI Lucide chevron-right
	local rightIndicator = icons:Create(inner, self._hasCustomIcon and config.Icon or "chevron-right", 15, self._hasCustomIcon and theme:Get("AccentSoft") or theme:Get("TextSecondary"))
	rightIndicator.AnchorPoint = Vector2.new(1, 0.5)
	rightIndicator.Position = UDim2.new(1, 0, 0.5, 0)
	rightIndicator.ZIndex = 4

	local function applyRestVisual()
		local st = self._customStyle
		if st then
			bevel:SetGradient(st.Top, st.Bottom)
			bevel:SetState("raised", st.LightRim)
			anim:Tween(card, { BackgroundTransparency = 0.08 }, "Hover")
			titleLbl.TextColor3 = st.TextColor
			if descLbl then descLbl.TextColor3 = st.DescColor end
			icons:SetColor(rightIndicator, st.IconColor, anim)
		else
			bevel:SetGradient(theme:Get("CardTop"), theme:Get("CardBottom"))
			bevel:SetState("raised", theme:Get("BorderSubtle"))
			anim:Tween(card, { BackgroundTransparency = theme:Get("CardTransparency") }, "Hover")
			titleLbl.TextColor3 = theme:Get("TextPrimary")
			if descLbl then descLbl.TextColor3 = theme:Get("TextSecondary") end
			icons:SetColor(rightIndicator, self._hasCustomIcon and theme:Get("AccentSoft") or theme:Get("TextSecondary"), anim)
		end
	end

	theme:Bind(titleLbl, "TextColor3", "TextPrimary")
	theme:OnChanged(function(_, pal)
		local st = self._customStyle
		if st then
			bevel:SetGradient(st.Top, st.Bottom)
			bevel:SetState("raised", st.LightRim)
			titleLbl.TextColor3 = st.TextColor
			if descLbl then descLbl.TextColor3 = st.DescColor end
			icons:SetColor(rightIndicator, st.IconColor, anim)
		else
			bevel:SetGradient(pal.CardTop, pal.CardBottom)
			bevel:SetState("raised", pal.BorderSubtle)
			icons:SetColor(rightIndicator, self._hasCustomIcon and pal.AccentSoft or pal.TextSecondary, anim)
		end
	end)

	signals:Connect(card.MouseEnter, function()
		local st = self._customStyle
		if st then
			bevel:SetGradient(st.TopHover, st.BottomHover)
			bevel:SetState("raised", st.LightRim)
			anim:Tween(card, { BackgroundTransparency = 0.04 }, "Hover")
			icons:SetColor(rightIndicator, st.IconColor, anim)
		else
			bevel:SetGradient(theme:Get("SurfaceHover"), theme:Get("CardBottom"))
			bevel:SetState("raised", theme:Get("AccentSoft"))
			anim:Tween(card, { BackgroundTransparency = 0.08 }, "Hover")
			icons:SetColor(rightIndicator, theme:Get("AccentSoft"), anim)
		end
	end)

	signals:Connect(card.MouseLeave, function()
		applyRestVisual()
	end)

	signals:Connect(card.MouseButton1Down, function()
		local st = self._customStyle
		if st then
			bevel:SetGradient(st.TopActive, st.BottomActive)
			bevel:SetState("pressed", st.LightRim)
		else
			bevel:SetGradient(theme:Get("ActiveTop"), theme:Get("ActiveBottom"))
			bevel:SetState("pressed", theme:Get("AccentSoft"))
		end
	end)

	signals:Connect(card.MouseButton1Up, function()
		local st = self._customStyle
		if st then
			bevel:SetGradient(st.TopHover, st.BottomHover)
			bevel:SetState("raised", st.LightRim)
		else
			bevel:SetGradient(theme:Get("SurfaceHover"), theme:Get("CardBottom"))
			bevel:SetState("raised", theme:Get("AccentSoft"))
		end
	end)

	signals:Connect(card.MouseButton1Click, function()
		if window.Sound then
			window.Sound:Play("Click")
		end
		task.spawn(self.Callback)
	end)

	self.Frame = card
	self.Bevel = bevel
	self.TitleLabel = titleLbl
	self.DescLabel = descLbl
	self.RightIndicator = rightIndicator
	self._applyRestVisual = applyRestVisual

	window:RegisterElement({
		Type = "Button",
		Title = self.Title,
		Tab = section.Tab,
		Section = section,
		Frame = card,
		Object = self,
	})

	return self
end

function Button:_stopShimmer()
	if self._shimmerConn then
		pcall(function() self._shimmerConn:Disconnect() end)
		self._shimmerConn = nil
	end
	if self._shimmerFrame then
		pcall(function() self._shimmerFrame:Destroy() end)
		self._shimmerFrame = nil
	end
end

function Button:_startShimmer(shimmerColor)
	self:_stopShimmer()
	if not self.Frame or not self.Frame.Parent then
		return
	end
	local util = self.Window.Utility
	local shimmer = util.Create("Frame", {
		Name = "ShimmerOverlay",
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundColor3 = shimmerColor or EMERALD_STYLE.ShimmerColor,
		BackgroundTransparency = 0.08,
		BorderSizePixel = 0,
		ZIndex = 6,
		Parent = self.Frame,
	})
	util.AddCorner(shimmer, 9)

	local shimmerGrad = util.Create("UIGradient", {
		Rotation = -22,
		Offset = Vector2.new(-1.35, 0),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0.00, 1.00),
			NumberSequenceKeypoint.new(0.30, 1.00),
			NumberSequenceKeypoint.new(0.45, 0.70),
			NumberSequenceKeypoint.new(0.50, 0.38),
			NumberSequenceKeypoint.new(0.55, 0.70),
			NumberSequenceKeypoint.new(0.70, 1.00),
			NumberSequenceKeypoint.new(1.00, 1.00),
		}),
		Parent = shimmer,
	})

	local elapsed = 0
	self._shimmerFrame = shimmer
	self._shimmerConn = self.Window.Signals:Connect(util.Services.RunService.Heartbeat, function(dt)
		if not self.Frame or not self.Frame.Parent then
			self:_stopShimmer()
			return
		end
		if not self.Window.Visible then
			return
		end
		elapsed = (elapsed + dt) % 2.45
		if elapsed <= 1.40 then
			local p = elapsed / 1.40
			local eased = p < 0.5 and (2 * p * p) or (1 - ((-2 * p + 2) ^ 2) / 2)
			shimmerGrad.Offset = Vector2.new(-1.35 + (2.70 * eased), 0)
		else
			shimmerGrad.Offset = Vector2.new(1.35, 0)
		end
	end)
end

function Button:SetEmerald(enabled, newTitle)
	if newTitle ~= nil then
		self:SetTitle(newTitle)
	end
	if enabled then
		self._customStyle = EMERALD_STYLE
		self:_startShimmer(EMERALD_STYLE.ShimmerColor)
	else
		self._customStyle = nil
		self:_stopShimmer()
	end
	if self._applyRestVisual then
		self._applyRestVisual()
	end
end

function Button:SetStyle(styleName, newTitle)
	if type(styleName) == "string" and string.lower(styleName) == "emerald" then
		self:SetEmerald(true, newTitle)
	else
		self:SetEmerald(false, newTitle)
	end
end

function Button:SetTitle(text)
	self.Title = tostring(text or "")
	self.TitleLabel.Text = self.Title
end

function Button:SetDesc(text)
	self.Description = tostring(text or "")
	if self.DescLabel then
		self.DescLabel.Text = self.Description
	end
end

function Button:Destroy()
	self:_stopShimmer()
	if self.Frame then
		self.Frame:Destroy()
	end
end

return Button
