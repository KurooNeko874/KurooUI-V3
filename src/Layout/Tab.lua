-- KurooUI V3 | Layout/Tab.lua
-- Tactile 3D Embossed Glass Tabs ("Kaca Timbul" inactive -> "Tertekan / Efek Sebaliknya" active)
-- Plus special Purple-to-Dark Glass "Premium" Tab with continuous left-to-right shimmer effect

local Tab = {}
Tab.__index = Tab

local PREMIUM_COLORS = {
	TopInactive = Color3.fromHex("#6D28D9"),
	BottomInactive = Color3.fromHex("#1F0A3D"),
	TopHover = Color3.fromHex("#7C3AED"),
	BottomHover = Color3.fromHex("#2B0E54"),
	TopActive = Color3.fromHex("#8B5CF6"),
	BottomActive = Color3.fromHex("#240B47"),
	LightRim = Color3.fromHex("#E9D5FF"),
	Indicator = Color3.fromHex("#E9D5FF"),
	IconActive = Color3.fromHex("#FAF5FF"),
	IconInactive = Color3.fromHex("#DDD6FE"),
	TextActive = Color3.fromHex("#FFFFFF"),
	TextInactive = Color3.fromHex("#F3E8FF"),
	ShimmerColor = Color3.fromHex("#F5D0FE"),
}

local SPECIAL_COLORS = {
	TopInactive = Color3.fromHex("#B47B07"),
	BottomInactive = Color3.fromHex("#362203"),
	TopHover = Color3.fromHex("#CA8A04"),
	BottomHover = Color3.fromHex("#472D04"),
	TopActive = Color3.fromHex("#EAB308"),
	BottomActive = Color3.fromHex("#4A2E03"),
	LightRim = Color3.fromHex("#FEF08A"),
	Indicator = Color3.fromHex("#FEF9C3"),
	IconActive = Color3.fromHex("#FFFFFF"),
	IconInactive = Color3.fromHex("#FEF08A"),
	TextActive = Color3.fromHex("#FFFFFF"),
	TextInactive = Color3.fromHex("#FFFBEB"),
	ShimmerColor = Color3.fromHex("#FEF9C3"),
}

