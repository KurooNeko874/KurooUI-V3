-- KurooUI V3 | Core/Utility.lua
-- Shared Roblox services, UI builders, safe parenting (Studio & Executor), and PC/Mobile drag

local Utility = {}

local cloneref = (cloneref or clonereference or function(obj)
	return obj
end)

Utility.Services = {
	Players = cloneref(game:GetService("Players")),
	RunService = cloneref(game:GetService("RunService")),
	TweenService = cloneref(game:GetService("TweenService")),
	UserInputService = cloneref(game:GetService("UserInputService")),
	HttpService = cloneref(game:GetService("HttpService")),
	CoreGui = cloneref(game:GetService("CoreGui")),
	TextService = cloneref(game:GetService("TextService")),
}

function Utility.IsStudio()
	return Utility.Services.RunService:IsStudio()
end

function Utility.IsMobile()
	local uis = Utility.Services.UserInputService
	local cam = workspace.CurrentCamera
	local viewport = cam and cam.ViewportSize or Vector2.new(1280, 720)
	return (uis.TouchEnabled and not uis.KeyboardEnabled) or viewport.X <= 960 or viewport.Y <= 520
end

function Utility.GetSafeParent()
	-- 1. Executor hidden UI container (gethui)
	if not Utility.IsStudio() and type(gethui) == "function" then
		local ok, hui = pcall(gethui)
		if ok and hui then
			return hui
		end
	end

	-- 2. CoreGui (Executor / elevated context)
	if not Utility.IsStudio() then
		local ok, cg = pcall(function()
			local probe = Utility.Services.CoreGui
			local _ = probe.Name
			return probe
		end)
		if ok and cg then
			return cg
		end
	end

	-- 3. Roblox Studio / Standard PlayerGui fallback
	local lp = Utility.Services.Players.LocalPlayer
	if lp then
		return lp:WaitForChild("PlayerGui")
	end

	return Utility.Services.CoreGui
end

function Utility.Create(className, props, children)
	local inst = Instance.new(className)

	if props then
		local parent = props.Parent
		for k, v in pairs(props) do
			if k ~= "Parent" then
				inst[k] = v
			end
		end
		if children then
			for _, child in ipairs(children) do
				child.Parent = inst
			end
		end
		if parent then
			inst.Parent = parent
		end
	elseif children then
		for _, child in ipairs(children) do
			child.Parent = inst
		end
	end

	return inst
end

function Utility.AddCorner(parent, radius)
	return Utility.Create("UICorner", {
		CornerRadius = UDim.new(0, radius or 8),
		Parent = parent,
	})
end

function Utility.AddStroke(parent, color, thickness, transparency)
	return Utility.Create("UIStroke", {
		Color = color or Color3.fromRGB(255, 255, 255),
		Thickness = thickness or 1,
		Transparency = transparency ~= nil and transparency or 0.86,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		Parent = parent,
	})
end

function Utility.AddPadding(parent, top, right, bottom, left)
	if right == nil then
		right = top
		bottom = top
		left = top
	end
	return Utility.Create("UIPadding", {
		PaddingTop = UDim.new(0, top or 0),
		PaddingRight = UDim.new(0, right or 0),
		PaddingBottom = UDim.new(0, bottom or 0),
		PaddingLeft = UDim.new(0, left or 0),
		Parent = parent,
	})
end

function Utility.AddGlassSheen(parent, rotation)
	return Utility.Create("UIGradient", {
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
			ColorSequenceKeypoint.new(0.45, Color3.fromRGB(215, 220, 232)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(155, 162, 180)),
		}),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.00),
			NumberSequenceKeypoint.new(1, 0.14),
		}),
		Rotation = rotation or 135,
		Parent = parent,
	})
end

