-- KurooUI V3 | Core/CMatrix.lua
-- Dense, larger, luminous Neon-Glowing CMatrix rain background layer (pauses when hidden, leak-free via Signals)

local CMatrix = {}
CMatrix.__index = CMatrix

local DEFAULT_GLYPHS = {
	"0", "1", "K", "U", "R", "O", "3", "V",
	"ｱ", "ｲ", "ｳ", "ｴ", "ｵ", "ｶ", "ｷ", "ｸ",
	"ｻ", "ｼ", "ｽ", "ﾀ", "ﾁ", "ﾂ", "ﾅ", "ﾆ",
	"ﾊ", "ﾋ", "ﾌ", "ﾍ", "ﾎ", "ﾏ", "ﾐ", "ﾑ",
	"+", ":", ".", "*", "=", "7", "9", "X",
}

local NEWYEAR_2027_GLYPHS = {
	"2", "0", "2", "7", "★", "*", "+", "•",
	"2", "0", "2", "7", "★", "•", "7", "2",
	"2", "0", "2", "7", "*", "★", "+", "0",
}

local function randomColumnString(len, glyphSet)
	local pool = glyphSet or DEFAULT_GLYPHS
	local chars = table.create(len)
	for i = 1, len do
		chars[i] = pool[math.random(1, #pool)]
	end
	return table.concat(chars, "\n")
end

local function buildNeonColorSequence(neonColor)
	local midGlow = neonColor:Lerp(Color3.fromRGB(255, 255, 255), 0.28)
	local hotHead = neonColor:Lerp(Color3.fromRGB(255, 255, 255), 0.82)
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0.00, neonColor),
		ColorSequenceKeypoint.new(0.72, neonColor),
		ColorSequenceKeypoint.new(0.90, midGlow),
		ColorSequenceKeypoint.new(1.00, hotHead),
	})
end

