-- KurooUI V3 | Layout/Window.lua
-- Tri-Dock Master Shell: Left Dock (Tabs) + Bottom Utility Bar + Right Panel (Section Bar + Content)
-- Center of screen remains 100% open & unobstructed for gameplay on PC & Mobile

local Window = {}
Window.__index = Window

function Window.new(deps, config)
	config = config or {}
	local Signals = deps.Signals
	local Utility = deps.Utility
	local Animator = deps.Animator
	local Theme = deps.Theme
	local Icons = deps.Icons
	local TabModule = deps.Tab
	local SectionModule = deps.Section
	local BottomBarModule = deps.BottomBar
	local MobileToggleModule = deps.MobileToggle

	local signals = Signals.new()
	local animator = Animator.new(Utility.Services.TweenService)
	local theme = Theme.new(config.Theme or "Kuroo Red", animator)
	local premiumTheme = Theme.CreatePremiumTheme()
	local specialTheme = Theme.CreateSpecialTheme()
	local icons = Icons.new(Utility, config.IconPack or "lucide")

	local self = setmetatable({
		Title = config.Title or "KurooUI",
		Subtitle = config.Subtitle or "v3.0",
		ToggleKey = config.ToggleKey or Enum.KeyCode.K,
		ShowFloatingOnPC = (type(config.MobileButton) == "table" and config.MobileButton.ShowOnPC == true) or false,
		ConfigFolder = config.ConfigFolder or "KurooUI_V3_Configs",
		Signals = signals,
		Utility = Utility,
		Animator = animator,
		Theme = theme,
		PremiumTheme = premiumTheme,
		SpecialTheme = specialTheme,
		Icons = icons,
		_TabModule = TabModule,
		_SectionModule = SectionModule,
		_Components = deps.Components or {},
		Tabs = {},
		Flags = {},
		FlagControls = {},
		Elements = {},
		ActiveTab = nil,
		Visible = true,
		_animating = false,
		_settingsOpen = false,
	}, Window)

	-- Clean up any previous KurooUI_V3 instance in the same parent
	local parent = Utility.GetSafeParent()
	local existing = parent:FindFirstChild("KurooUI_V3")
	if existing then
		existing:Destroy()
	end

	local screenGui = Utility.Create("ScreenGui", {
		Name = "KurooUI_V3",
		IgnoreGuiInset = false,
		ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets,
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		DisplayOrder = 999999,
		Parent = parent,
	})
	signals:TrackInstance(screenGui)
	self.ScreenGui = screenGui

	-- Subtle Glass UI SFX Manager
	if deps.Sound then
		self.Sound = deps.Sound.new(screenGui, signals, config.SoundEnabled ~= false)
	end
	self.MatrixEnabled = config.MatrixEnabled ~= false
	self.WatermarkEnabled = config.Watermark ~= false
	self.AutoHideGameUI = config.AutoHideGameUI ~= false
	self._autoHideSuppressed = false
	self._gameUiHidden = false
	self._exemptGuis = {} -- [Instance or string] = true
	self._savedCoreGui = nil
	self._savedMapGuis = {} -- [ScreenGui] = origEnabled
	self._mapGuiPropConns = {} -- [ScreenGui] = RBXScriptConnection
	self._mapGuiAddedConn = nil
	self.BgOpacity = math.clamp(tonumber(config.Opacity) or 0.92, 0.20, 1.00)
	self._transitionGen = 0

	-- Adaptive UIScale for Mobile & high/low DPI screens
	local uiScale = Utility.Create("UIScale", {
		Name = "AdaptiveScale",
		Scale = 1,
		Parent = screenGui,
	})
	self.UIScale = uiScale

	-- Transparent full-screen container (pass-through center)
	local root = Utility.Create("Frame", {
		Name = "TriDockRoot",
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		Parent = screenGui,
	})
	self.Root = root

	-- ============================================================
	-- 1. LEFT DOCK (Raised 3D Embossed Crimson-to-Dark Glass Frame)
	-- ============================================================
	local leftDock = Utility.Create("Frame", {
		Name = "LeftDock",
		Size = UDim2.new(0, 192, 1, -26),
		Position = UDim2.new(0, 16, 0, 12),
		BackgroundTransparency = theme:Get("GlassTransparency"),
		BorderSizePixel = 0,
		ClipsDescendants = false,
		ZIndex = 2,
		Parent = root,
	})
	Utility.AddCorner(leftDock, 14)
	Utility.AddDockShadow(leftDock, 14)
	local leftBevel = Utility.AddGlassBevel(leftDock, {
		TopColor = theme:Get("SurfaceTop"),
		BottomColor = theme:Get("SurfaceBottom"),
		LightColor = theme:Get("BorderSubtle"),
		State = "raised",
		Thickness = 1.35,
		ZIndex = 10,
	})
	self.LeftBevel = leftBevel
	if deps.CMatrix then
		self.LeftMatrix = deps.CMatrix.new(leftDock, 14, theme:Get("MatrixNeon") or theme:Get("AccentSoft"), signals, self, 14)
		self.LeftMatrix:SetEnabled(self.MatrixEnabled)
	end
	theme:OnChanged(function(_, pal)
		leftBevel:SetGradient(pal.SurfaceTop, pal.SurfaceBottom)
		leftBevel:SetState("raised", pal.BorderSubtle)
		if self.LeftMatrix then
			self.LeftMatrix:SetColor(pal.MatrixNeon or pal.AccentSoft, animator)
		end
	end)
	self.LeftDock = leftDock

	-- Left Dock Header: Clean customizable hub title (no version/year capsule so users can name their own hub freely)
	local header = Utility.Create("Frame", {
		Name = "Header",
		Size = UDim2.new(1, 0, 0, 50),
		BackgroundTransparency = 1,
		ZIndex = 3,
		Parent = leftDock,
	})
	Utility.AddPadding(header, 0, 14, 0, 14)

	local headerTitle = Utility.Create("TextLabel", {
		Name = "Title",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 1, 0),
		Text = self.Title,
		Font = Enum.Font.SpecialElite,
		TextSize = 18,
		TextColor3 = theme:Get("TextPrimary"),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 4,
		Parent = header,
	})
	theme:Bind(headerTitle, "TextColor3", "TextPrimary")
	self.HeaderTitle = headerTitle

	-- Glowing hairline divider under header
	local headerDiv = Utility.Create("Frame", {
		Name = "Divider",
		Size = UDim2.new(1, -24, 0, 1),
		Position = UDim2.new(0, 12, 0, 50),
		BackgroundColor3 = theme:Get("BorderSubtle"),
		BackgroundTransparency = 0.84,
		BorderSizePixel = 0,
		ZIndex = 3,
		Parent = leftDock,
	})
	theme:Bind(headerDiv, "BackgroundColor3", "BorderSubtle")

	-- Scrollable Tab List (PC drag + wheel & Mobile touch swipe; reserves 60px bottom for User Profile footer)
	local tabScroll = Utility.Create("ScrollingFrame", {
		Name = "TabList",
		Size = UDim2.new(1, 0, 1, -116),
		Position = UDim2.new(0, 0, 0, 54),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 2,
		ScrollBarImageColor3 = theme:Get("Accent"),
		ScrollBarImageTransparency = 0.45,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.None,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		ElasticBehavior = Enum.ElasticBehavior.WhenScrollable,
		ZIndex = 3,
		Parent = leftDock,
	})
	Utility.AddPadding(tabScroll, 6, 8, 8, 8)
	local tabLayout = Utility.Create("UIListLayout", {
		FillDirection = Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 5),
		Parent = tabScroll,
	})

	-- Helper to build clean LeftDock category divider headers (NORMAL, PREMIUM, SPECIAL)
	local function createTabGroupDivider(name, order, labelText, lineColor, textColor, bindToTheme, heightPx, yOff)
		local wrap = Utility.Create("Frame", {
			Name = name,
			LayoutOrder = order,
			Size = UDim2.new(1, 0, 0, heightPx or 26),
			BackgroundTransparency = 1,
			Visible = false,
			ZIndex = 4,
			Parent = tabScroll,
		})

		local lineL = Utility.Create("Frame", {
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 2, 0.5, yOff or 3),
			Size = UDim2.new(0.5, -36, 0, 1),
			BackgroundColor3 = lineColor,
			BackgroundTransparency = bindToTheme and 0.45 or 0.22,
			BorderSizePixel = 0,
			ZIndex = 4,
			Parent = wrap,
		})
		Utility.Create("UIGradient", {
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(1, 0.15),
			}),
			Parent = lineL,
		})

		local heading = Utility.Create("TextLabel", {
			Name = "Heading",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, 0, 0.5, yOff or 3),
			AutomaticSize = Enum.AutomaticSize.X,
			Size = UDim2.new(0, 0, 0, 14),
			BackgroundTransparency = 1,
			Text = labelText,
			Font = Enum.Font.SpecialElite,
			TextSize = 10,
			TextColor3 = textColor,
			TextXAlignment = Enum.TextXAlignment.Center,
			ZIndex = 5,
			Parent = wrap,
		})

		local lineR = Utility.Create("Frame", {
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -2, 0.5, yOff or 3),
			Size = UDim2.new(0.5, -36, 0, 1),
			BackgroundColor3 = lineColor,
			BackgroundTransparency = bindToTheme and 0.45 or 0.22,
			BorderSizePixel = 0,
			ZIndex = 4,
			Parent = wrap,
		})
		Utility.Create("UIGradient", {
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.15),
				NumberSequenceKeypoint.new(1, 1),
			}),
			Parent = lineR,
		})

		if bindToTheme then
			theme:Bind(lineL, "BackgroundColor3", "BorderSubtle")
			theme:Bind(lineR, "BackgroundColor3", "BorderSubtle")
			theme:Bind(heading, "TextColor3", "TextSecondary")
		end

		return wrap
	end

	-- 3 Categorized Tab Groups: NORMAL (0 / 1..9999), PREMIUM (10000 / 10001..19999), SPECIAL (20000 / 20001+)
	self.NormalDivider = createTabGroupDivider("NormalSectionDivider", 0, "NORMAL", theme:Get("BorderSubtle"), theme:Get("TextSecondary"), true, 20, 0)
	self.PremiumDivider = createTabGroupDivider("PremiumSectionDivider", 10000, "PREMIUM", Color3.fromHex("#A855F7"), Color3.fromHex("#E9D5FF"), false, 26, 3)
	self.SpecialDivider = createTabGroupDivider("SpecialSectionDivider", 20000, "SPECIAL", Color3.fromHex("#FACC15"), Color3.fromHex("#FEF08A"), false, 26, 3)

	self._normalTabCount = 0
	self._premiumTabCount = 0
	self._specialTabCount = 0

	local function updateTabCanvas()
		local sc = (uiScale and uiScale.Scale > 0) and uiScale.Scale or 1
		tabScroll.CanvasSize = UDim2.fromOffset(0, math.ceil(tabLayout.AbsoluteContentSize.Y / sc) + 18)
	end
	signals:Connect(tabLayout:GetPropertyChangedSignal("AbsoluteContentSize"), updateTabCanvas)
	task.defer(updateTabCanvas)
	theme:Bind(tabScroll, "ScrollBarImageColor3", "Accent")
	self.TabListScroll = tabScroll
	self.TabDragScroll = Utility.EnableDragScroll(tabScroll, "Y", signals)
	self._updateTabCanvas = updateTabCanvas

	-- ============================================================
	-- 1B. LEFT DOCK USER PROFILE FOOTER (Player Avatar + Display Name)
	-- ============================================================
	local userFooter = Utility.Create("Frame", {
		Name = "UserProfileFooter",
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 0, 1, 0),
		Size = UDim2.new(1, 0, 0, 60),
		BackgroundTransparency = 1,
		ZIndex = 4,
		Parent = leftDock,
	})

	local footerDiv = Utility.Create("Frame", {
		Name = "FooterDivider",
		Size = UDim2.new(1, -24, 0, 1),
		Position = UDim2.new(0, 12, 0, 0),
		BackgroundColor3 = theme:Get("BorderSubtle"),
		BackgroundTransparency = 0.84,
		BorderSizePixel = 0,
		ZIndex = 4,
		Parent = userFooter,
	})
	theme:Bind(footerDiv, "BackgroundColor3", "BorderSubtle")

	local userCard = Utility.Create("Frame", {
		Name = "UserCard",
		Position = UDim2.new(0, 8, 0, 8),
		Size = UDim2.new(1, -16, 1, -16),
		BackgroundTransparency = theme:Get("CardTransparency"),
		ClipsDescendants = true,
		ZIndex = 4,
		Parent = userFooter,
	})
	Utility.AddCorner(userCard, 10)
	Utility.AddPadding(userCard, 0, 8, 0, 7)

	local userBevel = Utility.AddGlassBevel(userCard, {
		TopColor = theme:Get("CardTop"),
		BottomColor = theme:Get("CardBottom"),
		LightColor = theme:Get("BorderSubtle"),
		State = "raised",
		Thickness = 1.1,
		SkipInnerStrips = true,
	})

	local lp = Utility.Services.Players.LocalPlayer
	local displayName = (lp and lp.DisplayName) or "Player"
	local userName = (lp and lp.Name) or "User"
	local userId = (lp and lp.UserId) or 0

	local avatarWrap = Utility.Create("Frame", {
		Name = "AvatarWrap",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 0, 0.5, 0),
		Size = UDim2.fromOffset(32, 32),
		BackgroundColor3 = theme:Get("SurfacePrimary"),
		BackgroundTransparency = 0.15,
		ZIndex = 5,
		Parent = userCard,
	})
	Utility.AddCorner(avatarWrap, 99)
	local avatarStroke = Utility.AddStroke(avatarWrap, theme:Get("AccentSoft"), 1.25, 0.25)
	theme:Bind(avatarWrap, "BackgroundColor3", "SurfacePrimary")
	theme:Bind(avatarStroke, "Color", "AccentSoft")

	local avatarImg = Utility.Create("ImageLabel", {
		Name = "Avatar",
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		Image = (userId > 0) and ("rbxthumb://type=AvatarHeadShot&id=" .. tostring(userId) .. "&w=100&h=100") or "",
		ScaleType = Enum.ScaleType.Crop,
		ZIndex = 5,
		Parent = avatarWrap,
	})
	Utility.AddCorner(avatarImg, 99)

	-- Async verified headshot fetch fallback
	if userId > 0 then
		task.spawn(function()
			local ok, thumb = pcall(function()
				return Utility.Services.Players:GetUserThumbnailAsync(
					userId,
					Enum.ThumbnailType.HeadShot,
					Enum.ThumbnailSize.Size100x100
				)
			end)
			if ok and thumb and #thumb > 0 and avatarImg and avatarImg.Parent then
				avatarImg.Image = thumb
			end
		end)
	end

	-- Online status dot
	local onlineDot = Utility.Create("Frame", {
		Name = "OnlineDot",
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, 1, 1, 1),
		Size = UDim2.fromOffset(8, 8),
		BackgroundColor3 = theme:Get("Success"),
		BorderSizePixel = 0,
		ZIndex = 7,
		Parent = avatarWrap,
	})
	Utility.AddCorner(onlineDot, 99)
	Utility.AddStroke(onlineDot, Color3.fromRGB(10, 8, 12), 1.4, 0)

	local userTextWrap = Utility.Create("Frame", {
		Name = "UserText",
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 40, 0, 0),
		Size = UDim2.new(1, -40, 1, 0),
		ZIndex = 5,
		Parent = userCard,
	})

	local displayLbl = Utility.Create("TextLabel", {
		Name = "DisplayName",
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 0, 0, 6),
		Size = UDim2.new(1, 0, 0, 16),
		Text = displayName,
		Font = Enum.Font.SpecialElite,
		TextSize = 12,
		TextColor3 = theme:Get("TextPrimary"),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 5,
		Parent = userTextWrap,
	})

	local handleLbl = Utility.Create("TextLabel", {
		Name = "Username",
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 0, 0, 22),
		Size = UDim2.new(1, 0, 0, 14),
		Text = "@" .. userName,
		Font = Enum.Font.SpecialElite,
		TextSize = 10,
		TextColor3 = theme:Get("TextSecondary"),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 5,
		Parent = userTextWrap,
	})

	theme:Bind(displayLbl, "TextColor3", "TextPrimary")
	theme:Bind(handleLbl, "TextColor3", "TextSecondary")
	theme:OnChanged(function(_, pal)
		userBevel:SetGradient(pal.CardTop, pal.CardBottom)
		userBevel:SetState("raised", pal.BorderSubtle)
	end)
	self.UserFooter = userFooter

	-- ============================================================
	-- 2. RIGHT PANEL (Raised 3D Embossed Crimson-to-Dark Glass Frame)
	-- ============================================================
	local rightPanel = Utility.Create("Frame", {
		Name = "RightPanel",
		AnchorPoint = Vector2.new(1, 0),
		Size = UDim2.new(0, 344, 1, -26),
		Position = UDim2.new(1, -16, 0, 12),
		BackgroundTransparency = theme:Get("GlassTransparency"),
		BorderSizePixel = 0,
		ClipsDescendants = false,
		ZIndex = 2,
		Parent = root,
	})
	Utility.AddCorner(rightPanel, 14)
	Utility.AddDockShadow(rightPanel, 14)
	local rightBevel = Utility.AddGlassBevel(rightPanel, {
		TopColor = theme:Get("SurfaceTop"),
		BottomColor = theme:Get("SurfaceBottom"),
		LightColor = theme:Get("BorderSubtle"),
		State = "raised",
		Thickness = 1.35,
		ZIndex = 10,
	})
	self.RightBevel = rightBevel

	-- Dense Neon CMatrix Background Layer inside Right Panel (follows theme, turns Neon Purple on Premium Tab!)
	if deps.CMatrix then
		self.RightMatrix = deps.CMatrix.new(rightPanel, 24, theme:Get("MatrixNeon") or theme:Get("AccentSoft"), signals, self, 14)
		self.RightMatrix:SetEnabled(self.MatrixEnabled)
	end

	-- Special Purple Glass Left-to-Right Shimmer Layer inside Right Panel (active ONLY on Premium Tab!)
	local rightShimmerWrap = Utility.Create("Frame", {
		Name = "PremiumRightShimmer",
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		Visible = false,
		ZIndex = 2,
		Parent = rightPanel,
	})
	Utility.AddCorner(rightShimmerWrap, 14)

	local rightShimmerBar = Utility.Create("Frame", {
		Name = "ShimmerSweep",
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundColor3 = Color3.fromHex("#F0ABFC"),
		BackgroundTransparency = 0.12,
		BorderSizePixel = 0,
		ZIndex = 2,
		Parent = rightShimmerWrap,
	})
	Utility.AddCorner(rightShimmerBar, 14)

	local rightShimmerGrad = Utility.Create("UIGradient", {
		Rotation = -20,
		Offset = Vector2.new(-1.35, 0),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0.00, 1.00),
			NumberSequenceKeypoint.new(0.32, 1.00),
			NumberSequenceKeypoint.new(0.46, 0.80),
			NumberSequenceKeypoint.new(0.50, 0.56),
			NumberSequenceKeypoint.new(0.54, 0.80),
			NumberSequenceKeypoint.new(0.68, 1.00),
			NumberSequenceKeypoint.new(1.00, 1.00),
		}),
		Parent = rightShimmerBar,
	})
	self.RightShimmerWrap = rightShimmerWrap
	self.RightShimmerBar = rightShimmerBar

	local rShimElapsed = 0
	local rShimAccum = 0
	signals:Connect(Utility.Services.RunService.Heartbeat, function(dt)
		if not rightShimmerWrap.Visible or not self.Visible then
			return
		end
		if self:IsMobile() then
			rShimAccum = rShimAccum + dt
			if rShimAccum < 0.036 then
				return
			end
			dt = rShimAccum
			rShimAccum = 0
		end
		rShimElapsed = (rShimElapsed + dt) % 2.90
		if rShimElapsed <= 1.70 then
			local p = rShimElapsed / 1.70
			local eased = p < 0.5 and (2 * p * p) or (1 - ((-2 * p + 2) ^ 2) / 2)
			rightShimmerGrad.Offset = Vector2.new(-1.35 + (2.70 * eased), 0)
		else
			rightShimmerGrad.Offset = Vector2.new(1.35, 0)
		end
	end)

	theme:OnChanged(function()
		self:_updateRightPanelStyle()
	end)
	self.RightPanel = rightPanel

	-- Top Section Bar ("tombol section" — horizontal scrollable pill buttons)
	local sectionBarWrap = Utility.Create("Frame", {
		Name = "SectionBarWrap",
		Size = UDim2.new(1, 0, 0, 50),
		BackgroundTransparency = 1,
		ZIndex = 3,
		Parent = rightPanel,
	})
	self.SectionBarWrap = sectionBarWrap

	local sectionScroll = Utility.Create("ScrollingFrame", {
		Name = "SectionBar",
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 2,
		ScrollBarImageColor3 = theme:Get("AccentSoft"),
		ScrollBarImageTransparency = 0.45,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.None,
		ScrollingDirection = Enum.ScrollingDirection.X,
		ElasticBehavior = Enum.ElasticBehavior.WhenScrollable,
		Parent = sectionBarWrap,
	})
	Utility.AddPadding(sectionScroll, 9, 12, 9, 12)
	local sectionLayout = Utility.Create("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 7),
		Parent = sectionScroll,
	})
	local function updateSectionCanvas()
		local sc = (uiScale and uiScale.Scale > 0) and uiScale.Scale or 1
		sectionScroll.CanvasSize = UDim2.fromOffset(math.ceil(sectionLayout.AbsoluteContentSize.X / sc) + 24, 0)
	end
	signals:Connect(sectionLayout:GetPropertyChangedSignal("AbsoluteContentSize"), updateSectionCanvas)
	task.defer(updateSectionCanvas)
	theme:Bind(sectionScroll, "ScrollBarImageColor3", "AccentSoft")
	self.SectionBarScroll = sectionScroll
	self.SectionDragScroll = Utility.EnableDragScroll(sectionScroll, "X", signals)
	self._updateSectionCanvas = updateSectionCanvas

	-- Divider between Section Bar and Section Content
	local rightDiv = Utility.Create("Frame", {
		Name = "Divider",
		Size = UDim2.new(1, -24, 0, 1),
		Position = UDim2.new(0, 12, 0, 50),
		BackgroundColor3 = theme:Get("BorderSubtle"),
		BackgroundTransparency = 0.84,
		BorderSizePixel = 0,
		Parent = rightPanel,
	})
	theme:Bind(rightDiv, "BackgroundColor3", "BorderSubtle")

	-- Main Content Holder ("Isi dari section")
	local contentHolder = Utility.Create("Frame", {
		Name = "ContentHolder",
		Size = UDim2.new(1, 0, 1, -51),
		Position = UDim2.new(0, 0, 0, 51),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		ZIndex = 3,
		Parent = rightPanel,
	})
	self.ContentHolder = contentHolder

	-- ============================================================
	-- 3. BOTTOM UTILITY BAR (Icon-Only: Settings, Theme, Search, Hide [Red])
	-- ============================================================
	self.BottomBar = BottomBarModule.new(self, {
		OnSettings = function()
			if self.SettingsPanel then
				self.SettingsPanel:Toggle()
			end
		end,
		OnTheme = function()
			local nextTheme = theme:CycleTheme()
			if self.Notifications then
				self.Notifications:Notify({
					Title = "Theme Switched",
					Content = "Tema aktif sekarang: " .. nextTheme,
					Duration = 2.5,
					Type = "Info",
				})
			end
		end,
		OnSearch = function()
			if self.SearchPanel then
				self.SearchPanel:Toggle()
			end
		end,
		OnHide = function()
			self:SetVisible(false, true)
		end,
	})

	-- Special New Year 2027 FX (Top Snow Drift Caps + Snowfall + Fireworks + Gold Shimmer)
	if deps.NewYearFX then
		self.NewYearFX = deps.NewYearFX.new(self)
	end

	local function syncSpecialTheme(pal)
		local isNY = pal and pal.IsNewYear2027 == true
		if self.LeftMatrix then
			self.LeftMatrix:SetGlyphMode(isNY and "newyear2027" or "default")
		end
		if self.NewYearFX then
			self.NewYearFX:SetActive(isNY)
		end
		self:_updateRightPanelStyle()
	end

	syncSpecialTheme(theme.Palette)
	theme:OnChanged(function(_, pal)
		syncSpecialTheme(pal)
	end)

	-- Systems (Notifications, Watermark, ConfigManager, SearchPanel, SettingsPanel)
	if deps.Systems then
		if deps.Systems.Notification then
			self.Notifications = deps.Systems.Notification.new(self)
		end
		if deps.Systems.Watermark then
			self.Watermark = deps.Systems.Watermark.new(self)
		end
		if deps.Systems.ConfigManager then
			self.ConfigManager = deps.Systems.ConfigManager.new(self)
		end
		if deps.Systems.SearchPanel then
			self.SearchPanel = deps.Systems.SearchPanel.new(self)
		end
		if deps.Systems.SettingsPanel then
			self.SettingsPanel = deps.Systems.SettingsPanel.new(self)
		end
	end

	-- ============================================================
	-- 4. MOBILE FLOATING TOGGLE + PC KEYBIND
	-- ============================================================
	self.MobileToggle = MobileToggleModule.new(self, config.MobileButton)

	local uis = Utility.Services.UserInputService
	signals:Connect(uis.InputBegan, function(input, gameProcessed)
		if gameProcessed or self:IsMobile() then
			return
		end
		if input.UserInputType ~= Enum.UserInputType.Keyboard then
			return
		end
		-- Jangan buka/tutup UI saat user sedang mengetik di Chat atau TextBox mana pun
		if uis:GetFocusedTextBox() ~= nil then
			return
		end
		-- Jangan toggle saat sedang rebind tombol ToggleKey atau Keybind komponen
		if (self.SettingsPanel and self.SettingsPanel._listeningKey) or os.clock() < (self._rebindSuppressUntil or 0) then
			return
		end
		for _, meta in ipairs(self.Elements) do
			if meta.Type == "Keybind" and meta.Object and meta.Object.Listening then
				return
			end
		end
		if self.ToggleKey and input.KeyCode == self.ToggleKey then
			self:Toggle()
		end
	end)

	-- ============================================================
	-- 5. RESPONSIVE PC / MOBILE LAYOUT ADAPTER (with Safe Area & Gap Centering)
	-- ============================================================
	self._layoutMetrics = {
		marginX = 16,
		marginTop = 14,
		marginBottom = 14,
		leftWidth = 184,
		rightWidth = 336,
		gapCenterX = 0,
		gapWidth = 310,
	}

	local function applyResponsiveLayout()
		local cam = workspace.CurrentCamera
		local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
		local isCompact = vp.X <= 960 or vp.Y <= 520

		-- Smoothly scale UI down on compact mobile screens so cards, sliders & toasts fit comfortably
		local scale = 1
		if isCompact then
			scale = math.clamp(math.min(vp.X / 1000, vp.Y / 500), 0.72, 0.92)
		end
		uiScale.Scale = scale

		-- Effective logical screen dimensions after UIScale & SafeInsets
		local guiSize = screenGui.AbsoluteSize
		local effW = (guiSize.X > 0 and guiSize.X or vp.X) / scale
		local effH = (guiSize.Y > 0 and guiSize.Y or vp.Y) / scale

		local mX = isCompact and 10 or 16
		local mTop = isCompact and 8 or 12
		local mBot = isCompact and 8 or 14
		local lW = isCompact and math.clamp(math.floor(effW * 0.21), 150, 180) or 192
		local rW = isCompact and math.clamp(math.floor(effW * 0.35), 260, 315) or 344

		-- Exact bounds of the open gameplay gap between LeftDock and RightPanel
		local leftEdge = mX + lW
		local rightEdge = effW - mX - rW
		local gapW = math.max(180, rightEdge - leftEdge - 16)

		-- Keep BottomBar dead-center (0.5) whenever it fits cleanly in the open gap; only nudge on very narrow screens
		local barHalfW = 90
		local centerX = effW * 0.5
		local clampedBarX = math.clamp(centerX, leftEdge + barHalfW + 8, math.max(leftEdge + barHalfW + 8, rightEdge - barHalfW - 8))
		local useTrueCenterForBar = (not isCompact) or (math.abs(clampedBarX - centerX) <= 2)

		local bottomPos = useTrueCenterForBar
			and UDim2.new(0.5, 0, 1, -mBot)
			or UDim2.new(0, math.floor(clampedBarX), 1, -mBot)
		local bottomHiddenPos = useTrueCenterForBar
			and UDim2.new(0.5, 0, 1, 70)
			or UDim2.new(0, math.floor(clampedBarX), 1, 70)

		-- Toast & Watermark centering: dead-center (0.5) on PC; clamped inside open gap on Mobile
		local toastW = math.clamp(math.floor(gapW - 12), 180, 300)
		local toastHalfW = toastW * 0.5
		local clampedToastX = math.clamp(centerX, leftEdge + toastHalfW + 8, math.max(leftEdge + toastHalfW + 8, rightEdge - toastHalfW - 8))
		local useTrueCenterForToast = (not isCompact) or (math.abs(clampedToastX - centerX) <= 2)

		local wmOffset = (self.Watermark and self.Watermark.Enabled and not self.Watermark._userDragged) and 36 or 0
		local wmPos = useTrueCenterForToast
			and UDim2.new(0.5, 0, 0, mTop)
			or UDim2.new(0, math.floor(clampedToastX), 0, mTop)
		local toastPos = useTrueCenterForToast
			and UDim2.new(0.5, 0, 0, mTop + wmOffset)
			or UDim2.new(0, math.floor(clampedToastX), 0, mTop + wmOffset)

		self._layoutMetrics = {
			marginX = mX,
			marginTop = mTop,
			marginBottom = mBot,
			leftWidth = lW,
			rightWidth = rW,
			bottomPos = bottomPos,
			bottomHiddenPos = bottomHiddenPos,
		}

		leftDock.Size = UDim2.new(0, lW, 1, -(mTop + mBot))
		rightPanel.Size = UDim2.new(0, rW, 1, -(mTop + mBot))

		if self.Visible then
			leftDock.Position = UDim2.new(0, mX, 0, mTop)
			rightPanel.Position = UDim2.new(1, -mX, 0, mTop)
			self.BottomBar.Container.Position = bottomPos
		end

		if self.Watermark and self.Watermark.UpdateLayout then
			self.Watermark:UpdateLayout(wmPos)
		end

		if self.Notifications and self.Notifications.UpdateLayout then
			self.Notifications:UpdateLayout(toastPos, toastW)
		end

		self:_syncPlatformVisibility()
		task.defer(function()
			updateTabCanvas()
			updateSectionCanvas()
		end)
	end

	self._applyResponsiveLayout = applyResponsiveLayout
	applyResponsiveLayout()
	self:SetOpacity(self.BgOpacity)
	signals:Connect(screenGui:GetPropertyChangedSignal("AbsoluteSize"), applyResponsiveLayout)
	local cam = workspace.CurrentCamera
	if cam then
		signals:Connect(cam:GetPropertyChangedSignal("ViewportSize"), applyResponsiveLayout)
	end

	-- Entrance animation on creation
	self:PlayOpenAnimation()

	-- Register cleanup so game UI (map HUDs, TouchGui, CoreGui) is ALWAYS restored on Destroy/Unload
	signals:AddCleanup(function()
		self:_restoreGameUI(true)
	end)

	-- Terapkan Auto Hide Game UI awal saat UI pertama kali terbuka
	task.defer(function()
		if self.Visible and self.AutoHideGameUI and self.ScreenGui and self.ScreenGui.Parent then
			self:_syncGameUIHidden()
		end
	end)

	return self