-- Tactile 3D Embossed Glass Bevel Controller ("Kaca Timbul" <-> "Tertekan / Aktif")
-- Raised  ("raised") : Bright catchlight on TOP + dark shadow on BOTTOM + top-to-bottom color->dark gradient
-- Pressed ("pressed"): Dark inner shadow on TOP + bright rim light on BOTTOM + inverted dark->color gradient
function Utility.AddGlassBevel(parent, opts)
	opts = opts or {}
	local topColor = opts.TopColor or Color3.fromRGB(45, 20, 28)
	local bottomColor = opts.BottomColor or Color3.fromRGB(10, 5, 7)
	local lightColor = opts.LightColor or Color3.fromRGB(255, 240, 245)
	local state = opts.State or "raised"
	local thickness = opts.Thickness or 1.2
	local zBase = opts.ZIndex or 8
	local skipInnerStrips = opts.SkipInnerStrips == true

	-- Use white BackgroundColor3 so SurfaceGrad controls the exact color->dark gradient cleanly
	parent.BackgroundColor3 = Color3.fromRGB(255, 255, 255)

	local surfaceGrad = Utility.Create("UIGradient", {
		Name = "BevelSurfaceGrad",
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, topColor),
			ColorSequenceKeypoint.new(1, bottomColor),
		}),
		Rotation = (state == "pressed") and 270 or 90,
		Parent = parent,
	})

	local stroke = Utility.Create("UIStroke", {
		Name = "BevelStroke",
		Color = Color3.fromRGB(255, 255, 255),
		Thickness = thickness,
		Transparency = 0,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		Parent = parent,
	})

	local strokeGrad = Utility.Create("UIGradient", {
		Name = "BevelStrokeGrad",
		Rotation = 90,
		Parent = stroke,
	})

	local topEdge, bottomEdge = nil, nil
	if not skipInnerStrips then
		topEdge = Utility.Create("Frame", {
			Name = "BevelTopEdge",
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.new(0.5, 0, 0, 0),
			Size = UDim2.new(0.92, 0, 0, 2),
			BorderSizePixel = 0,
			ZIndex = zBase,
			Parent = parent,
		})
		Utility.Create("UIGradient", {
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.12, 0.15),
				NumberSequenceKeypoint.new(0.5, 0),
				NumberSequenceKeypoint.new(0.88, 0.15),
				NumberSequenceKeypoint.new(1, 1),
			}),
			Parent = topEdge,
		})

		bottomEdge = Utility.Create("Frame", {
			Name = "BevelBottomEdge",
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.new(0.5, 0, 1, 0),
			Size = UDim2.new(0.94, 0, 0, 2),
			BorderSizePixel = 0,
			ZIndex = zBase,
			Parent = parent,
		})
		Utility.Create("UIGradient", {
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.10, 0.15),
				NumberSequenceKeypoint.new(0.5, 0),
				NumberSequenceKeypoint.new(0.90, 0.15),
				NumberSequenceKeypoint.new(1, 1),
			}),
			Parent = bottomEdge,
		})
	end

	local controller = {
		Stroke = stroke,
		StrokeGrad = strokeGrad,
		SurfaceGrad = surfaceGrad,
		TopEdge = topEdge,
		BottomEdge = bottomEdge,
		State = state,
		LightColor = lightColor,
	}

	function controller:SetGradient(cTop, cBottom)
		surfaceGrad.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, cTop),
			ColorSequenceKeypoint.new(1, cBottom),
		})
	end

	function controller:SetState(newState, rimColor)
		self.State = newState
		local lc = rimColor or self.LightColor
		local dark = Color3.fromRGB(0, 0, 0)

		if newState == "pressed" then
			-- INVERTED BEVEL (Active / Pressed into glass):
			-- Dark inner shadow at TOP, luminous light catch on BOTTOM, dark-top -> glowing-bottom gradient
			surfaceGrad.Rotation = 270
			strokeGrad.Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0.00, dark),
				ColorSequenceKeypoint.new(0.45, Color3.fromRGB(25, 25, 30)),
				ColorSequenceKeypoint.new(1.00, lc),
			})
			strokeGrad.Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0.00, 0.12),
				NumberSequenceKeypoint.new(0.48, 0.72),
				NumberSequenceKeypoint.new(1.00, 0.18),
			})
			if topEdge then
				topEdge.Size = UDim2.new(0.94, 0, 0, 3)
				topEdge.BackgroundColor3 = dark
				topEdge.BackgroundTransparency = 0.30
			end
			if bottomEdge then
				bottomEdge.Size = UDim2.new(0.90, 0, 0, 1)
				bottomEdge.BackgroundColor3 = lc
				bottomEdge.BackgroundTransparency = 0.25
			end
		else
			-- RAISED BEVEL (Elevated tactile glass):
			-- Bright specular light on TOP, deep shadow lip on BOTTOM, vibrant-top -> dark-bottom gradient
			surfaceGrad.Rotation = 90
			strokeGrad.Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0.00, lc),
				ColorSequenceKeypoint.new(0.48, Color3.fromRGB(120, 120, 130)),
				ColorSequenceKeypoint.new(1.00, dark),
			})
			strokeGrad.Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0.00, 0.28),
				NumberSequenceKeypoint.new(0.48, 0.78),
				NumberSequenceKeypoint.new(1.00, 0.14),
			})
			if topEdge then
				topEdge.Size = UDim2.new(0.90, 0, 0, 1)
				topEdge.BackgroundColor3 = lc
				topEdge.BackgroundTransparency = 0.35
			end
			if bottomEdge then
				bottomEdge.Size = UDim2.new(0.94, 0, 0, 3)
				bottomEdge.BackgroundColor3 = dark
				bottomEdge.BackgroundTransparency = 0.32
			end
		end
	end

	controller:SetState(state, lightColor)
	return controller
