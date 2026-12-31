-- KurooUI V3 | Systems/SearchPanel.lua
-- Global Search across all Tabs, Sections, and Components (3D Embossed Glass, Live Theme Sync, Staggered Slide-In, SFX)

local SearchPanel = {}
SearchPanel.__index = SearchPanel

local PREMIUM_ROW = {
	CardTop = Color3.fromHex("#3B1670"),
	CardBottom = Color3.fromHex("#16072C"),
	HoverTop = Color3.fromHex("#522096"),
	Rim = Color3.fromHex("#E9D5FF"),
	BadgeBg = Color3.fromHex("#240B47"),
	BadgeText = Color3.fromHex("#E9D5FF"),
	TextPrimary = Color3.fromHex("#FAF5FF"),
	TextSecondary = Color3.fromHex("#C4B5FD"),
}

local SPECIAL_ROW = {
	CardTop = Color3.fromHex("#593D08"),
	CardBottom = Color3.fromHex("#1E1403"),
	HoverTop = Color3.fromHex("#734F0B"),
	Rim = Color3.fromHex("#FEF08A"),
	BadgeBg = Color3.fromHex("#362406"),
	BadgeText = Color3.fromHex("#FEF08A"),
	TextPrimary = Color3.fromHex("#FFFBEB"),
	TextSecondary = Color3.fromHex("#FDE68A"),
}

