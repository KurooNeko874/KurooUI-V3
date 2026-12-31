-- KurooUI V3 | Core/NewYearFX.lua
-- Special "New Year 2027" visual package:
-- 1) Sculpted 3D Piled-Up Top Snow Drift Cap + scalloped overhangs & crystal frost icicles (LeftDock, RightPanel, BottomBar)
-- 2) Gentle falling snowflakes with horizontal sway
-- 3) Pre-allocated micro-fireworks bursts in the midnight glass background
-- 4) Soft Champagne Gold diagonal shimmer sweep
-- Automatically hides on other themes, pauses when UI is hidden, and cleans up via Signals.

local NewYearFX = {}
NewYearFX.__index = NewYearFX

local FIREWORK_PALETTE = {
	Color3.fromHex("#FFE46B"), -- Champagne Gold
	Color3.fromHex("#38BDF8"), -- Midnight Ice Cyan
	Color3.fromHex("#F472B6"), -- Celebration Rose
	Color3.fromHex("#FFFFFF"), -- Starlight White
	Color3.fromHex("#FDE047"), -- Sparkle Gold
}

local SNOW_BODY_GRADIENT = ColorSequence.new({
	ColorSequenceKeypoint.new(0.00, Color3.fromRGB(255, 255, 255)),
	ColorSequenceKeypoint.new(0.55, Color3.fromHex("#EDF6FF")),
	ColorSequenceKeypoint.new(1.00, Color3.fromHex("#A5CCF5")),
})

local SNOW_CREST_GRADIENT = ColorSequence.new({
	ColorSequenceKeypoint.new(0.00, Color3.fromRGB(255, 255, 255)),
	ColorSequenceKeypoint.new(0.62, Color3.fromHex("#F5FAFF")),
	ColorSequenceKeypoint.new(1.00, Color3.fromHex("#BFDBFE")),
})

local ICICLE_GRADIENT = ColorSequence.new({
	ColorSequenceKeypoint.new(0.00, Color3.fromHex("#F0F9FF")),
	ColorSequenceKeypoint.new(0.55, Color3.fromHex("#93C5FD")),
	ColorSequenceKeypoint.new(1.00, Color3.fromHex("#60A5FA")),
})

local function makeCorner(parent, radius)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, radius)
	c.Parent = parent
	return c
end

local function makeGrad(parent, colorSeq, rot, transSeq)
	local g = Instance.new("UIGradient")
	g.Color = colorSeq
	g.Rotation = rot or 90
	if transSeq then
		g.Transparency = transSeq
	end
	g.Parent = parent
	return g
end

local function makeFrostStroke(parent, trans)
	local s = Instance.new("UIStroke")
	s.Color = Color3.fromHex("#93C5FD")
	s.Thickness = 1
	s.Transparency = trans or 0.42
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = parent
	return s
end