end

function Window:RegisterElement(meta)
	table.insert(self.Elements, meta)
	if meta.Flag and meta.Object then
		self.FlagControls[meta.Flag] = meta.Object
	end
end

function Window:SetTitle(newTitle)
	self.Title = tostring(newTitle or "")
	if self.HeaderTitle then
		self.HeaderTitle.Text = self.Title
	end
	if self.Watermark and self.Watermark.SetTitle then
		self.Watermark:SetTitle(self.Title)
	end
end

function Window:AddTab(config)
	local tab = self._TabModule.new(self, config, self._SectionModule)
	table.insert(self.Tabs, tab)

	if tab.IsPremium then
		self._premiumTabCount = (self._premiumTabCount or 0) + 1
		tab.Button.LayoutOrder = 10000 + self._premiumTabCount
		if self.PremiumDivider then
			self.PremiumDivider.Visible = true
		end
	elseif tab.IsSpecial then
		self._specialTabCount = (self._specialTabCount or 0) + 1
		tab.Button.LayoutOrder = 20000 + self._specialTabCount
		if self.SpecialDivider then
			self.SpecialDivider.Visible = true
		end
	else
		self._normalTabCount = (self._normalTabCount or 0) + 1
		tab.Button.LayoutOrder = self._normalTabCount
		if self.NormalDivider then
			self.NormalDivider.Visible = true
		end
	end

	if self._updateTabCanvas then
		task.defer(self._updateTabCanvas)
	end

	if not self.ActiveTab then
		self:SelectTab(tab, true)
	end

	return tab