function Tab.new(window, config, SectionModule)
	config = config or {}
	local util = window.Utility
	local theme = window.Theme
	local anim = window.Animator
	local icons = window.Icons
	local signals = window.Signals

	local isPremium = config.Premium == true
	local isSpecial = (not isPremium) and (config.Special == true)
	local customColors = isPremium and PREMIUM_COLORS or (isSpecial and SPECIAL_COLORS or nil)
	local isLockedStyle = customColors ~= nil
	local defaultIcon = isPremium and "crown" or (isSpecial and "star" or "layers")

	local self = setmetatable({
		Window = window,
		_SectionModule = SectionModule,
		Title = config.Title or (isPremium and "Premium" or (isSpecial and "Special" or "Tab")),
		IconName = config.Icon or defaultIcon,
		IsPremium = isPremium,
		IsSpecial = isSpecial,
		_customColors = customColors,
		Sections = {},
		ActiveSection = nil,
		Active = false,
	}, Tab)

	local btn = util.Create("TextButton", {
		Name = (isPremium and "PremiumTab_" or (isSpecial and "SpecialTab_" or "Tab_")) .. self.Title,
		AutoButtonColor = false,
		Size = UDim2.new(1, 0, 0, 40),
		BackgroundTransparency = isLockedStyle and 0.14 or 0.24,
		Text = "",
		ClipsDescendants = true,
		Parent = window.TabListScroll,
	})
	util.AddCorner(btn, 9)

	-- 3D Embossed Glass Bevel (Raised by default; flips to Pressed/Inverted when Active!)
	local bevel = util.AddGlassBevel(btn, {
		TopColor = customColors and customColors.TopInactive or theme:Get("CardTop"),
		BottomColor = customColors and customColors.BottomInactive or theme:Get("CardBottom"),
		LightColor = customColors and customColors.LightRim or theme:Get("BorderSubtle"),
		State = "raised",
		Thickness = isLockedStyle and 1.3 or 1.15,
		ZIndex = 6,
	})

	-- Left luminous vertical accent pill bar
	local indicator = util.Create("Frame", {
		Name = "Indicator",
		Size = isLockedStyle and UDim2.new(0, 3, 0, 14) or UDim2.new(0, 3, 0, 0),
		Position = UDim2.new(0, 2, 0.5, 0),
		AnchorPoint = Vector2.new(0, 0.5),
		BackgroundColor3 = customColors and customColors.Indicator or theme:Get("AccentSoft"),
		BackgroundTransparency = isLockedStyle and 0.30 or 1,
		BorderSizePixel = 0,
		ZIndex = 5,
		Parent = btn,
	})
	util.AddCorner(indicator, 99)

	-- Inner layout: WindUI Lucide Icon + Title
	local inner = util.Create("Frame", {
		Name = "Inner",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, -20, 1, 0),
		Position = UDim2.new(0, 12, 0, 0),
		ZIndex = 3,
		Parent = btn,
	})
	util.Create("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 10),
		Parent = inner,
	})

	local iconObj = icons:Create(inner, self.IconName, 17, customColors and customColors.IconInactive or theme:Get("TextSecondary"))
	iconObj.LayoutOrder = 1
	iconObj.ZIndex = 4

	local titleLabel = util.Create("TextLabel", {
		Name = "Title",
		LayoutOrder = 2,
		BackgroundTransparency = 1,
		Size = UDim2.new(1, -28, 1, 0),
		Text = self.Title,
		Font = Enum.Font.SpecialElite,
		TextSize = 13,
		TextColor3 = customColors and customColors.TextInactive or theme:Get("TextSecondary"),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 4,
		Parent = inner,
	})

	-- Continuous left-to-right glass shimmer sweep for Premium (Purple) and Special (Golden Yellow) Tabs
	if isLockedStyle then
		local shimmer = util.Create("Frame", {
			Name = "ShimmerOverlay",
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundColor3 = customColors.ShimmerColor,
			BackgroundTransparency = 0.06,
			BorderSizePixel = 0,
			ZIndex = 7,
			Parent = btn,
		})
		util.AddCorner(shimmer, 9)

		local shimmerGrad = util.Create("UIGradient", {
			Rotation = -22,
			Offset = Vector2.new(-1.35, 0),
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0.00, 1.00),
				NumberSequenceKeypoint.new(0.30, 1.00),
				NumberSequenceKeypoint.new(0.45, 0.72),
				NumberSequenceKeypoint.new(0.50, 0.44),
				NumberSequenceKeypoint.new(0.55, 0.72),
				NumberSequenceKeypoint.new(0.70, 1.00),
				NumberSequenceKeypoint.new(1.00, 1.00),
			}),
			Parent = shimmer,
		})

		local elapsed = isSpecial and 0.85 or 0
		local shimAccum = 0
		local isMob = window and window.IsMobile and window:IsMobile() or false
		signals:Connect(util.Services.RunService.Heartbeat, function(dt)
			if not btn or not btn.Parent or not window.Visible then
				return
			end
			shimAccum += dt
			if isMob and shimAccum < 0.036 then
				return
			end
			local step = shimAccum
			shimAccum = 0
			elapsed = (elapsed + step) % 2.55
			if elapsed <= 1.45 then
				local p = elapsed / 1.45
				local eased = p < 0.5 and (2 * p * p) or (1 - ((-2 * p + 2) ^ 2) / 2)
				shimmerGrad.Offset = Vector2.new(-1.35 + (2.70 * eased), 0)
			else
				shimmerGrad.Offset = Vector2.new(1.35, 0)
			end
		end)
	end

	self.Button = btn
	self.Bevel = bevel
	self.Indicator = indicator
	self.IconObj = iconObj
	self.TitleLabel = titleLabel

	-- Hover / Click
	signals:Connect(btn.MouseEnter, function()
		if not self.Active then
			if customColors then
				bevel:SetGradient(customColors.TopHover, customColors.BottomHover)
				anim:Tween(btn, { BackgroundTransparency = 0.06 }, "Hover")
				anim:Tween(titleLabel, { TextColor3 = customColors.TextActive }, "Hover")
				icons:SetColor(iconObj, customColors.IconActive, anim)
			else
				bevel:SetGradient(theme:Get("SurfaceHover"), theme:Get("CardBottom"))
				anim:Tween(btn, { BackgroundTransparency = 0.14 }, "Hover")
				anim:Tween(titleLabel, { TextColor3 = theme:Get("TextPrimary") }, "Hover")
				icons:SetColor(iconObj, theme:Get("TextPrimary"), anim)
			end
		end
	end)

	signals:Connect(btn.MouseLeave, function()
		if not self.Active then
			if customColors then
				bevel:SetGradient(customColors.TopInactive, customColors.BottomInactive)
				anim:Tween(btn, { BackgroundTransparency = 0.14 }, "Hover")
				anim:Tween(titleLabel, { TextColor3 = customColors.TextInactive }, "Hover")
				icons:SetColor(iconObj, customColors.IconInactive, anim)
			else
				bevel:SetGradient(theme:Get("CardTop"), theme:Get("CardBottom"))
				anim:Tween(btn, { BackgroundTransparency = 0.24 }, "Hover")
				anim:Tween(titleLabel, { TextColor3 = theme:Get("TextSecondary") }, "Hover")
				icons:SetColor(iconObj, theme:Get("TextSecondary"), anim)
			end
		end
	end)

	signals:Connect(btn.MouseButton1Click, function()
		if window.TabDragScroll and window.TabDragScroll.WasDragged() then
			return
		end
		window:SelectTab(self)
	end)

	-- Live Theme sync (skip locked Premium & Special tabs)
	if not isLockedStyle then
		theme:OnChanged(function(_, pal)
			anim:Tween(indicator, { BackgroundColor3 = pal.AccentSoft }, "TabSwitch")
			if self.Active then
				bevel:SetGradient(pal.ActiveTop, pal.ActiveBottom)
				bevel:SetState("pressed", pal.AccentSoft)
				anim:Tween(titleLabel, { TextColor3 = pal.TextPrimary }, "TabSwitch")
				icons:SetColor(iconObj, pal.AccentSoft, anim)
			else
				bevel:SetGradient(pal.CardTop, pal.CardBottom)
				bevel:SetState("raised", pal.BorderSubtle)
				anim:Tween(titleLabel, { TextColor3 = pal.TextSecondary }, "TabSwitch")
				icons:SetColor(iconObj, pal.TextSecondary, anim)
			end
		end)
	end

	return self
