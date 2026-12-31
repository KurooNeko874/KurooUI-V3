-- KurooUI V3 | Components/Paragraph.lua
-- Auto-wrapping Title + multi-line Description card with live SetTitle / SetDesc

local Paragraph = {}
Paragraph.__index = Paragraph

function Paragraph.new(section, config)
	config = config or {}
	local window = section.Window
	local util = window.Utility
	local theme = section:GetTheme()

	local self = setmetatable({
		Section = section,
		Window = window,
		Type = "Paragraph",
		Title = config.Title or "Information",
		Content = config.Content or config.Description or "",
	}, Paragraph)

	local card = util.Create("Frame", {
		Name = "Paragraph_" .. self.Title,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 0.22,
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
		Padding = UDim.new(0, 4),
		Parent = card,
	})

	local titleLbl = util.Create("TextLabel", {
		Name = "Title",
		LayoutOrder = 1,
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		TextWrapped = true,
		Text = self.Title,
		Font = Enum.Font.SpecialElite,
		TextSize = 13,
		TextColor3 = theme:Get("TextPrimary"),
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = card,
	})

	local contentLbl = util.Create("TextLabel", {
		Name = "Content",
		LayoutOrder = 2,
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		TextWrapped = true,
		Text = self.Content,
		Font = Enum.Font.SpecialElite,
		TextSize = 12,
		TextColor3 = theme:Get("TextSecondary"),
		TextXAlignment = Enum.TextXAlignment.Left,
		Visible = #self.Content > 0,
		Parent = card,
	})

	theme:Bind(titleLbl, "TextColor3", "TextPrimary")
	theme:Bind(contentLbl, "TextColor3", "TextSecondary")
	theme:OnChanged(function(_, pal)
		bevel:SetGradient(pal.CardTop, pal.CardBottom)
		bevel:SetState("raised", pal.BorderSubtle)
	end)

	self.Frame = card
	self.TitleLabel = titleLbl
	self.ContentLabel = contentLbl

	window:RegisterElement({
		Type = "Paragraph",
		Title = self.Title,
		Tab = section.Tab,
		Section = section,
		Frame = card,
		Object = self,
	})

	return self
end

function Paragraph:SetTitle(text)
	self.Title = tostring(text or "")
	self.TitleLabel.Text = self.Title
end

function Paragraph:SetDesc(text)
	self.Content = tostring(text or "")
	self.ContentLabel.Text = self.Content
	self.ContentLabel.Visible = #self.Content > 0
end

Paragraph.SetContent = Paragraph.SetDesc

function Paragraph:Destroy()
	if self.Frame then
		self.Frame:Destroy()
	end
end

return Paragraph