-- Build a lush, sculpted 3D piled-up snow drift cap resting along the top rim of a dock/capsule
local function buildSnowCap(parentFrame, presetType, glintsOut, fixedWidthPx)
	local cap = Instance.new("Frame")
	cap.Name = "NewYearSnowCap"
	cap.BackgroundTransparency = 1
	cap.BorderSizePixel = 0
	cap.ClipsDescendants = false
	cap.ZIndex = 20
	cap.Visible = false

	if fixedWidthPx then
		-- Pure offset positioning (zero Scale.X) so AutomaticSize.X on BottomBar NEVER expands!
		cap.AnchorPoint = Vector2.new(0, 0)
		cap.Position = UDim2.fromOffset(1, -9)
		cap.Size = UDim2.fromOffset(fixedWidthPx, 24)
	else
		cap.Position = UDim2.new(0, -1, 0, -10)
		cap.Size = UDim2.new(1, 2, 0, 26)
	end
	cap.Parent = parentFrame

	-- 1. Soft icy cast shadow right under the snow pile for crisp 3D depth on the glass rim
	local shadow = Instance.new("Frame")
	shadow.Name = "SnowRimShadow"
	shadow.BackgroundColor3 = Color3.fromHex("#020614")
	shadow.BackgroundTransparency = 0.46
	shadow.BorderSizePixel = 0
	shadow.Position = UDim2.new(0.015, 0, 0, 12)
	shadow.Size = UDim2.new(0.97, 0, 0, 7)
	shadow.ZIndex = 19
	shadow.Parent = cap
	makeCorner(shadow, 99)

	-- 2. Organic puffy snow mounds, scalloped front snow overhangs, corner snow wraps, & frosty icicles
	local mounds
	local overhangs
	local icicles
	local glints

	if presetType == "right" then
		mounds = {
			-- { xScale, yOffset, wScale, hPx, isCrest }
			{ -0.005, 6, 0.14, 14, false }, -- left shoulder wrap
			{ 0.08, 1, 0.21, 18, true },    -- plump hill 1
			{ 0.25, 4, 0.17, 14, false },   -- soft valley drift
			{ 0.38, 0, 0.24, 19, true },    -- tall center snow pillow
			{ 0.58, 4, 0.17, 14, false },   -- right valley drift
			{ 0.71, 1, 0.21, 18, true },    -- plump hill 3
			{ 0.87, 6, 0.135, 14, false },  -- right shoulder wrap
		}
		overhangs = {
			{ 0.07, 12, 18, 9 },
			{ 0.22, 13, 15, 8 },
			{ 0.44, 13, 22, 10 },
			{ 0.64, 12, 16, 8 },
			{ 0.83, 13, 18, 9 },
			{ 0.94, 12, 14, 8 },
		}
		icicles = {
			{ 0.15, 16, 3, 10 },
			{ 0.52, 17, 3, 12 },
			{ 0.78, 16, 3, 9 },
		}
		glints = {
			{ 0.18, 6 },
			{ 0.50, 5 },
			{ 0.81, 6 },
		}
	elseif presetType == "bottom" then
		mounds = {
			{ 0.01, 5, 0.26, 12, false },
			{ 0.20, 1, 0.33, 15, true },
			{ 0.48, 2, 0.31, 14, true },
			{ 0.73, 5, 0.26, 12, false },
		}
		overhangs = {
			{ 0.15, 11, 13, 6 },
			{ 0.49, 12, 16, 7 },
			{ 0.83, 11, 13, 6 },
		}
		icicles = {
			{ 0.33, 14, 3, 7 },
			{ 0.69, 14, 2, 6 },
		}
		glints = {
			{ 0.35, 5 },
			{ 0.65, 6 },
		}
	else -- "left"
		mounds = {
			{ -0.005, 6, 0.25, 14, false },
			{ 0.17, 0, 0.35, 19, true },
			{ 0.45, 4, 0.28, 14, false },
			{ 0.67, 1, 0.335, 18, true },
		}
		overhangs = {
			{ 0.12, 13, 18, 9 },
			{ 0.42, 14, 21, 10 },
			{ 0.74, 13, 17, 9 },
			{ 0.91, 12, 14, 8 },
		}
		icicles = {
			{ 0.28, 17, 3, 11 },
			{ 0.66, 16, 3, 9 },
		}
		glints = {
			{ 0.34, 5 },
			{ 0.81, 6 },
		}
	end

	-- Continuous sculpted snow shelf bridging along the top rim
	local baseBlanket = Instance.new("Frame")
	baseBlanket.Name = "SnowBaseBlanket"
	baseBlanket.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	baseBlanket.BorderSizePixel = 0
	baseBlanket.Position = UDim2.new(0.01, 0, 0, presetType == "bottom" and 7 or 8)
	baseBlanket.Size = UDim2.new(0.98, 0, 0, presetType == "bottom" and 9 or 11)
	baseBlanket.ZIndex = 20
	baseBlanket.Parent = cap
	makeCorner(baseBlanket, 99)
	makeGrad(baseBlanket, SNOW_BODY_GRADIENT, 90)
	makeFrostStroke(baseBlanket, 0.48)

	-- Plump overlapping snow pillow drifts (puffed above the top border!)
	for idx, m in ipairs(mounds) do
		local pillow = Instance.new("Frame")
		pillow.Name = "SnowDrift_" .. idx
		pillow.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		pillow.BorderSizePixel = 0
		pillow.Position = UDim2.new(m[1], 0, 0, m[2])
		pillow.Size = UDim2.new(m[3], 0, 0, m[4])
		pillow.ZIndex = m[5] and 21 or 20
		pillow.Parent = cap
		makeCorner(pillow, 99)
		makeGrad(pillow, m[5] and SNOW_CREST_GRADIENT or SNOW_BODY_GRADIENT, 90)
		if m[5] then
			makeFrostStroke(pillow, 0.55)
		end
	end

	-- Soft scalloped snow overhangs draping gently over the top inner edge of the glass frame
	for idx, d in ipairs(overhangs) do
		local drip = Instance.new("Frame")
		drip.Name = "SnowOverhang_" .. idx
		drip.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		drip.BorderSizePixel = 0
		drip.AnchorPoint = Vector2.new(0.5, 0)
		drip.Position = UDim2.new(d[1], 0, 0, d[2])
		drip.Size = UDim2.fromOffset(d[3], d[4])
		drip.ZIndex = 21
		drip.Parent = cap
		makeCorner(drip, 99)
		makeGrad(drip, SNOW_BODY_GRADIENT, 90)
	end

	-- Delicate crystal ice drips beneath selected drifts
	for idx, ic in ipairs(icicles) do
		local ice = Instance.new("Frame")
		ice.Name = "FrostIcicle_" .. idx
		ice.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		ice.BackgroundTransparency = 0.16
		ice.BorderSizePixel = 0
		ice.AnchorPoint = Vector2.new(0.5, 0)
		ice.Position = UDim2.new(ic[1], 0, 0, ic[2])
		ice.Size = UDim2.fromOffset(ic[3], ic[4])
		ice.ZIndex = 19
		ice.Parent = cap
		makeCorner(ice, 99)
		makeGrad(ice, ICICLE_GRADIENT, 90, NumberSequence.new({
			NumberSequenceKeypoint.new(0.00, 0.04),
			NumberSequenceKeypoint.new(0.65, 0.28),
			NumberSequenceKeypoint.new(1.00, 0.86),
		}))
	end

	-- Procedural rotated-diamond frost glints (zero font tofu boxes!)
	for idx, g in ipairs(glints) do
		local glint = Instance.new("Frame")
		glint.Name = "SnowGlint_" .. idx
		glint.AnchorPoint = Vector2.new(0.5, 0.5)
		glint.Position = UDim2.new(g[1], 0, 0, g[2])
		glint.Size = UDim2.fromOffset(presetType == "bottom" and 4 or 5, presetType == "bottom" and 4 or 5)
		glint.Rotation = 45
		glint.BackgroundColor3 = (idx % 2 == 0) and Color3.fromHex("#FFE46B") or Color3.fromHex("#FFFFFF")
		glint.BackgroundTransparency = 0.15
		glint.BorderSizePixel = 0
		glint.ZIndex = 22
		glint.Parent = cap

		table.insert(glintsOut, {
			Frame = glint,
			Phase = math.random() * math.pi * 2,
			Speed = 2.2 + math.random() * 1.8,
		})
	end

	return cap