end

-- Special callable Premium Tab: Purple Frosted Glass with left-to-right shimmer animation
function Window:Premium(config)
	config = type(config) == "table" and table.clone(config) or { Title = type(config) == "string" and config or "Premium" }
	config.Premium = true
	config.Title = config.Title or "Premium"
	config.Icon = config.Icon or "crown"
	return self:AddTab(config)
end

Window.AddPremiumTab = Window.Premium

-- Special callable Golden Tab: Golden Yellow Frosted Glass with left-to-right shimmer animation
function Window:Special(config)
	config = type(config) == "table" and table.clone(config) or { Title = type(config) == "string" and config or "Special" }
	config.Special = true
	config.Title = config.Title or "Special"
	config.Icon = config.Icon or "star"
	return self:AddTab(config)
end

Window.AddSpecialTab = Window.Special

function Window:SelectTab(tab, instant)
	if not tab then
		return
	end
	-- Close overlays when user clicks any tab
	if self.SettingsPanel and self.SettingsPanel.Open then
		self.SettingsPanel:SetOpen(false)
	end
	if self.SearchPanel and self.SearchPanel.Open then
		self.SearchPanel:SetOpen(false)
	end
	if self.ActiveTab == tab and tab.Active then
		return
	end

	local prevTab = self.ActiveTab
	local prevSec = prevTab and prevTab.ActiveSection

	-- Play glass Tab SFX
	if not instant and prevTab ~= tab and self.Sound then
		self.Sound:Play("Tab")
	end

	local oldOrder = (prevTab and prevTab.Button and prevTab.Button.LayoutOrder) or 1
	local newOrder = (tab.Button and tab.Button.LayoutOrder) or 1
	local enterDir = (newOrder >= oldOrder) and 1 or -1

	-- Update Tab dock visual states immediately (snappy inverted bevel press!)
	for _, t in ipairs(self.Tabs) do
		t:SetVisualState(t == tab, instant)
	end
	self.ActiveTab = tab
	self:_updateRightPanelStyle()

	if instant then
		for _, t in ipairs(self.Tabs) do
			if t ~= tab then
				for _, sec in ipairs(t.Sections) do
					sec.Button.Visible = false
					sec.Content.Visible = false
					sec:ResetCardPositions()
				end
			end
		end
		for _, sec in ipairs(tab.Sections) do
			sec.Button.Visible = true
		end
		local targetSec = tab.ActiveSection or tab.Sections[1]
		if targetSec then
			tab:SelectSection(targetSec, true, true)
		end
		if self.SectionBarScroll then
			self.SectionBarScroll.CanvasPosition = Vector2.new(0, 0)
		end
		if self._updateSectionCanvas then
			task.defer(self._updateSectionCanvas)
		end
		return
	end

	-- Bump generation so rapid tab clicking never glitches
	self._transitionGen = (self._transitionGen or 0) + 1
	local myGen = self._transitionGen

	-- Swap Section Bar buttons with crisp directional slide animation!
	for _, t in ipairs(self.Tabs) do
		if t ~= tab then
			for _, sec in ipairs(t.Sections) do
				sec.Button.Visible = false
				if sec ~= prevSec then
					sec._animGen += 1
					sec.Content.Visible = false
					sec:ResetCardPositions()
				end
			end
		end
	end

	for _, sec in ipairs(tab.Sections) do
		sec.Button.Visible = true
	end
	local targetSec = tab.ActiveSection or tab.Sections[1]
	if targetSec then
		for _, sec in ipairs(tab.Sections) do
			sec:SetButtonVisual(sec == targetSec, false)
		end
		tab.ActiveSection = targetSec
	end

	if self.SectionBarScroll then
		self.SectionBarScroll.CanvasPosition = Vector2.new(0, 0)
		self.SectionBarScroll.Position = UDim2.new(0, enterDir * 16, 0, 0)
		self.Animator:Tween(self.SectionBarScroll, { Position = UDim2.new(0, 0, 0, 0) }, "TabSwitch")
	end
	if self._updateSectionCanvas then
		task.defer(self._updateSectionCanvas)
	end

	-- Staggered Slide-Out of outgoing Tab's active section -> Staggered Slide-In of new Tab's active section!
	if prevSec and prevSec.Content.Visible then
		prevSec:AnimateOut(-enterDir, function()
			if self._transitionGen == myGen and self.ActiveTab == tab and targetSec then
				targetSec:AnimateIn(enterDir)
			end
		end)
	elseif targetSec then
		targetSec:AnimateIn(enterDir)
	end
