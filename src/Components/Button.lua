-- KurooUI V3 | Components/Button.lua
-- Action button with optional description & optional WindUI icon

local Button = {}
Button.__index = Button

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
	}, Button)

	local hasDesc = type(self.Description) == "string" and #self.Description > 0

	local card = util.Create("TextButton", {
		Name = "Button_" .. self.Title,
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
		Thickness = 1.15,
		SkipInnerStrips = true,
	})

	local textWrap = util.Create("Frame", {
		Name = "TextWrap",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, -28, 0, 0),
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
			Parent = textWrap,
		})
		theme:Bind(descLbl, "TextColor3", "TextSecondary")
	end

	-- Right side: optional icon or crisp WindUI Lucide chevron-right
	local rightIndicator = icons:Create(card, (config.Icon and config.Icon ~= "") and config.Icon or "chevron-right", 15, (config.Icon and config.Icon ~= "") and theme:Get("AccentSoft") or theme:Get("TextSecondary"))
	rightIndicator.AnchorPoint = Vector2.new(1, 0.5)
	rightIndicator.Position = UDim2.new(1, 0, 0.5, 0)

	theme:Bind(titleLbl, "TextColor3", "TextPrimary")
	theme:OnChanged(function(_, pal)
		bevel:SetGradient(pal.CardTop, pal.CardBottom)
		bevel:SetState("raised", pal.BorderSubtle)
		icons:SetColor(rightIndicator, config.Icon and pal.AccentSoft or pal.TextSecondary, anim)
	end)

	signals:Connect(card.MouseEnter, function()
		bevel:SetGradient(theme:Get("SurfaceHover"), theme:Get("CardBottom"))
		bevel:SetState("raised", theme:Get("AccentSoft"))
		anim:Tween(card, { BackgroundTransparency = 0.08 }, "Hover")
		icons:SetColor(rightIndicator, theme:Get("AccentSoft"), anim)
	end)

	signals:Connect(card.MouseLeave, function()
		bevel:SetGradient(theme:Get("CardTop"), theme:Get("CardBottom"))
		bevel:SetState("raised", theme:Get("BorderSubtle"))
		anim:Tween(card, { BackgroundTransparency = theme:Get("CardTransparency") }, "Hover")
		icons:SetColor(rightIndicator, config.Icon and theme:Get("AccentSoft") or theme:Get("TextSecondary"), anim)
	end)

	signals:Connect(card.MouseButton1Down, function()
		bevel:SetGradient(theme:Get("ActiveTop"), theme:Get("ActiveBottom"))
		bevel:SetState("pressed", theme:Get("AccentSoft"))
	end)

	signals:Connect(card.MouseButton1Up, function()
		bevel:SetGradient(theme:Get("SurfaceHover"), theme:Get("CardBottom"))
		bevel:SetState("raised", theme:Get("AccentSoft"))
	end)

	signals:Connect(card.MouseButton1Click, function()
		if window.Sound then
			window.Sound:Play("Click")
		end
		task.spawn(self.Callback)
	end)

	self.Frame = card
	self.TitleLabel = titleLbl
	self.DescLabel = descLbl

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
	if self.Frame then
		self.Frame:Destroy()
	end
end

return Button
