-- KurooUI V3 | Layout/Section.lua
-- Tactile 3D Embossed Section Pill Buttons + Staggered Slide-In / Slide-Out for all section content cards

local Section = {}
Section.__index = Section

function Section.new(tab, config)
	config = config or {}
	local window = tab.Window
	local util = window.Utility
	local theme = (tab.IsPremium and window.PremiumTheme) or (tab.IsSpecial and window.SpecialTheme) or window.Theme
	local anim = window.Animator
	local signals = window.Signals

	local self = setmetatable({
		Tab = tab,
		Window = window,
		Title = config.Title or "Section",
		Active = false,
		Elements = {},
		_cards = {},
		_animGen = 0,
	}, Section)

	-- 1. Section Pill Button (clean text-only, tactile 3D glass bevel)
	local btn = util.Create("TextButton", {
		Name = "SecBtn_" .. self.Title,
		AutoButtonColor = false,
		AutomaticSize = Enum.AutomaticSize.X,
		Size = UDim2.new(0, 0, 1, 0),
		BackgroundTransparency = 0.16,
		Text = "",
		ClipsDescendants = true,
		Visible = false,
		Parent = window.SectionBarScroll,
	})
	util.AddCorner(btn, 8)
	util.AddPadding(btn, 0, 14, 0, 14)

	local bevel = util.AddGlassBevel(btn, {
		TopColor = theme:Get("CardTop"),
		BottomColor = theme:Get("CardBottom"),
		LightColor = theme:Get("BorderSubtle"),
		State = "raised",
		Thickness = 1.15,
		ZIndex = 6,
	})

	local label = util.Create("TextLabel", {
		Name = "Title",
		BackgroundTransparency = 1,
		AutomaticSize = Enum.AutomaticSize.X,
		Size = UDim2.new(0, 0, 1, 0),
		Text = self.Title,
		Font = Enum.Font.SpecialElite,
		TextSize = 12,
		TextColor3 = theme:Get("TextSecondary"),
		TextXAlignment = Enum.TextXAlignment.Center,
		TextYAlignment = Enum.TextYAlignment.Center,
		ZIndex = 4,
		Parent = btn,
	})

	-- 2. Section Content Container
	local content = util.Create("ScrollingFrame", {
		Name = "SecContent_" .. self.Title,
		Size = UDim2.new(1, 0, 1, 0),
		Position = UDim2.new(0, 0, 0, 0),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 3,
		ScrollBarImageColor3 = theme:Get("Accent"),
		ScrollBarImageTransparency = 0.30,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		ClipsDescendants = true,
		Visible = false,
		Parent = window.ContentHolder,
	})
	util.AddPadding(content, 10, 10, 12, 10)
	util.Create("UIListLayout", {
		FillDirection = Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 8),
		Parent = content,
	})

	theme:Bind(content, "ScrollBarImageColor3", "Accent")

	self.Button = btn
	self.Bevel = bevel
	self.Label = label
	self.Content = content
	self._theme = theme

	signals:Connect(btn.MouseEnter, function()
		if not self.Active then
			bevel:SetGradient(theme:Get("SurfaceHover"), theme:Get("CardBottom"))
			anim:Tween(btn, { BackgroundTransparency = 0.08 }, "Hover")
			anim:Tween(label, { TextColor3 = theme:Get("TextPrimary") }, "Hover")
		end
	end)

	signals:Connect(btn.MouseLeave, function()
		if not self.Active then
			bevel:SetGradient(theme:Get("CardTop"), theme:Get("CardBottom"))
			anim:Tween(btn, { BackgroundTransparency = 0.16 }, "Hover")
			anim:Tween(label, { TextColor3 = theme:Get("TextSecondary") }, "Hover")
		end
	end)

	signals:Connect(btn.MouseButton1Click, function()
		if window.SectionDragScroll and window.SectionDragScroll.WasDragged() then
			return
		end
		tab:SelectSection(self)
	end)

	theme:OnChanged(function(_, pal)
		if self.Active then
			bevel:SetGradient(pal.AccentTop, pal.AccentBottom)
			bevel:SetState("pressed", pal.AccentSoft)
			anim:Tween(label, { TextColor3 = pal.TextOnAccent }, "TabSwitch")
		else
			bevel:SetGradient(pal.CardTop, pal.CardBottom)
			bevel:SetState("raised", pal.BorderSubtle)
			anim:Tween(label, { TextColor3 = pal.TextSecondary }, "TabSwitch")
		end
	end)

	return self