function SearchPanel.new(window)
	local util = window.Utility
	local theme = window.Theme
	local anim = window.Animator
	local icons = window.Icons
	local signals = window.Signals

	local self = setmetatable({
		Window = window,
		Open = false,
		_resultItems = {},
		_animGen = 0,
		_inputFocused = false,
	}, SearchPanel)

	local panel = util.Create("Frame", {
		Name = "GlobalSearchPanel",
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		Visible = false,
		ZIndex = 12,
		Parent = window.RightPanel,
	})

	-- Header bar (50px height to align cleanly with LeftDock divider)
	local header = util.Create("Frame", {
		Name = "Header",
		Size = UDim2.new(1, 0, 0, 50),
		BackgroundTransparency = 1,
		ZIndex = 13,
		Parent = panel,
	})
	util.AddPadding(header, 0, 12, 0, 14)

	local titleWrap = util.Create("Frame", {
		Name = "TitleWrap",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, -36, 1, 0),
		ZIndex = 14,
		Parent = header,
	})
	util.Create("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 8),
		Parent = titleWrap,
	})

	local headerIcon = icons:Create(titleWrap, "search", 16, theme:Get("AccentSoft"))
	headerIcon.LayoutOrder = 1
	headerIcon.ZIndex = 14

	local headerTitle = util.Create("TextLabel", {
		Name = "Title",
		LayoutOrder = 2,
		BackgroundTransparency = 1,
		Size = UDim2.new(1, -24, 1, 0),
		Text = "Global Search",
		Font = Enum.Font.SpecialElite,
		TextSize = 14,
		TextColor3 = theme:Get("TextPrimary"),
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 14,
		Parent = titleWrap,
	})
	theme:Bind(headerTitle, "TextColor3", "TextPrimary")

	-- Tactile 3D Embossed Close Button
	local closeBtn = util.Create("TextButton", {
		Name = "CloseBtn",
		AutoButtonColor = false,
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.fromOffset(28, 28),
		BackgroundTransparency = 0.14,
		Text = "",
		ClipsDescendants = true,
		ZIndex = 14,
		Parent = header,
	})
	util.AddCorner(closeBtn, 8)
	local closeBevel = util.AddGlassBevel(closeBtn, {
		TopColor = theme:Get("CardTop"),
		BottomColor = theme:Get("CardBottom"),
		LightColor = theme:Get("BorderSubtle"),
		State = "raised",
		Thickness = 1.15,
		ZIndex = 16,
	})
	local closeIcon = icons:Create(closeBtn, "x", 14, theme:Get("TextSecondary"))
	closeIcon.AnchorPoint = Vector2.new(0.5, 0.5)
	closeIcon.Position = UDim2.new(0.5, 0, 0.5, 0)
	closeIcon.ZIndex = 15

	signals:Connect(closeBtn.MouseEnter, function()
		closeBevel:SetGradient(theme:Get("SurfaceHover"), theme:Get("CardBottom"))
		icons:SetColor(closeIcon, theme:Get("TextPrimary"), anim)
	end)
	signals:Connect(closeBtn.MouseLeave, function()
		closeBevel:SetGradient(theme:Get("CardTop"), theme:Get("CardBottom"))
		closeBevel:SetState("raised", theme:Get("BorderSubtle"))
		icons:SetColor(closeIcon, theme:Get("TextSecondary"), anim)
	end)
	signals:Connect(closeBtn.MouseButton1Down, function()
		closeBevel:SetState("pressed", theme:Get("AccentSoft"))
	end)
	signals:Connect(closeBtn.MouseButton1Up, function()
		closeBevel:SetState("raised", theme:Get("BorderSubtle"))
	end)

	local div = util.Create("Frame", {
		Name = "Divider",
		Size = UDim2.new(1, -24, 0, 1),
		Position = UDim2.new(0, 12, 0, 50),
		BackgroundColor3 = theme:Get("BorderSubtle"),
		BackgroundTransparency = 0.84,
		BorderSizePixel = 0,
		ZIndex = 13,
		Parent = panel,
	})
	theme:Bind(div, "BackgroundColor3", "BorderSubtle")

	-- Recessed 3D Glass Search Input Well
	local inputWrap = util.Create("Frame", {
		Name = "SearchWrap",
		Position = UDim2.new(0, 12, 0, 60),
		Size = UDim2.new(1, -24, 0, 36),
		BackgroundTransparency = 0.14,
		ClipsDescendants = true,
		ZIndex = 13,
		Parent = panel,
	})
	util.AddCorner(inputWrap, 9)
	local inputBevel = util.AddGlassBevel(inputWrap, {
		TopColor = theme:Get("CardTop"),
		BottomColor = theme:Get("CardBottom"),
		LightColor = theme:Get("BorderSubtle"),
		State = "pressed",
		Thickness = 1.2,
		SkipInnerStrips = true,
	})

	local inputIcon = icons:Create(inputWrap, "search", 14, theme:Get("TextSecondary"))
	inputIcon.AnchorPoint = Vector2.new(0, 0.5)
	inputIcon.Position = UDim2.new(0, 10, 0.5, 0)
	inputIcon.ZIndex = 15

	local searchBox = util.Create("TextBox", {
		Name = "SearchInput",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, -56, 1, 0),
		Position = UDim2.new(0, 30, 0, 0),
		Text = "",
		PlaceholderText = "Cari fitur, toggle, slider, tab...",
		PlaceholderColor3 = theme:Get("TextSecondary"),
		Font = Enum.Font.SpecialElite,
		TextSize = 12,
		TextColor3 = theme:Get("TextPrimary"),
		TextXAlignment = Enum.TextXAlignment.Left,
		ClearTextOnFocus = false,
		ZIndex = 15,
		Parent = inputWrap,
	})
	theme:Bind(searchBox, "TextColor3", "TextPrimary")
	theme:Bind(searchBox, "PlaceholderColor3", "TextSecondary")

	local clearBtn = util.Create("TextButton", {
		Name = "ClearBtn",
		AutoButtonColor = false,
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -6, 0.5, 0),
		Size = UDim2.fromOffset(22, 22),
		BackgroundTransparency = 1,
		Text = "",
		Visible = false,
		ZIndex = 15,
		Parent = inputWrap,
	})
	local clearIcon = icons:Create(clearBtn, "x", 13, theme:Get("TextSecondary"))
	clearIcon.AnchorPoint = Vector2.new(0.5, 0.5)
	clearIcon.Position = UDim2.new(0.5, 0, 0.5, 0)
	clearIcon.ZIndex = 16

	signals:Connect(searchBox.Focused, function()
		self._inputFocused = true
		inputBevel:SetState("pressed", theme:Get("AccentSoft"))
		icons:SetColor(inputIcon, theme:Get("AccentSoft"), anim)
	end)
	signals:Connect(searchBox.FocusLost, function()
		self._inputFocused = false
		inputBevel:SetState("pressed", theme:Get("BorderSubtle"))
		icons:SetColor(inputIcon, theme:Get("TextSecondary"), anim)
	end)

	-- Result count label
	local countLbl = util.Create("TextLabel", {
		Name = "CountLabel",
		Position = UDim2.new(0, 14, 0, 102),
		Size = UDim2.new(1, -28, 0, 16),
		BackgroundTransparency = 1,
		Text = "Menampilkan semua fitur",
		Font = Enum.Font.SpecialElite,
		TextSize = 11,
		TextColor3 = theme:Get("TextSecondary"),
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 13,
		Parent = panel,
	})
	theme:Bind(countLbl, "TextColor3", "TextSecondary")

	-- Results ScrollingFrame
	local resultsScroll = util.Create("ScrollingFrame", {
		Name = "Results",
		Position = UDim2.new(0, 0, 0, 122),
		Size = UDim2.new(1, 0, 1, -122),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 3,
		ScrollBarImageColor3 = theme:Get("Accent"),
		ScrollBarImageTransparency = 0.30,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		ClipsDescendants = true,
		ZIndex = 13,
		Parent = panel,
	})
	util.AddPadding(resultsScroll, 4, 12, 14, 12)
	util.Create("UIListLayout", {
		FillDirection = Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 7),
		Parent = resultsScroll,
	})
	theme:Bind(resultsScroll, "ScrollBarImageColor3", "Accent")

	self.Panel = panel
	self.SearchBox = searchBox
	self.ClearBtn = clearBtn
	self.CountLabel = countLbl
	self.ResultsScroll = resultsScroll

	-- Live Theme Sync across header, close button, input well, and all active result cards
	theme:OnChanged(function(_, pal)
		icons:SetColor(headerIcon, pal.AccentSoft, anim)
		icons:SetColor(closeIcon, pal.TextSecondary, anim)
		icons:SetColor(clearIcon, pal.TextSecondary, anim)
		icons:SetColor(inputIcon, self._inputFocused and pal.AccentSoft or pal.TextSecondary, anim)

		closeBevel:SetGradient(pal.CardTop, pal.CardBottom)
		closeBevel:SetState("raised", pal.BorderSubtle)

		inputBevel:SetGradient(pal.CardTop, pal.CardBottom)
		inputBevel:SetState("pressed", self._inputFocused and pal.AccentSoft or pal.BorderSubtle)

		if self.Open then
			self:RefreshResults(searchBox.Text, false)
		end
	end)

	signals:Connect(closeBtn.MouseButton1Click, function()
		if window.Sound then window.Sound:Play("Click") end
		self:SetOpen(false)
	end)

	signals:Connect(clearBtn.MouseButton1Click, function()
		if window.Sound then window.Sound:Play("Click") end
		searchBox.Text = ""
		self:RefreshResults("", false)
	end)

	signals:Connect(searchBox:GetPropertyChangedSignal("Text"), function()
		clearBtn.Visible = #searchBox.Text > 0
		self:RefreshResults(searchBox.Text, false)
	end)

	return self
