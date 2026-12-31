-- KurooUI V3 | Components/Dropdown.lua
-- Collapsible Single-Select & Multi-Select Dropdown with optional Search & Refresh()

local Dropdown = {}
Dropdown.__index = Dropdown

function Dropdown.new(section, config)
	config = config or {}
	local window = section.Window
	local util = window.Utility
	local theme = section:GetTheme()
	local anim = window.Animator
	local signals = window.Signals

	local isMulti = config.Multi == true
	local initialOptions = type(config.Options) == "table" and config.Options or {}

	local initialValue
	if isMulti then
		initialValue = {}
		if type(config.Default) == "table" then
			for _, v in ipairs(config.Default) do
				initialValue[v] = true
			end
		end
	else
		initialValue = config.Default or initialOptions[1]
	end

	local self = setmetatable({
		Section = section,
		Window = window,
		Type = "Dropdown",
		Title = config.Title or "Dropdown",
		Description = config.Description,
		Flag = config.Flag,
		Multi = isMulti,
		Searchable = config.Searchable == true,
		Options = {},
		Default = isMulti and (type(config.Default) == "table" and config.Default or {}) or (config.Default or initialOptions[1]),
		Value = initialValue,
		Open = false,
		Callback = config.Callback or function() end,
		_optionButtons = {},
	}, Dropdown)

	local hasDesc = type(self.Description) == "string" and #self.Description > 0

	local card = util.Create("Frame", {
		Name = "Dropdown_" .. self.Title,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = theme:Get("CardTransparency"),
		ClipsDescendants = true,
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
	local stroke = bevel.Stroke
	util.Create("UIListLayout", {
		FillDirection = Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 6),
		Parent = card,
	})

	-- Header Button (click to expand/collapse)
	local headerBtn = util.Create("TextButton", {
		Name = "Header",
		LayoutOrder = 1,
		AutoButtonColor = false,
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, hasDesc and 34 or 22),
		Text = "",
		Parent = card,
	})

	local titleLbl = util.Create("TextLabel", {
		Name = "Title",
		BackgroundTransparency = 1,
		Size = UDim2.new(0.55, 0, 0, 16),
		Position = UDim2.new(0, 0, 0, hasDesc and 0 or 3),
		Text = self.Title,
		Font = Enum.Font.SpecialElite,
		TextSize = 13,
		TextColor3 = theme:Get("TextPrimary"),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = headerBtn,
	})

	if hasDesc then
		local descLbl = util.Create("TextLabel", {
			Name = "Description",
			BackgroundTransparency = 1,
			Size = UDim2.new(0.65, 0, 0, 14),
			Position = UDim2.new(0, 0, 0, 18),
			Text = self.Description,
			Font = Enum.Font.SpecialElite,
			TextSize = 11,
			TextColor3 = theme:Get("TextSecondary"),
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			Parent = headerBtn,
		})
		theme:Bind(descLbl, "TextColor3", "TextSecondary")
	end

	local selectedLbl = util.Create("TextLabel", {
		Name = "Selected",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -20, 0.5, 0),
		Size = UDim2.new(0.40, 0, 0, 20),
		BackgroundTransparency = 1,
		Text = "",
		Font = Enum.Font.SpecialElite,
		TextSize = 11,
		TextColor3 = theme:Get("AccentSoft"),
		TextXAlignment = Enum.TextXAlignment.Right,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = headerBtn,
	})

	local chevron = window.Icons:Create(headerBtn, "chevron-down", 14, theme:Get("TextSecondary"))
	chevron.AnchorPoint = Vector2.new(1, 0.5)
	chevron.Position = UDim2.new(1, 0, 0.5, 0)

	-- Collapsible Drawer
	local drawer = util.Create("Frame", {
		Name = "Drawer",
		LayoutOrder = 2,
		Size = UDim2.new(1, 0, 0, 0),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		Visible = false,
		Parent = card,
	})
	util.Create("UIListLayout", {
		FillDirection = Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 5),
		Parent = drawer,
	})

	local searchBox = nil
	if self.Searchable then
		searchBox = util.Create("TextBox", {
			Name = "SearchBox",
			LayoutOrder = 1,
			Size = UDim2.new(1, 0, 0, 26),
			BackgroundColor3 = theme:Get("SurfacePrimary"),
			BackgroundTransparency = 0.15,
			PlaceholderText = "Cari opsi...",
			PlaceholderColor3 = theme:Get("TextSecondary"),
			Text = "",
			Font = Enum.Font.SpecialElite,
			TextSize = 11,
			TextColor3 = theme:Get("TextPrimary"),
			TextXAlignment = Enum.TextXAlignment.Left,
			ClearTextOnFocus = false,
			Parent = drawer,
		})
		util.AddCorner(searchBox, 6)
		util.AddPadding(searchBox, 0, 8, 0, 8)
		util.AddStroke(searchBox, theme:Get("BorderSubtle"), 1, 0.88)
		theme:Bind(searchBox, "BackgroundColor3", "SurfacePrimary")
		theme:Bind(searchBox, "TextColor3", "TextPrimary")
	end

	local listScroll = util.Create("ScrollingFrame", {
		Name = "List",
		LayoutOrder = 2,
		Size = UDim2.new(1, 0, 0, 120),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 2,
		ScrollBarImageColor3 = theme:Get("Accent"),
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		Parent = drawer,
	})
	util.Create("UIListLayout", {
		FillDirection = Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 4),
		Parent = listScroll,
	})

	self.Frame = card
	self.Bevel = bevel
	self.Stroke = stroke
	self.SelectedLabel = selectedLbl
	self.Chevron = chevron
	self.Drawer = drawer
	self.ListScroll = listScroll
	self.SearchBox = searchBox

	theme:Bind(titleLbl, "TextColor3", "TextPrimary")
	theme:Bind(selectedLbl, "TextColor3", "AccentSoft")
	theme:Bind(chevron, "ImageColor3", "TextSecondary")
	theme:Bind(listScroll, "ScrollBarImageColor3", "Accent")

	signals:Connect(headerBtn.MouseButton1Click, function()
		if window.Sound then
			window.Sound:Play("Click")
		end
		self:SetOpen(not self.Open)
	end)

	if searchBox then
		signals:Connect(searchBox:GetPropertyChangedSignal("Text"), function()
			local q = searchBox.Text:lower()
			for _, item in ipairs(self._optionButtons) do
				item.Button.Visible = (q == "") or (item.Label:lower():find(q, 1, true) ~= nil)
			end
		end)
	end

	theme:OnChanged(function(_, pal)
		bevel:SetGradient(pal.CardTop, pal.CardBottom)
		bevel:SetState(self.Open and "pressed" or "raised", self.Open and pal.AccentSoft or pal.BorderSubtle)
		self:_updateOptionVisuals()
	end)

	self:Refresh(initialOptions, true)
	self:_updateSelectedText()

	window:RegisterElement({
		Type = "Dropdown",
		Title = self.Title,
		Flag = self.Flag,
		Tab = section.Tab,
		Section = section,
		Frame = card,
		Object = self,
	})

	if self.Flag then
		window.Flags[self.Flag] = self:Get()
	end

	return self
