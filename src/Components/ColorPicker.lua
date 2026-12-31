-- KurooUI V3 | Components/ColorPicker.lua
-- Collapsible HSV Color Picker (Saturation/Value canvas + Hue bar + Hex input + Preview swatch)

local ColorPicker = {}
ColorPicker.__index = ColorPicker

local function colorToHex(c)
	return string.format("#%02X%02X%02X",
		math.clamp(math.floor(c.R * 255 + 0.5), 0, 255),
		math.clamp(math.floor(c.G * 255 + 0.5), 0, 255),
		math.clamp(math.floor(c.B * 255 + 0.5), 0, 255)
	)
end

local function hexToColor(hex)
	if type(hex) ~= "string" then
		return nil
	end
	local clean = hex:gsub("#", ""):gsub("%s+", "")
	if #clean == 6 and clean:match("^[%x]+$") then
		local r = tonumber(clean:sub(1, 2), 16)
		local g = tonumber(clean:sub(3, 4), 16)
		local b = tonumber(clean:sub(5, 6), 16)
		if r and g and b then
			return Color3.fromRGB(r, g, b)
		end
	end
	return nil
end

function ColorPicker.new(section, config)
	config = config or {}
	local window = section.Window
	local util = window.Utility
	local theme = section:GetTheme()
	local anim = window.Animator
	local signals = window.Signals
	local uis = util.Services.UserInputService

	local defaultColor = typeof(config.Default) == "Color3" and config.Default or theme:Get("Accent")
	local h, s, v = Color3.toHSV(defaultColor)

	local self = setmetatable({
		Section = section,
		Window = window,
		Type = "ColorPicker",
		Title = config.Title or "Color Picker",
		Description = config.Description,
		Flag = config.Flag,
		Default = defaultColor,
		Value = defaultColor,
		H = h,
		S = s,
		V = v,
		Open = false,
		Callback = config.Callback or function() end,
	}, ColorPicker)

	local hasDesc = type(self.Description) == "string" and #self.Description > 0

	local card = util.Create("Frame", {
		Name = "ColorPicker_" .. self.Title,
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

	-- Header row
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
		Size = UDim2.new(1, -54, 0, 16),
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
			Size = UDim2.new(1, -54, 0, 14),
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

	local swatch = util.Create("Frame", {
		Name = "Swatch",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.fromOffset(36, 20),
		BackgroundColor3 = self.Value,
		BorderSizePixel = 0,
		Parent = headerBtn,
	})
	util.AddCorner(swatch, 6)
	util.AddStroke(swatch, Color3.fromRGB(255, 255, 255), 1, 0.72)

	-- Collapsible Picker Drawer
	local drawer = util.Create("Frame", {
		Name = "Drawer",
		LayoutOrder = 2,
		Size = UDim2.new(1, 0, 0, 0),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		Visible = false,
		Parent = card,
	})

	-- SV Square (Saturation left->right, Value top->bottom)
	local svBox = util.Create("TextButton", {
		Name = "SVBox",
		AutoButtonColor = false,
		Size = UDim2.new(1, -26, 0, 118),
		Position = UDim2.new(0, 0, 0, 2),
		BackgroundColor3 = Color3.fromHSV(self.H, 1, 1),
		BorderSizePixel = 0,
		Text = "",
		ClipsDescendants = true,
		Parent = drawer,
	})
	util.AddCorner(svBox, 6)

	-- White -> Transparent horizontal gradient (Saturation)
	local satLayer = util.Create("Frame", {
		Name = "SatLayer",
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BorderSizePixel = 0,
		Parent = svBox,
	})
	util.Create("UIGradient", {
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(1, 1),
		}),
		Rotation = 0,
		Parent = satLayer,
	})

	-- Transparent -> Black vertical gradient (Value)
	local valLayer = util.Create("Frame", {
		Name = "ValLayer",
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		ZIndex = 2,
		Parent = svBox,
	})
	util.Create("UIGradient", {
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(1, 0),
		}),
		Rotation = 90,
		Parent = valLayer,
	})

	local svCursor = util.Create("Frame", {
		Name = "Cursor",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(self.S, 0, 1 - self.V, 0),
		Size = UDim2.fromOffset(12, 12),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 0.15,
		BorderSizePixel = 0,
		ZIndex = 4,
		Parent = svBox,
	})
	util.AddCorner(svCursor, 99)
	util.AddStroke(svCursor, Color3.fromRGB(0, 0, 0), 1.5, 0.25)

	-- Vertical Hue Bar (right side of SV Square)
	local hueBar = util.Create("TextButton", {
		Name = "HueBar",
		AutoButtonColor = false,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, 0, 0, 2),
		Size = UDim2.new(0, 18, 0, 118),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BorderSizePixel = 0,
		Text = "",
		Parent = drawer,
	})
	util.AddCorner(hueBar, 6)
	util.Create("UIGradient", {
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0.00, Color3.fromRGB(255, 0, 0)),
			ColorSequenceKeypoint.new(0.17, Color3.fromRGB(255, 255, 0)),
			ColorSequenceKeypoint.new(0.33, Color3.fromRGB(0, 255, 0)),
			ColorSequenceKeypoint.new(0.50, Color3.fromRGB(0, 255, 255)),
			ColorSequenceKeypoint.new(0.67, Color3.fromRGB(0, 0, 255)),
			ColorSequenceKeypoint.new(0.83, Color3.fromRGB(255, 0, 255)),
			ColorSequenceKeypoint.new(1.00, Color3.fromRGB(255, 0, 0)),
		}),
		Rotation = 90,
		Parent = hueBar,
	})

	local hueCursor = util.Create("Frame", {
		Name = "HueCursor",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, self.H, 0),
		Size = UDim2.new(1, 4, 0, 5),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BorderSizePixel = 0,
		ZIndex = 3,
		Parent = hueBar,
	})
	util.AddCorner(hueCursor, 99)
	util.AddStroke(hueCursor, Color3.fromRGB(0, 0, 0), 1, 0.35)

	-- Bottom row: Hex input + RGB readout
	local hexBox = util.Create("TextBox", {
		Name = "HexBox",
		Position = UDim2.new(0, 0, 0, 128),
		Size = UDim2.new(0.46, 0, 0, 26),
		BackgroundColor3 = theme:Get("SurfacePrimary"),
		BackgroundTransparency = 0.14,
		Text = colorToHex(self.Value),
		PlaceholderText = "#RRGGBB",
		PlaceholderColor3 = theme:Get("TextSecondary"),
		Font = Enum.Font.SpecialElite,
		TextSize = 11,
		TextColor3 = theme:Get("TextPrimary"),
		ClearTextOnFocus = false,
		Parent = drawer,
	})
	util.AddCorner(hexBox, 6)
	util.AddStroke(hexBox, theme:Get("BorderSubtle"), 1, 0.88)

	local rgbLbl = util.Create("TextLabel", {
		Name = "RGBReadout",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, 0, 0, 128),
		Size = UDim2.new(0.50, 0, 0, 26),
		BackgroundColor3 = theme:Get("SurfacePrimary"),
		BackgroundTransparency = 0.28,
		Text = string.format("RGB(%d, %d, %d)", math.floor(self.Value.R * 255 + 0.5), math.floor(self.Value.G * 255 + 0.5), math.floor(self.Value.B * 255 + 0.5)),
		Font = Enum.Font.SpecialElite,
		TextSize = 11,
		TextColor3 = theme:Get("TextSecondary"),
		Parent = drawer,
	})
	util.AddCorner(rgbLbl, 6)

	self.Frame = card
	self.Bevel = bevel
	self.Stroke = stroke
	self.Swatch = swatch
	self.Drawer = drawer
	self.SVBox = svBox
	self.SVCursor = svCursor
	self.HueBar = hueBar
	self.HueCursor = hueCursor
	self.HexBox = hexBox
	self.RGBLabel = rgbLbl

	theme:Bind(titleLbl, "TextColor3", "TextPrimary")
	theme:Bind(hexBox, "BackgroundColor3", "SurfacePrimary")
	theme:Bind(hexBox, "TextColor3", "TextPrimary")
	theme:Bind(rgbLbl, "BackgroundColor3", "SurfacePrimary")
	theme:Bind(rgbLbl, "TextColor3", "TextSecondary")
	theme:OnChanged(function(_, pal)
		bevel:SetGradient(pal.CardTop, pal.CardBottom)
		bevel:SetState(self.Open and "pressed" or "raised", self.Open and pal.AccentSoft or pal.BorderSubtle)
	end)

	signals:Connect(headerBtn.MouseButton1Click, function()
		if window.Sound then
			window.Sound:Play("Click")
		end
		self:SetOpen(not self.Open)
	end)

	-- Dragging SV & Hue (PC + Mobile)
	local dragMode = nil -- "SV" | "Hue" | nil

	local function updateFromInput(pos)
		if dragMode == "SV" then
			local relX = math.clamp((pos.X - svBox.AbsolutePosition.X) / math.max(1, svBox.AbsoluteSize.X), 0, 1)
			local relY = math.clamp((pos.Y - svBox.AbsolutePosition.Y) / math.max(1, svBox.AbsoluteSize.Y), 0, 1)
			self.S = relX
			self.V = 1 - relY
			self:_applyHSV(false)
		elseif dragMode == "Hue" then
			local relY = math.clamp((pos.Y - hueBar.AbsolutePosition.Y) / math.max(1, hueBar.AbsoluteSize.Y), 0, 1)
			self.H = relY
			self:_applyHSV(false)
		end
	end

	signals:Connect(svBox.InputBegan, function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragMode = "SV"
			if self.Section and self.Section.Content then
				self.Section.Content.ScrollingEnabled = false
			end
			updateFromInput(input.Position)
		end
	end)

	signals:Connect(hueBar.InputBegan, function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragMode = "Hue"
			if self.Section and self.Section.Content then
				self.Section.Content.ScrollingEnabled = false
			end
			updateFromInput(input.Position)
		end
	end)

	signals:Connect(uis.InputChanged, function(input)
		if dragMode and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			updateFromInput(input.Position)
		end
	end)

	signals:Connect(uis.InputEnded, function(input)
		if dragMode and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
			dragMode = nil
			if self.Section and self.Section.Content then
				self.Section.Content.ScrollingEnabled = true
			end
		end
	end)

	signals:Connect(hexBox.FocusLost, function()
		local parsed = hexToColor(hexBox.Text)
		if parsed then
			self:Set(parsed)
		else
			hexBox.Text = colorToHex(self.Value)
		end
	end)

	window:RegisterElement({
		Type = "ColorPicker",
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

function ColorPicker:_applyHSV(silent)
	local col = Color3.fromHSV(self.H, self.S, self.V)
	self.Value = col
	self.Swatch.BackgroundColor3 = col
	self.SVBox.BackgroundColor3 = Color3.fromHSV(self.H, 1, 1)
	self.SVCursor.Position = UDim2.new(self.S, 0, 1 - self.V, 0)
	self.HueCursor.Position = UDim2.new(0.5, 0, self.H, 0)
	self.HexBox.Text = colorToHex(col)
	self.RGBLabel.Text = string.format("RGB(%d, %d, %d)",
		math.floor(col.R * 255 + 0.5),
		math.floor(col.G * 255 + 0.5),
		math.floor(col.B * 255 + 0.5)
	)

	if self.Flag then
		self.Window.Flags[self.Flag] = col
	end
	if not silent then
		task.spawn(self.Callback, col)
	end
end

function ColorPicker:SetOpen(isOpen)
	self.Open = isOpen
	local anim = self.Window.Animator
	local theme = self.Section:GetTheme()

	if isOpen then
		self.Drawer.Visible = true
		anim:Tween(self.Drawer, { Size = UDim2.new(1, 0, 0, 158) }, "Dropdown")
		self.Bevel:SetState("pressed", theme:Get("AccentSoft"))
	else
		anim:Tween(self.Drawer, { Size = UDim2.new(1, 0, 0, 0) }, "Dropdown")
		self.Bevel:SetState("raised", theme:Get("BorderSubtle"))
		task.delay(0.20, function()
			if not self.Open and self.Drawer then
				self.Drawer.Visible = false
			end
		end)
	end
end

function ColorPicker:Set(color, silent)
	if typeof(color) == "string" then
		color = hexToColor(color)
	end
	if typeof(color) ~= "Color3" then
		return
	end
	self.H, self.S, self.V = Color3.toHSV(color)
	self:_applyHSV(silent)
end

function ColorPicker:Get()
	return self.Value
end

function ColorPicker:Reset(silent)
	self:Set(self.Default, silent)
end

function ColorPicker:Destroy()
	if self.Frame then
		self.Frame:Destroy()
	end
end

return ColorPicker