end

function SearchPanel:RefreshResults(query, animateStagger)
	local util = self.Window.Utility
	local theme = self.Window.Theme
	local anim = self.Window.Animator
	local signals = self.Window.Signals

	self._animGen += 1
	local gen = self._animGen

	for _, item in ipairs(self._resultItems) do
		if item and item.Parent then
			item:Destroy()
		end
	end
	table.clear(self._resultItems)

	local q = tostring(query or ""):lower():gsub("^%s+", ""):gsub("%s+$", "")
	local matches = {}

	for _, meta in ipairs(self.Window.Elements) do
		if meta.Title and meta.Tab and meta.Section then
			local hay = (meta.Title .. " " .. (meta.Type or "") .. " " .. meta.Tab.Title .. " " .. meta.Section.Title):lower()
			if q == "" or hay:find(q, 1, true) then
				table.insert(matches, meta)
			end
		end
	end

	if #matches == 0 then
		self.CountLabel.Text = "Tidak ada hasil untuk \"" .. query .. "\""
		return
	end

	self.CountLabel.Text = (q == "")
		and ("Semua fitur (" .. tostring(#matches) .. ")")
		or ("Ditemukan " .. tostring(#matches) .. " hasil")

	for idx, meta in ipairs(matches) do
		local isPrem = meta.Tab.IsPremium == true
		local isSpec = (not isPrem) and (meta.Tab.IsSpecial == true)
		local palRow = isPrem and PREMIUM_ROW or (isSpec and SPECIAL_ROW or nil)
		local cardTop = palRow and palRow.CardTop or theme:Get("CardTop")
		local cardBot = palRow and palRow.CardBottom or theme:Get("CardBottom")
		local hoverTop = palRow and palRow.HoverTop or theme:Get("SurfaceHover")
		local rimSubtle = palRow and palRow.Rim or theme:Get("BorderSubtle")
		local rimActive = palRow and palRow.Rim or theme:Get("AccentSoft")
		local titleCol = palRow and palRow.TextPrimary or theme:Get("TextPrimary")
		local subCol = palRow and palRow.TextSecondary or theme:Get("TextSecondary")
		local badgeBg = palRow and palRow.BadgeBg or theme:Get("SurfacePrimary")
		local badgeTxt = palRow and palRow.BadgeText or theme:Get("AccentSoft")

		-- Slot wrapper enables smooth X Staggered Slide-In inside UIListLayout
		local slot = util.Create("Frame", {
			Name = "SearchSlot_" .. idx,
			LayoutOrder = idx,
			Size = UDim2.new(1, 0, 0, 46),
			BackgroundTransparency = 1,
			ClipsDescendants = false,
			ZIndex = 14,
			Parent = self.ResultsScroll,
		})

		local row = util.Create("TextButton", {
			Name = "SearchItem_" .. idx,
			AutoButtonColor = false,
			Size = UDim2.new(1, 0, 1, 0),
			Position = UDim2.new(0, 0, 0, 0),
			BackgroundTransparency = theme:Get("CardTransparency"),
			Text = "",
			ClipsDescendants = true,
			ZIndex = 14,
			Parent = slot,
		})
		util.AddCorner(row, 9)
		util.AddPadding(row, 6, 10, 6, 11)

		local rowBevel = util.AddGlassBevel(row, {
			TopColor = cardTop,
			BottomColor = cardBot,
			LightColor = rimSubtle,
			State = "raised",
			Thickness = 1.15,
			SkipInnerStrips = true,
		})

		util.Create("TextLabel", {
			Name = "Title",
			BackgroundTransparency = 1,
			Size = UDim2.new(1, -76, 0, 17),
			Text = meta.Title,
			Font = Enum.Font.SpecialElite,
			TextSize = 12,
			TextColor3 = titleCol,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 15,
			Parent = row,
		})

		util.Create("TextLabel", {
			Name = "Path",
			BackgroundTransparency = 1,
			Position = UDim2.new(0, 0, 0, 18),
			Size = UDim2.new(1, -76, 0, 14),
			Text = (isPrem and "[VIP] " or (isSpec and "[SPECIAL] " or "")) .. meta.Tab.Title .. " > " .. meta.Section.Title,
			Font = Enum.Font.SpecialElite,
			TextSize = 10,
			TextColor3 = subCol,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 15,
			Parent = row,
		})

		local badge = util.Create("TextLabel", {
			Name = "TypeBadge",
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, 0, 0.5, 0),
			AutomaticSize = Enum.AutomaticSize.X,
			Size = UDim2.new(0, 0, 0, 20),
			BackgroundColor3 = badgeBg,
			BackgroundTransparency = 0.22,
			Text = meta.Type or "Item",
			Font = Enum.Font.SpecialElite,
			TextSize = 10,
			TextColor3 = badgeTxt,
			ZIndex = 15,
			Parent = row,
		})
		util.AddCorner(badge, 6)
		util.AddPadding(badge, 0, 7, 0, 7)
		util.AddStroke(badge, rimActive, 1, 0.65)

		signals:Connect(row.MouseEnter, function()
			rowBevel:SetGradient(hoverTop, cardBot)
			rowBevel:SetState("raised", rimActive)
			anim:Tween(row, { BackgroundTransparency = 0.06 }, "Hover")
		end)
		signals:Connect(row.MouseLeave, function()
			rowBevel:SetGradient(cardTop, cardBot)
			rowBevel:SetState("raised", rimSubtle)
			anim:Tween(row, { BackgroundTransparency = theme:Get("CardTransparency") }, "Hover")
		end)
		signals:Connect(row.MouseButton1Down, function()
			rowBevel:SetState("pressed", rimActive)
		end)
		signals:Connect(row.MouseButton1Up, function()
			rowBevel:SetState("raised", rimActive)
		end)
		signals:Connect(row.MouseButton1Click, function()
			if self.Window.Sound then self.Window.Sound:Play("Section") end
			self:SetOpen(false)
			self.Window:SelectTab(meta.Tab)
			meta.Tab:SelectSection(meta.Section, false, true)
			-- Briefly pulse highlight on target component's 3D glass bevel
			if meta.Object and meta.Object.Bevel then
				local targetBevel = meta.Object.Bevel
				local targetTheme = meta.Section:GetTheme()
				targetBevel:SetState("pressed", targetTheme:Get("AccentSoft"))
				task.delay(0.85, function()
					if meta.Frame and meta.Frame.Parent then
						targetBevel:SetState("raised", targetTheme:Get("BorderSubtle"))
					end
				end)
			end
		end)

		if animateStagger and idx <= 10 then
			local delaySec = (idx - 1) * 0.025
			row.Position = UDim2.new(0, 32, 0, 0)
			if delaySec == 0 then
				anim:Tween(row, { Position = UDim2.new(0, 0, 0, 0) }, "StaggerIn")
			else
				task.delay(delaySec, function()
					if self._animGen == gen and row and row.Parent then
						anim:Tween(row, { Position = UDim2.new(0, 0, 0, 0) }, "StaggerIn")
					end
				end)
			end
		end

		table.insert(self._resultItems, slot)
	end
end

function SearchPanel:SetOpen(isOpen)
	self.Open = isOpen
	if isOpen then
		if self.Window.SettingsPanel and self.Window.SettingsPanel.Open then
			self.Window.SettingsPanel:SetOpen(false)
		end
		if self.Window.SectionBarWrap then self.Window.SectionBarWrap.Visible = false end
		if self.Window.ContentHolder then self.Window.ContentHolder.Visible = false end
		self.Panel.Visible = true
		self.Panel.Position = UDim2.new(0, 0, 0, 0)
		self:RefreshResults(self.SearchBox.Text, true)
		if self.Window.BottomBar and self.Window.BottomBar.SetActive then
			self.Window.BottomBar:SetActive("Search", true)
		end
	else
		self._animGen += 1
		if self.SearchBox and self.SearchBox:IsFocused() then
			pcall(function() self.SearchBox:ReleaseFocus() end)
		end
		self.Panel.Visible = false
		if not (self.Window.SettingsPanel and self.Window.SettingsPanel.Open) then
			if self.Window.SectionBarWrap then self.Window.SectionBarWrap.Visible = true end
			if self.Window.ContentHolder then self.Window.ContentHolder.Visible = true end
		end
		if self.Window.BottomBar and self.Window.BottomBar.SetActive then
			self.Window.BottomBar:SetActive("Search", false)
		end
	end
	if self.Window._updateRightPanelStyle then
		self.Window:_updateRightPanelStyle()
	end
end

function SearchPanel:Toggle()
	self:SetOpen(not self.Open)
end

return SearchPanel