end

function Section:GetTheme()
	return self._theme or (self.Tab.IsPremium and self.Window.PremiumTheme) or (self.Tab.IsSpecial and self.Window.SpecialTheme) or self.Window.Theme
end

-- Wrap each component card inside an AutoSize Slot so UIListLayout never blocks X Slide-In / Slide-Out!
function Section:_registerCard(obj)
	table.insert(self.Elements, obj)
	if not obj or not obj.Frame then
		return obj
	end

	local util = self.Window.Utility
	local signals = self.Window.Signals
	local card = obj.Frame
	local order = #self._cards + 1

	local slot = util.Create("Frame", {
		Name = "Slot_" .. order,
		LayoutOrder = order,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		ClipsDescendants = false,
		Visible = card.Visible,
		Parent = self.Content,
	})

	card.Position = UDim2.new(0, 0, 0, 0)
	card.Parent = slot

	-- Keep Slot visibility synced (e.g. Mobile-hidden Keybinds leave zero vertical gap)
	signals:Connect(card:GetPropertyChangedSignal("Visible"), function()
		if slot and slot.Parent then
			slot.Visible = card.Visible
		end
	end)
	signals:Connect(card.Destroying, function()
		if slot and slot.Parent then
			slot:Destroy()
		end
	end)

	table.insert(self._cards, { Slot = slot, Card = card })
	return obj
end

function Section:ResetCardPositions()
	for _, entry in ipairs(self._cards) do
		if entry.Card and entry.Card.Parent then
			entry.Card.Position = UDim2.new(0, 0, 0, 0)
		end
	end
end

-- Staggered Slide-Out of section cards (direction: -1 slides left, +1 slides right)
function Section:AnimateOut(direction, onDone)
	self._animGen += 1
	local gen = self._animGen
	local anim = self.Window.Animator
	local dir = direction or -1

	if not self.Content.Visible or #self._cards == 0 then
		self.Content.Visible = false
		if type(onDone) == "function" then
			onDone()
		end
		return
	end

	local animated = 0
	for _, entry in ipairs(self._cards) do
		local card = entry.Card
		if card and card.Parent and entry.Slot and entry.Slot.Visible then
			if animated < 9 then
				local delaySec = animated * 0.016
				animated += 1
				if delaySec == 0 then
					anim:Tween(card, { Position = UDim2.new(0, dir * 34, 0, 0) }, "StaggerOut")
				else
					task.delay(delaySec, function()
						if self._animGen == gen and card and card.Parent then
							anim:Tween(card, { Position = UDim2.new(0, dir * 34, 0, 0) }, "StaggerOut")
						end
					end)
				end
			else
				card.Position = UDim2.new(0, dir * 34, 0, 0)
			end
		end
	end

	local handoff = math.min(0.13, 0.06 + (animated * 0.012))
	task.delay(handoff, function()
		if self._animGen ~= gen then
			return
		end
		self.Content.Visible = false
		self:ResetCardPositions()
		if type(onDone) == "function" then
			onDone()
		end
	end)
end