function CMatrix.new(parentFrame, colCount, initialColor, signals, window, cornerRadius)
	local self = setmetatable({
		Window = window,
		Enabled = true,
		Color = initialColor or Color3.fromHex("#FF2A5F"),
		GlyphMode = "default",
		_glyphs = DEFAULT_GLYPHS,
		_columns = {},
	}, CMatrix)

	local layer = Instance.new("Frame")
	layer.Name = "CMatrixLayer"
	layer.Size = UDim2.new(1, 0, 1, 0)
	layer.Position = UDim2.new(0, 0, 0, 0)
	layer.BackgroundTransparency = 1
	layer.ClipsDescendants = true
	layer.ZIndex = 1
	layer.Parent = parentFrame

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, cornerRadius or 14)
	corner.Parent = layer

	local isMobile = window and window.IsMobile and window:IsMobile() or false
	local neonSeq = buildNeonColorSequence(self.Color)
	local baseCount = colCount or 16
	-- Di HP, kurangi kepadatan kolom & matikan TextStroke mahal agar tidak memicu FRM downgrade render distance Roblox Mobile!
	local count = isMobile and math.max(5, math.floor(baseCount * 0.45)) or baseCount
	for i = 1, count do
		local isFront = (i % 2 == 0)
		local trailLen = isMobile and math.random(6, 9) or (isFront and math.random(9, 13) or math.random(8, 12))
		local speed = isFront and (math.random(22, 40) / 100) or (math.random(14, 28) / 100)
		local startY = math.random(-48, 100) / 100
		local xFrac = (i - 0.5) / count
		local textSize = isFront and 16 or 14

		local lbl = Instance.new("TextLabel")
		lbl.Name = "Col_" .. i
		lbl.BackgroundTransparency = 1
		lbl.AnchorPoint = Vector2.new(0.5, 0)
		lbl.Size = UDim2.new(0, 24, 0, trailLen * (textSize + 3))
		lbl.Position = UDim2.new(xFrac, math.random(-3, 3), startY, 0)
		lbl.Font = Enum.Font.Code
		lbl.TextSize = textSize
		lbl.LineHeight = 1.04
		lbl.TextColor3 = Color3.fromRGB(255, 255, 255)
		lbl.TextTransparency = isFront and 0.14 or 0.36
		lbl.TextStrokeColor3 = self.Color
		lbl.TextStrokeTransparency = isMobile and 1 or (isFront and 0.44 or 0.68)
		lbl.Text = randomColumnString(trailLen, self._glyphs)
		lbl.TextXAlignment = Enum.TextXAlignment.Center
		lbl.TextYAlignment = Enum.TextYAlignment.Top
		lbl.ZIndex = 1
		lbl.Parent = layer

		-- Luminous neon trail: blazing white-hot leading glyph at bottom -> vivid neon body -> fading tail at top
		local grad = Instance.new("UIGradient")
		grad.Rotation = 90
		grad.Color = neonSeq
		grad.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0.00, 1.00),
			NumberSequenceKeypoint.new(0.24, 0.52),
			NumberSequenceKeypoint.new(0.75, 0.08),
			NumberSequenceKeypoint.new(1.00, 0.00),
		})
		grad.Parent = lbl

		table.insert(self._columns, {
			Label = lbl,
			Grad = grad,
			XFrac = xFrac,
			Y = startY,
			Speed = speed,
			IsFront = isFront,
			TrailLen = trailLen,
			FlickerTimer = isMobile and (0.35 + math.random() * 0.45) or (math.random() * 0.16),
		})
	end

	self.Layer = layer

	local accum = 0
	local frameInterval = isMobile and 0.042 or 0 -- ~24 FPS ringan di HP, full 60 FPS di PC
	signals:Connect(window.Utility.Services.RunService.Heartbeat, function(dt)
		if not self.Enabled or not layer.Parent or not window.Visible then
			return
		end
		accum += dt
		if frameInterval > 0 and accum < frameInterval then
			return
		end
		local step = math.min(accum, 0.06)
		accum = 0
		for _, col in ipairs(self._columns) do
			col.Y += col.Speed * step
			if col.Y > 1.08 then
				col.Y = -0.45 - (math.random(0, 26) / 100)
				col.Speed = col.IsFront and (math.random(22, 40) / 100) or (math.random(14, 28) / 100)
				col.Label.Text = randomColumnString(col.TrailLen, self._glyphs)
			end
			col.Label.Position = UDim2.new(col.XFrac, 0, col.Y, 0)

			col.FlickerTimer -= step
			if col.FlickerTimer <= 0 then
				col.FlickerTimer = isMobile and (0.48 + math.random() * 0.45) or (0.11 + math.random() * 0.14)
				col.Label.Text = randomColumnString(col.TrailLen, self._glyphs)
			end
		end
	end)

	return self
end

function CMatrix:SetColor(color, animator)
	self.Color = color
	local neonSeq = buildNeonColorSequence(color)
	for _, col in ipairs(self._columns) do
		if col.Grad and col.Grad.Parent then
			col.Grad.Color = neonSeq
		end
		if col.Label and col.Label.Parent then
			if animator then
				animator:Tween(col.Label, { TextStrokeColor3 = color }, "TabSwitch")
			else
				col.Label.TextStrokeColor3 = color
			end
		end
	end
end

function CMatrix:SetGlyphMode(mode)
	local nextMode = (mode == "newyear2027") and "newyear2027" or "default"
	if self.GlyphMode == nextMode then
		return
	end
	self.GlyphMode = nextMode
	self._glyphs = (nextMode == "newyear2027") and NEWYEAR_2027_GLYPHS or DEFAULT_GLYPHS
	for _, col in ipairs(self._columns) do
		if col.Label and col.Label.Parent then
			col.Label.Text = randomColumnString(col.TrailLen, self._glyphs)
		end
	end
end

function CMatrix:SetEnabled(state)
	self.Enabled = state == true
	if self.Layer then
		self.Layer.Visible = self.Enabled
	end
end

return CMatrix