end

-- Soft elevated outer shadow behind main UI Docks so frames physically float/protrude
function Utility.AddDockShadow(parent, radius)
	local shadow = Utility.Create("Frame", {
		Name = "DropShadow",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, 5),
		Size = UDim2.new(1, 10, 1, 10),
		BackgroundColor3 = Color3.fromRGB(0, 0, 0),
		BackgroundTransparency = 0.58,
		BorderSizePixel = 0,
		ZIndex = 0,
		Parent = parent,
	})
	Utility.AddCorner(shadow, (radius or 14) + 3)
	Utility.Create("UIStroke", {
		Color = Color3.fromRGB(0, 0, 0),
		Thickness = 3,
		Transparency = 0.72,
		Parent = shadow,
	})
	return shadow
end

-- Subtle top specular highlight line matching frosted glass mockup rim
function Utility.AddTopSpecular(parent, color)
	local line = Utility.Create("Frame", {
		Name = "TopSpecular",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 0),
		Size = UDim2.new(0.76, 0, 0, 1),
		BackgroundColor3 = color or Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 0.52,
		BorderSizePixel = 0,
		ZIndex = 10,
		Parent = parent,
	})
	Utility.Create("UIGradient", {
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.25, 0.25),
			NumberSequenceKeypoint.new(0.5, 0),
			NumberSequenceKeypoint.new(0.75, 0.25),
			NumberSequenceKeypoint.new(1, 1),
		}),
		Parent = line,
	})
	return line
end

-- Soft glowing gradient border for Glassmorphism depth
function Utility.AddGlassBorder(parent, color, thickness, transparency)
	local stroke = Utility.AddStroke(parent, color, thickness or 1, transparency ~= nil and transparency or 0.80)
	Utility.Create("UIGradient", {
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.05),
			NumberSequenceKeypoint.new(0.45, 0.45),
			NumberSequenceKeypoint.new(1, 0.25),
		}),
		Rotation = 135,
		Parent = stroke,
	})
	return stroke
end

-- PC Mouse + Mobile Touch drag with tap-vs-drag detection
function Utility.MakeDraggable(handle, target, signals, onTap)
	local uis = Utility.Services.UserInputService
	local dragging = false
	local moved = false
	local dragInput = nil
	local dragStart = Vector2.new()
	local startPos = target.Position
	local TAP_THRESHOLD = 7

	signals:Connect(handle.InputBegan, function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			moved = false
			dragInput = input
			dragStart = Vector2.new(input.Position.X, input.Position.Y)
			startPos = target.Position
		end
	end)

	signals:Connect(uis.InputChanged, function(input)
		if not dragging then
			return
		end
		if input.UserInputType == Enum.UserInputType.MouseMovement
			or input.UserInputType == Enum.UserInputType.Touch then
			local delta = Vector2.new(input.Position.X, input.Position.Y) - dragStart
			if delta.Magnitude > TAP_THRESHOLD then
				moved = true
			end
			if moved then
				local gui = target:FindFirstAncestorOfClass("ScreenGui")
				local uiScale = gui and gui:FindFirstChildOfClass("UIScale")
				local sc = (uiScale and uiScale.Scale > 0) and uiScale.Scale or 1
				local guiSize = gui and gui.AbsoluteSize or Vector2.new(1280, 720)
				local maxW = guiSize.X / sc
				local maxH = guiSize.Y / sc
				local size = target.AbsoluteSize / sc
				local newX = math.clamp(startPos.X.Offset + (delta.X / sc), 6, math.max(6, maxW - size.X - 6))
				local newY = math.clamp(startPos.Y.Offset + (delta.Y / sc), 6, math.max(6, maxH - size.Y - 6))
				target.Position = UDim2.new(startPos.X.Scale, newX, startPos.Y.Scale, newY)
			end
		end
	end)

	signals:Connect(uis.InputEnded, function(input)
		if not dragging then
			return
		end
		if input == dragInput
			or input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
			local wasTap = not moved
			dragging = false
			dragInput = nil
			if wasTap and type(onTap) == "function" then
				onTap()
			end
		end
	end)
