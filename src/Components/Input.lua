-- KurooUI V3 | Components/Input.lua
-- Glass TextBox with Numeric-only option, focus highlight, and Clear button

local Input = {}
Input.__index = Input

function Input.new(section, config)
	config = config or {}
	local window = section.Window
	local util = window.Utility
	local theme = section:GetTheme()
	local anim = window.Animator
	local signals = window.Signals

	local self = setmetatable({
		Section = section,
		Window = window,
		Type = "Input",
		Title = config.Title or "Input",
		Description = config.Description,
		Flag = config.Flag,
		Numeric = config.Numeric == true,
		Live = config.Live == true,
		Default = tostring(config.Default or ""),
		Value = tostring(config.Default or ""),
		Callback = config.Callback or function() end,
	}, Input)

	local hasDesc = type(self.Description) == "string" and #self.Description > 0

	local card = util.Create("Frame", {
		Name = "Input_" .. self.Title,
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
	util.Create("UIListLayout", {
		FillDirection = Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 6),
		Parent = card,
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
		Parent = card,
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
			Parent = card,
		})
		theme:Bind(descLbl, "TextColor3", "TextSecondary")
	end

	-- Input Field Container
	local boxWrap = util.Create("Frame", {
		Name = "BoxWrap",
		LayoutOrder = 3,
		Size = UDim2.new(1, 0, 0, 30),
		BackgroundColor3 = theme:Get("SurfacePrimary"),
		BackgroundTransparency = 0.14,
		Parent = card,
	})
	util.AddCorner(boxWrap, 6)
	local boxStroke = util.AddStroke(boxWrap, theme:Get("BorderSubtle"), 1, 0.88)

	local textBox = util.Create("TextBox", {
		Name = "TextBox",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, -30, 1, 0),
		Position = UDim2.new(0, 8, 0, 0),
		Text = self.Value,
		PlaceholderText = config.Placeholder or "Ketik di sini...",
		PlaceholderColor3 = theme:Get("TextSecondary"),
		Font = Enum.Font.SpecialElite,
		TextSize = 12,
		TextColor3 = theme:Get("TextPrimary"),
		TextXAlignment = Enum.TextXAlignment.Left,
		ClearTextOnFocus = config.ClearOnFocus == true,
		ClipsDescendants = true,
		Parent = boxWrap,
	})

	local clearBtn = util.Create("TextButton", {
		Name = "Clear",
		AutoButtonColor = false,
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -6, 0.5, 0),
		Size = UDim2.fromOffset(18, 18),
		BackgroundTransparency = 1,
		Text = "x",
		Font = Enum.Font.SpecialElite,
		TextSize = 12,
		TextColor3 = theme:Get("TextSecondary"),
		Visible = #self.Value > 0,
		Parent = boxWrap,
	})

	self.Frame = card
	self.TextBox = textBox
	self.ClearButton = clearBtn

	theme:Bind(titleLbl, "TextColor3", "TextPrimary")
	theme:Bind(boxWrap, "BackgroundColor3", "SurfacePrimary")
	theme:Bind(boxStroke, "Color", "BorderSubtle")
	theme:Bind(textBox, "TextColor3", "TextPrimary")
	theme:Bind(textBox, "PlaceholderColor3", "TextSecondary")
	theme:Bind(clearBtn, "TextColor3", "TextSecondary")
	theme:OnChanged(function(_, pal)
		bevel:SetGradient(pal.CardTop, pal.CardBottom)
		bevel:SetState("raised", pal.BorderSubtle)
	end)

	signals:Connect(textBox.Focused, function()
		anim:Tween(boxStroke, { Color = theme:Get("Accent"), Transparency = 0.25 }, "Hover")
	end)

	signals:Connect(textBox:GetPropertyChangedSignal("Text"), function()
		local txt = textBox.Text
		if self.Numeric then
			local filtered = txt:gsub("[^%d%.%-]", "")
			if filtered ~= txt then
				textBox.Text = filtered
				return
			end
		end
		clearBtn.Visible = #txt > 0
		if self.Live then
			self.Value = txt
			if self.Flag then
				self.Window.Flags[self.Flag] = txt
			end
			task.spawn(self.Callback, txt)
		end
	end)

	signals:Connect(textBox.FocusLost, function(enterPressed)
		anim:Tween(boxStroke, { Color = theme:Get("BorderSubtle"), Transparency = 0.88 }, "Hover")
		self:Set(textBox.Text, false, enterPressed)
	end)

	signals:Connect(clearBtn.MouseButton1Click, function()
		self:Set("")
	end)

	window:RegisterElement({
		Type = "Input",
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

function Input:Set(text, silent, enterPressed)
	local str = tostring(text or "")
	if self.Numeric then
		str = str:gsub("[^%d%.%-]", "")
	end
	self.Value = str
	self.TextBox.Text = str
	self.ClearButton.Visible = #str > 0

	if self.Flag then
		self.Window.Flags[self.Flag] = str
	end
	if not silent then
		task.spawn(self.Callback, str, enterPressed == true)
	end
end

function Input:Get()
	return self.Value
end

function Input:Reset(silent)
	self:Set(self.Default, silent)
end

function Input:Destroy()
	if self.Frame then
		self.Frame:Destroy()
	end
end

return Input