end

function Window:PlayOpenAnimation()
	local m = self._layoutMetrics
	local anim = self.Animator

	self.Root.Visible = true
	self.LeftDock.Position = UDim2.new(0, -(m.leftWidth + 40), 0, m.marginTop)
	self.RightPanel.Position = UDim2.new(1, m.rightWidth + 40, 0, m.marginTop)
	self.BottomBar.Container.Position = m.bottomHiddenPos or UDim2.new(0.5, 0, 1, 70)

	anim:Tween(self.LeftDock, { Position = UDim2.new(0, m.marginX, 0, m.marginTop) }, "OpenDock")
	anim:Tween(self.RightPanel, { Position = UDim2.new(1, -m.marginX, 0, m.marginTop) }, "OpenDock")
	anim:Tween(self.BottomBar.Container, { Position = m.bottomPos or UDim2.new(0.5, 0, 1, -m.marginBottom) }, "OpenDock")
end

function Window:SetVisible(state, notifyHide)
	if self.Visible == state or self._animating then
		return
	end
	self.Visible = state
	self._animating = true

	local m = self._layoutMetrics
	local anim = self.Animator

	if state then
		-- Lepaskan fokus TextBox yang tertinggal saat membuka UI
		local focused = self.Utility.Services.UserInputService:GetFocusedTextBox()
		if focused then
			pcall(function() focused:ReleaseFocus() end)
		end
		if self.Sound then self.Sound:Play("Open") end
		self.MobileToggle:SetVisible(false)
		self:_syncGameUIHidden()
		self:PlayOpenAnimation()
		task.delay(0.28, function()
			self._animating = false
		end)
	else
		-- Lepaskan fokus TextBox milik UI saat disembunyikan agar tidak tetap bisa diketik saat tertutup
		local focused = self.Utility.Services.UserInputService:GetFocusedTextBox()
		if focused and self.ScreenGui and focused:IsDescendantOf(self.ScreenGui) then
			pcall(function() focused:ReleaseFocus() end)
		end
		if self.Sound then self.Sound:Play("Close") end
		self:_syncGameUIHidden()
		anim:Tween(self.LeftDock, { Position = UDim2.new(0, -(m.leftWidth + 40), 0, m.marginTop) }, "CloseDock")
		anim:Tween(self.RightPanel, { Position = UDim2.new(1, m.rightWidth + 40, 0, m.marginTop) }, "CloseDock")
		anim:Tween(self.BottomBar.Container, { Position = m.bottomHiddenPos or UDim2.new(0.5, 0, 1, 70) }, "CloseDock")
		task.delay(0.23, function()
			if not self.Visible and self.Root then
				self.Root.Visible = false
				local showFloat = self:IsMobile() or self.ShowFloatingOnPC
				self.MobileToggle:SetVisible(showFloat)
				-- Notifikasi hide hanya muncul jika ditekan dari tombol Hide di BottomBar (bukan via keybind K)
				if notifyHide == true and self.Notifications then
					local keyName = self.ToggleKey and self.ToggleKey.Name or "K"
					local msg
					if self:IsMobile() then
						msg = "Ketuk tombol melayang untuk membuka UI kembali."
					elseif showFloat then
						msg = "Tekan tombol [" .. keyName .. "] atau tombol melayang untuk membuka UI kembali."
					else
						msg = "Tekan tombol [" .. keyName .. "] untuk membuka UI kembali."
					end
					self.Notifications:Notify({
						Title = "UI Disembunyikan",
						Content = msg,
						Duration = 2.8,
						Type = "Info",
					})
				end
			end
			self._animating = false
		end)
	end