end

-- Smooth PC click-drag + horizontal mouse-wheel scrolling for ScrollingFrames
-- Works even when drag starts directly on child TextButtons, and suppresses accidental clicks after drag
function Utility.EnableDragScroll(scrollFrame, axis, signals)
	local uis = Utility.Services.UserInputService
	local isX = (axis == "X")
	local dragging = false
	local moved = false
	local lastDragTime = 0
	local startMouse = Vector2.new()
	local startCanvas = Vector2.new()
	local DRAG_THRESHOLD = 6

	local function isPointInside(pos)
		if not scrollFrame or not scrollFrame.Parent or not scrollFrame.Visible then
			return false
		end
		-- Ensure all ancestor GuiObjects & ScreenGui are visible
		local cur = scrollFrame.Parent
		while cur do
			if cur:IsA("GuiObject") and not cur.Visible then
				return false
			elseif cur:IsA("LayerCollector") and not cur.Enabled then
				return false
			end
			cur = cur.Parent
		end
		local absPos = scrollFrame.AbsolutePosition
		local absSize = scrollFrame.AbsoluteSize
		return pos.X >= absPos.X and pos.X <= (absPos.X + absSize.X)
			and pos.Y >= absPos.Y and pos.Y <= (absPos.Y + absSize.Y)
	end

	local function getMaxCanvas()
		local cw = scrollFrame.AbsoluteCanvasSize.X - scrollFrame.AbsoluteWindowSize.X
		local ch = scrollFrame.AbsoluteCanvasSize.Y - scrollFrame.AbsoluteWindowSize.Y
		return math.max(0, cw), math.max(0, ch)
	end

	signals:Connect(uis.InputBegan, function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			local pos = Vector2.new(input.Position.X, input.Position.Y)
			if isPointInside(pos) then
				dragging = true
				moved = false
				startMouse = pos
				startCanvas = scrollFrame.CanvasPosition
			end
		end
	end)

	signals:Connect(uis.InputChanged, function(input)
		-- Horizontal mouse wheel support when hovering over an X ScrollingFrame
		if isX and input.UserInputType == Enum.UserInputType.MouseWheel then
			local mPos = uis:GetMouseLocation() - Vector2.new(0, 36)
			local pos = Vector2.new(input.Position.X, input.Position.Y)
			if isPointInside(pos) or isPointInside(mPos) then
				local maxX = getMaxCanvas()
				if maxX > 0 then
					local nextX = math.clamp(scrollFrame.CanvasPosition.X - (input.Position.Z * 46), 0, maxX)
					scrollFrame.CanvasPosition = Vector2.new(nextX, scrollFrame.CanvasPosition.Y)
				end
			end
			return
		end

		if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
			local pos = Vector2.new(input.Position.X, input.Position.Y)
			local delta = pos - startMouse
			local primaryDelta = isX and math.abs(delta.X) or math.abs(delta.Y)
			if primaryDelta > DRAG_THRESHOLD then
				moved = true
				lastDragTime = os.clock()
			end
			if moved then
				local maxX, maxY = getMaxCanvas()
				if isX then
					scrollFrame.CanvasPosition = Vector2.new(math.clamp(startCanvas.X - delta.X, 0, maxX), startCanvas.Y)
				else
					scrollFrame.CanvasPosition = Vector2.new(startCanvas.X, math.clamp(startCanvas.Y - delta.Y, 0, maxY))
				end
			end
		end
	end)

	signals:Connect(uis.InputEnded, function(input)
		if dragging and input.UserInputType == Enum.UserInputType.MouseButton1 then
			if moved then
				lastDragTime = os.clock()
			end
			dragging = false
			moved = false
		end
	end)

	return {
		WasDragged = function()
			return (os.clock() - lastDragTime) < 0.14
		end,
	}
end

return Utility
