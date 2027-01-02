-- KurooUI V3 | Components/Slider.lua
-- Smooth PC mouse & Mobile touch Slider with Increment snapping and Suffix

local Slider = {}
Slider.__index = Slider

local function roundIncrement(value, inc)
	if not inc or inc <= 0 then
		return value
	end
	local snapped = math.floor((value / inc) + 0.5) * inc
	-- Avoid floating point artifacts like 0.30000000000000004
	local decimals = 0
	local s = tostring(inc)
	local dot = s:find("%.")
	if dot then
		decimals = #s - dot
	end
	local mult = 10 ^ decimals
	return math.floor(snapped * mult + 0.5) / mult
end

function Slider.new(section, config)
	config = config or {}
	local window = section.Window
	local util = window.Utility
	local theme = section:GetTheme()
	local anim = window.Animator
	local signals = window.Signals
	local uis = util.Services.UserInputService

	local minVal = tonumber(config.Min) or 0
	local maxVal = tonumber(config.Max) or 100
	if maxVal <= minVal then
		maxVal = minVal + 1
	end
	local inc = tonumber(config.Increment) or 1
	local defaultVal = math.clamp(roundIncrement(tonumber(config.Default) or minVal, inc), minVal, maxVal)

	local self = setmetatable({
		Section = section,
		Window = window,
		Type = "Slider",
		Title = config.Title or "Slider",
		Description = config.Description,
		Flag = config.Flag,
		Min = minVal,
		Max = maxVal,
		Increment = inc,
		Suffix = config.Suffix or "",
		Default = defaultVal,
		Value = defaultVal,
		Callback = config.Callback or function() end,
	}, Slider)

	local hasDesc = type(self.Description) == "string" and #self.Description > 0

	local card = util.Create("Frame", {
		Name = "Slider_" .. self.Title,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = theme:Get("CardTransparency"),
		Parent = section.Content,
	})
	util.AddCorner(card, 9)
	util.AddPadding(card, 10, 12, 12, 12)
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

	-- Top Row: Title + Value badge
	local topRow = util.Create("Frame", {
		Name = "TopRow",
		LayoutOrder = 1,
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 18),
		Parent = card,
	})

	local titleLbl = util.Create("TextLabel", {
		Name = "Title",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, -70, 1, 0),
		Text = self.Title,
		Font = Enum.Font.SpecialElite,
		TextSize = 13,
		TextColor3 = theme:Get("TextPrimary"),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = topRow,
	})

	local valLbl = util.Create("TextLabel", {
		Name = "Value",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		AutomaticSize = Enum.AutomaticSize.X,
		Size = UDim2.new(0, 0, 0, 20),
		BackgroundColor3 = theme:Get("Accent"),
		BackgroundTransparency = 0.72,
		Text = tostring(self.Value) .. self.Suffix,
		Font = Enum.Font.SpecialElite,
		TextSize = 11,
		TextColor3 = theme:Get("AccentSoft"),
		Parent = topRow,
	})
	util.AddCorner(valLbl, 99)
	util.AddPadding(valLbl, 0, 8, 0, 8)
	local valStroke = util.AddStroke(valLbl, theme:Get("AccentSoft"), 1, 0.45)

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

	-- Interactive Hitbox (generous height for easy Mobile touch, Active=true prevents touch bleed)
	local hitArea = util.Create("TextButton", {
		Name = "SliderHitArea",
		LayoutOrder = 3,
		AutoButtonColor = false,
		Active = true,
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 20),
		Text = "",
		Parent = card,
	})

	local barBg = util.Create("Frame", {
		Name = "Track",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 0, 0.5, 0),
		Size = UDim2.new(1, 0, 0, 6),
		BackgroundColor3 = theme:Get("SurfacePrimary"),
		BackgroundTransparency = 0.10,
		BorderSizePixel = 0,
		Parent = hitArea,
	})
	util.AddCorner(barBg, 99)

	local initAlpha = (self.Value - minVal) / (maxVal - minVal)

	local fill = util.Create("Frame", {
		Name = "Fill",
		Size = UDim2.new(initAlpha, 0, 1, 0),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BorderSizePixel = 0,
		Parent = barBg,
	})
	util.AddCorner(fill, 99)
	local fillGrad = util.Create("UIGradient", {
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, theme:Get("AccentBottom")),
			ColorSequenceKeypoint.new(1, theme:Get("AccentTop")),
		}),
		Parent = fill,
	})

	local knob = util.Create("Frame", {
		Name = "Knob",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(initAlpha, 0, 0.5, 0),
		Size = UDim2.fromOffset(14, 14),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BorderSizePixel = 0,
		ZIndex = 2,
		Parent = barBg,
	})
	util.AddCorner(knob, 99)
	local knobStroke = util.AddStroke(knob, theme:Get("AccentSoft"), 2.5, 0.15)

	self.Frame = card
	self.ValueLabel = valLbl
	self.BarBg = barBg
	self.Fill = fill
	self.Knob = knob

	theme:Bind(titleLbl, "TextColor3", "TextPrimary")
	theme:Bind(valLbl, "BackgroundColor3", "Accent")
	theme:Bind(valLbl, "TextColor3", "AccentSoft")
	theme:Bind(valStroke, "Color", "AccentSoft")
	theme:Bind(barBg, "BackgroundColor3", "SurfacePrimary")
	theme:Bind(knobStroke, "Color", "AccentSoft")
	theme:OnChanged(function(_, pal)
		bevel:SetGradient(pal.CardTop, pal.CardBottom)
		bevel:SetState("raised", pal.BorderSubtle)
		fillGrad.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, pal.AccentBottom),
			ColorSequenceKeypoint.new(1, pal.AccentTop),
		})
	end)

	-- Dragging logic (PC + Mobile — strict exclusive drag lock & Touch InputObject tracking!)
	local dragging = false
	local activeInput = nil
	local stateChangedConn = nil

	local function stopDragging()
		if not dragging then
			return
		end
		dragging = false
		activeInput = nil
		if stateChangedConn then
			pcall(function() stateChangedConn:Disconnect() end)
			stateChangedConn = nil
		end
		if window._activeSlider == self then
			window._activeSlider = nil
		end
		if self.Section and self.Section.Content then
			self.Section.Content.ScrollingEnabled = true
		end
		if knob and knob.Parent then
			anim:Tween(knob, { Size = UDim2.fromOffset(14, 14) }, "Hover")
		end
	end

	local function updateFromX(posX)
		local absPos = barBg.AbsolutePosition.X
		local absSize = math.max(1, barBg.AbsoluteSize.X)
		local alpha = math.clamp((posX - absPos) / absSize, 0, 1)
		local rawVal = minVal + (maxVal - minVal) * alpha
		local snapped = math.clamp(roundIncrement(rawVal, self.Increment), minVal, maxVal)
		if snapped ~= self.Value then
			self:Set(snapped)
		end
	end

	signals:Connect(hitArea.InputBegan, function(input)
		if input.UserInputType ~= Enum.UserInputType.MouseButton1
			and input.UserInputType ~= Enum.UserInputType.Touch then
			return
		end
		if not window.Visible then
			return
		end
		if self.Section and self.Section.Content and not self.Section.Content.Visible then
			return
		end
		-- Cegah slider lain ikut terseret saat 1 slider sedang digeser di layar sentuh HP
		if window._activeSlider ~= nil and window._activeSlider ~= self then
			return
		end
		-- Pastikan sentuhan benar-benar berada di dalam area vertikal slider ini
		local hy = hitArea.AbsolutePosition.Y
		local hh = hitArea.AbsoluteSize.Y
		if hh > 0 and (input.Position.Y < hy - 4 or input.Position.Y > hy + hh + 4) then
			return
		end

		dragging = true
		activeInput = input
		window._activeSlider = self
		if self.Section and self.Section.Content then
			self.Section.Content.ScrollingEnabled = false
		end
		anim:Tween(knob, { Size = UDim2.fromOffset(17, 17) }, "Hover")
		updateFromX(input.Position.X)

		if stateChangedConn then
			pcall(function() stateChangedConn:Disconnect() end)
			stateChangedConn = nil
		end
		local okConn, conn = pcall(function()
			return input:GetPropertyChangedSignal("UserInputState"):Connect(function()
				if input.UserInputState == Enum.UserInputState.End
					or input.UserInputState == Enum.UserInputState.Cancel then
					if activeInput == input then
						stopDragging()
					end
				end
			end)
		end)
		if okConn and conn then
			stateChangedConn = conn
		end
	end)

	signals:Connect(uis.InputChanged, function(input)
		if not dragging or window._activeSlider ~= self then
			return
		end
		if not window.Visible or (self.Section and self.Section.Content and not self.Section.Content.Visible) then
			stopDragging()
			return
		end
		if activeInput and activeInput.UserInputType == Enum.UserInputType.Touch then
			if input == activeInput then
				updateFromX(input.Position.X)
			end
		elseif input.UserInputType == Enum.UserInputType.MouseMovement then
			updateFromX(input.Position.X)
		end
	end)

	signals:Connect(uis.InputEnded, function(input)
		if not dragging then
			return
		end
		if activeInput and activeInput.UserInputType == Enum.UserInputType.Touch then
			if input == activeInput then
				stopDragging()
			end
		elseif input.UserInputType == Enum.UserInputType.MouseButton1 then
			stopDragging()
		end
	end)

	self._stopDragging = stopDragging

	window:RegisterElement({
		Type = "Slider",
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

function Slider:Set(value, silent)
	local num = tonumber(value)
	if not num then
		return
	end
	local clamped = math.clamp(roundIncrement(num, self.Increment), self.Min, self.Max)
	self.Value = clamped

	local alpha = (clamped - self.Min) / (self.Max - self.Min)
	self.ValueLabel.Text = tostring(clamped) .. self.Suffix
	self.Window.Animator:Tween(self.Fill, { Size = UDim2.new(alpha, 0, 1, 0) }, "Press")
	self.Window.Animator:Tween(self.Knob, { Position = UDim2.new(alpha, 0, 0.5, 0) }, "Press")

	if self.Flag then
		self.Window.Flags[self.Flag] = clamped
	end
	if not silent then
		task.spawn(self.Callback, clamped)
	end
end

function Slider:Get()
	return self.Value
end

function Slider:Reset(silent)
	self:Set(self.Default, silent)
end

function Slider:Destroy()
	if self._stopDragging then
		self._stopDragging()
	end
	if self.Frame then
		self.Frame:Destroy()
	end
end

return Slider
