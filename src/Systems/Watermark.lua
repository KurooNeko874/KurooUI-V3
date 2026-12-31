-- KurooUI V3 | Systems/Watermark.lua
-- Compact Draggable 3D Embossed Glass FPS | Ping | Clock Pill (Default ON, Clamped Inside Safe PC/Mobile Frame, Stays Visible When UI Hidden)

local Watermark = {}
Watermark.__index = Watermark

function Watermark.new(window)
	local util = window.Utility
	local theme = window.Theme
	local signals = window.Signals
	local uis = util.Services.UserInputService

	local self = setmetatable({
		Window = window,
		Enabled = window.WatermarkEnabled ~= false,
		_fps = 60,
		_ping = 0,
		_userDragged = false,
		_dragging = false,
	}, Watermark)

	local statsSvc = game:GetService("Stats")

	-- Outer wrapper parented directly to ScreenGui so Watermark stays visible even when TriDockRoot is hidden
	local container = util.Create("Frame", {
		Name = "KurooWatermark",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 12),
		AutomaticSize = Enum.AutomaticSize.X,
		Size = UDim2.new(0, 0, 0, 28),
		BackgroundTransparency = 1,
		Visible = self.Enabled,
		ZIndex = 40,
		Parent = window.ScreenGui,
	})

	-- Tactile draggable 3D Glass Pill (TextButton so mouse & touch dragging work seamlessly on PC & Mobile)
	local glass = util.Create("TextButton", {
		Name = "GlassPill",
		AutoButtonColor = false,
		AutomaticSize = Enum.AutomaticSize.X,
		Size = UDim2.new(0, 0, 1, 0),
		BackgroundTransparency = 1 - (window.BgOpacity or 0.92),
		BorderSizePixel = 0,
		Text = "",
		ClipsDescendants = true,
		ZIndex = 41,
		Parent = container,
	})
	util.AddCorner(glass, 9)
	util.AddPadding(glass, 0, 11, 0, 10)

	local bevel = util.AddGlassBevel(glass, {
		TopColor = theme:Get("SurfaceTop"),
		BottomColor = theme:Get("SurfaceBottom"),
		LightColor = theme:Get("BorderSubtle"),
		State = "raised",
		Thickness = 1.15,
		SkipInnerStrips = true,
	})

	util.Create("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 7),
		Parent = glass,
	})

	local dot = util.Create("Frame", {
		Name = "AccentDot",
		LayoutOrder = 1,
		Size = UDim2.fromOffset(7, 7),
		BackgroundColor3 = theme:Get("AccentSoft"),
		BorderSizePixel = 0,
		ZIndex = 42,
		Parent = glass,
	})
	util.AddCorner(dot, 99)
	theme:Bind(dot, "BackgroundColor3", "AccentSoft")

	local statsLbl = util.Create("TextLabel", {
		Name = "StatsText",
		LayoutOrder = 2,
		AutomaticSize = Enum.AutomaticSize.X,
		Size = UDim2.new(0, 0, 1, 0),
		BackgroundTransparency = 1,
		Text = "60 FPS  |  0 ms  |  " .. tostring(os.date("%H:%M:%S")),
		Font = Enum.Font.SpecialElite,
		TextSize = 11,
		TextColor3 = theme:Get("TextPrimary"),
		ZIndex = 42,
		Parent = glass,
	})
	theme:Bind(statsLbl, "TextColor3", "TextPrimary")

	theme:OnChanged(function(_, pal)
		bevel:SetGradient(pal.SurfaceTop, pal.SurfaceBottom)
		bevel:SetState("raised", pal.BorderSubtle)
	end)

	self.Container = container
	self.GlassPill = glass
	self.Bevel = bevel
	self.StatsLabel = statsLbl

	-- Helper: clamp container strictly inside ScreenGui safe area bounds (never leaves PC or Mobile screen edges!)
	local function getClampedLogicalPos(targetCenterX, targetTopY)
		local sg = window.ScreenGui
		local sc = (window.UIScale and window.UIScale.Scale > 0) and window.UIScale.Scale or 1
		local sgSize = sg.AbsoluteSize
		local effW = (sgSize.X > 0 and sgSize.X or 1280) / sc
		local effH = (sgSize.Y > 0 and sgSize.Y or 720) / sc

		local pillW = math.max(120, container.AbsoluteSize.X / sc)
		local pillH = math.max(28, container.AbsoluteSize.Y / sc)
		local margin = 6

		local minX = margin + (pillW * 0.5)
		local maxX = math.max(minX, effW - margin - (pillW * 0.5))
		local minY = margin
		local maxY = math.max(minY, effH - margin - pillH)

		return math.clamp(targetCenterX, minX, maxX), math.clamp(targetTopY, minY, maxY)
	end

	function self:ClampToScreen()
		if not self._userDragged or not container or not container.Parent then
			return
		end
		local sg = window.ScreenGui
		local sc = (window.UIScale and window.UIScale.Scale > 0) and window.UIScale.Scale or 1
		local pillW = container.AbsoluteSize.X / sc
		local curCenterX = (container.AbsolutePosition.X - sg.AbsolutePosition.X) / sc + (pillW * 0.5)
		local curTopY = (container.AbsolutePosition.Y - sg.AbsolutePosition.Y) / sc
		local cx, cy = getClampedLogicalPos(curCenterX, curTopY)
		container.Position = UDim2.fromOffset(math.floor(cx + 0.5), math.floor(cy + 0.5))
	end

	-- Smooth PC Mouse + Mobile Touch Dragging with strict screen boundary clamping
	local dragInput = nil
	local dragStart = nil
	local startCenterX = 0
	local startTopY = 0

	signals:Connect(glass.InputBegan, function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			self._dragging = true
			dragInput = input
			dragStart = input.Position

			local sg = window.ScreenGui
			local sc = (window.UIScale and window.UIScale.Scale > 0) and window.UIScale.Scale or 1
			local pillW = container.AbsoluteSize.X / sc
			startCenterX = (container.AbsolutePosition.X - sg.AbsolutePosition.X) / sc + (pillW * 0.5)
			startTopY = (container.AbsolutePosition.Y - sg.AbsolutePosition.Y) / sc

			bevel:SetState("pressed", theme:Get("AccentSoft"))
		end
	end)

	signals:Connect(uis.InputChanged, function(input)
		if not self._dragging then
			return
		end
		local isMouseMove = (input.UserInputType == Enum.UserInputType.MouseMovement)
		local isSameTouch = (input.UserInputType == Enum.UserInputType.Touch and input == dragInput)
		if isMouseMove or isSameTouch then
			local sc = (window.UIScale and window.UIScale.Scale > 0) and window.UIScale.Scale or 1
			local delta = (input.Position - dragStart) / sc
			if math.abs(delta.X) > 2 or math.abs(delta.Y) > 2 then
				if not self._userDragged then
					self._userDragged = true
					if window._applyResponsiveLayout then
						window._applyResponsiveLayout()
					end
				end
			end
			local cx, cy = getClampedLogicalPos(startCenterX + delta.X, startTopY + delta.Y)
			container.Position = UDim2.fromOffset(math.floor(cx + 0.5), math.floor(cy + 0.5))
		end
	end)

	signals:Connect(uis.InputEnded, function(input)
		if self._dragging and (input.UserInputType == Enum.UserInputType.MouseButton1 or input == dragInput) then
			self._dragging = false
			dragInput = nil
			bevel:SetState("raised", theme:Get("BorderSubtle"))
		end
	end)

	-- Smooth low-overhead FPS, Ping & Local Clock (HH:MM:SS) updater
	local frames = 0
	local elapsed = 0
	signals:Connect(util.Services.RunService.Heartbeat, function(dt)
		if not self.Enabled or not container.Parent then
			return
		end
		frames += 1
		elapsed += dt
		if elapsed >= 0.40 then
			local fps = math.clamp(math.floor((frames / elapsed) + 0.5), 1, 999)
			frames = 0
			elapsed = 0

			local ping = 0
			pcall(function()
				local net = statsSvc and statsSvc:FindFirstChild("Network")
				local ssi = net and net:FindFirstChild("ServerStatsItem")
				local dp = ssi and ssi:FindFirstChild("Data Ping")
				if dp then
					ping = math.max(0, math.floor(dp:GetValue() + 0.5))
				end
			end)

			local clockStr = tostring(os.date("%H:%M:%S"))
			self._fps = fps
			self._ping = ping
			statsLbl.Text = string.format("%d FPS  |  %d ms  |  %s", fps, ping, clockStr)

			if self._userDragged and not self._dragging then
				self:ClampToScreen()
			end
		end
	end)

	return self
end

function Watermark:SetEnabled(state)
	self.Enabled = state == true
	if self.Container then
		self.Container.Visible = self.Enabled
	end
end

function Watermark:SetOpacity(opacity)
	if self.GlassPill then
		self.GlassPill.BackgroundTransparency = math.clamp(1 - opacity, 0, 0.85)
	end
end

function Watermark:UpdateLayout(pos)
	if not self.Container then
		return
	end
	if self._userDragged then
		self:ClampToScreen()
	elseif pos then
		self.Container.Position = pos
	end
end

return Watermark
