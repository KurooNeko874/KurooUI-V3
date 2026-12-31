-- KurooUI V3 | Components/Keybind.lua
-- PC Keybind picker supporting Toggle / Hold / Always modes

local Keybind = {}
Keybind.__index = Keybind

local function formatKey(key)
	if not key then
		return "None"
	end
	if typeof(key) == "EnumItem" then
		local name = key.Name
		if name == "MouseButton2" then return "MB2" end
		if name == "MouseButton3" then return "MB3" end
		return name
	end
	return tostring(key)
end

function Keybind.new(section, config)
	config = config or {}
	local window = section.Window
	local util = window.Utility
	local theme = section:GetTheme()
	local anim = window.Animator
	local signals = window.Signals
	local uis = util.Services.UserInputService

	local self = setmetatable({
		Section = section,
		Window = window,
		Type = "Keybind",
		Title = config.Title or "Keybind",
		Description = config.Description,
		Flag = config.Flag,
		Mode = config.Mode or "Toggle", -- "Toggle" | "Hold" | "Always"
		ShowOnMobile = config.ShowOnMobile == true,
		Default = config.Default,
		Value = config.Default, -- Enum.KeyCode or Enum.UserInputType
		State = config.Mode == "Always",
		Listening = false,
		Callback = config.Callback or function() end,
		ChangedCallback = config.ChangedCallback or function() end,
	}, Keybind)

	local hasDesc = type(self.Description) == "string" and #self.Description > 0

	local card = util.Create("Frame", {
		Name = "Keybind_" .. self.Title,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = theme:Get("CardTransparency"),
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
		Size = UDim2.new(1, -86, 0, 0),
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

	local bindBtn = util.Create("TextButton", {
		Name = "BindBadge",
		AutoButtonColor = false,
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		AutomaticSize = Enum.AutomaticSize.X,
		Size = UDim2.new(0, 44, 0, 24),
		BackgroundColor3 = theme:Get("SurfacePrimary"),
		BackgroundTransparency = 0.14,
		Text = formatKey(self.Value),
		Font = Enum.Font.SpecialElite,
		TextSize = 11,
		TextColor3 = theme:Get("AccentSoft"),
		Parent = card,
	})
	util.AddCorner(bindBtn, 6)
	util.AddPadding(bindBtn, 0, 8, 0, 8)
	local bindStroke = util.AddStroke(bindBtn, theme:Get("BorderSubtle"), 1, 0.86)

	self.Frame = card
	self.BindButton = bindBtn
	self.BindStroke = bindStroke

	theme:Bind(titleLbl, "TextColor3", "TextPrimary")
	theme:Bind(bindBtn, "BackgroundColor3", "SurfacePrimary")
	theme:Bind(bindBtn, "TextColor3", "AccentSoft")
	theme:Bind(bindStroke, "Color", "BorderSubtle")
	theme:OnChanged(function(_, pal)
		bevel:SetGradient(pal.CardTop, pal.CardBottom)
		bevel:SetState("raised", pal.BorderSubtle)
	end)

	signals:Connect(bindBtn.MouseButton1Click, function()
		self.Listening = true
		bindBtn.Text = "..."
		anim:Tween(bindStroke, { Color = theme:Get("Accent"), Transparency = 0.25 }, "Hover")
	end)

	local function matchesKey(input)
		if not self.Value then
			return false
		end
		if typeof(self.Value) == "EnumItem" then
			if self.Value.EnumType == Enum.KeyCode then
				return input.KeyCode == self.Value
			elseif self.Value.EnumType == Enum.UserInputType then
				return input.UserInputType == self.Value
			end
		end
		return false
	end

	signals:Connect(uis.InputBegan, function(input, gameProcessed)
		if self.Listening then
			if input.UserInputType == Enum.UserInputType.Keyboard then
				self.Listening = false
				window._rebindSuppressUntil = os.clock() + 0.15
				anim:Tween(bindStroke, { Color = theme:Get("BorderSubtle"), Transparency = 0.86 }, "Hover")
				if input.KeyCode == Enum.KeyCode.Escape or input.KeyCode == Enum.KeyCode.Backspace then
					self:Set(nil)
				else
					self:Set(input.KeyCode)
				end
			elseif input.UserInputType == Enum.UserInputType.MouseButton2
				or input.UserInputType == Enum.UserInputType.MouseButton3 then
				self.Listening = false
				window._rebindSuppressUntil = os.clock() + 0.15
				anim:Tween(bindStroke, { Color = theme:Get("BorderSubtle"), Transparency = 0.86 }, "Hover")
				self:Set(input.UserInputType)
			end
			return
		end

		if gameProcessed or window:IsMobile() or uis:GetFocusedTextBox() ~= nil or not matchesKey(input) then
			return
		end

		if self.Mode == "Toggle" then
			self.State = not self.State
			task.spawn(self.Callback, self.State)
		elseif self.Mode == "Hold" then
			self.State = true
			task.spawn(self.Callback, true)
		elseif self.Mode == "Always" then
			self.State = true
			task.spawn(self.Callback, true)
		end
	end)

	signals:Connect(uis.InputEnded, function(input)
		if self.Mode == "Hold" and matchesKey(input) then
			self.State = false
			task.spawn(self.Callback, false)
		end
	end)

	window:RegisterElement({
		Type = "Keybind",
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

	self:UpdatePlatformVisibility()

	return self
end

function Keybind:UpdatePlatformVisibility()
	if not self.Frame then
		return
	end
	local hideOnMobile = self.Window:IsMobile() and (not self.ShowOnMobile)
	self.Frame.Visible = not hideOnMobile
	if hideOnMobile then
		self.Listening = false
	end
end

function Keybind:Set(key, silent)
	self.Value = key
	self.BindButton.Text = formatKey(key)
	if self.Flag then
		self.Window.Flags[self.Flag] = key
	end
	if not silent then
		task.spawn(self.ChangedCallback, key)
	end
end

function Keybind:Get()
	return self.Value
end

function Keybind:Reset(silent)
	self:Set(self.Default, silent)
end

function Keybind:GetState()
	if self.Mode == "Always" then
		return true
	end
	return self.State
end

function Keybind:Destroy()
	if self.Frame then
		self.Frame:Destroy()
	end
end

return Keybind