end

function Window:IsMobile()
	return self.Utility.IsMobile()
end

function Window:SetShowFloatingOnPC(state)
	self.ShowFloatingOnPC = state == true
	if not self.Visible then
		self.MobileToggle:SetVisible(self:IsMobile() or self.ShowFloatingOnPC)
	end
end

function Window:_syncPlatformVisibility()
	local mobile = self:IsMobile()
	if not self.Visible and self.MobileToggle then
		self.MobileToggle:SetVisible(mobile or self.ShowFloatingOnPC)
	end
	if self.SettingsPanel and self.SettingsPanel.UpdatePlatformVisibility then
		self.SettingsPanel:UpdatePlatformVisibility()
	end
	for _, meta in ipairs(self.Elements) do
		if meta.Type == "Keybind" and meta.Object and meta.Object.UpdatePlatformVisibility then
			meta.Object:UpdatePlatformVisibility()
		end
	end
end

function Window:Toggle()
	self:SetVisible(not self.Visible, false)
end

function Window:SetMatrixEnabled(state)
	self.MatrixEnabled = state == true
	if self.LeftMatrix then self.LeftMatrix:SetEnabled(self.MatrixEnabled) end
	if self.RightMatrix then self.RightMatrix:SetEnabled(self.MatrixEnabled) end