end

function Tab:AddSection(config)
	local sec = self._SectionModule.new(self, config)
	table.insert(self.Sections, sec)

	if self.Active then
		sec.Button.Visible = true
		if not self.ActiveSection then
			self:SelectSection(sec, true)
		end
	end

	return sec
end

function Tab:SelectSection(section, instant, force, slideDirOverride)
	if not section then
		return
	end
	if not force and self.ActiveSection == section and section.Active and section.Content.Visible then
		return
	end

	local prevSection = self.ActiveSection
	local window = self.Window

	-- Play subtle tactile section click SFX on user-initiated switch
	if not instant and prevSection ~= section and window.Sound then
		window.Sound:Play("Section")
	end

	-- Determine directional slide (+1 = enters from right, -1 = enters from left)
	local oldIdx = prevSection and table.find(self.Sections, prevSection) or 1
	local newIdx = table.find(self.Sections, section) or 1
	local enterDir = slideDirOverride or ((newIdx >= oldIdx) and 1 or -1)

	-- Update pill buttons immediately for snappy feedback
	for _, sec in ipairs(self.Sections) do
		sec:SetButtonVisual(sec == section, instant)
	end
	self.ActiveSection = section

	-- Instant mode (first build)
	if instant then
		for _, sec in ipairs(self.Sections) do
			if sec ~= section then
				sec._animGen += 1
				sec.Content.Visible = false
				sec:ResetCardPositions()
			end
		end
		section:SetActive(true, true)
		return
	end

	-- Cancel any older transition via Window generation counter
	window._transitionGen = (window._transitionGen or 0) + 1
	local myGen = window._transitionGen

	-- Hide any other stray sections immediately
	for _, sec in ipairs(self.Sections) do
		if sec ~= prevSection and sec ~= section then
			sec._animGen += 1
			sec.Content.Visible = false
			sec:ResetCardPositions()
		end
	end

	-- Staggered Slide-Out on previous section -> Staggered Slide-In on new section!
	if prevSection and prevSection ~= section and prevSection.Content.Visible then
		prevSection:AnimateOut(-enterDir, function()
			if window._transitionGen == myGen and self.Active and self.ActiveSection == section then
				section:AnimateIn(enterDir)
			end
		end)
	else
		section:AnimateIn(enterDir)
	end