-- Staggered Slide-In of section cards (direction: +1 enters from right, -1 enters from left)
function Section:AnimateIn(direction)
	self._animGen += 1
	local gen = self._animGen
	local anim = self.Window.Animator
	local dir = direction or 1

	self.Content.Visible = true
	self.Content.Position = UDim2.new(0, 0, 0, 0)

	local visibleIndex = 0
	for _, entry in ipairs(self._cards) do
		local card = entry.Card
		if card and card.Parent and entry.Slot and entry.Slot.Visible then
			if visibleIndex < 10 then
				local delaySec = visibleIndex * 0.030
				visibleIndex += 1
				card.Position = UDim2.new(0, dir * 36, 0, 0)
				if delaySec == 0 then
					anim:Tween(card, { Position = UDim2.new(0, 0, 0, 0) }, "StaggerIn")
				else
					task.delay(delaySec, function()
						if self._animGen == gen and card and card.Parent then
							anim:Tween(card, { Position = UDim2.new(0, 0, 0, 0) }, "StaggerIn")
						end
					end)
				end
			else
				card.Position = UDim2.new(0, 0, 0, 0)
			end
		end
	end
end

-- Update pill button visual + optionally trigger staggered content transition
function Section:SetButtonVisual(isActive, instant)
	self.Active = isActive
	local theme = self:GetTheme()
	local anim = self.Window.Animator

	if isActive then
		self.Label.Font = Enum.Font.SpecialElite
		self.Bevel:SetGradient(theme:Get("AccentTop"), theme:Get("AccentBottom"))
		self.Bevel:SetState("pressed", theme:Get("AccentSoft"))
		local activeTxt = theme:Get("TextOnAccent")
		if instant then
			self.Button.BackgroundTransparency = 0.02
			self.Label.TextColor3 = activeTxt
		else
			anim:Tween(self.Button, { BackgroundTransparency = 0.02 }, "SectionSwitch")
			anim:Tween(self.Label, { TextColor3 = activeTxt }, "SectionSwitch")
		end
	else
		self.Label.Font = Enum.Font.SpecialElite
		self.Bevel:SetGradient(theme:Get("CardTop"), theme:Get("CardBottom"))
		self.Bevel:SetState("raised", theme:Get("BorderSubtle"))
		if instant then
			self.Button.BackgroundTransparency = 0.16
			self.Label.TextColor3 = theme:Get("TextSecondary")
		else
			anim:Tween(self.Button, { BackgroundTransparency = 0.16 }, "SectionSwitch")
			anim:Tween(self.Label, { TextColor3 = theme:Get("TextSecondary") }, "SectionSwitch")
		end
	end
end

function Section:SetActive(isActive, instant, slideDir)
	self:SetButtonVisual(isActive, instant)
	if isActive then
		if instant then
			self._animGen += 1
			self:ResetCardPositions()
			self.Content.Visible = true
		else
			self:AnimateIn(slideDir or 1)
		end
	else
		self._animGen += 1
		self.Content.Visible = false
		self:ResetCardPositions()
	end
end

function Section:AddButton(config)
	return self:_registerCard(self.Window._Components.Button.new(self, config))
end

function Section:AddToggle(config)
	return self:_registerCard(self.Window._Components.Toggle.new(self, config))
end

function Section:AddSlider(config)
	return self:_registerCard(self.Window._Components.Slider.new(self, config))
end

function Section:AddDropdown(config)
	return self:_registerCard(self.Window._Components.Dropdown.new(self, config))
end

function Section:AddInput(config)
	return self:_registerCard(self.Window._Components.Input.new(self, config))
end

function Section:AddKeybind(config)
	return self:_registerCard(self.Window._Components.Keybind.new(self, config))
end

function Section:AddColorPicker(config)
	return self:_registerCard(self.Window._Components.ColorPicker.new(self, config))
end

function Section:AddParagraph(config)
	return self:_registerCard(self.Window._Components.Paragraph.new(self, config))
end

function Section:AddDivider(config)
	return self:_registerCard(self.Window._Components.Divider.new(self, config))
end

function Section:AddIconGrid(config)
	return self:_registerCard(self.Window._Components.IconGrid.new(self, config))
end

Section.AddGrid = Section.AddIconGrid

return Section