end

-- ============================================================
-- AUTO HIDE GAME UI (Map ScreenGuis + Mobile TouchGui + CoreGui)
-- Tetap menampilkan ESC Roblox, tombol burger Unibar, dan Mic!
-- Mendukung dynamic Exempt API agar fitur seperti Pengurang Koin tidak bentrok.
-- ============================================================
local HIDDEN_CORE_GUI_TYPES = {
	Enum.CoreGuiType.Backpack,
	Enum.CoreGuiType.PlayerList,
	Enum.CoreGuiType.EmotesMenu,
	Enum.CoreGuiType.Health,
	Enum.CoreGuiType.Chat,
}

function Window:_isGuiExempt(gui)
	if not gui or not gui:IsA("ScreenGui") then
		return true
	end
	if gui == self.ScreenGui then
		return true
	end
	local name = tostring(gui.Name or "")
	if string.sub(string.lower(name), 1, 5) == "kuroo" then
		return true
	end
	if self._exemptGuis[gui] or self._exemptGuis[name] then
		return true
	end
	local globalExempt = rawget(_G, "__KurooUI_ExemptGuis")
	if type(globalExempt) == "table" and (globalExempt[gui] or globalExempt[name]) then
		return true
	end
	return false
end

function Window:_hideSingleMapGui(gui)
	if not gui or not gui.Parent or not gui:IsA("ScreenGui") then
		return
	end
	if self:_isGuiExempt(gui) then
		return
	end
	if self._savedMapGuis[gui] == nil then
		self._savedMapGuis[gui] = gui.Enabled
	end
	pcall(function()
		gui.Enabled = false
	end)
	if not self._mapGuiPropConns[gui] then
		local ok, conn = pcall(function()
			return gui:GetPropertyChangedSignal("Enabled"):Connect(function()
				if not self._gameUiHidden then
					return
				end
				if self:_isGuiExempt(gui) then
					return
				end
				if gui.Parent and gui.Enabled then
					-- Catat bahwa map ingin UI ini aktif agar dikembalikan menyala saat UI kita ditutup
					self._savedMapGuis[gui] = true
					pcall(function()
						gui.Enabled = false
					end)
				end
			end)
		end)
		if ok and conn then
			self._mapGuiPropConns[gui] = conn
		end
	end