end

-- Build clipped background ambient layer (falling snowflakes + micro fireworks + golden shimmer)
local function buildDockAmbient(parentFrame, cornerRadius, flakeCount, burstCount)
	local layer = Instance.new("Frame")
	layer.Name = "NewYearAmbientLayer"
	layer.Size = UDim2.new(1, 0, 1, 0)
	layer.Position = UDim2.new(0, 0, 0, 0)
	layer.BackgroundTransparency = 1
	layer.ClipsDescendants = true
	layer.Visible = false
	layer.ZIndex = 1
	layer.Parent = parentFrame
	makeCorner(layer, cornerRadius or 14)

	-- 1. Subtle Champagne Gold diagonal shimmer sweep
	local shimBar = Instance.new("Frame")
	shimBar.Name = "GoldShimmerSweep"
	shimBar.Size = UDim2.new(1, 0, 1, 0)
	shimBar.BackgroundColor3 = Color3.fromHex("#FDE68A")
	shimBar.BackgroundTransparency = 0.30
	shimBar.BorderSizePixel = 0
	shimBar.ZIndex = 1
	shimBar.Parent = layer
	makeCorner(shimBar, cornerRadius or 14)

	local shimGrad = Instance.new("UIGradient")
	shimGrad.Rotation = -22
	shimGrad.Offset = Vector2.new(-1.4, 0)
	shimGrad.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0.00, 1.00),
		NumberSequenceKeypoint.new(0.36, 1.00),
		NumberSequenceKeypoint.new(0.48, 0.88),
		NumberSequenceKeypoint.new(0.50, 0.76),
		NumberSequenceKeypoint.new(0.52, 0.88),
		NumberSequenceKeypoint.new(0.64, 1.00),
		NumberSequenceKeypoint.new(1.00, 1.00),
	})
	shimGrad.Parent = shimBar

	-- 2. Gentle Falling Snowflakes
	local flakes = {}
	for i = 1, flakeCount do
		local sz = (i % 3 == 0) and 4 or ((i % 2 == 0) and 3 or 2)
		local dot = Instance.new("Frame")
		dot.Name = "Flake_" .. i
		dot.AnchorPoint = Vector2.new(0.5, 0.5)
		dot.Size = UDim2.fromOffset(sz, sz)
		dot.BackgroundColor3 = (i % 4 == 0) and Color3.fromHex("#DCF2FF") or Color3.fromRGB(255, 255, 255)
		dot.BackgroundTransparency = (sz >= 4) and 0.22 or 0.46
		dot.BorderSizePixel = 0
		dot.ZIndex = 1
		dot.Parent = layer
		makeCorner(dot, 99)

		table.insert(flakes, {
			Dot = dot,
			BaseX = math.random(4, 96) / 100,
			Y = math.random(0, 100) / 100,
			SpeedY = 0.045 + (math.random(0, 55) / 1000),
			SwayAmp = 0.012 + (math.random(0, 20) / 1000),
			SwaySpeed = 1.0 + math.random() * 1.4,
			Phase = math.random() * math.pi * 2,
		})
	end

	-- 3. Pre-allocated Micro-Fireworks Pool (zero per-frame Instance creation!)
	local bursts = {}
	local sparkCount = 10
	for b = 1, burstCount do
		local sparks = {}
		for s = 1, sparkCount do
			local ang = ((s - 1) / sparkCount) * (math.pi * 2) + (math.random(-15, 15) / 100)
			local sp = Instance.new("Frame")
			sp.Name = "Fw_" .. b .. "_" .. s
			sp.AnchorPoint = Vector2.new(0.5, 0.5)
			sp.Size = UDim2.fromOffset(4, 4)
			sp.BackgroundColor3 = FIREWORK_PALETTE[1]
			sp.BackgroundTransparency = 1
			sp.BorderSizePixel = 0
			sp.ZIndex = 1
			sp.Parent = layer
			makeCorner(sp, 99)

			table.insert(sparks, {
				Frame = sp,
				DirX = math.cos(ang),
				DirY = math.sin(ang),
				SpeedScale = 0.72 + (math.random(0, 45) / 100),
			})
		end

		table.insert(bursts, {
			Sparks = sparks,
			OriginX = 0.5,
			OriginY = 0.35,
			Radius = 30,
			Color = FIREWORK_PALETTE[1],
			Elapsed = 0,
			Duration = 1.25,
			Cooldown = (b - 1) * 1.20 + 0.25,
			Active = false,
		})
	end

	return {
		Layer = layer,
		ShimmerGrad = shimGrad,
		ShimmerElapsed = math.random() * 2.5,
		Flakes = flakes,
		Bursts = bursts,
	}