end

function Dropdown:_getTargetDrawerHeight()
	local count = #self.Options
	local listH = math.min(count * 30, 136)
	local searchH = self.Searchable and 31 or 0
	return math.max(30, listH + searchH)
end

function Dropdown:SetOpen(isOpen)
	self.Open = isOpen
	local anim = self.Window.Animator
	local theme = self.Section:GetTheme()

	if isOpen then
		self.Drawer.Visible = true
		local listH = math.min(#self.Options * 30, 136)
		self.ListScroll.Size = UDim2.new(1, 0, 0, math.max(28, listH))
		local targetH = self:_getTargetDrawerHeight()
		anim:Tween(self.Drawer, { Size = UDim2.new(1, 0, 0, targetH) }, "Dropdown")
		anim:Tween(self.Chevron, { Rotation = 180 }, "Dropdown")
		self.Bevel:SetState("pressed", theme:Get("AccentSoft"))
	else
		anim:Tween(self.Drawer, { Size = UDim2.new(1, 0, 0, 0) }, "Dropdown")
		anim:Tween(self.Chevron, { Rotation = 0 }, "Dropdown")
		self.Bevel:SetState("raised", theme:Get("BorderSubtle"))
		task.delay(0.20, function()
			if not self.Open and self.Drawer then
				self.Drawer.Visible = false
			end
		end)
	end
end

function Dropdown:_updateSelectedText()
	if self.Multi then
		local picked = {}
		for _, opt in ipairs(self.Options) do
			if self.Value[opt] then
				table.insert(picked, tostring(opt))
			end
		end
		if #picked == 0 then
			self.SelectedLabel.Text = "None"
		elseif #picked <= 2 then
			self.SelectedLabel.Text = table.concat(picked, ", ")
		else
			self.SelectedLabel.Text = tostring(#picked) .. " selected"
		end
	else
		self.SelectedLabel.Text = self.Value ~= nil and tostring(self.Value) or "None"
	end
end

function Dropdown:_updateOptionVisuals()
	local theme = self.Section:GetTheme()
	for _, item in ipairs(self._optionButtons) do
		local selected = self.Multi and (self.Value[item.Value] == true) or (self.Value == item.Value)
		item.Button.BackgroundColor3 = selected and theme:Get("SurfaceActive") or theme:Get("SurfacePrimary")
		item.Button.BackgroundTransparency = selected and 0.12 or 0.35
		item.TextLabel.TextColor3 = selected and theme:Get("TextPrimary") or theme:Get("TextSecondary")
		item.TextLabel.Font = selected and Enum.Font.SpecialElite or Enum.Font.SpecialElite
		item.Dot.BackgroundColor3 = theme:Get("Accent")
		item.Dot.Visible = selected
	end
end

function Dropdown:Refresh(newOptions, keepSelection)
	local util = self.Window.Utility
	local theme = self.Section:GetTheme()
	local signals = self.Window.Signals

	for _, item in ipairs(self._optionButtons) do
		if item.Button then
			item.Button:Destroy()
		end
	end
	table.clear(self._optionButtons)

	self.Options = {}
	for _, opt in ipairs(newOptions or {}) do
		table.insert(self.Options, opt)
	end

	if not keepSelection then
		if self.Multi then
			self.Value = {}
		else
			self.Value = self.Options[1]
		end
	end

	for idx, opt in ipairs(self.Options) do
		local optStr = tostring(opt)
		local btn = util.Create("TextButton", {
			Name = "Opt_" .. idx,
			LayoutOrder = idx,
			AutoButtonColor = false,
			Size = UDim2.new(1, 0, 0, 26),
			BackgroundColor3 = theme:Get("SurfacePrimary"),
			BackgroundTransparency = 0.35,
			Text = "",
			Parent = self.ListScroll,
		})
		util.AddCorner(btn, 6)
		util.AddPadding(btn, 0, 8, 0, 8)

		local lbl = util.Create("TextLabel", {
			Name = "Label",
			BackgroundTransparency = 1,
			Size = UDim2.new(1, -14, 1, 0),
			Text = optStr,
			Font = Enum.Font.SpecialElite,
			TextSize = 12,
			TextColor3 = theme:Get("TextSecondary"),
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			Parent = btn,
		})

		local dot = util.Create("Frame", {
			Name = "Dot",
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, 0, 0.5, 0),
			Size = UDim2.fromOffset(7, 7),
			BackgroundColor3 = theme:Get("Accent"),
			Visible = false,
			BorderSizePixel = 0,
			Parent = btn,
		})
		util.AddCorner(dot, 99)

		signals:Connect(btn.MouseButton1Click, function()
			if self.Multi then
				self.Value[opt] = not self.Value[opt]
				self:_updateSelectedText()
				self:_updateOptionVisuals()
				local out = self:Get()
				if self.Flag then
					self.Window.Flags[self.Flag] = out
				end
				task.spawn(self.Callback, out)
			else
				self:Set(opt)
				self:SetOpen(false)
			end
		end)

		table.insert(self._optionButtons, {
			Value = opt,
			Label = optStr,
			Button = btn,
			TextLabel = lbl,
			Dot = dot,
		})
	end

	self:_updateSelectedText()
	self:_updateOptionVisuals()
end

function Dropdown:Set(val, silent)
	if self.Multi then
		local map = {}
		if type(val) == "table" then
			for k, v in pairs(val) do
				if type(k) == "number" then
					map[v] = true
				elseif v == true then
					map[k] = true
				end
			end
		end
		self.Value = map
	else
		self.Value = val
	end

	self:_updateSelectedText()
	self:_updateOptionVisuals()

	local out = self:Get()
	if self.Flag then
		self.Window.Flags[self.Flag] = out
	end
	if not silent then
		task.spawn(self.Callback, out)
	end
end

function Dropdown:Get()
	if self.Multi then
		local list = {}
		for _, opt in ipairs(self.Options) do
			if self.Value[opt] then
				table.insert(list, opt)
			end
		end
		return list
	end
	return self.Value
end

function Dropdown:Reset(silent)
	self:Set(self.Default, silent)
end

function Dropdown:Destroy()
	if self.Frame then
		self.Frame:Destroy()
	end
end

return Dropdown