end

function Window:_releaseSingleMapGui(gui, forceEnableIfTrue)
	if not gui then
		return
	end
	local conn = self._mapGuiPropConns[gui]
	if conn then
		pcall(function() conn:Disconnect() end)
		self._mapGuiPropConns[gui] = nil
	end
	local orig = self._savedMapGuis[gui]
	self._savedMapGuis[gui] = nil
	if gui.Parent then
		if orig ~= nil then
			pcall(function() gui.Enabled = orig end)
		elseif forceEnableIfTrue then
			pcall(function() gui.Enabled = true end)
		end
	end
end

function Window:_applyHideGameUI()
	if self._gameUiHidden then
		return
	end
	if self._autoHideSuppressed or rawget(_G, "__KurooHUB_DroneHideUiActive") == true then
		return
	end
	self._gameUiHidden = true

	local starterGui = game:GetService("StarterGui")
	if not self._savedCoreGui then
		self._savedCoreGui = {}
		for _, cgType in ipairs(HIDDEN_CORE_GUI_TYPES) do
			local ok, cur = pcall(function()
				return starterGui:GetCoreGuiEnabled(cgType)
			end)
			self._savedCoreGui[cgType] = (ok and cur == true)
		end
	end
	for _, cgType in ipairs(HIDDEN_CORE_GUI_TYPES) do
		pcall(function()
			starterGui:SetCoreGuiEnabled(cgType, false)
		end)
	end

	local lp = self.Utility.Services.Players.LocalPlayer
	local pgui = lp and lp:FindFirstChildOfClass("PlayerGui")
	if pgui then
		for _, child in ipairs(pgui:GetChildren()) do
			if child:IsA("ScreenGui") then
				self:_hideSingleMapGui(child)
			end
		end
		if not self._mapGuiAddedConn then
			local ok, conn = pcall(function()
				return pgui.ChildAdded:Connect(function(ch)
					if self._gameUiHidden and ch:IsA("ScreenGui") then
						task.defer(function()
							if self._gameUiHidden and ch and ch.Parent then
								self:_hideSingleMapGui(ch)
							end
						end)
					end
				end)
			end)
			if ok and conn then
				self._mapGuiAddedConn = conn
			end
		end
	end
end

function Window:_restoreGameUI(forceRestore)
	if not self._gameUiHidden and not self._savedCoreGui and next(self._savedMapGuis) == nil then
		return
	end
	self._gameUiHidden = false

	if self._mapGuiAddedConn then
		pcall(function() self._mapGuiAddedConn:Disconnect() end)
		self._mapGuiAddedConn = nil
	end
	for gui, conn in pairs(self._mapGuiPropConns) do
		pcall(function() conn:Disconnect() end)
		self._mapGuiPropConns[gui] = nil
	end

	local skipVisualRestore = (not forceRestore) and (rawget(_G, "__KurooHUB_DroneHideUiActive") == true)
	if not skipVisualRestore then
		local starterGui = game:GetService("StarterGui")
		if self._savedCoreGui then
			for cgType, wasOn in pairs(self._savedCoreGui) do
				pcall(function()
					starterGui:SetCoreGuiEnabled(cgType, wasOn)
				end)
			end
		end
		for gui, wasOn in pairs(self._savedMapGuis) do
			if gui and gui.Parent then
				pcall(function()
					gui.Enabled = wasOn
				end)
			end
		end
	end

	self._savedCoreGui = nil
	table.clear(self._savedMapGuis)
end

function Window:_syncGameUIHidden()
	if self.Visible and self.AutoHideGameUI and not self._autoHideSuppressed then
		self:_applyHideGameUI()
	else
		self:_restoreGameUI(false)
	end
end

function Window:SetAutoHideGameUI(state)
	self.AutoHideGameUI = state == true
	self:_syncGameUIHidden()
	if self.SettingsPanel and self.SettingsPanel._refreshAutoHideSwitch then
		self.SettingsPanel._refreshAutoHideSwitch(true)
	end