end

function NewYearFX.new(window)
	local signals = window.Signals
	local self = setmetatable({
		Window = window,
		Active = false,
		RightSuppressed = false,
		_glints = {},
		_time = 0,
	}, NewYearFX)

	-- Sculpted piled-up snow caps on all 3 docks
	self.LeftSnowCap = buildSnowCap(window.LeftDock, "left", self._glints)
	self.RightSnowCap = buildSnowCap(window.RightPanel, "right", self._glints)
	if window.BottomBar and window.BottomBar.Container then
		-- Fixed 184px width matches BottomBar's 4-icon capsule (4*36 + 3*8 + 18 = 186px) without stretching AutomaticSize!
		self.BottomSnowCap = buildSnowCap(window.BottomBar.Container, "bottom", self._glints, 184)
	end

	-- Ambient snowfall, micro fireworks & gentle gold shimmer inside Left & Right glass docks
	self.LeftAmbient = buildDockAmbient(window.LeftDock, 14, 14, 2)
	self.RightAmbient = buildDockAmbient(window.RightPanel, 14, 22, 3)

	local function stepAmbient(amb, dt)
		if not amb or not amb.Layer.Visible then
			return
		end

		-- Gentle Gold Shimmer Sweep (every 4.6s)
		amb.ShimmerElapsed = (amb.ShimmerElapsed + dt) % 4.60
		if amb.ShimmerElapsed <= 1.80 then
			local p = amb.ShimmerElapsed / 1.80
			local eased = p < 0.5 and (2 * p * p) or (1 - ((-2 * p + 2) ^ 2) / 2)
			amb.ShimmerGrad.Offset = Vector2.new(-1.40 + (2.80 * eased), 0)
		else
			amb.ShimmerGrad.Offset = Vector2.new(1.40, 0)
		end

		-- Gentle Drifting Snowflakes
		for _, fl in ipairs(amb.Flakes) do
			fl.Y += fl.SpeedY * dt
			if fl.Y > 1.04 then
				fl.Y = -0.04
				fl.BaseX = math.random(4, 96) / 100
			end
			local swayX = fl.BaseX + math.sin(self._time * fl.SwaySpeed + fl.Phase) * fl.SwayAmp
			fl.Dot.Position = UDim2.new(swayX, 0, fl.Y, 0)
		end

		-- Micro Fireworks Bursts
		for _, b in ipairs(amb.Bursts) do
			if not b.Active then
				b.Cooldown -= dt
				if b.Cooldown <= 0 then
					b.Active = true
					b.Elapsed = 0
					b.Duration = 1.05 + (math.random(0, 45) / 100)
					b.OriginX = math.random(14, 86) / 100
					b.OriginY = math.random(14, 84) / 100
					b.Radius = math.random(22, 38)
					b.Color = FIREWORK_PALETTE[math.random(1, #FIREWORK_PALETTE)]
					for _, sp in ipairs(b.Sparks) do
						sp.Frame.BackgroundColor3 = b.Color
					end
				end
			else
				b.Elapsed += dt
				local t = b.Elapsed / b.Duration
				if t >= 1 then
					b.Active = false
					b.Cooldown = 1.2 + (math.random(0, 220) / 100)
					for _, sp in ipairs(b.Sparks) do
						sp.Frame.BackgroundTransparency = 1
					end
				else
					local easeOut = 1 - ((1 - t) ^ 3)
					local gravityY = (t * t) * 14
					local alpha
					if t < 0.15 then
						alpha = 1 - (t / 0.15) * 0.85
					else
						alpha = 0.15 + ((t - 0.15) / 0.85) * 0.85
					end
					local dotPx = (t < 0.45) and 4 or 3
					for idx, sp in ipairs(b.Sparks) do
						local dist = b.Radius * easeOut * sp.SpeedScale
						local ox = sp.DirX * dist
						local oy = (sp.DirY * dist) + gravityY
						sp.Frame.Position = UDim2.new(b.OriginX, ox, b.OriginY, oy)
						sp.Frame.Size = UDim2.fromOffset(dotPx, dotPx)
						local twinkle = (t > 0.35) and (math.sin(self._time * 24 + idx) * 0.12) or 0
						sp.Frame.BackgroundTransparency = math.clamp(alpha + twinkle, 0.10, 1)
					end
				end
			end
		end
	end

	signals:Connect(window.Utility.Services.RunService.Heartbeat, function(dt)
		if not self.Active or not window.Visible then
			return
		end
		local step = math.min(dt, 0.05)
		self._time += step

		-- Twinkle diamond frost glints on the piled snow cap
		for _, g in ipairs(self._glints) do
			if g.Frame and g.Frame.Parent then
				local wave = 0.5 + 0.5 * math.sin(self._time * g.Speed + g.Phase)
				g.Frame.BackgroundTransparency = 0.05 + (1 - wave) * 0.82
			end
		end

		stepAmbient(self.LeftAmbient, step)
		if not self.RightSuppressed then
			stepAmbient(self.RightAmbient, step)
		end
	end)

	return self
end

function NewYearFX:_applyVisibility()
	local on = self.Active == true
	local rightOn = on and (not self.RightSuppressed)

	if self.LeftSnowCap then self.LeftSnowCap.Visible = on end
	if self.BottomSnowCap then self.BottomSnowCap.Visible = on end
	if self.LeftAmbient then self.LeftAmbient.Layer.Visible = on end

	if self.RightSnowCap then self.RightSnowCap.Visible = rightOn end
	if self.RightAmbient then self.RightAmbient.Layer.Visible = rightOn end
end

function NewYearFX:SetActive(state)
	self.Active = state == true
	self:_applyVisibility()
end

-- Hide RightPanel New Year FX while VIP Premium Purple tab is open so Premium stays 100% pure purple
function NewYearFX:SetRightSuppressed(suppressed)
	self.RightSuppressed = suppressed == true
	self:_applyVisibility()
end

return NewYearFX