end

function Tab:SetVisualState(isActive, instant)
	self.Active = isActive
	local theme = self.Window.Theme
	local anim = self.Window.Animator
	local icons = self.Window.Icons
	local customColors = self._customColors

	if isActive then
		self.TitleLabel.Font = Enum.Font.SpecialElite
		if customColors then
			self.Bevel:SetGradient(customColors.TopActive, customColors.BottomActive)
			self.Bevel:SetState("pressed", customColors.LightRim)
		else
			self.Bevel:SetGradient(theme:Get("ActiveTop"), theme:Get("ActiveBottom"))
			self.Bevel:SetState("pressed", theme:Get("AccentSoft"))
		end

		local targetTrans = customColors and 0.06 or 0.10
		local targetText = customColors and customColors.TextActive or theme:Get("TextPrimary")
		local targetIcon = customColors and customColors.IconActive or theme:Get("AccentSoft")

		if instant then
			self.Button.BackgroundTransparency = targetTrans
			self.Indicator.Size = UDim2.new(0, 3, 0, 22)
			self.Indicator.BackgroundTransparency = 0
			self.TitleLabel.TextColor3 = targetText
			icons:SetColor(self.IconObj, targetIcon)
		else
			anim:Tween(self.Button, { BackgroundTransparency = targetTrans }, "TabSwitch")
			anim:Tween(self.Indicator, { Size = UDim2.new(0, 3, 0, 22), BackgroundTransparency = 0 }, "TabSwitch")
			anim:Tween(self.TitleLabel, { TextColor3 = targetText }, "TabSwitch")
			icons:SetColor(self.IconObj, targetIcon, anim)
		end
	else
		self.TitleLabel.Font = Enum.Font.SpecialElite
		if customColors then
			self.Bevel:SetGradient(customColors.TopInactive, customColors.BottomInactive)
			self.Bevel:SetState("raised", customColors.LightRim)
		else
			self.Bevel:SetGradient(theme:Get("CardTop"), theme:Get("CardBottom"))
			self.Bevel:SetState("raised", theme:Get("BorderSubtle"))
		end

		local targetTrans = customColors and 0.14 or 0.24
		local targetText = customColors and customColors.TextInactive or theme:Get("TextSecondary")
		local targetIcon = customColors and customColors.IconInactive or theme:Get("TextSecondary")
		local indSize = customColors and UDim2.new(0, 3, 0, 14) or UDim2.new(0, 3, 0, 0)
		local indTrans = customColors and 0.30 or 1

		if instant then
			self.Button.BackgroundTransparency = targetTrans
			self.Indicator.Size = indSize
			self.Indicator.BackgroundTransparency = indTrans
			self.TitleLabel.TextColor3 = targetText
			icons:SetColor(self.IconObj, targetIcon)
		else
			anim:Tween(self.Button, { BackgroundTransparency = targetTrans }, "TabSwitch")
			anim:Tween(self.Indicator, { Size = indSize, BackgroundTransparency = indTrans }, "TabSwitch")
			anim:Tween(self.TitleLabel, { TextColor3 = targetText }, "TabSwitch")
			icons:SetColor(self.IconObj, targetIcon, anim)
		end
	end
end

function Tab:SetActive(isActive, instant)
	self:SetVisualState(isActive, instant)
	if isActive then
		for _, sec in ipairs(self.Sections) do
			sec.Button.Visible = true
		end
		local targetSec = self.ActiveSection or self.Sections[1]
		if targetSec then
			self:SelectSection(targetSec, instant, true)
		end
	else
		for _, sec in ipairs(self.Sections) do
			sec.Button.Visible = false
			sec._animGen += 1
			sec.Content.Visible = false
			sec:ResetCardPositions()
		end
	end
end

return Tab