end

function Window:SetAutoHideSuppressed(suppressed)
	local nextVal = suppressed == true
	if self._autoHideSuppressed == nextVal then
		return
	end
	if nextVal then
		-- Kembalikan dulu UI game ke kondisi asli sebelum sistem lain (misal Drone Hide UI) mengambil snapshot
		self:_restoreGameUI(true)
		self._autoHideSuppressed = true
	else
		self._autoHideSuppressed = false
		self:_syncGameUIHidden()
	end
end

function Window:SetGuiExempt(guiOrName, exempt)
	if guiOrName == nil then
		return
	end
	local isExempt = exempt == true
	self._exemptGuis[guiOrName] = isExempt and true or nil

	local lp = self.Utility.Services.Players.LocalPlayer
	local pgui = lp and lp:FindFirstChildOfClass("PlayerGui")
	if not pgui then
		return
	end

	local targetGui = nil
	if typeof(guiOrName) == "Instance" and guiOrName:IsA("ScreenGui") then
		targetGui = guiOrName
	elseif type(guiOrName) == "string" then
		targetGui = pgui:FindFirstChild(guiOrName)
	end

	if targetGui and targetGui:IsA("ScreenGui") then
		if isExempt then
			self:_releaseSingleMapGui(targetGui, true)
		elseif self._gameUiHidden then
			self:_hideSingleMapGui(targetGui)
		end
	end
end

function Window:SetWatermarkEnabled(state)
	self.WatermarkEnabled = state == true
	if self.Watermark then
		self.Watermark:SetEnabled(self.WatermarkEnabled)
	end
	if self._applyResponsiveLayout then
		self._applyResponsiveLayout()
	end
	if self.SettingsPanel and self.SettingsPanel._refreshWatermarkSwitch then
		self.SettingsPanel._refreshWatermarkSwitch(true)
	end
end

function Window:SetOpacity(opacity)
	local clamped = math.clamp(tonumber(opacity) or 0.92, 0.20, 1.00)
	self.BgOpacity = clamped
	local dockTrans = math.clamp(1 - clamped, 0, 0.80)

	if self.LeftDock then
		self.LeftDock.BackgroundTransparency = dockTrans
	end
	if self.RightPanel then
		self.RightPanel.BackgroundTransparency = dockTrans
	end
	if self.BottomBar and self.BottomBar.GlassBar then
		self.BottomBar.GlassBar.BackgroundTransparency = dockTrans
	end
	if self.Watermark and self.Watermark.SetOpacity then
		self.Watermark:SetOpacity(clamped)
	end
	if self.SettingsPanel and self.SettingsPanel._refreshOpacitySlider then
		self.SettingsPanel._refreshOpacitySlider()
	end
end

-- Switch Right Panel between Active Theme Glass, VIP Purple Glass + Shimmer (Premium), and Golden Glass + Shimmer (Special)
function Window:_updateRightPanelStyle()
	if not self.RightBevel then
		return
	end
	local overlayOpen = (self.SettingsPanel and self.SettingsPanel.Open) or (self.SearchPanel and self.SearchPanel.Open)
	local isPremiumRight = (not overlayOpen) and self.ActiveTab and self.ActiveTab.IsPremium == true
	local isSpecialRight = (not overlayOpen) and (not isPremiumRight) and self.ActiveTab and self.ActiveTab.IsSpecial == true

	if isPremiumRight then
		self.RightBevel:SetGradient(Color3.fromHex("#4C1D95"), Color3.fromHex("#120526"))
		self.RightBevel:SetState("raised", Color3.fromHex("#E9D5FF"))
		if self.RightShimmerBar then
			self.RightShimmerBar.BackgroundColor3 = Color3.fromHex("#F0ABFC")
		end
		if self.RightShimmerWrap then
			self.RightShimmerWrap.Visible = true
		end
		if self.RightMatrix then
			self.RightMatrix:SetGlyphMode("default")
			self.RightMatrix:SetColor(Color3.fromHex("#E040FB"), self.Animator)
		end
		if self.NewYearFX then
			self.NewYearFX:SetRightSuppressed(true)
		end
	elseif isSpecialRight then
		self.RightBevel:SetGradient(Color3.fromHex("#7A5406"), Color3.fromHex("#170F02"))
		self.RightBevel:SetState("raised", Color3.fromHex("#FEF08A"))
		if self.RightShimmerBar then
			self.RightShimmerBar.BackgroundColor3 = Color3.fromHex("#FEF08A")
		end
		if self.RightShimmerWrap then
			self.RightShimmerWrap.Visible = true
		end
		if self.RightMatrix then
			self.RightMatrix:SetGlyphMode("default")
			self.RightMatrix:SetColor(Color3.fromHex("#FFE600"), self.Animator)
		end
		if self.NewYearFX then
			self.NewYearFX:SetRightSuppressed(true)
		end
	else
		local pal = self.Theme.Palette
		local isNY = pal and pal.IsNewYear2027 == true
		self.RightBevel:SetGradient(pal.SurfaceTop, pal.SurfaceBottom)
		self.RightBevel:SetState("raised", pal.BorderSubtle)
		if self.RightShimmerWrap then
			self.RightShimmerWrap.Visible = false
		end
		if self.RightMatrix then
			self.RightMatrix:SetGlyphMode(isNY and "newyear2027" or "default")
			self.RightMatrix:SetColor(pal.MatrixNeon or pal.AccentSoft, self.Animator)
		end
		if self.NewYearFX then
			self.NewYearFX:SetRightSuppressed(false)
		end
	end
end

function Window:SetTheme(themeName)
	return self.Theme:SetTheme(themeName, true)
end

function Window:RegisterTheme(name, palette)
	self.Theme:RegisterTheme(name, palette)
end

function Window:Notify(config)
	if self.Notifications then
		return self.Notifications:Notify(config)
	end
	return nil
end

function Window:ResetAllToggles(silent)
	for _, meta in ipairs(self.Elements) do
		if meta.Type == "Toggle" and meta.Object and type(meta.Object.Set) == "function" then
			meta.Object:Set(false, silent)
		end
	end
end

function Window:ResetAll(silent)
	for _, meta in ipairs(self.Elements) do
		if meta.Object and type(meta.Object.Reset) == "function" then
			meta.Object:Reset(silent)
		end
	end
end

function Window:SaveConfig(name)
	if self.ConfigManager then
		return self.ConfigManager:Save(name)
	end
	return false, "ConfigManager tidak tersedia."
end

function Window:LoadConfig(name)
	if self.ConfigManager then
		return self.ConfigManager:Load(name)
	end
	return false, "ConfigManager tidak tersedia."
end

function Window:LoadAutoloadConfig()
	if self.ConfigManager then
		return self.ConfigManager:LoadAutoload()
	end
	return false, "ConfigManager tidak tersedia."
end

function Window:Destroy()
	self:_restoreGameUI(true)
	self.Signals:Destroy()
end

return Window
