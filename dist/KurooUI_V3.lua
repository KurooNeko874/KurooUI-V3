--[[
    KurooUI V3 (Tri-Dock Glassmorphism Edition)
    Built from scratch | PC & Mobile Roblox Luau UI Library
    Generated: 2027-01-02 09:38:30
]]

local __KUROO_MODULES = {}
local __KUROO_CACHE = {}
local function __require(name)
    if __KUROO_CACHE[name] == nil then
        __KUROO_CACHE[name] = __KUROO_MODULES[name]()
    end
    return __KUROO_CACHE[name]
end

-- ============================================================
-- MODULE: Core/Signals
-- ============================================================
__KUROO_MODULES["Core/Signals"] = function()
-- KurooUI V3 | Core/Signals.lua
-- Connection & Instance lifecycle manager for leak-free Destroy()

local Signals = {}
Signals.__index = Signals

function Signals.new()
	return setmetatable({
		_connections = {},
		_instances = {},
		_cleanups = {},
		_destroyed = false,
	}, Signals)
end

function Signals:Track(connection)
	if self._destroyed then
		if connection and typeof(connection) == "RBXScriptConnection" then
			connection:Disconnect()
		end
		return connection
	end
	if connection then
		table.insert(self._connections, connection)
	end
	return connection
end

function Signals:Connect(rbxSignal, callback)
	local conn = rbxSignal:Connect(callback)
	return self:Track(conn)
end

function Signals:TrackInstance(instance)
	if self._destroyed then
		if instance and instance.Parent then
			instance:Destroy()
		end
		return instance
	end
	if instance then
		table.insert(self._instances, instance)
	end
	return instance
end

function Signals:AddCleanup(fn)
	if self._destroyed then
		pcall(fn)
		return
	end
	if type(fn) == "function" then
		table.insert(self._cleanups, fn)
	end
end

function Signals:Destroy()
	if self._destroyed then
		return
	end
	self._destroyed = true

	for _, conn in ipairs(self._connections) do
		if conn and typeof(conn) == "RBXScriptConnection" and conn.Connected then
			pcall(function()
				conn:Disconnect()
			end)
		end
	end
	table.clear(self._connections)

	for _, fn in ipairs(self._cleanups) do
		pcall(fn)
	end
	table.clear(self._cleanups)

	for _, inst in ipairs(self._instances) do
		if inst then
			pcall(function()
				inst:Destroy()
			end)
		end
	end
	table.clear(self._instances)
end

return Signals
end

-- ============================================================
-- MODULE: Core/Utility
-- ============================================================
__KUROO_MODULES["Core/Utility"] = function()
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
end

-- ============================================================
-- MODULE: Core/Animator
-- ============================================================
__KUROO_MODULES["Core/Animator"] = function()
-- KurooUI V3 | Core/Animator.lua
-- Smooth & Snappy TweenService presets

local Animator = {}
Animator.__index = Animator

local PRESETS = {
	OpenDock = TweenInfo.new(0.28, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
	CloseDock = TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.In),
	TabSwitch = TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
	SectionSwitch = TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
	Hover = TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
	Press = TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
	Toggle = TweenInfo.new(0.18, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
	Dropdown = TweenInfo.new(0.20, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
	Toast = TweenInfo.new(0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
	StaggerIn = TweenInfo.new(0.26, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
	StaggerOut = TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
}

function Animator.new(tweenService)
	return setmetatable({
		_tweenService = tweenService or game:GetService("TweenService"),
		_active = setmetatable({}, { __mode = "k" }),
	}, Animator)
end

function Animator:GetInfo(presetOrInfo)
	if typeof(presetOrInfo) == "TweenInfo" then
		return presetOrInfo
	end
	return PRESETS[presetOrInfo] or PRESETS.Hover
end

function Animator:Tween(instance, props, presetOrInfo)
	if not instance or not instance.Parent then
		return nil
	end
	local info = self:GetInfo(presetOrInfo)
	local tween = self._tweenService:Create(instance, info, props)
	tween:Play()
	return tween
end

return Animator
end

-- ============================================================
-- MODULE: Core/Theme
-- ============================================================
__KUROO_MODULES["Core/Theme"] = function()
-- KurooUI V3 | Core/Theme.lua
-- Rich Color-to-Dark Glassmorphism gradients + Neon CMatrix colors (Default: Kuroo Red) + 5 built-in presets

local Theme = {}
Theme.__index = Theme

local PRESETS = {
	["Kuroo Red"] = {
		SurfacePrimary = Color3.fromHex("#18090D"),
		SurfaceTop = Color3.fromHex("#2A0E16"),
		SurfaceBottom = Color3.fromHex("#090406"),

		SurfaceSecondary = Color3.fromHex("#210D13"),
		CardTop = Color3.fromHex("#2E131B"),
		CardBottom = Color3.fromHex("#11070A"),

		SurfaceHover = Color3.fromHex("#361520"),
		SurfaceActive = Color3.fromHex("#471321"),
		ActiveTop = Color3.fromHex("#571425"),
		ActiveBottom = Color3.fromHex("#1A060B"),

		Accent = Color3.fromHex("#E11D48"),
		AccentTop = Color3.fromHex("#F43F5E"),
		AccentBottom = Color3.fromHex("#7F1D1D"),
		AccentSoft = Color3.fromHex("#FB7185"),
		MatrixNeon = Color3.fromHex("#FF2A5F"),

		BorderSubtle = Color3.fromHex("#FFE4EA"),
		BorderActive = Color3.fromHex("#F43F5E"),
		TextPrimary = Color3.fromHex("#F9FAFB"),
		TextSecondary = Color3.fromHex("#AD9DA3"),
		TextOnAccent = Color3.fromHex("#FFFFFF"),
		Success = Color3.fromHex("#22C55E"),
		Warning = Color3.fromHex("#F59E0B"),
		Danger = Color3.fromHex("#EF4444"),
		GlassTransparency = 0.08,
		CardTransparency = 0.14,
		BorderTransparency = 0.80,
	},
	["Sakura Blossom"] = {
		SurfacePrimary = Color3.fromHex("#1F0D18"),
		SurfaceTop = Color3.fromHex("#421732"),
		SurfaceBottom = Color3.fromHex("#0D050A"),

		SurfaceSecondary = Color3.fromHex("#2B1222"),
		CardTop = Color3.fromHex("#4A1C39"),
		CardBottom = Color3.fromHex("#160811"),

		SurfaceHover = Color3.fromHex("#592145"),
		SurfaceActive = Color3.fromHex("#732354"),
		ActiveTop = Color3.fromHex("#9D2A6B"),
		ActiveBottom = Color3.fromHex("#2B0B1E"),

		Accent = Color3.fromHex("#EC4899"),
		AccentTop = Color3.fromHex("#F472B6"),
		AccentBottom = Color3.fromHex("#9D174D"),
		AccentSoft = Color3.fromHex("#F9A8D4"),
		MatrixNeon = Color3.fromHex("#FF77D9"),

		BorderSubtle = Color3.fromHex("#FFE4F3"),
		BorderActive = Color3.fromHex("#F9A8D4"),
		TextPrimary = Color3.fromHex("#FFF5FA"),
		TextSecondary = Color3.fromHex("#D6AEC6"),
		TextOnAccent = Color3.fromHex("#FFFFFF"),
		Success = Color3.fromHex("#22C55E"),
		Warning = Color3.fromHex("#F59E0B"),
		Danger = Color3.fromHex("#EF4444"),
		GlassTransparency = 0.08,
		CardTransparency = 0.14,
		BorderTransparency = 0.78,
	},
	["New Year 2027"] = {
		IsNewYear2027 = true,
		SurfacePrimary = Color3.fromHex("#0B152C"),
		SurfaceTop = Color3.fromHex("#142954"),
		SurfaceBottom = Color3.fromHex("#040712"),

		SurfaceSecondary = Color3.fromHex("#101F3F"),
		CardTop = Color3.fromHex("#193061"),
		CardBottom = Color3.fromHex("#081022"),

		SurfaceHover = Color3.fromHex("#213D78"),
		SurfaceActive = Color3.fromHex("#423110"),
		ActiveTop = Color3.fromHex("#694C14"),
		ActiveBottom = Color3.fromHex("#1A1306"),

		Accent = Color3.fromHex("#EAB308"),
		AccentTop = Color3.fromHex("#FDE047"),
		AccentBottom = Color3.fromHex("#B45309"),
		AccentSoft = Color3.fromHex("#FDE68A"),
		MatrixNeon = Color3.fromHex("#FFE46B"),

		BorderSubtle = Color3.fromHex("#FDE68A"),
		BorderActive = Color3.fromHex("#FACC15"),
		TextPrimary = Color3.fromHex("#F8FAFC"),
		TextSecondary = Color3.fromHex("#A5B6D4"),
		TextOnAccent = Color3.fromHex("#091024"),
		Success = Color3.fromHex("#22C55E"),
		Warning = Color3.fromHex("#F59E0B"),
		Danger = Color3.fromHex("#EF4444"),
		GlassTransparency = 0.08,
		CardTransparency = 0.14,
		BorderTransparency = 0.74,
	},
	["Kuroo Indigo"] = {
		SurfacePrimary = Color3.fromHex("#0E1120"),
		SurfaceTop = Color3.fromHex("#191F3B"),
		SurfaceBottom = Color3.fromHex("#060810"),

		SurfaceSecondary = Color3.fromHex("#161B30"),
		CardTop = Color3.fromHex("#202847"),
		CardBottom = Color3.fromHex("#0D101D"),

		SurfaceHover = Color3.fromHex("#252E52"),
		SurfaceActive = Color3.fromHex("#262B63"),
		ActiveTop = Color3.fromHex("#343A82"),
		ActiveBottom = Color3.fromHex("#10132E"),

		Accent = Color3.fromHex("#6366F1"),
		AccentTop = Color3.fromHex("#818CF8"),
		AccentBottom = Color3.fromHex("#312E81"),
		AccentSoft = Color3.fromHex("#A5B4FC"),
		MatrixNeon = Color3.fromHex("#6C7CFF"),

		BorderSubtle = Color3.fromHex("#E0E7FF"),
		BorderActive = Color3.fromHex("#818CF8"),
		TextPrimary = Color3.fromHex("#F3F4F6"),
		TextSecondary = Color3.fromHex("#9CA3AF"),
		TextOnAccent = Color3.fromHex("#FFFFFF"),
		Success = Color3.fromHex("#22C55E"),
		Warning = Color3.fromHex("#F59E0B"),
		Danger = Color3.fromHex("#EF4444"),
		GlassTransparency = 0.08,
		CardTransparency = 0.14,
		BorderTransparency = 0.80,
	},
	["Emerald Obsidian"] = {
		SurfacePrimary = Color3.fromHex("#0A1714"),
		SurfaceTop = Color3.fromHex("#112B24"),
		SurfaceBottom = Color3.fromHex("#040B09"),

		SurfaceSecondary = Color3.fromHex("#11241F"),
		CardTop = Color3.fromHex("#18362E"),
		CardBottom = Color3.fromHex("#091411"),

		SurfaceHover = Color3.fromHex("#1C4037"),
		SurfaceActive = Color3.fromHex("#124235"),
		ActiveTop = Color3.fromHex("#175947"),
		ActiveBottom = Color3.fromHex("#081F19"),

		Accent = Color3.fromHex("#10B981"),
		AccentTop = Color3.fromHex("#34D399"),
		AccentBottom = Color3.fromHex("#064E3B"),
		AccentSoft = Color3.fromHex("#6EE7B7"),
		MatrixNeon = Color3.fromHex("#00FF88"),

		BorderSubtle = Color3.fromHex("#D1FAE5"),
		BorderActive = Color3.fromHex("#34D399"),
		TextPrimary = Color3.fromHex("#ECFDF5"),
		TextSecondary = Color3.fromHex("#94ABA4"),
		TextOnAccent = Color3.fromHex("#FFFFFF"),
		Success = Color3.fromHex("#22C55E"),
		Warning = Color3.fromHex("#F59E0B"),
		Danger = Color3.fromHex("#EF4444"),
		GlassTransparency = 0.08,
		CardTransparency = 0.14,
		BorderTransparency = 0.80,
	},
	["Amber Carbon"] = {
		SurfacePrimary = Color3.fromHex("#17130B"),
		SurfaceTop = Color3.fromHex("#2B2212"),
		SurfaceBottom = Color3.fromHex("#090704"),

		SurfaceSecondary = Color3.fromHex("#211C11"),
		CardTop = Color3.fromHex("#302717"),
		CardBottom = Color3.fromHex("#120E08"),

		SurfaceHover = Color3.fromHex("#3B2F1A"),
		SurfaceActive = Color3.fromHex("#473211"),
		ActiveTop = Color3.fromHex("#5E4114"),
		ActiveBottom = Color3.fromHex("#1C1306"),

		Accent = Color3.fromHex("#F59E0B"),
		AccentTop = Color3.fromHex("#FBBF24"),
		AccentBottom = Color3.fromHex("#78350F"),
		AccentSoft = Color3.fromHex("#FCD34D"),
		MatrixNeon = Color3.fromHex("#FFD000"),

		BorderSubtle = Color3.fromHex("#FEF3C7"),
		BorderActive = Color3.fromHex("#FBBF24"),
		TextPrimary = Color3.fromHex("#FFFBEB"),
		TextSecondary = Color3.fromHex("#B8AA95"),
		TextOnAccent = Color3.fromHex("#111111"),
		Success = Color3.fromHex("#22C55E"),
		Warning = Color3.fromHex("#F59E0B"),
		Danger = Color3.fromHex("#EF4444"),
		GlassTransparency = 0.08,
		CardTransparency = 0.14,
		BorderTransparency = 0.80,
	},
}

local PRESET_ORDER = {
	"Kuroo Red",
	"Sakura Blossom",
	"New Year 2027",
	"Kuroo Indigo",
	"Emerald Obsidian",
	"Amber Carbon",
}

local ALIASES = {
	["Kuroo Dark"] = "Kuroo Indigo",
	["Midnight Rose"] = "Kuroo Red",
	["Red"] = "Kuroo Red",
	["Crimson"] = "Kuroo Red",
	["Sakura"] = "Sakura Blossom",
	["Pink"] = "Sakura Blossom",
	["2027"] = "New Year 2027",
	["New Year"] = "New Year 2027",
	["NewYear2027"] = "New Year 2027",
}

function Theme.new(initialThemeName, animator)
	local self = setmetatable({
		_presets = {},
		_order = {},
		_bindings = {},
		_listeners = {},
		_animator = animator,
		CurrentName = "Kuroo Red",
		Palette = nil,
	}, Theme)

	for _, name in ipairs(PRESET_ORDER) do
		self._presets[name] = PRESETS[name]
		table.insert(self._order, name)
	end

	local resolved = ALIASES[initialThemeName] or initialThemeName
	local chosen = (resolved and self._presets[resolved]) and resolved or "Kuroo Red"
	self.CurrentName = chosen
	self.Palette = self._presets[chosen]

	return self
end

function Theme:Get(token)
	return self.Palette[token]
end

function Theme:GetThemeNames()
	local copy = {}
	for i, name in ipairs(self._order) do
		copy[i] = name
	end
	return copy
end

function Theme:RegisterTheme(name, paletteTable)
	if type(name) ~= "string" or type(paletteTable) ~= "table" then
		return
	end
	local merged = {}
	for k, v in pairs(PRESETS["Kuroo Red"]) do
		merged[k] = paletteTable[k] ~= nil and paletteTable[k] or v
	end
	if not self._presets[name] then
		table.insert(self._order, name)
	end
	self._presets[name] = merged
end

function Theme:Bind(instance, property, tokenName)
	if not instance then
		return
	end
	local val = self.Palette[tokenName]
	if val ~= nil then
		instance[property] = val
	end
	table.insert(self._bindings, {
		Instance = instance,
		Property = property,
		Token = tokenName,
	})
end

function Theme:OnChanged(callback)
	if type(callback) == "function" then
		table.insert(self._listeners, callback)
	end
end

function Theme:SetTheme(name, animate)
	local resolved = ALIASES[name] or name
	local nextPalette = self._presets[resolved]
	if not nextPalette then
		return false
	end

	self.CurrentName = resolved
	self.Palette = nextPalette

	local aliveBindings = {}
	for _, entry in ipairs(self._bindings) do
		if entry.Instance and entry.Instance.Parent ~= nil then
			table.insert(aliveBindings, entry)
			local targetVal = nextPalette[entry.Token]
			if targetVal ~= nil then
				if animate ~= false and self._animator and (typeof(targetVal) == "Color3" or typeof(targetVal) == "number") then
					self._animator:Tween(entry.Instance, { [entry.Property] = targetVal }, "TabSwitch")
				else
					entry.Instance[entry.Property] = targetVal
				end
			end
		end
	end
	self._bindings = aliveBindings

	for _, fn in ipairs(self._listeners) do
		pcall(fn, resolved, nextPalette)
	end

	return true
end

function Theme:CycleTheme()
	local idx = table.find(self._order, self.CurrentName) or 1
	local nextIdx = (idx % #self._order) + 1
	local nextName = self._order[nextIdx]
	self:SetTheme(nextName, true)
	return nextName
end

-- Dedicated locked VIP Purple Glass theme exclusively for Window:Premium(...) tabs & all their children
local PREMIUM_PALETTE = {
	SurfacePrimary = Color3.fromHex("#16072B"),
	SurfaceTop = Color3.fromHex("#4C1D95"),
	SurfaceBottom = Color3.fromHex("#120526"),

	SurfaceSecondary = Color3.fromHex("#250D47"),
	CardTop = Color3.fromHex("#3B1670"),
	CardBottom = Color3.fromHex("#16072C"),

	SurfaceHover = Color3.fromHex("#4C1D95"),
	SurfaceActive = Color3.fromHex("#5B21B6"),
	ActiveTop = Color3.fromHex("#7C3AED"),
	ActiveBottom = Color3.fromHex("#240B47"),

	Accent = Color3.fromHex("#9333EA"),
	AccentTop = Color3.fromHex("#C084FC"),
	AccentBottom = Color3.fromHex("#581C87"),
	AccentSoft = Color3.fromHex("#E9D5FF"),
	MatrixNeon = Color3.fromHex("#E040FB"),

	BorderSubtle = Color3.fromHex("#F3E8FF"),
	BorderActive = Color3.fromHex("#D8B4FE"),
	TextPrimary = Color3.fromHex("#FAF5FF"),
	TextSecondary = Color3.fromHex("#C4B5FD"),
	TextOnAccent = Color3.fromHex("#FFFFFF"),
	Success = Color3.fromHex("#22C55E"),
	Warning = Color3.fromHex("#F59E0B"),
	Danger = Color3.fromHex("#EF4444"),
	GlassTransparency = 0.08,
	CardTransparency = 0.14,
	BorderTransparency = 0.78,
}

function Theme.CreatePremiumTheme()
	local proxy = {
		CurrentName = "Premium Purple",
		Palette = PREMIUM_PALETTE,
		IsPremium = true,
	}
	function proxy:Get(token)
		return PREMIUM_PALETTE[token]
	end
	function proxy:Bind(instance, property, tokenName)
		if not instance then
			return
		end
		local val = PREMIUM_PALETTE[tokenName]
		if val ~= nil then
			instance[property] = val
		end
	end
	function proxy:OnChanged()
	end
	return proxy
end

-- Dedicated locked Golden Yellow Glass theme exclusively for Window:Special(...) tabs & all their children
local SPECIAL_PALETTE = {
	SurfacePrimary = Color3.fromHex("#241904"),
	SurfaceTop = Color3.fromHex("#7A5406"),
	SurfaceBottom = Color3.fromHex("#170F02"),

	SurfaceSecondary = Color3.fromHex("#362406"),
	CardTop = Color3.fromHex("#593D08"),
	CardBottom = Color3.fromHex("#1E1403"),

	SurfaceHover = Color3.fromHex("#734F0B"),
	SurfaceActive = Color3.fromHex("#946509"),
	ActiveTop = Color3.fromHex("#CA8A04"),
	ActiveBottom = Color3.fromHex("#3D2804"),

	Accent = Color3.fromHex("#FACC15"),
	AccentTop = Color3.fromHex("#FEF08A"),
	AccentBottom = Color3.fromHex("#CA8A04"),
	AccentSoft = Color3.fromHex("#FEF08A"),
	MatrixNeon = Color3.fromHex("#FFE600"),

	BorderSubtle = Color3.fromHex("#FEF9C3"),
	BorderActive = Color3.fromHex("#FDE047"),
	TextPrimary = Color3.fromHex("#FFFBEB"),
	TextSecondary = Color3.fromHex("#FDE68A"),
	TextOnAccent = Color3.fromHex("#1A1102"),
	Success = Color3.fromHex("#22C55E"),
	Warning = Color3.fromHex("#F59E0B"),
	Danger = Color3.fromHex("#EF4444"),
	GlassTransparency = 0.08,
	CardTransparency = 0.14,
	BorderTransparency = 0.76,
}

function Theme.CreateSpecialTheme()
	local proxy = {
		CurrentName = "Special Gold",
		Palette = SPECIAL_PALETTE,
		IsSpecial = true,
	}
	function proxy:Get(token)
		return SPECIAL_PALETTE[token]
	end
	function proxy:Bind(instance, property, tokenName)
		if not instance then
			return
		end
		local val = SPECIAL_PALETTE[tokenName]
		if val ~= nil then
			instance[property] = val
		end
	end
	function proxy:OnChanged()
	end
	return proxy
end

return Theme
end

-- ============================================================
-- MODULE: Core/Icons
-- ============================================================
__KUROO_MODULES["Core/Icons"] = function()
-- KurooUI V3 | Core/Icons.lua
-- WindUI Icons (Footagesus/Icons Main-v2.lua) loader + 54 verified built-in WindUI Lucide rbxassetids
-- Renders 100% crisp Lucide vector icons in BOTH Roblox Studio and Executor (zero Unicode boxes)

local Icons = {}
Icons.__index = Icons

local WINDUI_ICONS_URL = "https://raw.githubusercontent.com/Footagesus/Icons/main/Main-v2.lua"

-- Verified WindUI Lucide rbxassetid registry (instant zero-latency fallback for Studio & offline)
local BUILTIN_LUCIDE = {
	["house"] = "rbxassetid://98755624629571",
	["home"] = "rbxassetid://98755624629571",
	["swords"] = "rbxassetid://81872698913435",
	["sword"] = "rbxassetid://124448418211665",
	["eye"] = "rbxassetid://100033680381365",
	["eye-off"] = "rbxassetid://135928786788378",
	["user"] = "rbxassetid://81589895647169",
	["users"] = "rbxassetid://115398113982385",
	["compass"] = "rbxassetid://115123411028382",
	["zap"] = "rbxassetid://130551565616516",
	["flame"] = "rbxassetid://98218034436456",
	["shield"] = "rbxassetid://110987169760162",
	["star"] = "rbxassetid://136141469398409",
	["globe"] = "rbxassetid://114238209622913",
	["sparkles"] = "rbxassetid://138635884129147",
	["crown"] = "rbxassetid://127843403295538",
	["gem"] = "rbxassetid://112904952151156",
	["diamond"] = "rbxassetid://105846996304890",
	["settings"] = "rbxassetid://80758916183665",
	["palette"] = "rbxassetid://86350350950064",
	["search"] = "rbxassetid://121018724060431",
	["menu"] = "rbxassetid://77021539815611",
	["check"] = "rbxassetid://93898873302694",
	["x"] = "rbxassetid://110786993356448",
	["info"] = "rbxassetid://124560466474914",
	["triangle-alert"] = "rbxassetid://125920361880643",
	["alert-triangle"] = "rbxassetid://125920361880643",
	["layers"] = "rbxassetid://81973586053257",
	["sliders-horizontal"] = "rbxassetid://85538382643347",
	["sliders"] = "rbxassetid://85538382643347",
	["sliders-vertical"] = "rbxassetid://101190569086853",
	["lock"] = "rbxassetid://134724289526879",
	["wrench"] = "rbxassetid://112148279212860",
	["chevron-right"] = "rbxassetid://92473583511724",
	["chevron-down"] = "rbxassetid://134243273101015",
	["refresh-cw"] = "rbxassetid://138133190015277",
	["trash-2"] = "rbxassetid://109843431391323",
	["save"] = "rbxassetid://126116963775616",
	["download"] = "rbxassetid://134814648082393",
	["folder"] = "rbxassetid://80846616596607",
	["target"] = "rbxassetid://87563802520297",
	["crosshair"] = "rbxassetid://134242818164054",
	["box"] = "rbxassetid://101768155599700",
	["bell"] = "rbxassetid://97392696311902",
	["gamepad-2"] = "rbxassetid://92483947987410",
	["cpu"] = "rbxassetid://77549309870247",
	["rocket"] = "rbxassetid://87412317685854",
	["bolt"] = "rbxassetid://102881251417484",
	["heart"] = "rbxassetid://116559368303288",
	["map-pin"] = "rbxassetid://84279202219901",
	["shopping-cart"] = "rbxassetid://128420521375441",
	["backpack"] = "rbxassetid://140420225386018",
	["key"] = "rbxassetid://96510194465420",
	["sprout"] = "rbxassetid://100091687832508",
	["power"] = "rbxassetid://96479131758775",
	["log-out"] = "rbxassetid://84895399304975",
	["chart-column"] = "rbxassetid://97915995538580",
	["stats"] = "rbxassetid://97915995538580",
}

local function tryLoadWindIcons(utility)
	if not utility.IsStudio() then
		local ok, mod = pcall(function()
			local src = nil
			if game.HttpGet then
				src = game:HttpGet(WINDUI_ICONS_URL)
			else
				src = utility.Services.HttpService:GetAsync(WINDUI_ICONS_URL)
			end
			if src and #src > 0 and type(loadstring) == "function" then
				return loadstring(src)()
			end
			return nil
		end)
		if ok and type(mod) == "table" then
			return mod
		end
	end

	local rs = game:GetService("ReplicatedStorage")
	local gi = rs:FindFirstChild("GetIcons")
	if gi and gi:IsA("RemoteFunction") then
		local ok, res = pcall(function()
			return gi:InvokeServer()
		end)
		if ok and type(res) == "table" then
			return res
		end
	end

	return nil
end

function Icons.new(utility, defaultPack)
	local self = setmetatable({
		_utility = utility,
		_pack = defaultPack or "lucide",
		_windIcons = nil,
	}, Icons)

	self._windIcons = tryLoadWindIcons(utility)
	if self._windIcons and type(self._windIcons.SetIconsType) == "function" then
		pcall(function()
			self._windIcons.SetIconsType(self._pack)
		end)
	end

	return self
end

function Icons:SetPack(packName)
	self._pack = packName or "lucide"
	if self._windIcons and type(self._windIcons.SetIconsType) == "function" then
		pcall(function()
			self._windIcons.SetIconsType(self._pack)
		end)
	end
end

function Icons:Resolve(iconInput)
	if not iconInput or iconInput == "" then
		return nil
	end

	if type(iconInput) == "number" then
		return {
			Image = "rbxassetid://" .. tostring(iconInput),
			RectSize = Vector2.new(0, 0),
			RectOffset = Vector2.new(0, 0),
		}
	end

	if type(iconInput) == "string" then
		if iconInput:match("^rbxassetid://") or iconInput:match("^https?://") then
			return {
				Image = iconInput,
				RectSize = Vector2.new(0, 0),
				RectOffset = Vector2.new(0, 0),
			}
		end

		-- 1. Try dynamic WindUI Icons pack (Executor full 1,500+ registry)
		if self._windIcons and type(self._windIcons.Icon) == "function" then
			local ok, data = pcall(function()
				return self._windIcons.Icon(iconInput, self._pack, true)
			end)
			if ok and type(data) == "table" and data[1] and data[1] ~= "" then
				local meta = data[2] or {}
				return {
					Image = data[1],
					RectSize = meta.ImageRectSize or Vector2.new(0, 0),
					RectOffset = meta.ImageRectPosition or Vector2.new(0, 0),
				}
			end
		end

		-- 2. Built-in verified WindUI Lucide rbxassetid table (works natively in Studio & offline)
		local cleanKey = iconInput:lower():gsub("^[%w_%-]+:", "")
		local assetId = BUILTIN_LUCIDE[cleanKey]
		if assetId then
			return {
				Image = assetId,
				RectSize = Vector2.new(0, 0),
				RectOffset = Vector2.new(0, 0),
			}
		end
	end

	return nil
end

function Icons:Create(parent, iconInput, sizePx, color)
	local size = sizePx or 18
	local resolved = self:Resolve(iconInput) or {
		Image = BUILTIN_LUCIDE["layers"],
		RectSize = Vector2.new(0, 0),
		RectOffset = Vector2.new(0, 0),
	}

	return self._utility.Create("ImageLabel", {
		Name = "Icon",
		BackgroundTransparency = 1,
		Size = UDim2.fromOffset(size, size),
		Image = resolved.Image,
		ImageRectSize = resolved.RectSize,
		ImageRectOffset = resolved.RectOffset,
		ImageColor3 = color or Color3.fromRGB(243, 244, 246),
		ScaleType = Enum.ScaleType.Fit,
		Parent = parent,
	})
end

function Icons:SetColor(iconObject, color, animator)
	if not iconObject then
		return
	end
	local prop = iconObject:IsA("ImageLabel") and "ImageColor3" or "TextColor3"
	if animator then
		animator:Tween(iconObject, { [prop] = color }, "Hover")
	else
		iconObject[prop] = color
	end
end

return Icons
end

-- ============================================================
-- MODULE: Core/Sound
-- ============================================================
__KUROO_MODULES["Core/Sound"] = function()
-- KurooUI V3 | Core/Sound.lua
-- Subtle, tasteful Glass UI SFX manager (verified public Roblox sound assets + leak-free cleanup)

local Sound = {}
Sound.__index = Sound

local SOUND_PRESETS = {
	Tab = { Id = "rbxassetid://6895079853", Volume = 0.24, Speed = 1.15 },
	Section = { Id = "rbxassetid://6042053626", Volume = 0.24, Speed = 1.08 },
	Click = { Id = "rbxassetid://6042053626", Volume = 0.22, Speed = 1.00 },
	ToggleOn = { Id = "rbxassetid://421058925", Volume = 0.24, Speed = 1.18 },
	ToggleOff = { Id = "rbxassetid://421058925", Volume = 0.20, Speed = 0.85 },
	Notify = { Id = "rbxassetid://4590662766", Volume = 0.18, Speed = 1.05 },
	Open = { Id = "rbxassetid://6895079853", Volume = 0.20, Speed = 1.25 },
	Close = { Id = "rbxassetid://6895079853", Volume = 0.18, Speed = 0.82 },
}

function Sound.new(parent, signals, enabled)
	local self = setmetatable({
		Enabled = enabled ~= false,
		_folder = nil,
		_pool = {},
	}, Sound)

	local folder = Instance.new("Folder")
	folder.Name = "KurooUI_SFX"
	folder.Parent = parent
	signals:TrackInstance(folder)
	self._folder = folder

	for name, cfg in pairs(SOUND_PRESETS) do
		local s = Instance.new("Sound")
		s.Name = "SFX_" .. name
		s.SoundId = cfg.Id
		s.Volume = cfg.Volume
		s.PlaybackSpeed = cfg.Speed
		s.Parent = folder
		self._pool[name] = s
	end

	return self
end

function Sound:SetEnabled(state)
	self.Enabled = state == true
end

function Sound:Play(name)
	if not self.Enabled then
		return
	end
	local base = self._pool[name]
	if not base or not self._folder or not self._folder.Parent then
		return
	end
	-- Clone briefly so rapid clicks overlap cleanly without cutting off previous tick
	local clone = base:Clone()
	clone.Parent = self._folder
	clone:Play()
	clone.Ended:Once(function()
		if clone and clone.Parent then
			clone:Destroy()
		end
	end)
	task.delay(3, function()
		if clone and clone.Parent then
			clone:Destroy()
		end
	end)
end

return Sound
end

-- ============================================================
-- MODULE: Core/CMatrix
-- ============================================================
__KUROO_MODULES["Core/CMatrix"] = function()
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
end

-- ============================================================
-- MODULE: Core/NewYearFX
-- ============================================================
__KUROO_MODULES["Core/NewYearFX"] = function()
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
end

-- ============================================================
-- MODULE: Components/Button
-- ============================================================
__KUROO_MODULES["Components/Button"] = function()
-- KurooUI V3 | Components/Button.lua
-- Action button with optional description, optional WindUI icon, and Emerald Shimmer active state

local Button = {}
Button.__index = Button

local EMERALD_STYLE = {
	Top = Color3.fromHex("#059669"),
	Bottom = Color3.fromHex("#022C22"),
	TopHover = Color3.fromHex("#10B981"),
	BottomHover = Color3.fromHex("#064E3B"),
	TopActive = Color3.fromHex("#047857"),
	BottomActive = Color3.fromHex("#022C22"),
	LightRim = Color3.fromHex("#6EE7B7"),
	IconColor = Color3.fromHex("#ECFDF5"),
	TextColor = Color3.fromHex("#FFFFFF"),
	DescColor = Color3.fromHex("#A7F3D0"),
	ShimmerColor = Color3.fromHex("#A7F3D0"),
}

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
		_customStyle = nil,
		_shimmerFrame = nil,
		_shimmerConn = nil,
		_hasCustomIcon = (config.Icon and config.Icon ~= "") and true or false,
	}, Button)

	local hasDesc = type(self.Description) == "string" and #self.Description > 0

	local card = util.Create("TextButton", {
		Name = "Button_" .. self.Title,
		AutoButtonColor = false,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = theme:Get("CardTransparency"),
		Text = "",
		ClipsDescendants = true,
		Parent = section.Content,
	})
	util.AddCorner(card, 9)
	local bevel = util.AddGlassBevel(card, {
		TopColor = theme:Get("CardTop"),
		BottomColor = theme:Get("CardBottom"),
		LightColor = theme:Get("BorderSubtle"),
		State = "raised",
		Thickness = 1.15,
		SkipInnerStrips = true,
	})

	local inner = util.Create("Frame", {
		Name = "Inner",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		ZIndex = 3,
		Parent = card,
	})
	util.AddPadding(inner, 10, 12, 10, 12)

	local textWrap = util.Create("Frame", {
		Name = "TextWrap",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, -28, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		ZIndex = 4,
		Parent = inner,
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
		ZIndex = 4,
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
			ZIndex = 4,
			Parent = textWrap,
		})
		theme:Bind(descLbl, "TextColor3", "TextSecondary")
	end

	-- Right side: optional icon or crisp WindUI Lucide chevron-right
	local rightIndicator = icons:Create(inner, self._hasCustomIcon and config.Icon or "chevron-right", 15, self._hasCustomIcon and theme:Get("AccentSoft") or theme:Get("TextSecondary"))
	rightIndicator.AnchorPoint = Vector2.new(1, 0.5)
	rightIndicator.Position = UDim2.new(1, 0, 0.5, 0)
	rightIndicator.ZIndex = 4

	local function applyRestVisual()
		local st = self._customStyle
		if st then
			bevel:SetGradient(st.Top, st.Bottom)
			bevel:SetState("raised", st.LightRim)
			anim:Tween(card, { BackgroundTransparency = 0.08 }, "Hover")
			titleLbl.TextColor3 = st.TextColor
			if descLbl then descLbl.TextColor3 = st.DescColor end
			icons:SetColor(rightIndicator, st.IconColor, anim)
		else
			bevel:SetGradient(theme:Get("CardTop"), theme:Get("CardBottom"))
			bevel:SetState("raised", theme:Get("BorderSubtle"))
			anim:Tween(card, { BackgroundTransparency = theme:Get("CardTransparency") }, "Hover")
			titleLbl.TextColor3 = theme:Get("TextPrimary")
			if descLbl then descLbl.TextColor3 = theme:Get("TextSecondary") end
			icons:SetColor(rightIndicator, self._hasCustomIcon and theme:Get("AccentSoft") or theme:Get("TextSecondary"), anim)
		end
	end

	theme:Bind(titleLbl, "TextColor3", "TextPrimary")
	theme:OnChanged(function(_, pal)
		local st = self._customStyle
		if st then
			bevel:SetGradient(st.Top, st.Bottom)
			bevel:SetState("raised", st.LightRim)
			titleLbl.TextColor3 = st.TextColor
			if descLbl then descLbl.TextColor3 = st.DescColor end
			icons:SetColor(rightIndicator, st.IconColor, anim)
		else
			bevel:SetGradient(pal.CardTop, pal.CardBottom)
			bevel:SetState("raised", pal.BorderSubtle)
			icons:SetColor(rightIndicator, self._hasCustomIcon and pal.AccentSoft or pal.TextSecondary, anim)
		end
	end)

	signals:Connect(card.MouseEnter, function()
		local st = self._customStyle
		if st then
			bevel:SetGradient(st.TopHover, st.BottomHover)
			bevel:SetState("raised", st.LightRim)
			anim:Tween(card, { BackgroundTransparency = 0.04 }, "Hover")
			icons:SetColor(rightIndicator, st.IconColor, anim)
		else
			bevel:SetGradient(theme:Get("SurfaceHover"), theme:Get("CardBottom"))
			bevel:SetState("raised", theme:Get("AccentSoft"))
			anim:Tween(card, { BackgroundTransparency = 0.08 }, "Hover")
			icons:SetColor(rightIndicator, theme:Get("AccentSoft"), anim)
		end
	end)

	signals:Connect(card.MouseLeave, function()
		applyRestVisual()
	end)

	signals:Connect(card.MouseButton1Down, function()
		local st = self._customStyle
		if st then
			bevel:SetGradient(st.TopActive, st.BottomActive)
			bevel:SetState("pressed", st.LightRim)
		else
			bevel:SetGradient(theme:Get("ActiveTop"), theme:Get("ActiveBottom"))
			bevel:SetState("pressed", theme:Get("AccentSoft"))
		end
	end)

	signals:Connect(card.MouseButton1Up, function()
		local st = self._customStyle
		if st then
			bevel:SetGradient(st.TopHover, st.BottomHover)
			bevel:SetState("raised", st.LightRim)
		else
			bevel:SetGradient(theme:Get("SurfaceHover"), theme:Get("CardBottom"))
			bevel:SetState("raised", theme:Get("AccentSoft"))
		end
	end)

	signals:Connect(card.MouseButton1Click, function()
		if window.Sound then
			window.Sound:Play("Click")
		end
		task.spawn(self.Callback)
	end)

	self.Frame = card
	self.Bevel = bevel
	self.TitleLabel = titleLbl
	self.DescLabel = descLbl
	self.RightIndicator = rightIndicator
	self._applyRestVisual = applyRestVisual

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

function Button:_stopShimmer()
	if self._shimmerConn then
		pcall(function() self._shimmerConn:Disconnect() end)
		self._shimmerConn = nil
	end
	if self._shimmerFrame then
		pcall(function() self._shimmerFrame:Destroy() end)
		self._shimmerFrame = nil
	end
end

function Button:_startShimmer(shimmerColor)
	self:_stopShimmer()
	if not self.Frame or not self.Frame.Parent then
		return
	end
	local util = self.Window.Utility
	local shimmer = util.Create("Frame", {
		Name = "ShimmerOverlay",
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundColor3 = shimmerColor or EMERALD_STYLE.ShimmerColor,
		BackgroundTransparency = 0.08,
		BorderSizePixel = 0,
		ZIndex = 6,
		Parent = self.Frame,
	})
	util.AddCorner(shimmer, 9)

	local shimmerGrad = util.Create("UIGradient", {
		Rotation = -22,
		Offset = Vector2.new(-1.35, 0),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0.00, 1.00),
			NumberSequenceKeypoint.new(0.30, 1.00),
			NumberSequenceKeypoint.new(0.45, 0.70),
			NumberSequenceKeypoint.new(0.50, 0.38),
			NumberSequenceKeypoint.new(0.55, 0.70),
			NumberSequenceKeypoint.new(0.70, 1.00),
			NumberSequenceKeypoint.new(1.00, 1.00),
		}),
		Parent = shimmer,
	})

	local elapsed = 0
	self._shimmerFrame = shimmer
	self._shimmerConn = self.Window.Signals:Connect(util.Services.RunService.Heartbeat, function(dt)
		if not self.Frame or not self.Frame.Parent then
			self:_stopShimmer()
			return
		end
		if not self.Window.Visible then
			return
		end
		elapsed = (elapsed + dt) % 2.45
		if elapsed <= 1.40 then
			local p = elapsed / 1.40
			local eased = p < 0.5 and (2 * p * p) or (1 - ((-2 * p + 2) ^ 2) / 2)
			shimmerGrad.Offset = Vector2.new(-1.35 + (2.70 * eased), 0)
		else
			shimmerGrad.Offset = Vector2.new(1.35, 0)
		end
	end)
end

function Button:SetEmerald(enabled, newTitle)
	if newTitle ~= nil then
		self:SetTitle(newTitle)
	end
	if enabled then
		self._customStyle = EMERALD_STYLE
		self:_startShimmer(EMERALD_STYLE.ShimmerColor)
	else
		self._customStyle = nil
		self:_stopShimmer()
	end
	if self._applyRestVisual then
		self._applyRestVisual()
	end
end

function Button:SetStyle(styleName, newTitle)
	if type(styleName) == "string" and string.lower(styleName) == "emerald" then
		self:SetEmerald(true, newTitle)
	else
		self:SetEmerald(false, newTitle)
	end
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
	self:_stopShimmer()
	if self.Frame then
		self.Frame:Destroy()
	end
end

return Button
end

-- ============================================================
-- MODULE: Components/Toggle
-- ============================================================
__KUROO_MODULES["Components/Toggle"] = function()
-- KurooUI V3 | Components/Toggle.lua
-- Smooth animated ON/OFF switch with Flag & Config support

local Toggle = {}
Toggle.__index = Toggle

function Toggle.new(section, config)
	config = config or {}
	local window = section.Window
	local util = window.Utility
	local theme = section:GetTheme()
	local anim = window.Animator
	local signals = window.Signals

	local self = setmetatable({
		Section = section,
		Window = window,
		Type = "Toggle",
		Title = config.Title or "Toggle",
		Description = config.Description,
		Flag = config.Flag,
		Default = config.Default == true,
		Value = config.Default == true,
		Callback = config.Callback or function() end,
	}, Toggle)

	local hasDesc = type(self.Description) == "string" and #self.Description > 0

	local card = util.Create("TextButton", {
		Name = "Toggle_" .. self.Title,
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
		Thickness = 1.1,
		SkipInnerStrips = true,
	})

	local textWrap = util.Create("Frame", {
		Name = "TextWrap",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, -50, 0, 0),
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
			Parent = textWrap,
		})
		theme:Bind(descLbl, "TextColor3", "TextSecondary")
	end

	-- Switch Track + Knob (matches 03_Right_Panel_Detail.png glowing pill switch)
	local track = util.Create("Frame", {
		Name = "Track",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.fromOffset(40, 22),
		BackgroundColor3 = self.Value and Color3.fromRGB(255, 255, 255) or theme:Get("SurfaceHover"),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		Parent = card,
	})
	util.AddCorner(track, 99)
	local trackStroke = util.AddStroke(track, self.Value and theme:Get("AccentSoft") or theme:Get("BorderSubtle"), 1, self.Value and 0.30 or 0.84)
	local trackGrad = util.Create("UIGradient", {
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, theme:Get("AccentTop")),
			ColorSequenceKeypoint.new(1, theme:Get("AccentBottom")),
		}),
		Rotation = 90,
		Enabled = self.Value,
		Parent = track,
	})

	local knob = util.Create("Frame", {
		Name = "Knob",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = self.Value and UDim2.new(0, 21, 0.5, 0) or UDim2.new(0, 3, 0.5, 0),
		Size = UDim2.fromOffset(16, 16),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BorderSizePixel = 0,
		Parent = track,
	})
	util.AddCorner(knob, 99)

	self.Frame = card
	self.Track = track
	self.TrackStroke = trackStroke
	self.TrackGrad = trackGrad
	self.Knob = knob

	theme:Bind(titleLbl, "TextColor3", "TextPrimary")

	theme:OnChanged(function(_, pal)
		bevel:SetGradient(pal.CardTop, pal.CardBottom)
		bevel:SetState("raised", pal.BorderSubtle)
		trackGrad.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, pal.AccentTop),
			ColorSequenceKeypoint.new(1, pal.AccentBottom),
		})
		anim:Tween(track, { BackgroundColor3 = self.Value and Color3.fromRGB(255, 255, 255) or pal.SurfaceHover }, "TabSwitch")
		anim:Tween(trackStroke, { Color = self.Value and pal.AccentSoft or pal.BorderSubtle }, "TabSwitch")
	end)

	signals:Connect(card.MouseEnter, function()
		bevel:SetGradient(theme:Get("SurfaceHover"), theme:Get("CardBottom"))
		anim:Tween(card, { BackgroundTransparency = 0.08 }, "Hover")
	end)
	signals:Connect(card.MouseLeave, function()
		bevel:SetGradient(theme:Get("CardTop"), theme:Get("CardBottom"))
		anim:Tween(card, { BackgroundTransparency = theme:Get("CardTransparency") }, "Hover")
	end)
	signals:Connect(card.MouseButton1Click, function()
		self:Set(not self.Value)
	end)

	window:RegisterElement({
		Type = "Toggle",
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

function Toggle:Set(state, silent)
	local nextVal = state == true
	self.Value = nextVal

	local theme = self.Section:GetTheme()
	local anim = self.Window.Animator

	self.TrackGrad.Enabled = nextVal
	anim:Tween(self.Track, {
		BackgroundColor3 = nextVal and Color3.fromRGB(255, 255, 255) or theme:Get("SurfaceHover"),
	}, "Hover")
	anim:Tween(self.TrackStroke, {
		Color = nextVal and theme:Get("AccentSoft") or theme:Get("BorderSubtle"),
		Transparency = nextVal and 0.30 or 0.84,
	}, "Hover")
	anim:Tween(self.Knob, {
		Position = nextVal and UDim2.new(0, 21, 0.5, 0) or UDim2.new(0, 3, 0.5, 0),
	}, "Toggle")

	if self.Flag then
		self.Window.Flags[self.Flag] = nextVal
	end
	if not silent then
		if self.Window.Sound then
			self.Window.Sound:Play(nextVal and "ToggleOn" or "ToggleOff")
		end
		task.spawn(self.Callback, nextVal)
	end
end

function Toggle:Get()
	return self.Value
end

function Toggle:Reset(silent)
	self:Set(self.Default, silent)
end

function Toggle:Destroy()
	if self.Frame then
		self.Frame:Destroy()
	end
end

return Toggle
end

-- ============================================================
-- MODULE: Components/Slider
-- ============================================================
__KUROO_MODULES["Components/Slider"] = function()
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
end

-- ============================================================
-- MODULE: Components/Dropdown
-- ============================================================
__KUROO_MODULES["Components/Dropdown"] = function()
-- KurooUI V3 | Components/Dropdown.lua
-- Collapsible Single-Select & Multi-Select Dropdown with optional Search & Refresh()

local Dropdown = {}
Dropdown.__index = Dropdown

function Dropdown.new(section, config)
	config = config or {}
	local window = section.Window
	local util = window.Utility
	local theme = section:GetTheme()
	local anim = window.Animator
	local signals = window.Signals

	local isMulti = config.Multi == true
	local initialOptions = type(config.Options) == "table" and config.Options or {}

	local initialValue
	if isMulti then
		initialValue = {}
		if type(config.Default) == "table" then
			for _, v in ipairs(config.Default) do
				initialValue[v] = true
			end
		end
	else
		initialValue = config.Default or initialOptions[1]
	end

	local self = setmetatable({
		Section = section,
		Window = window,
		Type = "Dropdown",
		Title = config.Title or "Dropdown",
		Description = config.Description,
		Flag = config.Flag,
		Multi = isMulti,
		Searchable = config.Searchable == true,
		Options = {},
		Default = isMulti and (type(config.Default) == "table" and config.Default or {}) or (config.Default or initialOptions[1]),
		Value = initialValue,
		Open = false,
		Callback = config.Callback or function() end,
		_optionButtons = {},
	}, Dropdown)

	local hasDesc = type(self.Description) == "string" and #self.Description > 0

	local card = util.Create("Frame", {
		Name = "Dropdown_" .. self.Title,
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

	-- Header Button (click to expand/collapse)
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
		Size = UDim2.new(0.55, 0, 0, 16),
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
			Size = UDim2.new(0.65, 0, 0, 14),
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

	local selectedLbl = util.Create("TextLabel", {
		Name = "Selected",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -20, 0.5, 0),
		Size = UDim2.new(0.40, 0, 0, 20),
		BackgroundTransparency = 1,
		Text = "",
		Font = Enum.Font.SpecialElite,
		TextSize = 11,
		TextColor3 = theme:Get("AccentSoft"),
		TextXAlignment = Enum.TextXAlignment.Right,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = headerBtn,
	})

	local chevron = window.Icons:Create(headerBtn, "chevron-down", 14, theme:Get("TextSecondary"))
	chevron.AnchorPoint = Vector2.new(1, 0.5)
	chevron.Position = UDim2.new(1, 0, 0.5, 0)

	-- Collapsible Drawer
	local drawer = util.Create("Frame", {
		Name = "Drawer",
		LayoutOrder = 2,
		Size = UDim2.new(1, 0, 0, 0),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		Visible = false,
		Parent = card,
	})
	util.Create("UIListLayout", {
		FillDirection = Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 5),
		Parent = drawer,
	})

	local searchBox = nil
	if self.Searchable then
		searchBox = util.Create("TextBox", {
			Name = "SearchBox",
			LayoutOrder = 1,
			Size = UDim2.new(1, 0, 0, 26),
			BackgroundColor3 = theme:Get("SurfacePrimary"),
			BackgroundTransparency = 0.15,
			PlaceholderText = "Cari opsi...",
			PlaceholderColor3 = theme:Get("TextSecondary"),
			Text = "",
			Font = Enum.Font.SpecialElite,
			TextSize = 11,
			TextColor3 = theme:Get("TextPrimary"),
			TextXAlignment = Enum.TextXAlignment.Left,
			ClearTextOnFocus = false,
			Parent = drawer,
		})
		util.AddCorner(searchBox, 6)
		util.AddPadding(searchBox, 0, 8, 0, 8)
		util.AddStroke(searchBox, theme:Get("BorderSubtle"), 1, 0.88)
		theme:Bind(searchBox, "BackgroundColor3", "SurfacePrimary")
		theme:Bind(searchBox, "TextColor3", "TextPrimary")
	end

	local listScroll = util.Create("ScrollingFrame", {
		Name = "List",
		LayoutOrder = 2,
		Size = UDim2.new(1, 0, 0, 120),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 2,
		ScrollBarImageColor3 = theme:Get("Accent"),
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		Parent = drawer,
	})
	util.Create("UIListLayout", {
		FillDirection = Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 4),
		Parent = listScroll,
	})

	self.Frame = card
	self.Bevel = bevel
	self.Stroke = stroke
	self.SelectedLabel = selectedLbl
	self.Chevron = chevron
	self.Drawer = drawer
	self.ListScroll = listScroll
	self.SearchBox = searchBox

	theme:Bind(titleLbl, "TextColor3", "TextPrimary")
	theme:Bind(selectedLbl, "TextColor3", "AccentSoft")
	theme:Bind(chevron, "ImageColor3", "TextSecondary")
	theme:Bind(listScroll, "ScrollBarImageColor3", "Accent")

	signals:Connect(headerBtn.MouseButton1Click, function()
		if window.Sound then
			window.Sound:Play("Click")
		end
		self:SetOpen(not self.Open)
	end)

	if searchBox then
		signals:Connect(searchBox:GetPropertyChangedSignal("Text"), function()
			local q = searchBox.Text:lower()
			for _, item in ipairs(self._optionButtons) do
				item.Button.Visible = (q == "") or (item.Label:lower():find(q, 1, true) ~= nil)
			end
		end)
	end

	theme:OnChanged(function(_, pal)
		bevel:SetGradient(pal.CardTop, pal.CardBottom)
		bevel:SetState(self.Open and "pressed" or "raised", self.Open and pal.AccentSoft or pal.BorderSubtle)
		self:_updateOptionVisuals()
	end)

	self:Refresh(initialOptions, true)
	self:_updateSelectedText()

	window:RegisterElement({
		Type = "Dropdown",
		Title = self.Title,
		Flag = self.Flag,
		Tab = section.Tab,
		Section = section,
		Frame = card,
		Object = self,
	})

	if self.Flag then
		window.Flags[self.Flag] = self:Get()
	end

	return self
end

function Dropdown:_getTargetDrawerHeight()
	local count = #self.Options
	local listH = math.min(count * 30, 136)
	local searchH = self.Searchable and 31 or 0
	return math.max(30, listH + searchH)
end

function Dropdown:SetOpen(isOpen)
	self.Open = isOpen
	local anim = self.Window.Animator
	local theme = self.Section:GetTheme()

	if isOpen then
		self.Drawer.Visible = true
		local listH = math.min(#self.Options * 30, 136)
		self.ListScroll.Size = UDim2.new(1, 0, 0, math.max(28, listH))
		local targetH = self:_getTargetDrawerHeight()
		anim:Tween(self.Drawer, { Size = UDim2.new(1, 0, 0, targetH) }, "Dropdown")
		anim:Tween(self.Chevron, { Rotation = 180 }, "Dropdown")
		self.Bevel:SetState("pressed", theme:Get("AccentSoft"))
	else
		anim:Tween(self.Drawer, { Size = UDim2.new(1, 0, 0, 0) }, "Dropdown")
		anim:Tween(self.Chevron, { Rotation = 0 }, "Dropdown")
		self.Bevel:SetState("raised", theme:Get("BorderSubtle"))
		task.delay(0.20, function()
			if not self.Open and self.Drawer then
				self.Drawer.Visible = false
			end
		end)
	end
end

function Dropdown:_updateSelectedText()
	if self.Multi then
		local picked = {}
		for _, opt in ipairs(self.Options) do
			if self.Value[opt] then
				table.insert(picked, tostring(opt))
			end
		end
		if #picked == 0 then
			self.SelectedLabel.Text = "None"
		elseif #picked <= 2 then
			self.SelectedLabel.Text = table.concat(picked, ", ")
		else
			self.SelectedLabel.Text = tostring(#picked) .. " selected"
		end
	else
		self.SelectedLabel.Text = self.Value ~= nil and tostring(self.Value) or "None"
	end
end

function Dropdown:_updateOptionVisuals()
	local theme = self.Section:GetTheme()
	for _, item in ipairs(self._optionButtons) do
		local selected = self.Multi and (self.Value[item.Value] == true) or (self.Value == item.Value)
		item.Button.BackgroundColor3 = selected and theme:Get("SurfaceActive") or theme:Get("SurfacePrimary")
		item.Button.BackgroundTransparency = selected and 0.12 or 0.35
		item.TextLabel.TextColor3 = selected and theme:Get("TextPrimary") or theme:Get("TextSecondary")
		item.TextLabel.Font = selected and Enum.Font.SpecialElite or Enum.Font.SpecialElite
		item.Dot.BackgroundColor3 = theme:Get("Accent")
		item.Dot.Visible = selected
	end
end

function Dropdown:Refresh(newOptions, keepSelection)
	local util = self.Window.Utility
	local theme = self.Section:GetTheme()
	local signals = self.Window.Signals

	for _, item in ipairs(self._optionButtons) do
		if item.Button then
			item.Button:Destroy()
		end
	end
	table.clear(self._optionButtons)

	self.Options = {}
	for _, opt in ipairs(newOptions or {}) do
		table.insert(self.Options, opt)
	end

	if not keepSelection then
		if self.Multi then
			self.Value = {}
		else
			self.Value = self.Options[1]
		end
	end

	for idx, opt in ipairs(self.Options) do
		local optStr = tostring(opt)
		local btn = util.Create("TextButton", {
			Name = "Opt_" .. idx,
			LayoutOrder = idx,
			AutoButtonColor = false,
			Size = UDim2.new(1, 0, 0, 26),
			BackgroundColor3 = theme:Get("SurfacePrimary"),
			BackgroundTransparency = 0.35,
			Text = "",
			Parent = self.ListScroll,
		})
		util.AddCorner(btn, 6)
		util.AddPadding(btn, 0, 8, 0, 8)

		local lbl = util.Create("TextLabel", {
			Name = "Label",
			BackgroundTransparency = 1,
			Size = UDim2.new(1, -14, 1, 0),
			Text = optStr,
			Font = Enum.Font.SpecialElite,
			TextSize = 12,
			TextColor3 = theme:Get("TextSecondary"),
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			Parent = btn,
		})

		local dot = util.Create("Frame", {
			Name = "Dot",
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, 0, 0.5, 0),
			Size = UDim2.fromOffset(7, 7),
			BackgroundColor3 = theme:Get("Accent"),
			Visible = false,
			BorderSizePixel = 0,
			Parent = btn,
		})
		util.AddCorner(dot, 99)

		signals:Connect(btn.MouseButton1Click, function()
			if self.Multi then
				self.Value[opt] = not self.Value[opt]
				self:_updateSelectedText()
				self:_updateOptionVisuals()
				local out = self:Get()
				if self.Flag then
					self.Window.Flags[self.Flag] = out
				end
				task.spawn(self.Callback, out)
			else
				self:Set(opt)
				self:SetOpen(false)
			end
		end)

		table.insert(self._optionButtons, {
			Value = opt,
			Label = optStr,
			Button = btn,
			TextLabel = lbl,
			Dot = dot,
		})
	end

	self:_updateSelectedText()
	self:_updateOptionVisuals()
end

function Dropdown:Set(val, silent)
	if self.Multi then
		local map = {}
		if type(val) == "table" then
			for k, v in pairs(val) do
				if type(k) == "number" then
					map[v] = true
				elseif v == true then
					map[k] = true
				end
			end
		end
		self.Value = map
	else
		self.Value = val
	end

	self:_updateSelectedText()
	self:_updateOptionVisuals()

	local out = self:Get()
	if self.Flag then
		self.Window.Flags[self.Flag] = out
	end
	if not silent then
		task.spawn(self.Callback, out)
	end
end

function Dropdown:Get()
	if self.Multi then
		local list = {}
		for _, opt in ipairs(self.Options) do
			if self.Value[opt] then
				table.insert(list, opt)
			end
		end
		return list
	end
	return self.Value
end

function Dropdown:Reset(silent)
	self:Set(self.Default, silent)
end

function Dropdown:Destroy()
	if self.Frame then
		self.Frame:Destroy()
	end
end

return Dropdown
end

-- ============================================================
-- MODULE: Components/Input
-- ============================================================
__KUROO_MODULES["Components/Input"] = function()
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
end

-- ============================================================
-- MODULE: Components/Keybind
-- ============================================================
__KUROO_MODULES["Components/Keybind"] = function()
-- KurooUI V3 | Components/Keybind.lua
-- PC Keybind picker supporting Toggle / Hold / Always modes

local Keybind = {}
Keybind.__index = Keybind

local function formatKey(key)
	if not key then
		return "None"
	end
	if typeof(key) == "EnumItem" then
		local name = key.Name
		if name == "MouseButton2" then return "MB2" end
		if name == "MouseButton3" then return "MB3" end
		return name
	end
	return tostring(key)
end

function Keybind.new(section, config)
	config = config or {}
	local window = section.Window
	local util = window.Utility
	local theme = section:GetTheme()
	local anim = window.Animator
	local signals = window.Signals
	local uis = util.Services.UserInputService

	local self = setmetatable({
		Section = section,
		Window = window,
		Type = "Keybind",
		Title = config.Title or "Keybind",
		Description = config.Description,
		Flag = config.Flag,
		Mode = config.Mode or "Toggle", -- "Toggle" | "Hold" | "Always"
		ShowOnMobile = config.ShowOnMobile == true,
		Default = config.Default,
		Value = config.Default, -- Enum.KeyCode or Enum.UserInputType
		State = config.Mode == "Always",
		Listening = false,
		Callback = config.Callback or function() end,
		ChangedCallback = config.ChangedCallback or function() end,
	}, Keybind)

	local hasDesc = type(self.Description) == "string" and #self.Description > 0

	local card = util.Create("Frame", {
		Name = "Keybind_" .. self.Title,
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

	local textWrap = util.Create("Frame", {
		Name = "TextWrap",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, -86, 0, 0),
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
			Parent = textWrap,
		})
		theme:Bind(descLbl, "TextColor3", "TextSecondary")
	end

	local bindBtn = util.Create("TextButton", {
		Name = "BindBadge",
		AutoButtonColor = false,
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		AutomaticSize = Enum.AutomaticSize.X,
		Size = UDim2.new(0, 44, 0, 24),
		BackgroundColor3 = theme:Get("SurfacePrimary"),
		BackgroundTransparency = 0.14,
		Text = formatKey(self.Value),
		Font = Enum.Font.SpecialElite,
		TextSize = 11,
		TextColor3 = theme:Get("AccentSoft"),
		Parent = card,
	})
	util.AddCorner(bindBtn, 6)
	util.AddPadding(bindBtn, 0, 8, 0, 8)
	local bindStroke = util.AddStroke(bindBtn, theme:Get("BorderSubtle"), 1, 0.86)

	self.Frame = card
	self.BindButton = bindBtn
	self.BindStroke = bindStroke

	theme:Bind(titleLbl, "TextColor3", "TextPrimary")
	theme:Bind(bindBtn, "BackgroundColor3", "SurfacePrimary")
	theme:Bind(bindBtn, "TextColor3", "AccentSoft")
	theme:Bind(bindStroke, "Color", "BorderSubtle")
	theme:OnChanged(function(_, pal)
		bevel:SetGradient(pal.CardTop, pal.CardBottom)
		bevel:SetState("raised", pal.BorderSubtle)
	end)

	signals:Connect(bindBtn.MouseButton1Click, function()
		self.Listening = true
		bindBtn.Text = "..."
		anim:Tween(bindStroke, { Color = theme:Get("Accent"), Transparency = 0.25 }, "Hover")
	end)

	local function matchesKey(input)
		if not self.Value then
			return false
		end
		if typeof(self.Value) == "EnumItem" then
			if self.Value.EnumType == Enum.KeyCode then
				return input.KeyCode == self.Value
			elseif self.Value.EnumType == Enum.UserInputType then
				return input.UserInputType == self.Value
			end
		end
		return false
	end

	signals:Connect(uis.InputBegan, function(input, gameProcessed)
		if self.Listening then
			if input.UserInputType == Enum.UserInputType.Keyboard then
				self.Listening = false
				window._rebindSuppressUntil = os.clock() + 0.15
				anim:Tween(bindStroke, { Color = theme:Get("BorderSubtle"), Transparency = 0.86 }, "Hover")
				if input.KeyCode == Enum.KeyCode.Escape or input.KeyCode == Enum.KeyCode.Backspace then
					self:Set(nil)
				else
					self:Set(input.KeyCode)
				end
			elseif input.UserInputType == Enum.UserInputType.MouseButton2
				or input.UserInputType == Enum.UserInputType.MouseButton3 then
				self.Listening = false
				window._rebindSuppressUntil = os.clock() + 0.15
				anim:Tween(bindStroke, { Color = theme:Get("BorderSubtle"), Transparency = 0.86 }, "Hover")
				self:Set(input.UserInputType)
			end
			return
		end

		if gameProcessed or window:IsMobile() or uis:GetFocusedTextBox() ~= nil or not matchesKey(input) then
			return
		end

		if self.Mode == "Toggle" then
			self.State = not self.State
			task.spawn(self.Callback, self.State)
		elseif self.Mode == "Hold" then
			self.State = true
			task.spawn(self.Callback, true)
		elseif self.Mode == "Always" then
			self.State = true
			task.spawn(self.Callback, true)
		end
	end)

	signals:Connect(uis.InputEnded, function(input)
		if self.Mode == "Hold" and matchesKey(input) then
			self.State = false
			task.spawn(self.Callback, false)
		end
	end)

	window:RegisterElement({
		Type = "Keybind",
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

	self:UpdatePlatformVisibility()

	return self
end

function Keybind:UpdatePlatformVisibility()
	if not self.Frame then
		return
	end
	local hideOnMobile = self.Window:IsMobile() and (not self.ShowOnMobile)
	self.Frame.Visible = not hideOnMobile
	if hideOnMobile then
		self.Listening = false
	end
end

function Keybind:Set(key, silent)
	self.Value = key
	self.BindButton.Text = formatKey(key)
	if self.Flag then
		self.Window.Flags[self.Flag] = key
	end
	if not silent then
		task.spawn(self.ChangedCallback, key)
	end
end

function Keybind:Get()
	return self.Value
end

function Keybind:Reset(silent)
	self:Set(self.Default, silent)
end

function Keybind:GetState()
	if self.Mode == "Always" then
		return true
	end
	return self.State
end

function Keybind:Destroy()
	if self.Frame then
		self.Frame:Destroy()
	end
end

return Keybind
end

-- ============================================================
-- MODULE: Components/ColorPicker
-- ============================================================
__KUROO_MODULES["Components/ColorPicker"] = function()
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
end

-- ============================================================
-- MODULE: Components/Paragraph
-- ============================================================
__KUROO_MODULES["Components/Paragraph"] = function()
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
end

-- ============================================================
-- MODULE: Components/Divider
-- ============================================================
__KUROO_MODULES["Components/Divider"] = function()
-- KurooUI V3 | Components/Divider.lua
-- Subtle horizontal divider with optional centered label

local Divider = {}
Divider.__index = Divider

function Divider.new(section, config)
	if type(config) == "string" then
		config = { Text = config }
	end
	config = config or {}

	local window = section.Window
	local util = window.Utility
	local theme = section:GetTheme()

	local labelText = config.Text or config.Title or ""
	local hasText = #labelText > 0

	local self = setmetatable({
		Section = section,
		Window = window,
		Type = "Divider",
		Text = labelText,
	}, Divider)

	local row = util.Create("Frame", {
		Name = "Divider",
		Size = UDim2.new(1, 0, 0, hasText and 20 or 10),
		BackgroundTransparency = 1,
		Parent = section.Content,
	})

	if hasText then
		local leftLine = util.Create("Frame", {
			Name = "LeftLine",
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 0, 0.5, 0),
			Size = UDim2.new(0.5, -48, 0, 1),
			BackgroundColor3 = theme:Get("BorderSubtle"),
			BackgroundTransparency = 0.86,
			BorderSizePixel = 0,
			Parent = row,
		})
		local rightLine = util.Create("Frame", {
			Name = "RightLine",
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, 0, 0.5, 0),
			Size = UDim2.new(0.5, -48, 0, 1),
			BackgroundColor3 = theme:Get("BorderSubtle"),
			BackgroundTransparency = 0.86,
			BorderSizePixel = 0,
			Parent = row,
		})
		local lbl = util.Create("TextLabel", {
			Name = "Label",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, 0, 0.5, 0),
			AutomaticSize = Enum.AutomaticSize.X,
			Size = UDim2.new(0, 0, 1, 0),
			BackgroundTransparency = 1,
			Text = labelText:upper(),
			Font = Enum.Font.SpecialElite,
			TextSize = 10,
			TextColor3 = theme:Get("TextSecondary"),
			Parent = row,
		})

		-- Dynamically size left/right lines around text width
		local function adjustLines()
			local halfGap = math.floor(lbl.AbsoluteSize.X / 2) + 8
			leftLine.Size = UDim2.new(0.5, -halfGap, 0, 1)
			rightLine.Size = UDim2.new(0.5, -halfGap, 0, 1)
		end
		window.Signals:Connect(lbl:GetPropertyChangedSignal("AbsoluteSize"), adjustLines)
		task.defer(adjustLines)

		theme:Bind(leftLine, "BackgroundColor3", "BorderSubtle")
		theme:Bind(rightLine, "BackgroundColor3", "BorderSubtle")
		theme:Bind(lbl, "TextColor3", "TextSecondary")
		self.Label = lbl
	else
		local line = util.Create("Frame", {
			Name = "Line",
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 0, 0.5, 0),
			Size = UDim2.new(1, 0, 0, 1),
			BackgroundColor3 = theme:Get("BorderSubtle"),
			BackgroundTransparency = 0.86,
			BorderSizePixel = 0,
			Parent = row,
		})
		theme:Bind(line, "BackgroundColor3", "BorderSubtle")
	end

	self.Frame = row
	return self
end

function Divider:SetText(text)
	self.Text = tostring(text or "")
	if self.Label then
		self.Label.Text = self.Text:upper()
	end
end

function Divider:Destroy()
	if self.Frame then
		self.Frame:Destroy()
	end
end

return Divider
end

-- ============================================================
-- MODULE: Components/IconGrid
-- ============================================================
__KUROO_MODULES["Components/IconGrid"] = function()
-- KurooUI V3 | Components/IconGrid.lua
-- Solid Framed 3x4 Scrollable 1:1 Square Icon Grid inside Right Panel
-- Supports: Roblox AssetId images, WindUI Lucide icons, Live Player Avatar lists (auto-refresh), and click-again deselect

local IconGrid = {}
IconGrid.__index = IconGrid

local function resolveImageAsset(img)
	if type(img) == "number" then
		return "rbxassetid://" .. tostring(img)
	end
	if type(img) == "string" and #img > 0 then
		if img:match("^%d+$") then
			return "rbxassetid://" .. img
		end
		return img
	end
	return nil
end

function IconGrid.new(section, config)
	config = config or {}
	local window = section.Window
	local util = window.Utility
	local theme = section:GetTheme()
	local anim = window.Animator
	local icons = window.Icons
	local signals = window.Signals

	local cols = math.max(1, math.floor(tonumber(config.Columns) or 3))
	local maxRows = math.max(1, math.floor(tonumber(config.MaxRows) or 4))
	local gap = math.max(4, math.floor(tonumber(config.Padding) or 7))

	local self = setmetatable({
		Section = section,
		Window = window,
		Theme = theme,
		Title = config.Title,
		Description = config.Description,
		Flag = config.Flag,
		Columns = cols,
		MaxRows = maxRows,
		Padding = gap,
		Selectable = config.Selectable == true,
		Deselectable = config.Deselectable ~= false,
		Multi = config.Multi == true,
		Callback = config.Callback,
		Items = {},
		Selected = {},
		_tiles = {},
		_playerConns = {},
		_playerModeOpts = nil,
	}, IconGrid)

	-- Solid 3D Embossed Outer Glass Card Frame inside the Right Sidebar
	local frame = util.Create("Frame", {
		Name = "IconGrid_" .. tostring(self.Title or "Grid"),
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 0.05,
		ClipsDescendants = true,
		ZIndex = 4,
		Parent = section.Content,
	})
	util.AddCorner(frame, 10)
	util.AddPadding(frame, 9, 9, 9, 9)

	local cardBevel = util.AddGlassBevel(frame, {
		TopColor = theme:Get("CardTop"),
		BottomColor = theme:Get("CardBottom"),
		LightColor = theme:Get("BorderSubtle"),
		State = "raised",
		Thickness = 1.15,
		SkipInnerStrips = true,
	})

	util.Create("UIListLayout", {
		FillDirection = Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 7),
		Parent = frame,
	})

	-- Clean Optional Header (Title + Description, zero pill badges)
	if self.Title or self.Description then
		local header = util.Create("Frame", {
			Name = "Header",
			LayoutOrder = 1,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			ZIndex = 5,
			Parent = frame,
		})
		util.Create("UIListLayout", {
			FillDirection = Enum.FillDirection.Vertical,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, 2),
			Parent = header,
		})

		if self.Title then
			local titleLbl = util.Create("TextLabel", {
				Name = "Title",
				LayoutOrder = 1,
				BackgroundTransparency = 1,
				Size = UDim2.new(1, 0, 0, 17),
				Text = self.Title,
				Font = Enum.Font.SpecialElite,
				TextSize = 13,
				TextColor3 = theme:Get("TextPrimary"),
				TextXAlignment = Enum.TextXAlignment.Left,
				TextTruncate = Enum.TextTruncate.AtEnd,
				ZIndex = 5,
				Parent = header,
			})
			theme:Bind(titleLbl, "TextColor3", "TextPrimary")
		end

		if self.Description then
			local descLbl = util.Create("TextLabel", {
				Name = "Description",
				LayoutOrder = 2,
				BackgroundTransparency = 1,
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				Text = self.Description,
				Font = Enum.Font.SpecialElite,
				TextSize = 11,
				TextColor3 = theme:Get("TextSecondary"),
				TextXAlignment = Enum.TextXAlignment.Left,
				TextWrapped = true,
				ZIndex = 5,
				Parent = header,
			})
			theme:Bind(descLbl, "TextColor3", "TextSecondary")
		end
	end

	-- Solid Inner Recessed Container Frame holding the 3x4 Scrollable Icon Grid
	local gridWell = util.Create("Frame", {
		Name = "GridWell",
		LayoutOrder = 2,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 0.08,
		ClipsDescendants = true,
		ZIndex = 4,
		Parent = frame,
	})
	util.AddCorner(gridWell, 8)
	util.AddPadding(gridWell, 6, 6, 6, 6)

	local wellBevel = util.AddGlassBevel(gridWell, {
		TopColor = theme:Get("SurfacePrimary"),
		BottomColor = theme:Get("SurfaceBottom"),
		LightColor = theme:Get("BorderSubtle"),
		State = "pressed",
		Thickness = 1.0,
		SkipInnerStrips = true,
	})

	-- Scrollable Grid Viewport (3 columns across x max 4 visible rows, scrolls smoothly when > 12 items!)
	local gridScroll = util.Create("ScrollingFrame", {
		Name = "GridHolder",
		Size = UDim2.new(1, 0, 0, 0),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 3,
		ScrollBarImageColor3 = theme:Get("Accent"),
		ScrollBarImageTransparency = 0.25,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.None,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		ElasticBehavior = Enum.ElasticBehavior.WhenScrollable,
		ClipsDescendants = true,
		ZIndex = 5,
		Parent = gridWell,
	})
	theme:Bind(gridScroll, "ScrollBarImageColor3", "Accent")

	local gridPad = util.AddPadding(gridScroll, 2, 2, 2, 2)

	local gridLayout = util.Create("UIGridLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		FillDirectionMaxCells = cols,
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
		VerticalAlignment = Enum.VerticalAlignment.Top,
		SortOrder = Enum.SortOrder.LayoutOrder,
		CellPadding = UDim2.fromOffset(gap, gap),
		CellSize = UDim2.fromOffset(88, 88),
		Parent = gridScroll,
	})

	local function updateCellSize()
		local sc = (window.UIScale and window.UIScale.Scale > 0) and window.UIScale.Scale or 1
		local rawW = gridScroll.AbsoluteSize.X / sc
		if rawW <= 24 then
			local rW = (window._layoutMetrics and window._layoutMetrics.rightWidth) or 344
			rawW = rW - 52
		end

		local itemCount = #self._tiles
		local actualRows = (itemCount > 0) and math.ceil(itemCount / cols) or 0
		local needsScroll = actualRows > maxRows

		local padRight = needsScroll and 7 or 2
		gridPad.PaddingRight = UDim.new(0, padRight)

		local availW = rawW - 2 - padRight
		local cellPx = math.max(44, math.floor((availW - gap * (cols - 1)) / cols))
		gridLayout.CellSize = UDim2.fromOffset(cellPx, cellPx)
		gridLayout.CellPadding = UDim2.fromOffset(gap, gap)

		local totalH = (actualRows > 0) and (actualRows * cellPx + math.max(0, actualRows - 1) * gap + 6) or 0
		local maxH = maxRows * cellPx + math.max(0, maxRows - 1) * gap + 6
		local viewH = math.min(totalH, maxH)

		gridScroll.Size = UDim2.new(1, 0, 0, viewH)
		gridScroll.CanvasSize = UDim2.fromOffset(0, totalH)
		gridScroll.ScrollingEnabled = needsScroll
		gridScroll.ScrollBarThickness = needsScroll and 3 or 0
	end

	signals:Connect(gridScroll:GetPropertyChangedSignal("AbsoluteSize"), updateCellSize)
	if window.UIScale then
		signals:Connect(window.UIScale:GetPropertyChangedSignal("Scale"), updateCellSize)
	end
	task.defer(updateCellSize)

	self.Frame = frame
	self.Bevel = cardBevel
	self.GridWell = gridWell
	self.GridHolder = gridScroll
	self.GridLayout = gridLayout
	self._updateCellSize = updateCellSize

	-- Live theme sync across outer solid card, inner recessed frame, and every 1:1 tile
	theme:OnChanged(function(_, pal)
		cardBevel:SetGradient(pal.CardTop, pal.CardBottom)
		cardBevel:SetState("raised", pal.BorderSubtle)
		wellBevel:SetGradient(pal.SurfacePrimary, pal.SurfaceBottom)
		wellBevel:SetState("pressed", pal.BorderSubtle)

		for _, t in ipairs(self._tiles) do
			if t.Button and t.Button.Parent then
				if t.Selected then
					t.Bevel:SetGradient(pal.ActiveTop, pal.ActiveBottom)
					t.Bevel:SetState("pressed", pal.AccentSoft)
				else
					t.Bevel:SetGradient(pal.CardTop, pal.CardBottom)
					t.Bevel:SetState("raised", pal.BorderSubtle)
				end
				if t.TitleLabel then
					t.TitleLabel.TextColor3 = t.Selected and pal.AccentSoft or pal.TextPrimary
				end
				if t.IconObj then
					icons:SetColor(t.IconObj, t.Selected and pal.AccentSoft or pal.TextPrimary, anim)
				end
			end
		end
	end)

	window:RegisterElement({
		Type = "IconGrid",
		Title = self.Title or "Icon Grid",
		Tab = section.Tab,
		Section = section,
		Frame = frame,
		Flag = self.Flag,
		Object = self,
	})

	if config.PlayerList then
		self:SetPlayers({
			IncludeLocalPlayer = config.IncludeLocalPlayer,
			AutoRefresh = config.AutoRefresh ~= false,
			OnSelect = config.OnSelect,
			Filter = config.Filter,
		})
	elseif type(config.Items) == "table" then
		self:SetItems(config.Items)
	end

	return self
end

function IconGrid:_syncFlag()
	if not self.Flag then
		return
	end
	if self.Multi then
		local out = {}
		for _, t in ipairs(self._tiles) do
			if t.Selected then
				table.insert(out, t.Item.Id or t.Item.Title)
			end
		end
		self.Window.Flags[self.Flag] = out
	else
		local sel = nil
		for _, t in ipairs(self._tiles) do
			if t.Selected then
				sel = t.Item.Id or t.Item.Title
				break
			end
		end
		self.Window.Flags[self.Flag] = sel
	end
end

function IconGrid:_applyTileVisual(tile, instant)
	local theme = self.Theme
	local anim = self.Window.Animator
	local icons = self.Window.Icons

	if tile.Selected then
		tile.Bevel:SetGradient(theme:Get("ActiveTop"), theme:Get("ActiveBottom"))
		tile.Bevel:SetState("pressed", theme:Get("AccentSoft"))
		if tile.TitleLabel then
			tile.TitleLabel.TextColor3 = theme:Get("AccentSoft")
		end
		if tile.IconObj then
			icons:SetColor(tile.IconObj, theme:Get("AccentSoft"), instant and nil or anim)
		end
		if instant then
			tile.Button.BackgroundTransparency = 0.02
		else
			anim:Tween(tile.Button, { BackgroundTransparency = 0.02 }, "Hover")
		end
	else
		tile.Bevel:SetGradient(theme:Get("CardTop"), theme:Get("CardBottom"))
		tile.Bevel:SetState("raised", theme:Get("BorderSubtle"))
		if tile.TitleLabel then
			tile.TitleLabel.TextColor3 = theme:Get("TextPrimary")
		end
		if tile.IconObj then
			icons:SetColor(tile.IconObj, theme:Get("TextPrimary"), instant and nil or anim)
		end
		if instant then
			tile.Button.BackgroundTransparency = 0.06
		else
			anim:Tween(tile.Button, { BackgroundTransparency = 0.06 }, "Hover")
		end
	end
end

-- Add a single 1:1 square tile (supports Image/AssetId, Icon/WindUI Lucide, Player/UserId Avatar, Title, Callback)
function IconGrid:AddItem(item)
	item = type(item) == "table" and item or { Title = tostring(item) }
	local window = self.Window
	local util = window.Utility
	local theme = self.Theme
	local anim = window.Animator
	local icons = window.Icons
	local signals = window.Signals
	local playersSvc = util.Services.Players

	local idx = #self._tiles + 1
	local playerObj = item.Player
	local userId = item.UserId or (playerObj and playerObj.UserId) or nil
	local titleText = item.Title or item.Name or (playerObj and playerObj.DisplayName) or nil
	local imageUrl = resolveImageAsset(item.Image or item.AssetId)
	local isAvatar = (imageUrl == nil) and (userId ~= nil)
	if isAvatar and tonumber(userId) and tonumber(userId) > 0 then
		imageUrl = "rbxthumb://type=AvatarHeadShot&id=" .. tostring(userId) .. "&w=150&h=150"
	end

	local btn = util.Create("TextButton", {
		Name = "Tile_" .. idx .. "_" .. tostring(titleText or "Item"),
		LayoutOrder = idx,
		AutoButtonColor = false,
		Size = UDim2.fromOffset(88, 88),
		BackgroundTransparency = 0.06,
		Text = "",
		ClipsDescendants = true,
		ZIndex = 6,
		Parent = self.GridHolder,
	})
	util.AddCorner(btn, 9)

	local bevel = util.AddGlassBevel(btn, {
		TopColor = theme:Get("CardTop"),
		BottomColor = theme:Get("CardBottom"),
		LightColor = theme:Get("BorderSubtle"),
		State = "raised",
		Thickness = 1.15,
		ZIndex = 10,
	})

	local iconObj = nil
	local imgLabel = nil

	if imageUrl then
		local isRound = item.RoundImage == true
		local bottomPad = titleText and 22 or 8
		local topPad = 7

		if isAvatar or item.FullBleed then
			imgLabel = util.Create("ImageLabel", {
				Name = "TileImage",
				AnchorPoint = Vector2.new(0.5, 0),
				Position = UDim2.new(0.5, 0, 0, isRound and 8 or 3),
				Size = isRound and UDim2.new(0.62, 0, 0.62, 0) or UDim2.new(1, -6, 1, -6),
				BackgroundTransparency = 1,
				Image = imageUrl,
				ScaleType = Enum.ScaleType.Crop,
				ZIndex = 7,
				Parent = btn,
			})
			util.AddCorner(imgLabel, isRound and 99 or 7)
		else
			imgLabel = util.Create("ImageLabel", {
				Name = "TileImage",
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.new(0.5, 0, 0.5, titleText and -9 or 0),
				Size = UDim2.new(1, -(topPad * 2 + 6), 1, -(topPad + bottomPad + 4)),
				BackgroundTransparency = 1,
				Image = imageUrl,
				ImageColor3 = item.ImageColor or Color3.fromRGB(255, 255, 255),
				ScaleType = Enum.ScaleType.Fit,
				ZIndex = 7,
				Parent = btn,
			})
			util.AddCorner(imgLabel, 6)
		end

		if isAvatar and tonumber(userId) and tonumber(userId) > 0 then
			local uid = tonumber(userId)
			task.spawn(function()
				local ok, thumb = pcall(function()
					return playersSvc:GetUserThumbnailAsync(uid, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size150x150)
				end)
				if ok and thumb and #thumb > 0 and imgLabel and imgLabel.Parent then
					imgLabel.Image = thumb
				end
			end)
		end
	elseif item.Icon then
		iconObj = icons:Create(btn, item.Icon, 28, item.IconColor or theme:Get("TextPrimary"))
		iconObj.AnchorPoint = Vector2.new(0.5, 0.5)
		iconObj.Position = UDim2.new(0.5, 0, 0.5, titleText and -9 or 0)
		iconObj.ZIndex = 7
	end

	-- Bottom gradient label scrim (keeps DisplayName / Button Title 100% legible over bright icons/avatars)
	local titleLbl = nil
	if titleText and #tostring(titleText) > 0 then
		local scrim = util.Create("Frame", {
			Name = "LabelScrim",
			AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.new(0, 0, 1, 0),
			Size = UDim2.new(1, 0, 0, 23),
			BackgroundColor3 = Color3.fromRGB(4, 4, 8),
			BackgroundTransparency = 0.14,
			BorderSizePixel = 0,
			ZIndex = 8,
			Parent = btn,
		})
		util.Create("UIGradient", {
			Rotation = 90,
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0.00, 1.00),
				NumberSequenceKeypoint.new(0.35, 0.28),
				NumberSequenceKeypoint.new(1.00, 0.06),
			}),
			Parent = scrim,
		})

		titleLbl = util.Create("TextLabel", {
			Name = "Title",
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.new(0.5, 0, 1, -3),
			Size = UDim2.new(1, -10, 0, 14),
			BackgroundTransparency = 1,
			Text = tostring(titleText),
			Font = Enum.Font.SpecialElite,
			TextSize = 10,
			TextColor3 = theme:Get("TextPrimary"),
			TextXAlignment = Enum.TextXAlignment.Center,
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 9,
			Parent = scrim,
		})
	end

	local tile = {
		Item = item,
		Button = btn,
		Bevel = bevel,
		ImageLabel = imgLabel,
		IconObj = iconObj,
		TitleLabel = titleLbl,
		Selected = item.Selected == true,
	}

	if tile.Selected then
		self:_applyTileVisual(tile, true)
	end

	signals:Connect(btn.MouseEnter, function()
		if not tile.Selected then
			bevel:SetGradient(theme:Get("SurfaceHover"), theme:Get("CardBottom"))
			bevel:SetState("raised", theme:Get("AccentSoft"))
			anim:Tween(btn, { BackgroundTransparency = 0.02 }, "Hover")
		end
	end)

	signals:Connect(btn.MouseLeave, function()
		if not tile.Selected then
			bevel:SetGradient(theme:Get("CardTop"), theme:Get("CardBottom"))
			bevel:SetState("raised", theme:Get("BorderSubtle"))
			anim:Tween(btn, { BackgroundTransparency = 0.06 }, "Hover")
		end
	end)

	signals:Connect(btn.MouseButton1Down, function()
		bevel:SetState("pressed", theme:Get("AccentSoft"))
	end)

	signals:Connect(btn.MouseButton1Up, function()
		if not tile.Selected then
			bevel:SetState("raised", theme:Get("AccentSoft"))
		end
	end)

	signals:Connect(btn.MouseButton1Click, function()
		if window.Sound then
			window.Sound:Play("Click")
		end

		if self.Selectable then
			if self.Multi then
				tile.Selected = not tile.Selected
				self:_applyTileVisual(tile, false)
			else
				if tile.Selected and self.Deselectable then
					-- Click again on an already-selected tile to close / deselect it
					tile.Selected = false
					self:_applyTileVisual(tile, false)
				else
					for _, other in ipairs(self._tiles) do
						local nextSel = (other == tile)
						if other.Selected ~= nextSel then
							other.Selected = nextSel
							self:_applyTileVisual(other, false)
						end
					end
				end
			end
			self:_syncFlag()
		end

		if type(item.Callback) == "function" then
			task.spawn(item.Callback, item, tile.Selected)
		end
		if type(self.Callback) == "function" then
			task.spawn(self.Callback, item, tile.Selected)
		end
	end)

	table.insert(self.Items, item)
	table.insert(self._tiles, tile)
	self._updateCellSize()

	return tile
end

function IconGrid:Clear()
	for _, t in ipairs(self._tiles) do
		if t.Button and t.Button.Parent then
			t.Button:Destroy()
		end
	end
	table.clear(self._tiles)
	table.clear(self.Items)
	self:_syncFlag()
	if self._updateCellSize then
		self._updateCellSize()
	end
end

function IconGrid:SetItems(itemsList)
	self:Clear()
	if type(itemsList) ~= "table" then
		return
	end
	for _, item in ipairs(itemsList) do
		self:AddItem(item)
	end
end

function IconGrid:RemoveItem(idOrTitle)
	for i = #self._tiles, 1, -1 do
		local t = self._tiles[i]
		if t.Item.Id == idOrTitle or t.Item.Title == idOrTitle or t.Item.Player == idOrTitle then
			if t.Button and t.Button.Parent then
				t.Button:Destroy()
			end
			table.remove(self._tiles, i)
			table.remove(self.Items, i)
		end
	end
	for idx, t in ipairs(self._tiles) do
		t.Button.LayoutOrder = idx
	end
	self:_syncFlag()
	if self._updateCellSize then
		self._updateCellSize()
	end
end

function IconGrid:GetItems()
	return self.Items
end

function IconGrid:GetSelected()
	if self.Multi then
		local out = {}
		for _, t in ipairs(self._tiles) do
			if t.Selected then
				table.insert(out, t.Item)
			end
		end
		return out
	end
	for _, t in ipairs(self._tiles) do
		if t.Selected then
			return t.Item
		end
	end
	return nil
end

function IconGrid:ClearSelection()
	for _, t in ipairs(self._tiles) do
		if t.Selected then
			t.Selected = false
			self:_applyTileVisual(t, false)
		end
	end
	self:_syncFlag()
end

function IconGrid:Reset()
	self:ClearSelection()
end

-- Built-in live Player Avatar Grid helper (auto-populates server players with 1:1 avatars + DisplayNames)
function IconGrid:SetPlayers(opts)
	opts = type(opts) == "table" and opts or {}
	local playersSvc = self.Window.Utility.Services.Players
	local signals = self.Window.Signals
	local includeLocal = opts.IncludeLocalPlayer ~= false
	local autoRefresh = opts.AutoRefresh ~= false

	for _, conn in ipairs(self._playerConns) do
		if conn and conn.Connected then
			conn:Disconnect()
		end
	end
	table.clear(self._playerConns)
	self._playerModeOpts = opts

	local function rebuildPlayers()
		local lp = playersSvc.LocalPlayer
		local prevSelectedUid = nil
		if not self.Multi then
			local prev = self:GetSelected()
			prevSelectedUid = prev and prev.UserId
		end

		local entries = {}
		for _, plr in ipairs(playersSvc:GetPlayers()) do
			local allow = includeLocal or (plr ~= lp)
			if allow and (type(opts.Filter) ~= "function" or opts.Filter(plr)) then
				table.insert(entries, {
					Id = plr.UserId,
					Title = plr.DisplayName,
					Player = plr,
					UserId = plr.UserId,
					Selected = (prevSelectedUid ~= nil and prevSelectedUid == plr.UserId),
					Callback = function(it, sel)
						if type(opts.OnSelect) == "function" then
							opts.OnSelect(plr, it, sel)
						end
					end,
				})
			end
		end
		self:SetItems(entries)
	end

	rebuildPlayers()

	if autoRefresh then
		table.insert(self._playerConns, signals:Connect(playersSvc.PlayerAdded, rebuildPlayers))
		table.insert(self._playerConns, signals:Connect(playersSvc.PlayerRemoving, function()
			task.defer(rebuildPlayers)
		end))
	end
end

return IconGrid
end

-- ============================================================
-- MODULE: Systems/Notification
-- ============================================================
__KUROO_MODULES["Systems/Notification"] = function()
-- KurooUI V3 | Systems/Notification.lua
-- Glassmorphism Toast stack anchored Top-Center (never blocks Left Dock, Right Panel, or Bottom Bar)

local Notification = {}
Notification.__index = Notification

local TYPE_META = {
	Info = { Token = "Accent", Icon = "info" },
	Success = { Token = "Success", Icon = "check" },
	Warning = { Token = "Warning", Icon = "alert-triangle" },
	Error = { Token = "Danger", Icon = "x" },
}

function Notification.new(window)
	local util = window.Utility

	local self = setmetatable({
		Window = window,
		MaxToasts = 3,
		_toasts = {},
		_fadingWraps = {},
		_seq = 0,
	}, Notification)

	local holder = util.Create("Frame", {
		Name = "NotificationStack",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 16),
		Size = UDim2.new(0, 300, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		ZIndex = 80,
		Parent = window.ScreenGui,
	})
	util.Create("UIListLayout", {
		FillDirection = Enum.FillDirection.Vertical,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 8),
		Parent = holder,
	})

	self.Holder = holder
	return self
end

function Notification:UpdateLayout(targetPos, targetWidth)
	if not self.Holder then
		return
	end
	self.Holder.Size = UDim2.new(0, targetWidth or 300, 0, 0)
	self.Holder.Position = targetPos or UDim2.new(0.5, 0, 0, 12)
end

function Notification:Notify(config)
	config = config or {}
	local window = self.Window
	local util = window.Utility
	local theme = window.Theme
	local anim = window.Animator
	local icons = window.Icons

	local title = tostring(config.Title or "Notification")
	local content = tostring(config.Content or config.Description or "")
	local duration = tonumber(config.Duration) or 4
	local nType = TYPE_META[config.Type] and config.Type or "Info"
	local meta = TYPE_META[nType]
	local accentColor = theme:Get(meta.Token)

	-- Batasi maksimal notifikasi aktif (default 3) agar tidak spam ke bawah
	local maxToasts = math.max(1, tonumber(self.MaxToasts) or 3)
	for i = #self._fadingWraps, 1, -1 do
		local fw = self._fadingWraps[i]
		if not fw or not fw.Parent then
			table.remove(self._fadingWraps, i)
		elseif (#self._toasts + #self._fadingWraps) >= maxToasts then
			table.remove(self._fadingWraps, i)
			pcall(function() fw:Destroy() end)
		end
	end
	while #self._toasts >= maxToasts do
		local oldest = self._toasts[1]
		if oldest and oldest.Dismiss then
			oldest.Dismiss(true)
		else
			table.remove(self._toasts, 1)
		end
	end

	self._seq += 1

	-- Outer wrapper (for smooth height collapse on dismiss)
	local wrap = util.Create("Frame", {
		Name = "ToastWrap",
		LayoutOrder = self._seq,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		ZIndex = 81,
		Parent = self.Holder,
	})

	local card = util.Create("TextButton", {
		Name = "ToastCard",
		AutoButtonColor = false,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Position = UDim2.new(0, 0, 0, -24),
		BackgroundColor3 = theme:Get("SurfacePrimary"),
		BackgroundTransparency = 0.08,
		Text = "",
		ClipsDescendants = true,
		ZIndex = 82,
		Parent = wrap,
	})
	util.AddCorner(card, 10)
	util.AddStroke(card, accentColor, 1, 0.45)
	util.AddGlassSheen(card, 130)

	-- Inner content container
	local body = util.Create("Frame", {
		Name = "Body",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		ZIndex = 83,
		Parent = card,
	})
	util.AddPadding(body, 10, 12, 12, 12)

	-- Icon badge on left
	local badge = util.Create("Frame", {
		Name = "IconBadge",
		Size = UDim2.fromOffset(26, 26),
		Position = UDim2.new(0, 0, 0, 1),
		BackgroundColor3 = accentColor,
		BackgroundTransparency = 0.82,
		BorderSizePixel = 0,
		ZIndex = 84,
		Parent = body,
	})
	util.AddCorner(badge, 7)

	local iconObj = icons:Create(badge, config.Icon or meta.Icon, 14, accentColor)
	iconObj.AnchorPoint = Vector2.new(0.5, 0.5)
	iconObj.Position = UDim2.new(0.5, 0, 0.5, 0)
	iconObj.ZIndex = 85

	-- Text block
	local textWrap = util.Create("Frame", {
		Name = "TextWrap",
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 36, 0, 0),
		Size = UDim2.new(1, -36, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		ZIndex = 84,
		Parent = body,
	})
	util.Create("UIListLayout", {
		FillDirection = Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 2),
		Parent = textWrap,
	})

	util.Create("TextLabel", {
		Name = "Title",
		LayoutOrder = 1,
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 16),
		Text = title,
		Font = Enum.Font.SpecialElite,
		TextSize = 13,
		TextColor3 = theme:Get("TextPrimary"),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 85,
		Parent = textWrap,
	})

	if #content > 0 then
		util.Create("TextLabel", {
			Name = "Content",
			LayoutOrder = 2,
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			TextWrapped = true,
			Text = content,
			Font = Enum.Font.SpecialElite,
			TextSize = 11,
			TextColor3 = theme:Get("TextSecondary"),
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 85,
			Parent = textWrap,
		})
	end

	-- Bottom duration progress bar
	local progBg = util.Create("Frame", {
		Name = "ProgressBg",
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 0, 1, 0),
		Size = UDim2.new(1, 0, 0, 3),
		BackgroundColor3 = theme:Get("SurfaceSecondary"),
		BackgroundTransparency = 0.4,
		BorderSizePixel = 0,
		ZIndex = 85,
		Parent = card,
	})

	local progFill = util.Create("Frame", {
		Name = "ProgressFill",
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundColor3 = accentColor,
		BorderSizePixel = 0,
		ZIndex = 86,
		Parent = progBg,
	})

	-- Slide-in animation & gentle chime SFX
	anim:Tween(card, { Position = UDim2.new(0, 0, 0, 0) }, "Toast")
	if window.Sound then
		window.Sound:Play("Notify")
	end

	local dismissed = false
	local toastHandle = nil

	local function removeFromActiveList()
		for i = #self._toasts, 1, -1 do
			if self._toasts[i] == toastHandle then
				table.remove(self._toasts, i)
				break
			end
		end
	end

	local function removeFromFadingList()
		for i = #self._fadingWraps, 1, -1 do
			if self._fadingWraps[i] == wrap then
				table.remove(self._fadingWraps, i)
				break
			end
		end
	end

	local function dismiss(instant)
		if instant then
			dismissed = true
			removeFromActiveList()
			removeFromFadingList()
			if wrap and wrap.Parent then
				wrap:Destroy()
			end
			return
		end
		if dismissed then
			return
		end
		dismissed = true
		removeFromActiveList()
		table.insert(self._fadingWraps, wrap)
		if card and card.Parent then
			anim:Tween(card, { Position = UDim2.new(0, 0, 0, -20), BackgroundTransparency = 1 }, "CloseDock")
		end
		task.delay(0.22, function()
			removeFromFadingList()
			if wrap and wrap.Parent then
				wrap:Destroy()
			end
		end)
	end

	toastHandle = { Dismiss = dismiss, Wrap = wrap }
	table.insert(self._toasts, toastHandle)

	-- Click toast to dismiss early
	window.Signals:Connect(card.MouseButton1Click, function()
		dismiss(false)
	end)

	-- Animate progress bar across duration
	if duration > 0 then
		local progInfo = TweenInfo.new(duration, Enum.EasingStyle.Linear, Enum.EasingDirection.Out)
		anim:Tween(progFill, { Size = UDim2.new(0, 0, 1, 0) }, progInfo)
		task.delay(duration, function()
			dismiss(false)
		end)
	end

	return toastHandle
end

return Notification
end

-- ============================================================
-- MODULE: Systems/Watermark
-- ============================================================
__KUROO_MODULES["Systems/Watermark"] = function()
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
end

-- ============================================================
-- MODULE: Systems/ConfigManager
-- ============================================================
__KUROO_MODULES["Systems/ConfigManager"] = function()
-- KurooUI V3 | Systems/ConfigManager.lua
-- Save, Load, Overwrite, Delete, List & Autoload JSON configs
-- Uses Executor filesystem (writefile/readfile/listfiles) with safe Studio in-memory fallback

local ConfigManager = {}
ConfigManager.__index = ConfigManager

local function hasFileSystem()
	return type(writefile) == "function"
		and type(readfile) == "function"
		and type(isfile) == "function"
		and type(isfolder) == "function"
		and type(makefolder) == "function"
		and type(listfiles) == "function"
end

local function sanitizeName(name)
	if type(name) ~= "string" then
		return ""
	end
	local clean = name:gsub("[^%w%-%_%. ]", ""):gsub("^%s+", ""):gsub("%s+$", "")
	return clean
end

local function serializeValue(val)
	local t = typeof(val)
	if t == "Color3" then
		return { __kurooType = "Color3", r = val.R, g = val.G, b = val.B }
	elseif t == "EnumItem" then
		return { __kurooType = "EnumItem", enumType = tostring(val.EnumType), name = val.Name }
	elseif t == "table" then
		local out = {}
		for k, v in pairs(val) do
			out[k] = serializeValue(v)
		end
		return out
	elseif t == "boolean" or t == "number" or t == "string" then
		return val
	end
	return nil
end

local function deserializeValue(val)
	if type(val) == "table" and val.__kurooType then
		if val.__kurooType == "Color3" then
			return Color3.new(tonumber(val.r) or 1, tonumber(val.g) or 1, tonumber(val.b) or 1)
		elseif val.__kurooType == "EnumItem" then
			local ok, enumObj = pcall(function()
				return Enum[val.enumType][val.name]
			end)
			if ok then
				return enumObj
			end
			return nil
		end
	end
	return val
end

function ConfigManager.new(window)
	local self = setmetatable({
		Window = window,
		Folder = window.ConfigFolder or "KurooUI_V3_Configs",
		UseFileSystem = (not window.Utility.IsStudio()) and hasFileSystem(),
		_memConfigs = {},
		_memAutoload = nil,
	}, ConfigManager)

	if self.UseFileSystem then
		pcall(function()
			if not isfolder(self.Folder) then
				makefolder(self.Folder)
			end
		end)
	end

	return self
end

function ConfigManager:_configPath(name)
	return self.Folder .. "/" .. name .. ".json"
end

function ConfigManager:_autoloadPath()
	return self.Folder .. "/_autoload.txt"
end

function ConfigManager:GetStorageLabel()
	return self.UseFileSystem and ("Executor FS (" .. self.Folder .. ")") or "Studio Memory (Simulasi)"
end

function ConfigManager:ExportPayload()
	local payload = {
		__version = "3.0",
		__theme = self.Window.Theme.CurrentName,
		__toggleKey = serializeValue(self.Window.ToggleKey),
		__showFloatingOnPC = self.Window.ShowFloatingOnPC == true,
		__soundEnabled = (self.Window.Sound and self.Window.Sound.Enabled) ~= false,
		__matrixEnabled = self.Window.MatrixEnabled ~= false,
		__watermarkEnabled = self.Window.WatermarkEnabled ~= false,
		__bgOpacity = self.Window.BgOpacity or 0.92,
		flags = {},
	}

	for flag, control in pairs(self.Window.FlagControls) do
		if control and type(control.Get) == "function" then
			payload.flags[flag] = serializeValue(control:Get())
		end
	end

	return payload
end

function ConfigManager:ApplyPayload(payload)
	if type(payload) ~= "table" then
		return false
	end

	if type(payload.__theme) == "string" then
		self.Window:SetTheme(payload.__theme)
	end

	if payload.__toggleKey ~= nil then
		local tk = deserializeValue(payload.__toggleKey)
		if typeof(tk) == "EnumItem" and tk.EnumType == Enum.KeyCode then
			self.Window.ToggleKey = tk
		end
	end

	if type(payload.__showFloatingOnPC) == "boolean" then
		self.Window:SetShowFloatingOnPC(payload.__showFloatingOnPC)
	end

	if type(payload.__soundEnabled) == "boolean" and self.Window.Sound then
		self.Window.Sound:SetEnabled(payload.__soundEnabled)
	end

	if type(payload.__matrixEnabled) == "boolean" and self.Window.SetMatrixEnabled then
		self.Window:SetMatrixEnabled(payload.__matrixEnabled)
	end

	if type(payload.__watermarkEnabled) == "boolean" and self.Window.SetWatermarkEnabled then
		self.Window:SetWatermarkEnabled(payload.__watermarkEnabled)
	end

	if type(payload.__bgOpacity) == "number" and self.Window.SetOpacity then
		self.Window:SetOpacity(payload.__bgOpacity)
	end

	if type(payload.flags) == "table" then
		for flag, rawVal in pairs(payload.flags) do
			local control = self.Window.FlagControls[flag]
			if control and type(control.Set) == "function" then
				local decoded = deserializeValue(rawVal)
				pcall(function()
					control:Set(decoded)
				end)
			end
		end
	end

	return true
end

function ConfigManager:Save(name)
	local clean = sanitizeName(name)
	if #clean == 0 then
		return false, "Nama config tidak boleh kosong."
	end

	local http = self.Window.Utility.Services.HttpService
	local okEnc, json = pcall(function()
		return http:JSONEncode(self:ExportPayload())
	end)
	if not okEnc then
		return false, "Gagal encode JSON."
	end

	if self.UseFileSystem then
		local ok, err = pcall(function()
			if not isfolder(self.Folder) then
				makefolder(self.Folder)
			end
			writefile(self:_configPath(clean), json)
		end)
		if not ok then
			return false, "Gagal menulis file: " .. tostring(err)
		end
	else
		self._memConfigs[clean] = json
	end

	return true, clean
end

function ConfigManager:Load(name)
	local clean = sanitizeName(name)
	if #clean == 0 then
		return false, "Pilih config terlebih dahulu."
	end

	local json = nil
	if self.UseFileSystem then
		local path = self:_configPath(clean)
		if not isfile(path) then
			return false, "Config '" .. clean .. "' tidak ditemukan."
		end
		local ok, data = pcall(readfile, path)
		if not ok then
			return false, "Gagal membaca file."
		end
		json = data
	else
		json = self._memConfigs[clean]
		if not json then
			return false, "Config '" .. clean .. "' belum disimpan di sesi ini."
		end
	end

	local http = self.Window.Utility.Services.HttpService
	local okDec, payload = pcall(function()
		return http:JSONDecode(json)
	end)
	if not okDec or type(payload) ~= "table" then
		return false, "Format JSON config rusak."
	end

	self:ApplyPayload(payload)
	return true, clean
end

function ConfigManager:Delete(name)
	local clean = sanitizeName(name)
	if #clean == 0 then
		return false, "Pilih config untuk dihapus."
	end

	if self.UseFileSystem then
		local path = self:_configPath(clean)
		if isfile(path) and type(delfile) == "function" then
			pcall(delfile, path)
		else
			return false, "Config tidak ditemukan."
		end
	else
		if not self._memConfigs[clean] then
			return false, "Config tidak ditemukan."
		end
		self._memConfigs[clean] = nil
	end

	if self:GetAutoload() == clean then
		self:ClearAutoload()
	end
	return true, clean
end

function ConfigManager:List()
	local names = {}
	if self.UseFileSystem then
		local ok, files = pcall(listfiles, self.Folder)
		if ok and type(files) == "table" then
			for _, f in ipairs(files) do
				local fname = tostring(f):match("([^/\\]+)%.json$")
				if fname then
					table.insert(names, fname)
				end
			end
		end
	else
		for k in pairs(self._memConfigs) do
			table.insert(names, k)
		end
	end
	table.sort(names)
	return names
end

function ConfigManager:SetAutoload(name)
	local clean = sanitizeName(name)
	if #clean == 0 then
		return false, "Pilih config untuk Autoload."
	end

	if self.UseFileSystem then
		pcall(function()
			if not isfolder(self.Folder) then
				makefolder(self.Folder)
			end
			writefile(self:_autoloadPath(), clean)
		end)
	else
		self._memAutoload = clean
	end
	return true, clean
end

function ConfigManager:GetAutoload()
	if self.UseFileSystem then
		local path = self:_autoloadPath()
		if isfile(path) then
			local ok, data = pcall(readfile, path)
			if ok and type(data) == "string" and #data > 0 then
				return sanitizeName(data)
			end
		end
		return nil
	end
	return self._memAutoload
end

function ConfigManager:ClearAutoload()
	if self.UseFileSystem then
		local path = self:_autoloadPath()
		if isfile(path) and type(delfile) == "function" then
			pcall(delfile, path)
		end
	else
		self._memAutoload = nil
	end
end

function ConfigManager:LoadAutoload()
	local target = self:GetAutoload()
	if target and #target > 0 then
		return self:Load(target)
	end
	return false, "Tidak ada Autoload aktif."
end

return ConfigManager
end

-- ============================================================
-- MODULE: Systems/SearchPanel
-- ============================================================
__KUROO_MODULES["Systems/SearchPanel"] = function()
-- KurooUI V3 | Systems/SearchPanel.lua
-- Global Search across all Tabs, Sections, and Components (3D Embossed Glass, Live Theme Sync, Staggered Slide-In, SFX)

local SearchPanel = {}
SearchPanel.__index = SearchPanel

local PREMIUM_ROW = {
	CardTop = Color3.fromHex("#3B1670"),
	CardBottom = Color3.fromHex("#16072C"),
	HoverTop = Color3.fromHex("#522096"),
	Rim = Color3.fromHex("#E9D5FF"),
	BadgeBg = Color3.fromHex("#240B47"),
	BadgeText = Color3.fromHex("#E9D5FF"),
	TextPrimary = Color3.fromHex("#FAF5FF"),
	TextSecondary = Color3.fromHex("#C4B5FD"),
}

local SPECIAL_ROW = {
	CardTop = Color3.fromHex("#593D08"),
	CardBottom = Color3.fromHex("#1E1403"),
	HoverTop = Color3.fromHex("#734F0B"),
	Rim = Color3.fromHex("#FEF08A"),
	BadgeBg = Color3.fromHex("#362406"),
	BadgeText = Color3.fromHex("#FEF08A"),
	TextPrimary = Color3.fromHex("#FFFBEB"),
	TextSecondary = Color3.fromHex("#FDE68A"),
}

function SearchPanel.new(window)
	local util = window.Utility
	local theme = window.Theme
	local anim = window.Animator
	local icons = window.Icons
	local signals = window.Signals

	local self = setmetatable({
		Window = window,
		Open = false,
		_resultItems = {},
		_animGen = 0,
		_inputFocused = false,
	}, SearchPanel)

	local panel = util.Create("Frame", {
		Name = "GlobalSearchPanel",
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		Visible = false,
		ZIndex = 12,
		Parent = window.RightPanel,
	})

	-- Header bar (50px height to align cleanly with LeftDock divider)
	local header = util.Create("Frame", {
		Name = "Header",
		Size = UDim2.new(1, 0, 0, 50),
		BackgroundTransparency = 1,
		ZIndex = 13,
		Parent = panel,
	})
	util.AddPadding(header, 0, 12, 0, 14)

	local titleWrap = util.Create("Frame", {
		Name = "TitleWrap",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, -36, 1, 0),
		ZIndex = 14,
		Parent = header,
	})
	util.Create("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 8),
		Parent = titleWrap,
	})

	local headerIcon = icons:Create(titleWrap, "search", 16, theme:Get("AccentSoft"))
	headerIcon.LayoutOrder = 1
	headerIcon.ZIndex = 14

	local headerTitle = util.Create("TextLabel", {
		Name = "Title",
		LayoutOrder = 2,
		BackgroundTransparency = 1,
		Size = UDim2.new(1, -24, 1, 0),
		Text = "Global Search",
		Font = Enum.Font.SpecialElite,
		TextSize = 14,
		TextColor3 = theme:Get("TextPrimary"),
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 14,
		Parent = titleWrap,
	})
	theme:Bind(headerTitle, "TextColor3", "TextPrimary")

	-- Tactile 3D Embossed Close Button
	local closeBtn = util.Create("TextButton", {
		Name = "CloseBtn",
		AutoButtonColor = false,
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.fromOffset(28, 28),
		BackgroundTransparency = 0.14,
		Text = "",
		ClipsDescendants = true,
		ZIndex = 14,
		Parent = header,
	})
	util.AddCorner(closeBtn, 8)
	local closeBevel = util.AddGlassBevel(closeBtn, {
		TopColor = theme:Get("CardTop"),
		BottomColor = theme:Get("CardBottom"),
		LightColor = theme:Get("BorderSubtle"),
		State = "raised",
		Thickness = 1.15,
		ZIndex = 16,
	})
	local closeIcon = icons:Create(closeBtn, "x", 14, theme:Get("TextSecondary"))
	closeIcon.AnchorPoint = Vector2.new(0.5, 0.5)
	closeIcon.Position = UDim2.new(0.5, 0, 0.5, 0)
	closeIcon.ZIndex = 15

	signals:Connect(closeBtn.MouseEnter, function()
		closeBevel:SetGradient(theme:Get("SurfaceHover"), theme:Get("CardBottom"))
		icons:SetColor(closeIcon, theme:Get("TextPrimary"), anim)
	end)
	signals:Connect(closeBtn.MouseLeave, function()
		closeBevel:SetGradient(theme:Get("CardTop"), theme:Get("CardBottom"))
		closeBevel:SetState("raised", theme:Get("BorderSubtle"))
		icons:SetColor(closeIcon, theme:Get("TextSecondary"), anim)
	end)
	signals:Connect(closeBtn.MouseButton1Down, function()
		closeBevel:SetState("pressed", theme:Get("AccentSoft"))
	end)
	signals:Connect(closeBtn.MouseButton1Up, function()
		closeBevel:SetState("raised", theme:Get("BorderSubtle"))
	end)

	local div = util.Create("Frame", {
		Name = "Divider",
		Size = UDim2.new(1, -24, 0, 1),
		Position = UDim2.new(0, 12, 0, 50),
		BackgroundColor3 = theme:Get("BorderSubtle"),
		BackgroundTransparency = 0.84,
		BorderSizePixel = 0,
		ZIndex = 13,
		Parent = panel,
	})
	theme:Bind(div, "BackgroundColor3", "BorderSubtle")

	-- Recessed 3D Glass Search Input Well
	local inputWrap = util.Create("Frame", {
		Name = "SearchWrap",
		Position = UDim2.new(0, 12, 0, 60),
		Size = UDim2.new(1, -24, 0, 36),
		BackgroundTransparency = 0.14,
		ClipsDescendants = true,
		ZIndex = 13,
		Parent = panel,
	})
	util.AddCorner(inputWrap, 9)
	local inputBevel = util.AddGlassBevel(inputWrap, {
		TopColor = theme:Get("CardTop"),
		BottomColor = theme:Get("CardBottom"),
		LightColor = theme:Get("BorderSubtle"),
		State = "pressed",
		Thickness = 1.2,
		SkipInnerStrips = true,
	})

	local inputIcon = icons:Create(inputWrap, "search", 14, theme:Get("TextSecondary"))
	inputIcon.AnchorPoint = Vector2.new(0, 0.5)
	inputIcon.Position = UDim2.new(0, 10, 0.5, 0)
	inputIcon.ZIndex = 15

	local searchBox = util.Create("TextBox", {
		Name = "SearchInput",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, -56, 1, 0),
		Position = UDim2.new(0, 30, 0, 0),
		Text = "",
		PlaceholderText = "Cari fitur, toggle, slider, tab...",
		PlaceholderColor3 = theme:Get("TextSecondary"),
		Font = Enum.Font.SpecialElite,
		TextSize = 12,
		TextColor3 = theme:Get("TextPrimary"),
		TextXAlignment = Enum.TextXAlignment.Left,
		ClearTextOnFocus = false,
		ZIndex = 15,
		Parent = inputWrap,
	})
	theme:Bind(searchBox, "TextColor3", "TextPrimary")
	theme:Bind(searchBox, "PlaceholderColor3", "TextSecondary")

	local clearBtn = util.Create("TextButton", {
		Name = "ClearBtn",
		AutoButtonColor = false,
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -6, 0.5, 0),
		Size = UDim2.fromOffset(22, 22),
		BackgroundTransparency = 1,
		Text = "",
		Visible = false,
		ZIndex = 15,
		Parent = inputWrap,
	})
	local clearIcon = icons:Create(clearBtn, "x", 13, theme:Get("TextSecondary"))
	clearIcon.AnchorPoint = Vector2.new(0.5, 0.5)
	clearIcon.Position = UDim2.new(0.5, 0, 0.5, 0)
	clearIcon.ZIndex = 16

	signals:Connect(searchBox.Focused, function()
		self._inputFocused = true
		inputBevel:SetState("pressed", theme:Get("AccentSoft"))
		icons:SetColor(inputIcon, theme:Get("AccentSoft"), anim)
	end)
	signals:Connect(searchBox.FocusLost, function()
		self._inputFocused = false
		inputBevel:SetState("pressed", theme:Get("BorderSubtle"))
		icons:SetColor(inputIcon, theme:Get("TextSecondary"), anim)
	end)

	-- Result count label
	local countLbl = util.Create("TextLabel", {
		Name = "CountLabel",
		Position = UDim2.new(0, 14, 0, 102),
		Size = UDim2.new(1, -28, 0, 16),
		BackgroundTransparency = 1,
		Text = "Menampilkan semua fitur",
		Font = Enum.Font.SpecialElite,
		TextSize = 11,
		TextColor3 = theme:Get("TextSecondary"),
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 13,
		Parent = panel,
	})
	theme:Bind(countLbl, "TextColor3", "TextSecondary")

	-- Results ScrollingFrame
	local resultsScroll = util.Create("ScrollingFrame", {
		Name = "Results",
		Position = UDim2.new(0, 0, 0, 122),
		Size = UDim2.new(1, 0, 1, -122),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 3,
		ScrollBarImageColor3 = theme:Get("Accent"),
		ScrollBarImageTransparency = 0.30,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		ClipsDescendants = true,
		ZIndex = 13,
		Parent = panel,
	})
	util.AddPadding(resultsScroll, 4, 12, 14, 12)
	util.Create("UIListLayout", {
		FillDirection = Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 7),
		Parent = resultsScroll,
	})
	theme:Bind(resultsScroll, "ScrollBarImageColor3", "Accent")

	self.Panel = panel
	self.SearchBox = searchBox
	self.ClearBtn = clearBtn
	self.CountLabel = countLbl
	self.ResultsScroll = resultsScroll

	-- Live Theme Sync across header, close button, input well, and all active result cards
	theme:OnChanged(function(_, pal)
		icons:SetColor(headerIcon, pal.AccentSoft, anim)
		icons:SetColor(closeIcon, pal.TextSecondary, anim)
		icons:SetColor(clearIcon, pal.TextSecondary, anim)
		icons:SetColor(inputIcon, self._inputFocused and pal.AccentSoft or pal.TextSecondary, anim)

		closeBevel:SetGradient(pal.CardTop, pal.CardBottom)
		closeBevel:SetState("raised", pal.BorderSubtle)

		inputBevel:SetGradient(pal.CardTop, pal.CardBottom)
		inputBevel:SetState("pressed", self._inputFocused and pal.AccentSoft or pal.BorderSubtle)

		if self.Open then
			self:RefreshResults(searchBox.Text, false)
		end
	end)

	signals:Connect(closeBtn.MouseButton1Click, function()
		if window.Sound then window.Sound:Play("Click") end
		self:SetOpen(false)
	end)

	signals:Connect(clearBtn.MouseButton1Click, function()
		if window.Sound then window.Sound:Play("Click") end
		searchBox.Text = ""
		self:RefreshResults("", false)
	end)

	signals:Connect(searchBox:GetPropertyChangedSignal("Text"), function()
		clearBtn.Visible = #searchBox.Text > 0
		self:RefreshResults(searchBox.Text, false)
	end)

	return self
end

function SearchPanel:RefreshResults(query, animateStagger)
	local util = self.Window.Utility
	local theme = self.Window.Theme
	local anim = self.Window.Animator
	local signals = self.Window.Signals

	self._animGen += 1
	local gen = self._animGen

	for _, item in ipairs(self._resultItems) do
		if item and item.Parent then
			item:Destroy()
		end
	end
	table.clear(self._resultItems)

	local q = tostring(query or ""):lower():gsub("^%s+", ""):gsub("%s+$", "")
	local matches = {}

	for _, meta in ipairs(self.Window.Elements) do
		if meta.Title and meta.Tab and meta.Section then
			local hay = (meta.Title .. " " .. (meta.Type or "") .. " " .. meta.Tab.Title .. " " .. meta.Section.Title):lower()
			if q == "" or hay:find(q, 1, true) then
				table.insert(matches, meta)
			end
		end
	end

	if #matches == 0 then
		self.CountLabel.Text = "Tidak ada hasil untuk \"" .. query .. "\""
		return
	end

	self.CountLabel.Text = (q == "")
		and ("Semua fitur (" .. tostring(#matches) .. ")")
		or ("Ditemukan " .. tostring(#matches) .. " hasil")

	for idx, meta in ipairs(matches) do
		local isPrem = meta.Tab.IsPremium == true
		local isSpec = (not isPrem) and (meta.Tab.IsSpecial == true)
		local palRow = isPrem and PREMIUM_ROW or (isSpec and SPECIAL_ROW or nil)
		local cardTop = palRow and palRow.CardTop or theme:Get("CardTop")
		local cardBot = palRow and palRow.CardBottom or theme:Get("CardBottom")
		local hoverTop = palRow and palRow.HoverTop or theme:Get("SurfaceHover")
		local rimSubtle = palRow and palRow.Rim or theme:Get("BorderSubtle")
		local rimActive = palRow and palRow.Rim or theme:Get("AccentSoft")
		local titleCol = palRow and palRow.TextPrimary or theme:Get("TextPrimary")
		local subCol = palRow and palRow.TextSecondary or theme:Get("TextSecondary")
		local badgeBg = palRow and palRow.BadgeBg or theme:Get("SurfacePrimary")
		local badgeTxt = palRow and palRow.BadgeText or theme:Get("AccentSoft")

		-- Slot wrapper enables smooth X Staggered Slide-In inside UIListLayout
		local slot = util.Create("Frame", {
			Name = "SearchSlot_" .. idx,
			LayoutOrder = idx,
			Size = UDim2.new(1, 0, 0, 46),
			BackgroundTransparency = 1,
			ClipsDescendants = false,
			ZIndex = 14,
			Parent = self.ResultsScroll,
		})

		local row = util.Create("TextButton", {
			Name = "SearchItem_" .. idx,
			AutoButtonColor = false,
			Size = UDim2.new(1, 0, 1, 0),
			Position = UDim2.new(0, 0, 0, 0),
			BackgroundTransparency = theme:Get("CardTransparency"),
			Text = "",
			ClipsDescendants = true,
			ZIndex = 14,
			Parent = slot,
		})
		util.AddCorner(row, 9)
		util.AddPadding(row, 6, 10, 6, 11)

		local rowBevel = util.AddGlassBevel(row, {
			TopColor = cardTop,
			BottomColor = cardBot,
			LightColor = rimSubtle,
			State = "raised",
			Thickness = 1.15,
			SkipInnerStrips = true,
		})

		util.Create("TextLabel", {
			Name = "Title",
			BackgroundTransparency = 1,
			Size = UDim2.new(1, -76, 0, 17),
			Text = meta.Title,
			Font = Enum.Font.SpecialElite,
			TextSize = 12,
			TextColor3 = titleCol,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 15,
			Parent = row,
		})

		util.Create("TextLabel", {
			Name = "Path",
			BackgroundTransparency = 1,
			Position = UDim2.new(0, 0, 0, 18),
			Size = UDim2.new(1, -76, 0, 14),
			Text = (isPrem and "[VIP] " or (isSpec and "[SPECIAL] " or "")) .. meta.Tab.Title .. " > " .. meta.Section.Title,
			Font = Enum.Font.SpecialElite,
			TextSize = 10,
			TextColor3 = subCol,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 15,
			Parent = row,
		})

		local badge = util.Create("TextLabel", {
			Name = "TypeBadge",
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, 0, 0.5, 0),
			AutomaticSize = Enum.AutomaticSize.X,
			Size = UDim2.new(0, 0, 0, 20),
			BackgroundColor3 = badgeBg,
			BackgroundTransparency = 0.22,
			Text = meta.Type or "Item",
			Font = Enum.Font.SpecialElite,
			TextSize = 10,
			TextColor3 = badgeTxt,
			ZIndex = 15,
			Parent = row,
		})
		util.AddCorner(badge, 6)
		util.AddPadding(badge, 0, 7, 0, 7)
		util.AddStroke(badge, rimActive, 1, 0.65)

		signals:Connect(row.MouseEnter, function()
			rowBevel:SetGradient(hoverTop, cardBot)
			rowBevel:SetState("raised", rimActive)
			anim:Tween(row, { BackgroundTransparency = 0.06 }, "Hover")
		end)
		signals:Connect(row.MouseLeave, function()
			rowBevel:SetGradient(cardTop, cardBot)
			rowBevel:SetState("raised", rimSubtle)
			anim:Tween(row, { BackgroundTransparency = theme:Get("CardTransparency") }, "Hover")
		end)
		signals:Connect(row.MouseButton1Down, function()
			rowBevel:SetState("pressed", rimActive)
		end)
		signals:Connect(row.MouseButton1Up, function()
			rowBevel:SetState("raised", rimActive)
		end)
		signals:Connect(row.MouseButton1Click, function()
			if self.Window.Sound then self.Window.Sound:Play("Section") end
			self:SetOpen(false)
			self.Window:SelectTab(meta.Tab)
			meta.Tab:SelectSection(meta.Section, false, true)
			-- Briefly pulse highlight on target component's 3D glass bevel
			if meta.Object and meta.Object.Bevel then
				local targetBevel = meta.Object.Bevel
				local targetTheme = meta.Section:GetTheme()
				targetBevel:SetState("pressed", targetTheme:Get("AccentSoft"))
				task.delay(0.85, function()
					if meta.Frame and meta.Frame.Parent then
						targetBevel:SetState("raised", targetTheme:Get("BorderSubtle"))
					end
				end)
			end
		end)

		if animateStagger and idx <= 10 then
			local delaySec = (idx - 1) * 0.025
			row.Position = UDim2.new(0, 32, 0, 0)
			if delaySec == 0 then
				anim:Tween(row, { Position = UDim2.new(0, 0, 0, 0) }, "StaggerIn")
			else
				task.delay(delaySec, function()
					if self._animGen == gen and row and row.Parent then
						anim:Tween(row, { Position = UDim2.new(0, 0, 0, 0) }, "StaggerIn")
					end
				end)
			end
		end

		table.insert(self._resultItems, slot)
	end
end

function SearchPanel:SetOpen(isOpen)
	self.Open = isOpen
	if isOpen then
		if self.Window.SettingsPanel and self.Window.SettingsPanel.Open then
			self.Window.SettingsPanel:SetOpen(false)
		end
		if self.Window.SectionBarWrap then self.Window.SectionBarWrap.Visible = false end
		if self.Window.ContentHolder then self.Window.ContentHolder.Visible = false end
		self.Panel.Visible = true
		self.Panel.Position = UDim2.new(0, 0, 0, 0)
		self:RefreshResults(self.SearchBox.Text, true)
		if self.Window.BottomBar and self.Window.BottomBar.SetActive then
			self.Window.BottomBar:SetActive("Search", true)
		end
	else
		self._animGen += 1
		if self.SearchBox and self.SearchBox:IsFocused() then
			pcall(function() self.SearchBox:ReleaseFocus() end)
		end
		self.Panel.Visible = false
		if not (self.Window.SettingsPanel and self.Window.SettingsPanel.Open) then
			if self.Window.SectionBarWrap then self.Window.SectionBarWrap.Visible = true end
			if self.Window.ContentHolder then self.Window.ContentHolder.Visible = true end
		end
		if self.Window.BottomBar and self.Window.BottomBar.SetActive then
			self.Window.BottomBar:SetActive("Search", false)
		end
	end
	if self.Window._updateRightPanelStyle then
		self.Window:_updateRightPanelStyle()
	end
end

function SearchPanel:Toggle()
	self:SetOpen(not self.Open)
end

return SearchPanel
end

-- ============================================================
-- MODULE: Systems/SettingsPanel
-- ============================================================
__KUROO_MODULES["Systems/SettingsPanel"] = function()
-- KurooUI V3 | Systems/SettingsPanel.lua
-- Built-in Settings Overlay inside RightPanel (3D Embossed Glass Bevel, Live Theme Sync, Staggered Slide-In, SFX)

local SettingsPanel = {}
SettingsPanel.__index = SettingsPanel

local DANGER_TOP = Color3.fromHex("#6E1726")
local DANGER_HOVER_TOP = Color3.fromHex("#8A1D30")
local DANGER_BOTTOM = Color3.fromHex("#1F060B")

function SettingsPanel.new(window)
	local util = window.Utility
	local theme = window.Theme
	local anim = window.Animator
	local icons = window.Icons
	local signals = window.Signals
	local uis = util.Services.UserInputService

	local self = setmetatable({
		Window = window,
		Open = false,
		SelectedConfig = nil,
		_themeButtons = {},
		_configButtons = {},
		_glassCards = {},
		_actionButtons = {},
		_staggerCards = {},
		_listeningKey = false,
		_nameFocused = false,
		_animGen = 0,
	}, SettingsPanel)

	local panel = util.Create("Frame", {
		Name = "SettingsPanel",
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		Visible = false,
		ZIndex = 12,
		Parent = window.RightPanel,
	})

	-- Header (50px height to align cleanly with LeftDock divider)
	local header = util.Create("Frame", {
		Name = "Header",
		Size = UDim2.new(1, 0, 0, 50),
		BackgroundTransparency = 1,
		ZIndex = 13,
		Parent = panel,
	})
	util.AddPadding(header, 0, 12, 0, 14)

	local titleWrap = util.Create("Frame", {
		Name = "TitleWrap",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, -36, 1, 0),
		ZIndex = 14,
		Parent = header,
	})
	util.Create("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 8),
		Parent = titleWrap,
	})

	local headerIcon = icons:Create(titleWrap, "settings", 16, theme:Get("AccentSoft"))
	headerIcon.LayoutOrder = 1
	headerIcon.ZIndex = 14

	local titleLbl = util.Create("TextLabel", {
		Name = "Title",
		LayoutOrder = 2,
		BackgroundTransparency = 1,
		Size = UDim2.new(1, -24, 1, 0),
		Text = "Settings & Config",
		Font = Enum.Font.SpecialElite,
		TextSize = 14,
		TextColor3 = theme:Get("TextPrimary"),
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 14,
		Parent = titleWrap,
	})
	theme:Bind(titleLbl, "TextColor3", "TextPrimary")

	-- Tactile 3D Embossed Close Button
	local closeBtn = util.Create("TextButton", {
		Name = "CloseBtn",
		AutoButtonColor = false,
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.fromOffset(28, 28),
		BackgroundTransparency = 0.14,
		Text = "",
		ClipsDescendants = true,
		ZIndex = 14,
		Parent = header,
	})
	util.AddCorner(closeBtn, 8)
	local closeBevel = util.AddGlassBevel(closeBtn, {
		TopColor = theme:Get("CardTop"),
		BottomColor = theme:Get("CardBottom"),
		LightColor = theme:Get("BorderSubtle"),
		State = "raised",
		Thickness = 1.15,
		ZIndex = 16,
	})
	local closeIcon = icons:Create(closeBtn, "x", 14, theme:Get("TextSecondary"))
	closeIcon.AnchorPoint = Vector2.new(0.5, 0.5)
	closeIcon.Position = UDim2.new(0.5, 0, 0.5, 0)
	closeIcon.ZIndex = 15

	signals:Connect(closeBtn.MouseEnter, function()
		closeBevel:SetGradient(theme:Get("SurfaceHover"), theme:Get("CardBottom"))
		icons:SetColor(closeIcon, theme:Get("TextPrimary"), anim)
	end)
	signals:Connect(closeBtn.MouseLeave, function()
		closeBevel:SetGradient(theme:Get("CardTop"), theme:Get("CardBottom"))
		closeBevel:SetState("raised", theme:Get("BorderSubtle"))
		icons:SetColor(closeIcon, theme:Get("TextSecondary"), anim)
	end)
	signals:Connect(closeBtn.MouseButton1Down, function()
		closeBevel:SetState("pressed", theme:Get("AccentSoft"))
	end)
	signals:Connect(closeBtn.MouseButton1Up, function()
		closeBevel:SetState("raised", theme:Get("BorderSubtle"))
	end)

	local div = util.Create("Frame", {
		Name = "Divider",
		Size = UDim2.new(1, -24, 0, 1),
		Position = UDim2.new(0, 12, 0, 50),
		BackgroundColor3 = theme:Get("BorderSubtle"),
		BackgroundTransparency = 0.84,
		BorderSizePixel = 0,
		ZIndex = 13,
		Parent = panel,
	})
	theme:Bind(div, "BackgroundColor3", "BorderSubtle")

	-- Body Scroll
	local body = util.Create("ScrollingFrame", {
		Name = "SettingsBody",
		Position = UDim2.new(0, 0, 0, 51),
		Size = UDim2.new(1, 0, 1, -51),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 3,
		ScrollBarImageColor3 = theme:Get("Accent"),
		ScrollBarImageTransparency = 0.30,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		ClipsDescendants = true,
		ZIndex = 13,
		Parent = panel,
	})
	util.AddPadding(body, 10, 12, 16, 12)
	util.Create("UIListLayout", {
		FillDirection = Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 8),
		Parent = body,
	})
	theme:Bind(body, "ScrollBarImageColor3", "Accent")

	local function addHeaderLabel(order, text)
		local slot = util.Create("Frame", {
			LayoutOrder = order,
			Size = UDim2.new(1, 0, 0, 16),
			BackgroundTransparency = 1,
			ZIndex = 14,
			Parent = body,
		})
		local lbl = util.Create("TextLabel", {
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 1, 0),
			Text = text:upper(),
			Font = Enum.Font.SpecialElite,
			TextSize = 10,
			TextColor3 = theme:Get("TextSecondary"),
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 14,
			Parent = slot,
		})
		theme:Bind(lbl, "TextColor3", "TextSecondary")
		table.insert(self._staggerCards, lbl)
		return lbl
	end

	-- Create a raised 3D Embossed Glass Card inside a Stagger Slot
	local function createGlassCard(order, padPx)
		local slot = util.Create("Frame", {
			LayoutOrder = order,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			ClipsDescendants = false,
			ZIndex = 14,
			Parent = body,
		})

		local card = util.Create("Frame", {
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = theme:Get("CardTransparency"),
			ClipsDescendants = true,
			ZIndex = 14,
			Parent = slot,
		})
		util.AddCorner(card, 10)
		util.AddPadding(card, padPx, padPx, padPx, padPx)

		local bevel = util.AddGlassBevel(card, {
			TopColor = theme:Get("CardTop"),
			BottomColor = theme:Get("CardBottom"),
			LightColor = theme:Get("BorderSubtle"),
			State = "raised",
			Thickness = 1.15,
			SkipInnerStrips = true,
		})

		table.insert(self._glassCards, { Card = card, Bevel = bevel })
		table.insert(self._staggerCards, card)
		return card
	end

	-- Create a tactile 3D Embossed Action Button with live theme sync & SFX
	local function makeActionBtn(parent, order, text, styleKind, onClick)
		local isDanger = styleKind == "Danger"
		local isAccent = styleKind == "Accent"

		local b = util.Create("TextButton", {
			LayoutOrder = order,
			AutoButtonColor = false,
			Size = UDim2.new(0.485, 0, 0, 30),
			BackgroundTransparency = isAccent and 0.04 or (isDanger and 0.08 or 0.14),
			Text = "",
			ClipsDescendants = true,
			ZIndex = 15,
			Parent = parent,
		})
		util.AddCorner(b, 8)

		local bBevel = util.AddGlassBevel(b, {
			TopColor = isAccent and theme:Get("AccentTop") or (isDanger and DANGER_TOP or theme:Get("SurfaceHover")),
			BottomColor = isAccent and theme:Get("AccentBottom") or (isDanger and DANGER_BOTTOM or theme:Get("CardBottom")),
			LightColor = isAccent and theme:Get("AccentSoft") or (isDanger and theme:Get("Danger") or theme:Get("BorderSubtle")),
			State = "raised",
			Thickness = 1.15,
			ZIndex = 17,
		})

		-- Child TextLabel so BevelSurfaceGrad only tints the glass button surface, NEVER darkens the text!
		local bLbl = util.Create("TextLabel", {
			Name = "Label",
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 1, 0),
			Text = text,
			Font = Enum.Font.SpecialElite,
			TextSize = 11,
			TextColor3 = isAccent and theme:Get("TextOnAccent") or (isDanger and Color3.fromHex("#FCA5A5") or theme:Get("TextPrimary")),
			ZIndex = 16,
			Parent = b,
		})

		local entry = { Button = b, Label = bLbl, Bevel = bBevel, Kind = styleKind }
		table.insert(self._actionButtons, entry)

		local function applyRestColors()
			if isAccent then
				bBevel:SetGradient(theme:Get("AccentTop"), theme:Get("AccentBottom"))
				bBevel:SetState("raised", theme:Get("AccentSoft"))
				bLbl.TextColor3 = theme:Get("TextOnAccent")
			elseif isDanger then
				bBevel:SetGradient(DANGER_TOP, DANGER_BOTTOM)
				bBevel:SetState("raised", theme:Get("Danger"))
				bLbl.TextColor3 = Color3.fromHex("#FCA5A5")
			else
				bBevel:SetGradient(theme:Get("SurfaceHover"), theme:Get("CardBottom"))
				bBevel:SetState("raised", theme:Get("BorderSubtle"))
				bLbl.TextColor3 = theme:Get("TextPrimary")
			end
		end

		signals:Connect(b.MouseEnter, function()
			if isAccent then
				bBevel:SetState("raised", Color3.fromRGB(255, 255, 255))
				anim:Tween(b, { BackgroundTransparency = 0.0 }, "Hover")
			elseif isDanger then
				bBevel:SetGradient(DANGER_HOVER_TOP, DANGER_BOTTOM)
				anim:Tween(b, { BackgroundTransparency = 0.02 }, "Hover")
			else
				bBevel:SetState("raised", theme:Get("AccentSoft"))
				anim:Tween(b, { BackgroundTransparency = 0.05 }, "Hover")
			end
		end)
		signals:Connect(b.MouseLeave, function()
			applyRestColors()
			anim:Tween(b, { BackgroundTransparency = isAccent and 0.04 or (isDanger and 0.08 or 0.14) }, "Hover")
		end)
		signals:Connect(b.MouseButton1Down, function()
			bBevel:SetState("pressed", isDanger and theme:Get("Danger") or theme:Get("AccentSoft"))
		end)
		signals:Connect(b.MouseButton1Up, function()
			applyRestColors()
		end)
		signals:Connect(b.MouseButton1Click, function()
			if window.Sound then window.Sound:Play("Click") end
			if type(onClick) == "function" then
				onClick()
			end
		end)

		return b
	end

	-- Helper for 3D Glass Toggle Switches inside Interface & Controls
	local function makeSettingsToggle(parent, order, labelText, getState, onToggle)
		local row = util.Create("TextButton", {
			LayoutOrder = order,
			AutoButtonColor = false,
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 0, 28),
			Text = "",
			ZIndex = 15,
			Parent = parent,
		})
		local lbl = util.Create("TextLabel", {
			BackgroundTransparency = 1,
			Size = UDim2.new(1, -50, 1, 0),
			Text = labelText,
			Font = Enum.Font.SpecialElite,
			TextSize = 12,
			TextColor3 = theme:Get("TextPrimary"),
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 15,
			Parent = row,
		})
		theme:Bind(lbl, "TextColor3", "TextPrimary")

		local initOn = getState() == true
		local track = util.Create("Frame", {
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, 0, 0.5, 0),
			Size = UDim2.fromOffset(40, 20),
			BackgroundTransparency = 0.04,
			BorderSizePixel = 0,
			ClipsDescendants = true,
			ZIndex = 15,
			Parent = row,
		})
		util.AddCorner(track, 99)
		local trackBevel = util.AddGlassBevel(track, {
			TopColor = initOn and theme:Get("AccentTop") or theme:Get("SurfacePrimary"),
			BottomColor = initOn and theme:Get("AccentBottom") or theme:Get("CardBottom"),
			LightColor = initOn and theme:Get("AccentSoft") or theme:Get("BorderSubtle"),
			State = "pressed",
			Thickness = 1.0,
			SkipInnerStrips = true,
		})

		local knob = util.Create("Frame", {
			AnchorPoint = Vector2.new(0, 0.5),
			Position = initOn and UDim2.new(0, 22, 0.5, 0) or UDim2.new(0, 3, 0.5, 0),
			Size = UDim2.fromOffset(14, 14),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BorderSizePixel = 0,
			ZIndex = 16,
			Parent = track,
		})
		util.AddCorner(knob, 99)

		local function refresh(animate)
			local on = getState() == true
			trackBevel:SetGradient(
				on and theme:Get("AccentTop") or theme:Get("SurfacePrimary"),
				on and theme:Get("AccentBottom") or theme:Get("CardBottom")
			)
			trackBevel:SetState("pressed", on and theme:Get("AccentSoft") or theme:Get("BorderSubtle"))
			local targetPos = on and UDim2.new(0, 22, 0.5, 0) or UDim2.new(0, 3, 0.5, 0)
			if animate then
				anim:Tween(knob, { Position = targetPos }, "Toggle")
			else
				knob.Position = targetPos
			end
		end

		signals:Connect(row.MouseButton1Click, function()
			onToggle()
			refresh(true)
		end)

		return row, refresh
	end

	-- ============================================================
	-- SECTION 1: THEME SWITCHER (2x3 3D Glass Grid)
	-- ============================================================
	addHeaderLabel(1, "Theme Switcher")

	local themeCard = createGlassCard(2, 9)
	util.Create("UIGridLayout", {
		CellSize = UDim2.new(0.485, 0, 0, 34),
		CellPadding = UDim2.new(0.03, 0, 0, 7),
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = themeCard,
	})
	self.ThemeGrid = themeCard

	-- ============================================================
	-- SECTION 2: CONFIG MANAGER (3D Glass Card)
	-- ============================================================
	addHeaderLabel(3, "Config Manager")

	local cfgCard = createGlassCard(4, 10)
	util.Create("UIListLayout", {
		FillDirection = Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 8),
		Parent = cfgCard,
	})

	local storageInfo = util.Create("TextLabel", {
		LayoutOrder = 1,
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 14),
		Text = "Storage: " .. (window.ConfigManager and window.ConfigManager:GetStorageLabel() or "Memory"),
		Font = Enum.Font.SpecialElite,
		TextSize = 10,
		TextColor3 = theme:Get("TextSecondary"),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 15,
		Parent = cfgCard,
	})
	theme:Bind(storageInfo, "TextColor3", "TextSecondary")

	-- Config Name Input (Recessed 3D Glass Well)
	local nameWrap = util.Create("Frame", {
		LayoutOrder = 2,
		Size = UDim2.new(1, 0, 0, 32),
		BackgroundTransparency = 0.14,
		ClipsDescendants = true,
		ZIndex = 15,
		Parent = cfgCard,
	})
	util.AddCorner(nameWrap, 8)
	local nameBevel = util.AddGlassBevel(nameWrap, {
		TopColor = theme:Get("SurfacePrimary"),
		BottomColor = theme:Get("CardBottom"),
		LightColor = theme:Get("BorderSubtle"),
		State = "pressed",
		Thickness = 1.1,
		SkipInnerStrips = true,
	})

	local nameBox = util.Create("TextBox", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, -16, 1, 0),
		Position = UDim2.new(0, 8, 0, 0),
		Text = "default",
		PlaceholderText = "Nama config (misal: farm_v1)",
		PlaceholderColor3 = theme:Get("TextSecondary"),
		Font = Enum.Font.SpecialElite,
		TextSize = 12,
		TextColor3 = theme:Get("TextPrimary"),
		TextXAlignment = Enum.TextXAlignment.Left,
		ClearTextOnFocus = false,
		ZIndex = 16,
		Parent = nameWrap,
	})
	theme:Bind(nameBox, "TextColor3", "TextPrimary")
	theme:Bind(nameBox, "PlaceholderColor3", "TextSecondary")
	self.ConfigNameBox = nameBox

	signals:Connect(nameBox.Focused, function()
		self._nameFocused = true
		nameBevel:SetState("pressed", theme:Get("AccentSoft"))
	end)
	signals:Connect(nameBox.FocusLost, function()
		self._nameFocused = false
		nameBevel:SetState("pressed", theme:Get("BorderSubtle"))
	end)

	-- Saved Configs List (Recessed Glass Box)
	local cfgListWrap = util.Create("Frame", {
		LayoutOrder = 3,
		Size = UDim2.new(1, 0, 0, 78),
		BackgroundTransparency = 0.22,
		ClipsDescendants = true,
		ZIndex = 15,
		Parent = cfgCard,
	})
	util.AddCorner(cfgListWrap, 8)
	local cfgListBevel = util.AddGlassBevel(cfgListWrap, {
		TopColor = theme:Get("SurfacePrimary"),
		BottomColor = theme:Get("SurfaceBottom"),
		LightColor = theme:Get("BorderSubtle"),
		State = "pressed",
		Thickness = 1.0,
		SkipInnerStrips = true,
	})

	local cfgList = util.Create("ScrollingFrame", {
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 2,
		ScrollBarImageColor3 = theme:Get("Accent"),
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		ZIndex = 16,
		Parent = cfgListWrap,
	})
	util.AddPadding(cfgList, 5, 5, 5, 5)
	util.Create("UIListLayout", {
		FillDirection = Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 4),
		Parent = cfgList,
	})
	theme:Bind(cfgList, "ScrollBarImageColor3", "Accent")
	self.ConfigListScroll = cfgList

	local autoloadLbl = util.Create("TextLabel", {
		LayoutOrder = 4,
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 14),
		Text = "Autoload: None",
		Font = Enum.Font.SpecialElite,
		TextSize = 10,
		TextColor3 = theme:Get("AccentSoft"),
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 15,
		Parent = cfgCard,
	})
	theme:Bind(autoloadLbl, "TextColor3", "AccentSoft")
	self.AutoloadLabel = autoloadLbl

	-- Action Buttons Row 1 (Save / Load)
	local row1 = util.Create("Frame", {
		LayoutOrder = 5,
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 30),
		ZIndex = 15,
		Parent = cfgCard,
	})
	util.Create("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0.03, 0),
		Parent = row1,
	})

	makeActionBtn(row1, 1, "Save / Overwrite", "Accent", function()
		local target = nameBox.Text
		local ok, msg = window.ConfigManager:Save(target)
		if ok then
			self.SelectedConfig = msg
			self:RefreshConfigs()
			window:Notify({ Title = "Config Saved", Content = "Config '" .. msg .. "' berhasil disimpan.", Duration = 3, Type = "Success" })
		else
			window:Notify({ Title = "Save Gagal", Content = msg, Duration = 3, Type = "Error" })
		end
	end)

	makeActionBtn(row1, 2, "Load Config", "Default", function()
		local target = (#nameBox.Text > 0 and nameBox.Text) or self.SelectedConfig
		local ok, msg = window.ConfigManager:Load(target)
		if ok then
			self:RefreshThemes()
			window:Notify({ Title = "Config Loaded", Content = "Config '" .. msg .. "' berhasil dimuat.", Duration = 3, Type = "Success" })
		else
			window:Notify({ Title = "Load Gagal", Content = msg, Duration = 3, Type = "Error" })
		end
	end)

	-- Action Buttons Row 2 (Autoload / Delete)
	local row2 = util.Create("Frame", {
		LayoutOrder = 6,
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 30),
		ZIndex = 15,
		Parent = cfgCard,
	})
	util.Create("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0.03, 0),
		Parent = row2,
	})

	makeActionBtn(row2, 1, "Set Autoload", "Default", function()
		local target = (#nameBox.Text > 0 and nameBox.Text) or self.SelectedConfig
		local ok, msg = window.ConfigManager:SetAutoload(target)
		if ok then
			self:RefreshConfigs()
			window:Notify({ Title = "Autoload Aktif", Content = "Config '" .. msg .. "' akan dimuat otomatis.", Duration = 3, Type = "Info" })
		else
			window:Notify({ Title = "Autoload Gagal", Content = msg, Duration = 3, Type = "Error" })
		end
	end)

	makeActionBtn(row2, 2, "Delete Config", "Danger", function()
		local target = (#nameBox.Text > 0 and nameBox.Text) or self.SelectedConfig
		local ok, msg = window.ConfigManager:Delete(target)
		if ok then
			self.SelectedConfig = nil
			self:RefreshConfigs()
			window:Notify({ Title = "Config Dihapus", Content = "Config '" .. msg .. "' telah dihapus.", Duration = 3, Type = "Warning" })
		else
			window:Notify({ Title = "Hapus Gagal", Content = msg, Duration = 3, Type = "Error" })
		end
	end)

	-- ============================================================
	-- SECTION 3: INTERFACE & CONTROLS (3D Glass Card)
	-- ============================================================
	addHeaderLabel(5, "Interface & Controls")

	local ctrlCard = createGlassCard(6, 10)
	util.Create("UIListLayout", {
		FillDirection = Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 7),
		Parent = ctrlCard,
	})

	-- UI Toggle Keybind Row (PC Only)
	local keyRow = util.Create("Frame", {
		LayoutOrder = 1,
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 28),
		ZIndex = 15,
		Parent = ctrlCard,
	})
	local keyLbl = util.Create("TextLabel", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, -90, 1, 0),
		Text = "UI Toggle Key (PC)",
		Font = Enum.Font.SpecialElite,
		TextSize = 12,
		TextColor3 = theme:Get("TextPrimary"),
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 15,
		Parent = keyRow,
	})
	theme:Bind(keyLbl, "TextColor3", "TextPrimary")

	local keyBtn = util.Create("TextButton", {
		AutoButtonColor = false,
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		AutomaticSize = Enum.AutomaticSize.X,
		Size = UDim2.new(0, 44, 0, 26),
		BackgroundTransparency = 0.12,
		Text = "",
		ClipsDescendants = true,
		ZIndex = 15,
		Parent = keyRow,
	})
	util.AddCorner(keyBtn, 7)
	util.AddPadding(keyBtn, 0, 12, 0, 12)
	local keyBevel = util.AddGlassBevel(keyBtn, {
		TopColor = theme:Get("SurfaceHover"),
		BottomColor = theme:Get("CardBottom"),
		LightColor = theme:Get("BorderSubtle"),
		State = "raised",
		Thickness = 1.1,
		SkipInnerStrips = true,
	})
	local keyBtnLbl = util.Create("TextLabel", {
		Name = "KeyText",
		BackgroundTransparency = 1,
		AutomaticSize = Enum.AutomaticSize.X,
		Size = UDim2.new(0, 0, 1, 0),
		Text = window.ToggleKey and window.ToggleKey.Name or "None",
		Font = Enum.Font.SpecialElite,
		TextSize = 11,
		TextColor3 = theme:Get("AccentSoft"),
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 16,
		Parent = keyBtn,
	})
	theme:Bind(keyBtnLbl, "TextColor3", "AccentSoft")
	self.ToggleKeyRow = keyRow
	self.ToggleKeyBtn = keyBtnLbl

	signals:Connect(keyBtn.MouseButton1Click, function()
		if window:IsMobile() then
			return
		end
		if window.Sound then window.Sound:Play("Click") end
		self._listeningKey = true
		keyBtnLbl.Text = "..."
		keyBevel:SetGradient(theme:Get("ActiveTop"), theme:Get("ActiveBottom"))
		keyBevel:SetState("pressed", theme:Get("AccentSoft"))
	end)

	signals:Connect(uis.InputBegan, function(input)
		if not self._listeningKey then
			return
		end
		if input.UserInputType == Enum.UserInputType.Keyboard then
			self._listeningKey = false
			window._rebindSuppressUntil = os.clock() + 0.15
			if input.KeyCode ~= Enum.KeyCode.Escape then
				window.ToggleKey = input.KeyCode
			end
			keyBtnLbl.Text = window.ToggleKey and window.ToggleKey.Name or "None"
			keyBevel:SetGradient(theme:Get("SurfaceHover"), theme:Get("CardBottom"))
			keyBevel:SetState("raised", theme:Get("BorderSubtle"))
		end
	end)

	-- Floating Open Icon (PC Only) toggle
	local floatRow, refreshFloatSwitch = makeSettingsToggle(
		ctrlCard,
		2,
		"Floating Open Icon (PC)",
		function() return window.ShowFloatingOnPC == true end,
		function()
			window:SetShowFloatingOnPC(not window.ShowFloatingOnPC)
			if window.Sound then
				window.Sound:Play(window.ShowFloatingOnPC and "ToggleOn" or "ToggleOff")
			end
		end
	)
	self.FloatRow = floatRow
	self._refreshFloatSwitch = refreshFloatSwitch

	-- UI Sounds (SFX) toggle
	local _, refreshSfxSwitch = makeSettingsToggle(
		ctrlCard,
		3,
		"UI Sound Effects (SFX)",
		function() return (window.Sound and window.Sound.Enabled) == true end,
		function()
			if window.Sound then
				local nextSfx = not window.Sound.Enabled
				window.Sound:SetEnabled(nextSfx)
				if nextSfx then
					window.Sound:Play("ToggleOn")
				end
			end
		end
	)
	self._refreshSfxSwitch = refreshSfxSwitch

	-- CMatrix Background toggle
	local _, refreshMatSwitch = makeSettingsToggle(
		ctrlCard,
		4,
		"CMatrix Background",
		function() return window.MatrixEnabled ~= false end,
		function()
			window:SetMatrixEnabled(not window.MatrixEnabled)
			if window.Sound then
				window.Sound:Play(window.MatrixEnabled and "ToggleOn" or "ToggleOff")
			end
		end
	)
	self._refreshMatSwitch = refreshMatSwitch

	-- FPS Watermark toggle (Default ON)
	local _, refreshWmSwitch = makeSettingsToggle(
		ctrlCard,
		5,
		"FPS Watermark",
		function() return window.WatermarkEnabled ~= false end,
		function()
			window:SetWatermarkEnabled(not window.WatermarkEnabled)
			if window.Sound then
				window.Sound:Play(window.WatermarkEnabled and "ToggleOn" or "ToggleOff")
			end
		end
	)
	self._refreshWatermarkSwitch = refreshWmSwitch

	-- Auto Hide Game UI toggle (Default ON: sembunyikan HUD map + joystick/lompat HP saat UI terbuka)
	local _, refreshAutoHideSwitch = makeSettingsToggle(
		ctrlCard,
		6,
		"Auto Hide Game UI",
		function() return window.AutoHideGameUI ~= false end,
		function()
			window:SetAutoHideGameUI(not window.AutoHideGameUI)
			if window.Sound then
				window.Sound:Play(window.AutoHideGameUI and "ToggleOn" or "ToggleOff")
			end
		end
	)
	self._refreshAutoHideSwitch = refreshAutoHideSwitch

	-- Background Opacity 3D Glass Slider (20% - 100%, live real-time transparency!)
	local opWrap = util.Create("Frame", {
		LayoutOrder = 7,
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 40),
		ZIndex = 15,
		Parent = ctrlCard,
	})

	local opLbl = util.Create("TextLabel", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, -54, 0, 16),
		Text = "Background Opacity",
		Font = Enum.Font.SpecialElite,
		TextSize = 12,
		TextColor3 = theme:Get("TextPrimary"),
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 15,
		Parent = opWrap,
	})
	theme:Bind(opLbl, "TextColor3", "TextPrimary")

	local opValLbl = util.Create("TextLabel", {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, 0, 0, 0),
		Size = UDim2.fromOffset(48, 16),
		BackgroundTransparency = 1,
		Text = tostring(math.floor((window.BgOpacity or 0.92) * 100 + 0.5)) .. "%",
		Font = Enum.Font.SpecialElite,
		TextSize = 11,
		TextColor3 = theme:Get("AccentSoft"),
		TextXAlignment = Enum.TextXAlignment.Right,
		ZIndex = 15,
		Parent = opWrap,
	})
	theme:Bind(opValLbl, "TextColor3", "AccentSoft")

	local opHit = util.Create("TextButton", {
		AutoButtonColor = false,
		Active = true,
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 0, 0, 18),
		Size = UDim2.new(1, 0, 0, 20),
		Text = "",
		ZIndex = 16,
		Parent = opWrap,
	})

	local opTrack = util.Create("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 0, 0.5, 0),
		Size = UDim2.new(1, 0, 0, 7),
		BackgroundColor3 = theme:Get("SurfacePrimary"),
		BackgroundTransparency = 0.10,
		BorderSizePixel = 0,
		ZIndex = 15,
		Parent = opHit,
	})
	util.AddCorner(opTrack, 99)
	local opTrackStroke = util.AddStroke(opTrack, theme:Get("BorderSubtle"), 1, 0.78)
	theme:Bind(opTrack, "BackgroundColor3", "SurfacePrimary")
	theme:Bind(opTrackStroke, "Color", "BorderSubtle")

	local initFrac = math.clamp(((window.BgOpacity or 0.92) - 0.20) / 0.80, 0, 1)
	local opFill = util.Create("Frame", {
		Size = UDim2.new(initFrac, 0, 1, 0),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BorderSizePixel = 0,
		ZIndex = 16,
		Parent = opTrack,
	})
	util.AddCorner(opFill, 99)
	local opFillGrad = util.Create("UIGradient", {
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, theme:Get("AccentBottom")),
			ColorSequenceKeypoint.new(1, theme:Get("AccentTop")),
		}),
		Parent = opFill,
	})

	local opKnob = util.Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(initFrac, 0, 0.5, 0),
		Size = UDim2.fromOffset(14, 14),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BorderSizePixel = 0,
		ZIndex = 17,
		Parent = opTrack,
	})
	util.AddCorner(opKnob, 99)
	local opKnobStroke = util.AddStroke(opKnob, theme:Get("Accent"), 1.5, 0.15)
	theme:Bind(opKnobStroke, "Color", "Accent")

	local function refreshOpacitySlider()
		local op = math.clamp(window.BgOpacity or 0.92, 0.20, 1.00)
		local f = math.clamp((op - 0.20) / 0.80, 0, 1)
		opFill.Size = UDim2.new(f, 0, 1, 0)
		opKnob.Position = UDim2.new(f, 0, 0.5, 0)
		opValLbl.Text = tostring(math.floor(op * 100 + 0.5)) .. "%"
	end
	self._refreshOpacitySlider = refreshOpacitySlider

	local draggingOp = false
	local activeOpInput = nil
	local function stopOpDrag()
		if not draggingOp then return end
		draggingOp = false
		activeOpInput = nil
		if window._activeSlider == opHit then
			window._activeSlider = nil
		end
		body.ScrollingEnabled = true
	end
	local function setOpacityFromX(screenX)
		local absX = opTrack.AbsolutePosition.X
		local absW = opTrack.AbsoluteSize.X
		if absW <= 1 then return end
		local f = math.clamp((screenX - absX) / absW, 0, 1)
		local op = 0.20 + (f * 0.80)
		op = math.floor(op * 100 + 0.5) / 100
		window:SetOpacity(op)
	end

	signals:Connect(opHit.InputBegan, function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			if window._activeSlider ~= nil and window._activeSlider ~= opHit then return end
			draggingOp = true
			activeOpInput = input
			window._activeSlider = opHit
			body.ScrollingEnabled = false
			setOpacityFromX(input.Position.X)
		end
	end)
	signals:Connect(uis.InputChanged, function(input)
		if not draggingOp or window._activeSlider ~= opHit then return end
		if activeOpInput and activeOpInput.UserInputType == Enum.UserInputType.Touch then
			if input == activeOpInput then
				setOpacityFromX(input.Position.X)
			end
		elseif input.UserInputType == Enum.UserInputType.MouseMovement then
			setOpacityFromX(input.Position.X)
		end
	end)
	signals:Connect(uis.InputEnded, function(input)
		if not draggingOp then return end
		if activeOpInput and activeOpInput.UserInputType == Enum.UserInputType.Touch then
			if input == activeOpInput then
				stopOpDrag()
			end
		elseif input.UserInputType == Enum.UserInputType.MouseButton1 then
			stopOpDrag()
		end
	end)

	-- ============================================================
	-- UNLOAD UI CONFIRMATION MODAL (Exclusive Popup for Unload UI!)
	-- ============================================================
	local unloadBackdrop = util.Create("TextButton", {
		Name = "UnloadConfirmBackdrop",
		AutoButtonColor = false,
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundColor3 = Color3.fromRGB(0, 0, 0),
		BackgroundTransparency = 0.45,
		Text = "",
		Visible = false,
		ZIndex = 60,
		Parent = window.ScreenGui,
	})

	local modalBox = util.Create("Frame", {
		Name = "UnloadModal",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, 0),
		Size = UDim2.fromOffset(304, 154),
		BackgroundTransparency = 0.05,
		ClipsDescendants = false,
		ZIndex = 62,
		Parent = unloadBackdrop,
	})
	util.AddCorner(modalBox, 13)
	util.AddDockShadow(modalBox, 13)
	local modalBevel = util.AddGlassBevel(modalBox, {
		TopColor = theme:Get("SurfaceTop"),
		BottomColor = theme:Get("SurfaceBottom"),
		LightColor = theme:Get("BorderSubtle"),
		State = "raised",
		Thickness = 1.3,
		SkipInnerStrips = true,
	})
	util.AddPadding(modalBox, 14, 16, 14, 16)

	local modalScale = util.Create("UIScale", { Scale = 1, Parent = modalBox })

	local modalHeader = util.Create("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 24),
		ZIndex = 63,
		Parent = modalBox,
	})
	util.Create("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 8),
		Parent = modalHeader,
	})

	local warnIcon = icons:Create(modalHeader, "triangle-alert", 18, theme:Get("Danger"))
	warnIcon.LayoutOrder = 1
	warnIcon.ZIndex = 64

	local modalTitle = util.Create("TextLabel", {
		LayoutOrder = 2,
		BackgroundTransparency = 1,
		Size = UDim2.new(1, -26, 1, 0),
		Text = "Unload UI?",
		Font = Enum.Font.SpecialElite,
		TextSize = 15,
		TextColor3 = theme:Get("TextPrimary"),
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 64,
		Parent = modalHeader,
	})
	theme:Bind(modalTitle, "TextColor3", "TextPrimary")

	local modalDesc = util.Create("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 0, 0, 32),
		Size = UDim2.new(1, 0, 0, 46),
		Text = "Tutup dan hapus seluruh UI dari layar? Kamu harus menjalankan ulang script untuk membukanya lagi.",
		Font = Enum.Font.SpecialElite,
		TextSize = 11,
		TextColor3 = theme:Get("TextSecondary"),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		TextWrapped = true,
		ZIndex = 64,
		Parent = modalBox,
	})
	theme:Bind(modalDesc, "TextColor3", "TextSecondary")

	local modalBtnRow = util.Create("Frame", {
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 0, 1, 0),
		Size = UDim2.new(1, 0, 0, 32),
		BackgroundTransparency = 1,
		ZIndex = 64,
		Parent = modalBox,
	})
	util.Create("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0.04, 0),
		Parent = modalBtnRow,
	})

	local function closeUnloadModal()
		unloadBackdrop.Visible = false
	end

	local function openUnloadModal()
		unloadBackdrop.Visible = true
		modalScale.Scale = 0.90
		anim:Tween(modalScale, { Scale = 1 }, "Toggle")
	end

	local cancelModalBtn = makeActionBtn(modalBtnRow, 1, "Cancel", "Default", function()
		closeUnloadModal()
	end)
	cancelModalBtn.Size = UDim2.new(0.48, 0, 0, 32)
	cancelModalBtn.ZIndex = 65
	for _, ch in ipairs(cancelModalBtn:GetChildren()) do
		if ch:IsA("GuiObject") then ch.ZIndex = 66 end
	end

	local confirmModalBtn = makeActionBtn(modalBtnRow, 2, "Unload", "Danger", function()
		if window.Sound then window.Sound:Play("Close") end
		closeUnloadModal()
		window:Destroy()
	end)
	confirmModalBtn.Size = UDim2.new(0.48, 0, 0, 32)
	confirmModalBtn.ZIndex = 65
	for _, ch in ipairs(confirmModalBtn:GetChildren()) do
		if ch:IsA("GuiObject") then ch.ZIndex = 66 end
	end

	signals:Connect(unloadBackdrop.MouseButton1Click, function()
		if window.Sound then window.Sound:Play("Click") end
		closeUnloadModal()
	end)

	-- Reset All Toggles / Unload Row
	local row3 = util.Create("Frame", {
		LayoutOrder = 7,
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 30),
		ZIndex = 15,
		Parent = ctrlCard,
	})
	util.Create("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0.03, 0),
		Parent = row3,
	})

	makeActionBtn(row3, 1, "Reset All Toggles", "Default", function()
		window:ResetAllToggles()
		window:Notify({ Title = "Toggles Reset", Content = "Semua toggle telah dimatikan.", Duration = 2.5, Type = "Warning" })
	end)

	makeActionBtn(row3, 2, "Unload UI", "Danger", function()
		openUnloadModal()
	end)

	self.Panel = panel

	signals:Connect(closeBtn.MouseButton1Click, function()
		if window.Sound then window.Sound:Play("Click") end
		self:SetOpen(false)
	end)

	-- Full Live Theme Synchronization across every single 3D glass element in Settings!
	theme:OnChanged(function(_, pal)
		icons:SetColor(headerIcon, pal.AccentSoft, anim)
		icons:SetColor(closeIcon, pal.TextSecondary, anim)

		closeBevel:SetGradient(pal.CardTop, pal.CardBottom)
		closeBevel:SetState("raised", pal.BorderSubtle)

		nameBevel:SetGradient(pal.SurfacePrimary, pal.CardBottom)
		nameBevel:SetState("pressed", self._nameFocused and pal.AccentSoft or pal.BorderSubtle)

		cfgListBevel:SetGradient(pal.SurfacePrimary, pal.SurfaceBottom)
		cfgListBevel:SetState("pressed", pal.BorderSubtle)

		if self._listeningKey then
			keyBevel:SetGradient(pal.ActiveTop, pal.ActiveBottom)
			keyBevel:SetState("pressed", pal.AccentSoft)
		else
			keyBevel:SetGradient(pal.SurfaceHover, pal.CardBottom)
			keyBevel:SetState("raised", pal.BorderSubtle)
		end

		for _, entry in ipairs(self._glassCards) do
			entry.Bevel:SetGradient(pal.CardTop, pal.CardBottom)
			entry.Bevel:SetState("raised", pal.BorderSubtle)
		end

		for _, ab in ipairs(self._actionButtons) do
			if ab.Kind == "Accent" then
				ab.Bevel:SetGradient(pal.AccentTop, pal.AccentBottom)
				ab.Bevel:SetState("raised", pal.AccentSoft)
				ab.Label.TextColor3 = pal.TextOnAccent
			elseif ab.Kind == "Danger" then
				ab.Bevel:SetGradient(DANGER_TOP, DANGER_BOTTOM)
				ab.Bevel:SetState("raised", pal.Danger)
				ab.Label.TextColor3 = Color3.fromHex("#FCA5A5")
			else
				ab.Bevel:SetGradient(pal.SurfaceHover, pal.CardBottom)
				ab.Bevel:SetState("raised", pal.BorderSubtle)
				ab.Label.TextColor3 = pal.TextPrimary
			end
		end

		modalBevel:SetGradient(pal.SurfaceTop, pal.SurfaceBottom)
		modalBevel:SetState("raised", pal.BorderSubtle)
		opFillGrad.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, pal.AccentBottom),
			ColorSequenceKeypoint.new(1, pal.AccentTop),
		})

		self:RefreshThemes()
		self:RefreshConfigs()
		if self._refreshFloatSwitch then self._refreshFloatSwitch(true) end
		if self._refreshSfxSwitch then self._refreshSfxSwitch(true) end
		if self._refreshMatSwitch then self._refreshMatSwitch(true) end
		if self._refreshWatermarkSwitch then self._refreshWatermarkSwitch(true) end
		if self._refreshOpacitySlider then self._refreshOpacitySlider() end
	end)

	self:RefreshThemes()
	self:RefreshConfigs()
	self:UpdatePlatformVisibility()

	return self
end

function SettingsPanel:UpdatePlatformVisibility()
	local isPC = not self.Window:IsMobile()
	if self.ToggleKeyRow then
		self.ToggleKeyRow.Visible = isPC
	end
	if self.FloatRow then
		self.FloatRow.Visible = isPC
	end
	if not isPC then
		self._listeningKey = false
	end
	if self._refreshFloatSwitch then self._refreshFloatSwitch(false) end
	if self._refreshSfxSwitch then self._refreshSfxSwitch(false) end
	if self._refreshMatSwitch then self._refreshMatSwitch(false) end
	if self._refreshWatermarkSwitch then self._refreshWatermarkSwitch(false) end
	if self._refreshOpacitySlider then self._refreshOpacitySlider() end
end

function SettingsPanel:RefreshThemes()
	local util = self.Window.Utility
	local theme = self.Window.Theme
	local anim = self.Window.Animator
	local signals = self.Window.Signals

	for _, b in ipairs(self._themeButtons) do
		if b and b.Parent then
			b:Destroy()
		end
	end
	table.clear(self._themeButtons)

	for idx, name in ipairs(theme:GetThemeNames()) do
		local pal = theme._presets[name]
		local isActive = (theme.CurrentName == name)

		local btn = util.Create("TextButton", {
			LayoutOrder = idx,
			AutoButtonColor = false,
			BackgroundTransparency = isActive and 0.04 or 0.16,
			Text = "",
			ClipsDescendants = true,
			ZIndex = 15,
			Parent = self.ThemeGrid,
		})
		util.AddCorner(btn, 8)
		util.AddPadding(btn, 0, 8, 0, 8)

		-- Each theme button previews its own color-to-dark glass! Active flips to inverted pressed 3D bevel!
		local btnBevel = util.AddGlassBevel(btn, {
			TopColor = isActive and pal.ActiveTop or pal.CardTop,
			BottomColor = isActive and pal.ActiveBottom or pal.CardBottom,
			LightColor = isActive and pal.AccentSoft or pal.BorderSubtle,
			State = isActive and "pressed" or "raised",
			Thickness = isActive and 1.25 or 1.05,
			SkipInnerStrips = true,
		})

		local dot = util.Create("Frame", {
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 0, 0.5, 0),
			Size = UDim2.fromOffset(10, 10),
			BackgroundColor3 = pal.Accent,
			BorderSizePixel = 0,
			ZIndex = 16,
			Parent = btn,
		})
		util.AddCorner(dot, 99)
		util.AddStroke(dot, pal.AccentSoft, 1, 0.35)

		util.Create("TextLabel", {
			BackgroundTransparency = 1,
			Position = UDim2.new(0, 16, 0, 0),
			Size = UDim2.new(1, -16, 1, 0),
			Text = name,
			Font = isActive and Enum.Font.SpecialElite or Enum.Font.SpecialElite,
			TextSize = 11,
			TextColor3 = isActive and pal.TextPrimary or pal.TextSecondary,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 16,
			Parent = btn,
		})

		if not isActive then
			signals:Connect(btn.MouseEnter, function()
				btnBevel:SetGradient(pal.SurfaceHover, pal.CardBottom)
				btnBevel:SetState("raised", pal.AccentSoft)
				anim:Tween(btn, { BackgroundTransparency = 0.06 }, "Hover")
			end)
			signals:Connect(btn.MouseLeave, function()
				btnBevel:SetGradient(pal.CardTop, pal.CardBottom)
				btnBevel:SetState("raised", pal.BorderSubtle)
				anim:Tween(btn, { BackgroundTransparency = 0.16 }, "Hover")
			end)
		end

		signals:Connect(btn.MouseButton1Click, function()
			if self.Window.Sound then self.Window.Sound:Play("Tab") end
			self.Window:SetTheme(name)
			self.Window:Notify({ Title = "Theme Switched", Content = "Tema aktif: " .. name, Duration = 2.5, Type = "Info" })
		end)

		table.insert(self._themeButtons, btn)
	end
end

function SettingsPanel:RefreshConfigs()
	local util = self.Window.Utility
	local theme = self.Window.Theme
	local signals = self.Window.Signals
	local cm = self.Window.ConfigManager
	if not cm then
		return
	end

	for _, b in ipairs(self._configButtons) do
		if b and b.Parent then
			b:Destroy()
		end
	end
	table.clear(self._configButtons)

	local autoloadName = cm:GetAutoload()
	self.AutoloadLabel.Text = "Autoload: " .. (autoloadName or "None")

	local list = cm:List()
	if #list == 0 then
		local empty = util.Create("TextLabel", {
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 0, 24),
			Text = "(Belum ada config tersimpan)",
			Font = Enum.Font.SpecialElite,
			TextSize = 11,
			TextColor3 = theme:Get("TextSecondary"),
			ZIndex = 17,
			Parent = self.ConfigListScroll,
		})
		table.insert(self._configButtons, empty)
		return
	end

	for idx, cfgName in ipairs(list) do
		local isSel = (self.SelectedConfig == cfgName)
		local isAuto = (autoloadName == cfgName)

		local row = util.Create("TextButton", {
			LayoutOrder = idx,
			AutoButtonColor = false,
			Size = UDim2.new(1, 0, 0, 26),
			BackgroundTransparency = isSel and 0.08 or 0.24,
			Text = "",
			ClipsDescendants = true,
			ZIndex = 17,
			Parent = self.ConfigListScroll,
		})
		util.AddCorner(row, 6)
		util.AddPadding(row, 0, 8, 0, 8)
		util.AddGlassBevel(row, {
			TopColor = isSel and theme:Get("ActiveTop") or theme:Get("CardTop"),
			BottomColor = isSel and theme:Get("ActiveBottom") or theme:Get("CardBottom"),
			LightColor = isSel and theme:Get("AccentSoft") or theme:Get("BorderSubtle"),
			State = isSel and "pressed" or "raised",
			Thickness = 1.0,
			SkipInnerStrips = true,
		})

		util.Create("TextLabel", {
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 1, 0),
			Text = cfgName .. (isAuto and "  [AUTO]" or ""),
			Font = isSel and Enum.Font.SpecialElite or Enum.Font.SpecialElite,
			TextSize = 11,
			TextColor3 = isSel and theme:Get("AccentSoft") or theme:Get("TextPrimary"),
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 18,
			Parent = row,
		})

		signals:Connect(row.MouseButton1Click, function()
			if self.Window.Sound then self.Window.Sound:Play("Click") end
			self.SelectedConfig = cfgName
			self.ConfigNameBox.Text = cfgName
			self:RefreshConfigs()
		end)

		table.insert(self._configButtons, row)
	end
end

function SettingsPanel:SetOpen(isOpen)
	self.Open = isOpen
	self._animGen += 1
	local gen = self._animGen
	local anim = self.Window.Animator

	if isOpen then
		if self.Window.SearchPanel and self.Window.SearchPanel.Open then
			self.Window.SearchPanel:SetOpen(false)
		end
		if self.Window.SectionBarWrap then self.Window.SectionBarWrap.Visible = false end
		if self.Window.ContentHolder then self.Window.ContentHolder.Visible = false end
		self.ToggleKeyBtn.Text = self.Window.ToggleKey and self.Window.ToggleKey.Name or "None"
		self:UpdatePlatformVisibility()
		self:RefreshThemes()
		self:RefreshConfigs()
		self.Panel.Visible = true
		self.Panel.Position = UDim2.new(0, 0, 0, 0)

		-- Staggered Slide-In for Settings headers & 3D glass cards
		for idx, item in ipairs(self._staggerCards) do
			if item and item.Parent then
				local delaySec = (idx - 1) * 0.028
				item.Position = UDim2.new(0, 32, 0, 0)
				if delaySec == 0 then
					anim:Tween(item, { Position = UDim2.new(0, 0, 0, 0) }, "StaggerIn")
				else
					task.delay(delaySec, function()
						if self._animGen == gen and item and item.Parent then
							anim:Tween(item, { Position = UDim2.new(0, 0, 0, 0) }, "StaggerIn")
						end
					end)
				end
			end
		end

		if self.Window.BottomBar and self.Window.BottomBar.SetActive then
			self.Window.BottomBar:SetActive("Settings", true)
		end
	else
		self.Panel.Visible = false
		if not (self.Window.SearchPanel and self.Window.SearchPanel.Open) then
			if self.Window.SectionBarWrap then self.Window.SectionBarWrap.Visible = true end
			if self.Window.ContentHolder then self.Window.ContentHolder.Visible = true end
		end
		if self.Window.BottomBar and self.Window.BottomBar.SetActive then
			self.Window.BottomBar:SetActive("Settings", false)
		end
	end
	if self.Window._updateRightPanelStyle then
		self.Window:_updateRightPanelStyle()
	end
end

function SettingsPanel:Toggle()
	self:SetOpen(not self.Open)
end

return SettingsPanel
end

-- ============================================================
-- MODULE: Layout/Section
-- ============================================================
__KUROO_MODULES["Layout/Section"] = function()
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
end

-- ============================================================
-- MODULE: Layout/Tab
-- ============================================================
__KUROO_MODULES["Layout/Tab"] = function()
-- KurooUI V3 | Layout/Tab.lua
-- Tactile 3D Embossed Glass Tabs ("Kaca Timbul" inactive -> "Tertekan / Efek Sebaliknya" active)
-- Plus special Purple-to-Dark Glass "Premium" Tab with continuous left-to-right shimmer effect

local Tab = {}
Tab.__index = Tab

local PREMIUM_COLORS = {
	TopInactive = Color3.fromHex("#6D28D9"),
	BottomInactive = Color3.fromHex("#1F0A3D"),
	TopHover = Color3.fromHex("#7C3AED"),
	BottomHover = Color3.fromHex("#2B0E54"),
	TopActive = Color3.fromHex("#8B5CF6"),
	BottomActive = Color3.fromHex("#240B47"),
	LightRim = Color3.fromHex("#E9D5FF"),
	Indicator = Color3.fromHex("#E9D5FF"),
	IconActive = Color3.fromHex("#FAF5FF"),
	IconInactive = Color3.fromHex("#DDD6FE"),
	TextActive = Color3.fromHex("#FFFFFF"),
	TextInactive = Color3.fromHex("#F3E8FF"),
	ShimmerColor = Color3.fromHex("#F5D0FE"),
}

local SPECIAL_COLORS = {
	TopInactive = Color3.fromHex("#B47B07"),
	BottomInactive = Color3.fromHex("#362203"),
	TopHover = Color3.fromHex("#CA8A04"),
	BottomHover = Color3.fromHex("#472D04"),
	TopActive = Color3.fromHex("#EAB308"),
	BottomActive = Color3.fromHex("#4A2E03"),
	LightRim = Color3.fromHex("#FEF08A"),
	Indicator = Color3.fromHex("#FEF9C3"),
	IconActive = Color3.fromHex("#FFFFFF"),
	IconInactive = Color3.fromHex("#FEF08A"),
	TextActive = Color3.fromHex("#FFFFFF"),
	TextInactive = Color3.fromHex("#FFFBEB"),
	ShimmerColor = Color3.fromHex("#FEF9C3"),
}

function Tab.new(window, config, SectionModule)
	config = config or {}
	local util = window.Utility
	local theme = window.Theme
	local anim = window.Animator
	local icons = window.Icons
	local signals = window.Signals

	local isPremium = config.Premium == true
	local isSpecial = (not isPremium) and (config.Special == true)
	local customColors = isPremium and PREMIUM_COLORS or (isSpecial and SPECIAL_COLORS or nil)
	local isLockedStyle = customColors ~= nil
	local defaultIcon = isPremium and "crown" or (isSpecial and "star" or "layers")

	local self = setmetatable({
		Window = window,
		_SectionModule = SectionModule,
		Title = config.Title or (isPremium and "Premium" or (isSpecial and "Special" or "Tab")),
		IconName = config.Icon or defaultIcon,
		IsPremium = isPremium,
		IsSpecial = isSpecial,
		_customColors = customColors,
		Sections = {},
		ActiveSection = nil,
		Active = false,
	}, Tab)

	local btn = util.Create("TextButton", {
		Name = (isPremium and "PremiumTab_" or (isSpecial and "SpecialTab_" or "Tab_")) .. self.Title,
		AutoButtonColor = false,
		Size = UDim2.new(1, 0, 0, 40),
		BackgroundTransparency = isLockedStyle and 0.14 or 0.24,
		Text = "",
		ClipsDescendants = true,
		Parent = window.TabListScroll,
	})
	util.AddCorner(btn, 9)

	-- 3D Embossed Glass Bevel (Raised by default; flips to Pressed/Inverted when Active!)
	local bevel = util.AddGlassBevel(btn, {
		TopColor = customColors and customColors.TopInactive or theme:Get("CardTop"),
		BottomColor = customColors and customColors.BottomInactive or theme:Get("CardBottom"),
		LightColor = customColors and customColors.LightRim or theme:Get("BorderSubtle"),
		State = "raised",
		Thickness = isLockedStyle and 1.3 or 1.15,
		ZIndex = 6,
	})

	-- Left luminous vertical accent pill bar
	local indicator = util.Create("Frame", {
		Name = "Indicator",
		Size = isLockedStyle and UDim2.new(0, 3, 0, 14) or UDim2.new(0, 3, 0, 0),
		Position = UDim2.new(0, 2, 0.5, 0),
		AnchorPoint = Vector2.new(0, 0.5),
		BackgroundColor3 = customColors and customColors.Indicator or theme:Get("AccentSoft"),
		BackgroundTransparency = isLockedStyle and 0.30 or 1,
		BorderSizePixel = 0,
		ZIndex = 5,
		Parent = btn,
	})
	util.AddCorner(indicator, 99)

	-- Inner layout: WindUI Lucide Icon + Title
	local inner = util.Create("Frame", {
		Name = "Inner",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, -20, 1, 0),
		Position = UDim2.new(0, 12, 0, 0),
		ZIndex = 3,
		Parent = btn,
	})
	util.Create("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 10),
		Parent = inner,
	})

	local iconObj = icons:Create(inner, self.IconName, 17, customColors and customColors.IconInactive or theme:Get("TextSecondary"))
	iconObj.LayoutOrder = 1
	iconObj.ZIndex = 4

	local titleLabel = util.Create("TextLabel", {
		Name = "Title",
		LayoutOrder = 2,
		BackgroundTransparency = 1,
		Size = UDim2.new(1, -28, 1, 0),
		Text = self.Title,
		Font = Enum.Font.SpecialElite,
		TextSize = 13,
		TextColor3 = customColors and customColors.TextInactive or theme:Get("TextSecondary"),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 4,
		Parent = inner,
	})

	-- Continuous left-to-right glass shimmer sweep for Premium (Purple) and Special (Golden Yellow) Tabs
	if isLockedStyle then
		local shimmer = util.Create("Frame", {
			Name = "ShimmerOverlay",
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundColor3 = customColors.ShimmerColor,
			BackgroundTransparency = 0.06,
			BorderSizePixel = 0,
			ZIndex = 7,
			Parent = btn,
		})
		util.AddCorner(shimmer, 9)

		local shimmerGrad = util.Create("UIGradient", {
			Rotation = -22,
			Offset = Vector2.new(-1.35, 0),
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0.00, 1.00),
				NumberSequenceKeypoint.new(0.30, 1.00),
				NumberSequenceKeypoint.new(0.45, 0.72),
				NumberSequenceKeypoint.new(0.50, 0.44),
				NumberSequenceKeypoint.new(0.55, 0.72),
				NumberSequenceKeypoint.new(0.70, 1.00),
				NumberSequenceKeypoint.new(1.00, 1.00),
			}),
			Parent = shimmer,
		})

		local elapsed = isSpecial and 0.85 or 0
		local shimAccum = 0
		local isMob = window and window.IsMobile and window:IsMobile() or false
		signals:Connect(util.Services.RunService.Heartbeat, function(dt)
			if not btn or not btn.Parent or not window.Visible then
				return
			end
			shimAccum += dt
			if isMob and shimAccum < 0.036 then
				return
			end
			local step = shimAccum
			shimAccum = 0
			elapsed = (elapsed + step) % 2.55
			if elapsed <= 1.45 then
				local p = elapsed / 1.45
				local eased = p < 0.5 and (2 * p * p) or (1 - ((-2 * p + 2) ^ 2) / 2)
				shimmerGrad.Offset = Vector2.new(-1.35 + (2.70 * eased), 0)
			else
				shimmerGrad.Offset = Vector2.new(1.35, 0)
			end
		end)
	end

	self.Button = btn
	self.Bevel = bevel
	self.Indicator = indicator
	self.IconObj = iconObj
	self.TitleLabel = titleLabel

	-- Hover / Click
	signals:Connect(btn.MouseEnter, function()
		if not self.Active then
			if customColors then
				bevel:SetGradient(customColors.TopHover, customColors.BottomHover)
				anim:Tween(btn, { BackgroundTransparency = 0.06 }, "Hover")
				anim:Tween(titleLabel, { TextColor3 = customColors.TextActive }, "Hover")
				icons:SetColor(iconObj, customColors.IconActive, anim)
			else
				bevel:SetGradient(theme:Get("SurfaceHover"), theme:Get("CardBottom"))
				anim:Tween(btn, { BackgroundTransparency = 0.14 }, "Hover")
				anim:Tween(titleLabel, { TextColor3 = theme:Get("TextPrimary") }, "Hover")
				icons:SetColor(iconObj, theme:Get("TextPrimary"), anim)
			end
		end
	end)

	signals:Connect(btn.MouseLeave, function()
		if not self.Active then
			if customColors then
				bevel:SetGradient(customColors.TopInactive, customColors.BottomInactive)
				anim:Tween(btn, { BackgroundTransparency = 0.14 }, "Hover")
				anim:Tween(titleLabel, { TextColor3 = customColors.TextInactive }, "Hover")
				icons:SetColor(iconObj, customColors.IconInactive, anim)
			else
				bevel:SetGradient(theme:Get("CardTop"), theme:Get("CardBottom"))
				anim:Tween(btn, { BackgroundTransparency = 0.24 }, "Hover")
				anim:Tween(titleLabel, { TextColor3 = theme:Get("TextSecondary") }, "Hover")
				icons:SetColor(iconObj, theme:Get("TextSecondary"), anim)
			end
		end
	end)

	signals:Connect(btn.MouseButton1Click, function()
		if window.TabDragScroll and window.TabDragScroll.WasDragged() then
			return
		end
		window:SelectTab(self)
	end)

	-- Live Theme sync (skip locked Premium & Special tabs)
	if not isLockedStyle then
		theme:OnChanged(function(_, pal)
			anim:Tween(indicator, { BackgroundColor3 = pal.AccentSoft }, "TabSwitch")
			if self.Active then
				bevel:SetGradient(pal.ActiveTop, pal.ActiveBottom)
				bevel:SetState("pressed", pal.AccentSoft)
				anim:Tween(titleLabel, { TextColor3 = pal.TextPrimary }, "TabSwitch")
				icons:SetColor(iconObj, pal.AccentSoft, anim)
			else
				bevel:SetGradient(pal.CardTop, pal.CardBottom)
				bevel:SetState("raised", pal.BorderSubtle)
				anim:Tween(titleLabel, { TextColor3 = pal.TextSecondary }, "TabSwitch")
				icons:SetColor(iconObj, pal.TextSecondary, anim)
			end
		end)
	end

	return self
end

function Tab:AddSection(config)
	local sec = self._SectionModule.new(self, config)
	table.insert(self.Sections, sec)

	if self.Active then
		sec.Button.Visible = true
		if not self.ActiveSection then
			self:SelectSection(sec, true)
		end
	end

	return sec
end

function Tab:SelectSection(section, instant, force, slideDirOverride)
	if not section then
		return
	end
	if not force and self.ActiveSection == section and section.Active and section.Content.Visible then
		return
	end

	local prevSection = self.ActiveSection
	local window = self.Window

	-- Play subtle tactile section click SFX on user-initiated switch
	if not instant and prevSection ~= section and window.Sound then
		window.Sound:Play("Section")
	end

	-- Determine directional slide (+1 = enters from right, -1 = enters from left)
	local oldIdx = prevSection and table.find(self.Sections, prevSection) or 1
	local newIdx = table.find(self.Sections, section) or 1
	local enterDir = slideDirOverride or ((newIdx >= oldIdx) and 1 or -1)

	-- Update pill buttons immediately for snappy feedback
	for _, sec in ipairs(self.Sections) do
		sec:SetButtonVisual(sec == section, instant)
	end
	self.ActiveSection = section

	-- Instant mode (first build)
	if instant then
		for _, sec in ipairs(self.Sections) do
			if sec ~= section then
				sec._animGen += 1
				sec.Content.Visible = false
				sec:ResetCardPositions()
			end
		end
		section:SetActive(true, true)
		return
	end

	-- Cancel any older transition via Window generation counter
	window._transitionGen = (window._transitionGen or 0) + 1
	local myGen = window._transitionGen

	-- Hide any other stray sections immediately
	for _, sec in ipairs(self.Sections) do
		if sec ~= prevSection and sec ~= section then
			sec._animGen += 1
			sec.Content.Visible = false
			sec:ResetCardPositions()
		end
	end

	-- Staggered Slide-Out on previous section -> Staggered Slide-In on new section!
	if prevSection and prevSection ~= section and prevSection.Content.Visible then
		prevSection:AnimateOut(-enterDir, function()
			if window._transitionGen == myGen and self.Active and self.ActiveSection == section then
				section:AnimateIn(enterDir)
			end
		end)
	else
		section:AnimateIn(enterDir)
	end
end

function Tab:SetVisualState(isActive, instant)
	self.Active = isActive
	local theme = self.Window.Theme
	local anim = self.Window.Animator
	local icons = self.Window.Icons
	local customColors = self._customColors

	if isActive then
		self.TitleLabel.Font = Enum.Font.SpecialElite
		if customColors then
			self.Bevel:SetGradient(customColors.TopActive, customColors.BottomActive)
			self.Bevel:SetState("pressed", customColors.LightRim)
		else
			self.Bevel:SetGradient(theme:Get("ActiveTop"), theme:Get("ActiveBottom"))
			self.Bevel:SetState("pressed", theme:Get("AccentSoft"))
		end

		local targetTrans = customColors and 0.06 or 0.10
		local targetText = customColors and customColors.TextActive or theme:Get("TextPrimary")
		local targetIcon = customColors and customColors.IconActive or theme:Get("AccentSoft")

		if instant then
			self.Button.BackgroundTransparency = targetTrans
			self.Indicator.Size = UDim2.new(0, 3, 0, 22)
			self.Indicator.BackgroundTransparency = 0
			self.TitleLabel.TextColor3 = targetText
			icons:SetColor(self.IconObj, targetIcon)
		else
			anim:Tween(self.Button, { BackgroundTransparency = targetTrans }, "TabSwitch")
			anim:Tween(self.Indicator, { Size = UDim2.new(0, 3, 0, 22), BackgroundTransparency = 0 }, "TabSwitch")
			anim:Tween(self.TitleLabel, { TextColor3 = targetText }, "TabSwitch")
			icons:SetColor(self.IconObj, targetIcon, anim)
		end
	else
		self.TitleLabel.Font = Enum.Font.SpecialElite
		if customColors then
			self.Bevel:SetGradient(customColors.TopInactive, customColors.BottomInactive)
			self.Bevel:SetState("raised", customColors.LightRim)
		else
			self.Bevel:SetGradient(theme:Get("CardTop"), theme:Get("CardBottom"))
			self.Bevel:SetState("raised", theme:Get("BorderSubtle"))
		end

		local targetTrans = customColors and 0.14 or 0.24
		local targetText = customColors and customColors.TextInactive or theme:Get("TextSecondary")
		local targetIcon = customColors and customColors.IconInactive or theme:Get("TextSecondary")
		local indSize = customColors and UDim2.new(0, 3, 0, 14) or UDim2.new(0, 3, 0, 0)
		local indTrans = customColors and 0.30 or 1

		if instant then
			self.Button.BackgroundTransparency = targetTrans
			self.Indicator.Size = indSize
			self.Indicator.BackgroundTransparency = indTrans
			self.TitleLabel.TextColor3 = targetText
			icons:SetColor(self.IconObj, targetIcon)
		else
			anim:Tween(self.Button, { BackgroundTransparency = targetTrans }, "TabSwitch")
			anim:Tween(self.Indicator, { Size = indSize, BackgroundTransparency = indTrans }, "TabSwitch")
			anim:Tween(self.TitleLabel, { TextColor3 = targetText }, "TabSwitch")
			icons:SetColor(self.IconObj, targetIcon, anim)
		end
	end
end

function Tab:SetActive(isActive, instant)
	self:SetVisualState(isActive, instant)
	if isActive then
		for _, sec in ipairs(self.Sections) do
			sec.Button.Visible = true
		end
		local targetSec = self.ActiveSection or self.Sections[1]
		if targetSec then
			self:SelectSection(targetSec, instant, true)
		end
	else
		for _, sec in ipairs(self.Sections) do
			sec.Button.Visible = false
			sec._animGen += 1
			sec.Content.Visible = false
			sec:ResetCardPositions()
		end
	end
end

return Tab
end

-- ============================================================
-- MODULE: Layout/BottomBar
-- ============================================================
__KUROO_MODULES["Layout/BottomBar"] = function()
-- KurooUI V3 | Layout/BottomBar.lua
-- Tactile 3D Embossed Frosted Glass Capsule (pure icon-only, zero text/tooltips, raised/pressed bevel buttons)

local BottomBar = {}
BottomBar.__index = BottomBar

local CRIMSON_TOP = Color3.fromHex("#6E1726")
local CRIMSON_BOTTOM = Color3.fromHex("#1F060B")
local CRIMSON_HOVER_TOP = Color3.fromHex("#8A1D30")

function BottomBar.new(window, callbacks)
	callbacks = callbacks or {}
	local util = window.Utility
	local theme = window.Theme
	local anim = window.Animator
	local icons = window.Icons
	local signals = window.Signals

	local self = setmetatable({
		Window = window,
		Buttons = {},
		_buttonMeta = {},
	}, BottomBar)

	-- Outer wrapper holds floating shadow + raised 3D glass capsule cleanly (no UIListLayout conflict!)
	local container = util.Create("Frame", {
		Name = "BottomUtilityBar",
		AutomaticSize = Enum.AutomaticSize.X,
		Size = UDim2.new(0, 0, 0, 50),
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -14),
		BackgroundTransparency = 1,
		Parent = window.Root,
	})

	-- Floating Drop Shadow behind the capsule
	local shadow = util.AddDockShadow(container, 14)
	shadow.ZIndex = 0

	-- Raised 3D Glass Capsule Surface
	local glassBar = util.Create("Frame", {
		Name = "GlassCapsule",
		AutomaticSize = Enum.AutomaticSize.X,
		Size = UDim2.new(0, 0, 1, 0),
		BackgroundTransparency = theme:Get("GlassTransparency"),
		BorderSizePixel = 0,
		ZIndex = 2,
		Parent = container,
	})
	util.AddCorner(glassBar, 14)
	util.AddPadding(glassBar, 7, 9, 7, 9)

	local barBevel = util.AddGlassBevel(glassBar, {
		TopColor = theme:Get("SurfaceTop"),
		BottomColor = theme:Get("SurfaceBottom"),
		LightColor = theme:Get("BorderSubtle"),
		State = "raised",
		Thickness = 1.3,
		SkipInnerStrips = true, -- keep UIListLayout purely on the 4 icon buttons
	})

	util.Create("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 8),
		Parent = glassBar,
	})

	theme:OnChanged(function(_, pal)
		barBevel:SetGradient(pal.SurfaceTop, pal.SurfaceBottom)
		barBevel:SetState("raised", pal.BorderSubtle)
	end)

	local function createIconButton(order, id, iconName, isDanger, onClick)
		local btn = util.Create("TextButton", {
			Name = "Btn_" .. id,
			LayoutOrder = order,
			AutoButtonColor = false,
			Size = UDim2.fromOffset(36, 36),
			BackgroundTransparency = isDanger and 0.10 or 0.14,
			Text = "",
			ClipsDescendants = true,
			ZIndex = 3,
			Parent = glassBar,
		})
		util.AddCorner(btn, 9)

		local btnBevel = util.AddGlassBevel(btn, {
			TopColor = isDanger and CRIMSON_TOP or theme:Get("CardTop"),
			BottomColor = isDanger and CRIMSON_BOTTOM or theme:Get("CardBottom"),
			LightColor = isDanger and theme:Get("Danger") or theme:Get("BorderSubtle"),
			State = "raised",
			Thickness = 1.15,
			ZIndex = 6,
		})

		local iconColor = isDanger and theme:Get("Danger") or theme:Get("TextPrimary")
		local iconObj = icons:Create(btn, iconName, 17, iconColor)
		iconObj.AnchorPoint = Vector2.new(0.5, 0.5)
		iconObj.Position = UDim2.new(0.5, 0, 0.5, 0)
		iconObj.ZIndex = 4

		local meta = { Button = btn, Bevel = btnBevel, Icon = iconObj, IsDanger = isDanger, Active = false }
		self._buttonMeta[id] = meta

		signals:Connect(btn.MouseEnter, function()
			if not meta.Active then
				btnBevel:SetGradient(isDanger and CRIMSON_HOVER_TOP or theme:Get("SurfaceHover"), isDanger and CRIMSON_BOTTOM or theme:Get("CardBottom"))
				anim:Tween(btn, { BackgroundTransparency = 0.04 }, "Hover")
				if not isDanger then
					icons:SetColor(iconObj, theme:Get("AccentSoft"), anim)
				end
			end
		end)

		signals:Connect(btn.MouseLeave, function()
			if not meta.Active then
				btnBevel:SetGradient(isDanger and CRIMSON_TOP or theme:Get("CardTop"), isDanger and CRIMSON_BOTTOM or theme:Get("CardBottom"))
				btnBevel:SetState("raised", isDanger and theme:Get("Danger") or theme:Get("BorderSubtle"))
				anim:Tween(btn, { BackgroundTransparency = isDanger and 0.10 or 0.14 }, "Hover")
				icons:SetColor(iconObj, isDanger and theme:Get("Danger") or theme:Get("TextPrimary"), anim)
			end
		end)

		signals:Connect(btn.MouseButton1Down, function()
			if not meta.Active then
				btnBevel:SetState("pressed", isDanger and theme:Get("Danger") or theme:Get("AccentSoft"))
			end
		end)

		signals:Connect(btn.MouseButton1Up, function()
			if not meta.Active then
				btnBevel:SetState("raised", isDanger and theme:Get("Danger") or theme:Get("BorderSubtle"))
			end
		end)

		signals:Connect(btn.MouseButton1Click, function()
			if window.Sound then
				window.Sound:Play("Click")
			end
			if type(onClick) == "function" then
				onClick()
			end
		end)

		theme:OnChanged(function(_, pal)
			if meta.Active then
				btnBevel:SetGradient(pal.AccentTop, pal.AccentBottom)
				btnBevel:SetState("pressed", pal.AccentSoft)
				icons:SetColor(iconObj, pal.TextOnAccent, anim)
			else
				btnBevel:SetGradient(isDanger and CRIMSON_TOP or pal.CardTop, isDanger and CRIMSON_BOTTOM or pal.CardBottom)
				btnBevel:SetState("raised", isDanger and pal.Danger or pal.BorderSubtle)
				icons:SetColor(iconObj, isDanger and pal.Danger or pal.TextPrimary, anim)
			end
		end)

		self.Buttons[id] = btn
		return btn
	end

	createIconButton(1, "Settings", "settings", false, callbacks.OnSettings)
	createIconButton(2, "Theme", "palette", false, callbacks.OnTheme)
	createIconButton(3, "Search", "search", false, callbacks.OnSearch)
	createIconButton(4, "Hide", "eye-off", true, callbacks.OnHide)

	self.Container = container
	self.GlassBar = glassBar
	return self
end

function BottomBar:SetActive(id, isActive)
	local meta = self._buttonMeta[id]
	if not meta or meta.IsDanger then
		return
	end
	meta.Active = isActive == true
	local theme = self.Window.Theme
	local anim = self.Window.Animator
	local icons = self.Window.Icons

	if meta.Active then
		-- Active button sinks in (inverted pressed 3D glass bevel!)
		meta.Bevel:SetGradient(theme:Get("AccentTop"), theme:Get("AccentBottom"))
		meta.Bevel:SetState("pressed", theme:Get("AccentSoft"))
		anim:Tween(meta.Button, { BackgroundTransparency = 0.04 }, "Hover")
		icons:SetColor(meta.Icon, theme:Get("TextOnAccent"), anim)
	else
		meta.Bevel:SetGradient(theme:Get("CardTop"), theme:Get("CardBottom"))
		meta.Bevel:SetState("raised", theme:Get("BorderSubtle"))
		anim:Tween(meta.Button, { BackgroundTransparency = 0.14 }, "Hover")
		icons:SetColor(meta.Icon, theme:Get("TextPrimary"), anim)
	end
end

return BottomBar
end

-- ============================================================
-- MODULE: Layout/MobileToggle
-- ============================================================
__KUROO_MODULES["Layout/MobileToggle"] = function()
-- KurooUI V3 | Layout/MobileToggle.lua
-- Draggable floating icon button for Mobile (and PC when UI is hidden)

local MobileToggle = {}
MobileToggle.__index = MobileToggle

function MobileToggle.new(window, config)
	config = config or {}
	local util = window.Utility
	local theme = window.Theme
	local anim = window.Animator
	local icons = window.Icons
	local signals = window.Signals

	local self = setmetatable({
		Window = window,
		Enabled = config.Enabled ~= false,
	}, MobileToggle)

	local btn = util.Create("Frame", {
		Name = "FloatingToggle",
		Size = UDim2.fromOffset(44, 44),
		Position = UDim2.new(0, 16, 0, 56),
		BackgroundColor3 = theme:Get("SurfacePrimary"),
		BackgroundTransparency = 0.10,
		Visible = false, -- shown automatically when UI is hidden
		ZIndex = 50,
		Parent = window.ScreenGui,
	})
	util.AddCorner(btn, 12)
	local stroke = util.AddStroke(btn, theme:Get("Accent"), 1.5, 0.35)
	util.AddGlassSheen(btn, 135)

	local iconObj = icons:Create(btn, config.Icon or "menu", 20, theme:Get("AccentSoft"))
	iconObj.AnchorPoint = Vector2.new(0.5, 0.5)
	iconObj.Position = UDim2.new(0.5, 0, 0.5, 0)
	iconObj.ZIndex = 51

	theme:Bind(btn, "BackgroundColor3", "SurfacePrimary")
	theme:Bind(stroke, "Color", "Accent")
	theme:OnChanged(function(_, pal)
		icons:SetColor(iconObj, pal.AccentSoft, anim)
	end)

	util.MakeDraggable(btn, btn, signals, function()
		window:Toggle()
	end)

	self.Button = btn
	return self
end

function MobileToggle:SetVisible(isVisible)
	if not self.Enabled then
		self.Button.Visible = false
		return
	end
	self.Button.Visible = isVisible
end

return MobileToggle
end

-- ============================================================
-- MODULE: Layout/Window
-- ============================================================
__KUROO_MODULES["Layout/Window"] = function()
-- KurooUI V3 | Layout/Window.lua
-- Tri-Dock Master Shell: Left Dock (Tabs) + Bottom Utility Bar + Right Panel (Section Bar + Content)
-- Center of screen remains 100% open & unobstructed for gameplay on PC & Mobile

local Window = {}
Window.__index = Window

function Window.new(deps, config)
	config = config or {}
	local Signals = deps.Signals
	local Utility = deps.Utility
	local Animator = deps.Animator
	local Theme = deps.Theme
	local Icons = deps.Icons
	local TabModule = deps.Tab
	local SectionModule = deps.Section
	local BottomBarModule = deps.BottomBar
	local MobileToggleModule = deps.MobileToggle

	local signals = Signals.new()
	local animator = Animator.new(Utility.Services.TweenService)
	local theme = Theme.new(config.Theme or "Kuroo Red", animator)
	local premiumTheme = Theme.CreatePremiumTheme()
	local specialTheme = Theme.CreateSpecialTheme()
	local icons = Icons.new(Utility, config.IconPack or "lucide")

	local self = setmetatable({
		Title = config.Title or "KurooUI",
		Subtitle = config.Subtitle or "v3.0",
		ToggleKey = config.ToggleKey or Enum.KeyCode.K,
		ShowFloatingOnPC = (type(config.MobileButton) == "table" and config.MobileButton.ShowOnPC == true) or false,
		ConfigFolder = config.ConfigFolder or "KurooUI_V3_Configs",
		Signals = signals,
		Utility = Utility,
		Animator = animator,
		Theme = theme,
		PremiumTheme = premiumTheme,
		SpecialTheme = specialTheme,
		Icons = icons,
		_TabModule = TabModule,
		_SectionModule = SectionModule,
		_Components = deps.Components or {},
		Tabs = {},
		Flags = {},
		FlagControls = {},
		Elements = {},
		ActiveTab = nil,
		Visible = true,
		_animating = false,
		_settingsOpen = false,
	}, Window)

	-- Clean up any previous KurooUI_V3 instance in the same parent
	local parent = Utility.GetSafeParent()
	local existing = parent:FindFirstChild("KurooUI_V3")
	if existing then
		existing:Destroy()
	end

	local screenGui = Utility.Create("ScreenGui", {
		Name = "KurooUI_V3",
		IgnoreGuiInset = false,
		ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets,
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		DisplayOrder = 999999,
		Parent = parent,
	})
	signals:TrackInstance(screenGui)
	self.ScreenGui = screenGui

	-- Subtle Glass UI SFX Manager
	if deps.Sound then
		self.Sound = deps.Sound.new(screenGui, signals, config.SoundEnabled ~= false)
	end
	self.MatrixEnabled = config.MatrixEnabled ~= false
	self.WatermarkEnabled = config.Watermark ~= false
	self.AutoHideGameUI = config.AutoHideGameUI ~= false
	self._autoHideSuppressed = false
	self._gameUiHidden = false
	self._exemptGuis = {} -- [Instance or string] = true
	self._savedCoreGui = nil
	self._savedMapGuis = {} -- [ScreenGui] = origEnabled
	self._mapGuiPropConns = {} -- [ScreenGui] = RBXScriptConnection
	self._mapGuiAddedConn = nil
	self.BgOpacity = math.clamp(tonumber(config.Opacity) or 0.92, 0.20, 1.00)
	self._transitionGen = 0

	-- Adaptive UIScale for Mobile & high/low DPI screens
	local uiScale = Utility.Create("UIScale", {
		Name = "AdaptiveScale",
		Scale = 1,
		Parent = screenGui,
	})
	self.UIScale = uiScale

	-- Transparent full-screen container (pass-through center)
	local root = Utility.Create("Frame", {
		Name = "TriDockRoot",
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		Parent = screenGui,
	})
	self.Root = root

	-- ============================================================
	-- 1. LEFT DOCK (Raised 3D Embossed Crimson-to-Dark Glass Frame)
	-- ============================================================
	local leftDock = Utility.Create("Frame", {
		Name = "LeftDock",
		Size = UDim2.new(0, 192, 1, -26),
		Position = UDim2.new(0, 16, 0, 12),
		BackgroundTransparency = theme:Get("GlassTransparency"),
		BorderSizePixel = 0,
		ClipsDescendants = false,
		ZIndex = 2,
		Parent = root,
	})
	Utility.AddCorner(leftDock, 14)
	Utility.AddDockShadow(leftDock, 14)
	local leftBevel = Utility.AddGlassBevel(leftDock, {
		TopColor = theme:Get("SurfaceTop"),
		BottomColor = theme:Get("SurfaceBottom"),
		LightColor = theme:Get("BorderSubtle"),
		State = "raised",
		Thickness = 1.35,
		ZIndex = 10,
	})
	self.LeftBevel = leftBevel
	if deps.CMatrix then
		self.LeftMatrix = deps.CMatrix.new(leftDock, 14, theme:Get("MatrixNeon") or theme:Get("AccentSoft"), signals, self, 14)
		self.LeftMatrix:SetEnabled(self.MatrixEnabled)
	end
	theme:OnChanged(function(_, pal)
		leftBevel:SetGradient(pal.SurfaceTop, pal.SurfaceBottom)
		leftBevel:SetState("raised", pal.BorderSubtle)
		if self.LeftMatrix then
			self.LeftMatrix:SetColor(pal.MatrixNeon or pal.AccentSoft, animator)
		end
	end)
	self.LeftDock = leftDock

	-- Left Dock Header: Clean customizable hub title (no version/year capsule so users can name their own hub freely)
	local header = Utility.Create("Frame", {
		Name = "Header",
		Size = UDim2.new(1, 0, 0, 50),
		BackgroundTransparency = 1,
		ZIndex = 3,
		Parent = leftDock,
	})
	Utility.AddPadding(header, 0, 14, 0, 14)

	local headerTitle = Utility.Create("TextLabel", {
		Name = "Title",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 1, 0),
		Text = self.Title,
		Font = Enum.Font.SpecialElite,
		TextSize = 18,
		TextColor3 = theme:Get("TextPrimary"),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 4,
		Parent = header,
	})
	theme:Bind(headerTitle, "TextColor3", "TextPrimary")
	self.HeaderTitle = headerTitle

	-- Glowing hairline divider under header
	local headerDiv = Utility.Create("Frame", {
		Name = "Divider",
		Size = UDim2.new(1, -24, 0, 1),
		Position = UDim2.new(0, 12, 0, 50),
		BackgroundColor3 = theme:Get("BorderSubtle"),
		BackgroundTransparency = 0.84,
		BorderSizePixel = 0,
		ZIndex = 3,
		Parent = leftDock,
	})
	theme:Bind(headerDiv, "BackgroundColor3", "BorderSubtle")

	-- Scrollable Tab List (PC drag + wheel & Mobile touch swipe; reserves 60px bottom for User Profile footer)
	local tabScroll = Utility.Create("ScrollingFrame", {
		Name = "TabList",
		Size = UDim2.new(1, 0, 1, -116),
		Position = UDim2.new(0, 0, 0, 54),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 2,
		ScrollBarImageColor3 = theme:Get("Accent"),
		ScrollBarImageTransparency = 0.45,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.None,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		ElasticBehavior = Enum.ElasticBehavior.WhenScrollable,
		ZIndex = 3,
		Parent = leftDock,
	})
	Utility.AddPadding(tabScroll, 6, 8, 8, 8)
	local tabLayout = Utility.Create("UIListLayout", {
		FillDirection = Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 5),
		Parent = tabScroll,
	})

	-- Helper to build clean LeftDock category divider headers (NORMAL, PREMIUM, SPECIAL)
	local function createTabGroupDivider(name, order, labelText, lineColor, textColor, bindToTheme, heightPx, yOff)
		local wrap = Utility.Create("Frame", {
			Name = name,
			LayoutOrder = order,
			Size = UDim2.new(1, 0, 0, heightPx or 26),
			BackgroundTransparency = 1,
			Visible = false,
			ZIndex = 4,
			Parent = tabScroll,
		})

		local lineL = Utility.Create("Frame", {
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 2, 0.5, yOff or 3),
			Size = UDim2.new(0.5, -36, 0, 1),
			BackgroundColor3 = lineColor,
			BackgroundTransparency = bindToTheme and 0.45 or 0.22,
			BorderSizePixel = 0,
			ZIndex = 4,
			Parent = wrap,
		})
		Utility.Create("UIGradient", {
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(1, 0.15),
			}),
			Parent = lineL,
		})

		local heading = Utility.Create("TextLabel", {
			Name = "Heading",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, 0, 0.5, yOff or 3),
			AutomaticSize = Enum.AutomaticSize.X,
			Size = UDim2.new(0, 0, 0, 14),
			BackgroundTransparency = 1,
			Text = labelText,
			Font = Enum.Font.SpecialElite,
			TextSize = 10,
			TextColor3 = textColor,
			TextXAlignment = Enum.TextXAlignment.Center,
			ZIndex = 5,
			Parent = wrap,
		})

		local lineR = Utility.Create("Frame", {
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -2, 0.5, yOff or 3),
			Size = UDim2.new(0.5, -36, 0, 1),
			BackgroundColor3 = lineColor,
			BackgroundTransparency = bindToTheme and 0.45 or 0.22,
			BorderSizePixel = 0,
			ZIndex = 4,
			Parent = wrap,
		})
		Utility.Create("UIGradient", {
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.15),
				NumberSequenceKeypoint.new(1, 1),
			}),
			Parent = lineR,
		})

		if bindToTheme then
			theme:Bind(lineL, "BackgroundColor3", "BorderSubtle")
			theme:Bind(lineR, "BackgroundColor3", "BorderSubtle")
			theme:Bind(heading, "TextColor3", "TextSecondary")
		end

		return wrap
	end

	-- 3 Categorized Tab Groups: NORMAL (0 / 1..9999), PREMIUM (10000 / 10001..19999), SPECIAL (20000 / 20001+)
	self.NormalDivider = createTabGroupDivider("NormalSectionDivider", 0, "NORMAL", theme:Get("BorderSubtle"), theme:Get("TextSecondary"), true, 20, 0)
	self.PremiumDivider = createTabGroupDivider("PremiumSectionDivider", 10000, "PREMIUM", Color3.fromHex("#A855F7"), Color3.fromHex("#E9D5FF"), false, 26, 3)
	self.SpecialDivider = createTabGroupDivider("SpecialSectionDivider", 20000, "SPECIAL", Color3.fromHex("#FACC15"), Color3.fromHex("#FEF08A"), false, 26, 3)

	self._normalTabCount = 0
	self._premiumTabCount = 0
	self._specialTabCount = 0

	local function updateTabCanvas()
		local sc = (uiScale and uiScale.Scale > 0) and uiScale.Scale or 1
		tabScroll.CanvasSize = UDim2.fromOffset(0, math.ceil(tabLayout.AbsoluteContentSize.Y / sc) + 18)
	end
	signals:Connect(tabLayout:GetPropertyChangedSignal("AbsoluteContentSize"), updateTabCanvas)
	task.defer(updateTabCanvas)
	theme:Bind(tabScroll, "ScrollBarImageColor3", "Accent")
	self.TabListScroll = tabScroll
	self.TabDragScroll = Utility.EnableDragScroll(tabScroll, "Y", signals)
	self._updateTabCanvas = updateTabCanvas

	-- ============================================================
	-- 1B. LEFT DOCK USER PROFILE FOOTER (Player Avatar + Display Name)
	-- ============================================================
	local userFooter = Utility.Create("Frame", {
		Name = "UserProfileFooter",
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 0, 1, 0),
		Size = UDim2.new(1, 0, 0, 60),
		BackgroundTransparency = 1,
		ZIndex = 4,
		Parent = leftDock,
	})

	local footerDiv = Utility.Create("Frame", {
		Name = "FooterDivider",
		Size = UDim2.new(1, -24, 0, 1),
		Position = UDim2.new(0, 12, 0, 0),
		BackgroundColor3 = theme:Get("BorderSubtle"),
		BackgroundTransparency = 0.84,
		BorderSizePixel = 0,
		ZIndex = 4,
		Parent = userFooter,
	})
	theme:Bind(footerDiv, "BackgroundColor3", "BorderSubtle")

	local userCard = Utility.Create("Frame", {
		Name = "UserCard",
		Position = UDim2.new(0, 8, 0, 8),
		Size = UDim2.new(1, -16, 1, -16),
		BackgroundTransparency = theme:Get("CardTransparency"),
		ClipsDescendants = true,
		ZIndex = 4,
		Parent = userFooter,
	})
	Utility.AddCorner(userCard, 10)
	Utility.AddPadding(userCard, 0, 8, 0, 7)

	local userBevel = Utility.AddGlassBevel(userCard, {
		TopColor = theme:Get("CardTop"),
		BottomColor = theme:Get("CardBottom"),
		LightColor = theme:Get("BorderSubtle"),
		State = "raised",
		Thickness = 1.1,
		SkipInnerStrips = true,
	})

	local lp = Utility.Services.Players.LocalPlayer
	local displayName = (lp and lp.DisplayName) or "Player"
	local userName = (lp and lp.Name) or "User"
	local userId = (lp and lp.UserId) or 0

	local avatarWrap = Utility.Create("Frame", {
		Name = "AvatarWrap",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 0, 0.5, 0),
		Size = UDim2.fromOffset(32, 32),
		BackgroundColor3 = theme:Get("SurfacePrimary"),
		BackgroundTransparency = 0.15,
		ZIndex = 5,
		Parent = userCard,
	})
	Utility.AddCorner(avatarWrap, 99)
	local avatarStroke = Utility.AddStroke(avatarWrap, theme:Get("AccentSoft"), 1.25, 0.25)
	theme:Bind(avatarWrap, "BackgroundColor3", "SurfacePrimary")
	theme:Bind(avatarStroke, "Color", "AccentSoft")

	local avatarImg = Utility.Create("ImageLabel", {
		Name = "Avatar",
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		Image = (userId > 0) and ("rbxthumb://type=AvatarHeadShot&id=" .. tostring(userId) .. "&w=100&h=100") or "",
		ScaleType = Enum.ScaleType.Crop,
		ZIndex = 5,
		Parent = avatarWrap,
	})
	Utility.AddCorner(avatarImg, 99)

	-- Async verified headshot fetch fallback
	if userId > 0 then
		task.spawn(function()
			local ok, thumb = pcall(function()
				return Utility.Services.Players:GetUserThumbnailAsync(
					userId,
					Enum.ThumbnailType.HeadShot,
					Enum.ThumbnailSize.Size100x100
				)
			end)
			if ok and thumb and #thumb > 0 and avatarImg and avatarImg.Parent then
				avatarImg.Image = thumb
			end
		end)
	end

	-- Online status dot
	local onlineDot = Utility.Create("Frame", {
		Name = "OnlineDot",
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, 1, 1, 1),
		Size = UDim2.fromOffset(8, 8),
		BackgroundColor3 = theme:Get("Success"),
		BorderSizePixel = 0,
		ZIndex = 7,
		Parent = avatarWrap,
	})
	Utility.AddCorner(onlineDot, 99)
	Utility.AddStroke(onlineDot, Color3.fromRGB(10, 8, 12), 1.4, 0)

	local userTextWrap = Utility.Create("Frame", {
		Name = "UserText",
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 40, 0, 0),
		Size = UDim2.new(1, -40, 1, 0),
		ZIndex = 5,
		Parent = userCard,
	})

	local displayLbl = Utility.Create("TextLabel", {
		Name = "DisplayName",
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 0, 0, 6),
		Size = UDim2.new(1, 0, 0, 16),
		Text = displayName,
		Font = Enum.Font.SpecialElite,
		TextSize = 12,
		TextColor3 = theme:Get("TextPrimary"),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 5,
		Parent = userTextWrap,
	})

	local handleLbl = Utility.Create("TextLabel", {
		Name = "Username",
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 0, 0, 22),
		Size = UDim2.new(1, 0, 0, 14),
		Text = "@" .. userName,
		Font = Enum.Font.SpecialElite,
		TextSize = 10,
		TextColor3 = theme:Get("TextSecondary"),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 5,
		Parent = userTextWrap,
	})

	theme:Bind(displayLbl, "TextColor3", "TextPrimary")
	theme:Bind(handleLbl, "TextColor3", "TextSecondary")
	theme:OnChanged(function(_, pal)
		userBevel:SetGradient(pal.CardTop, pal.CardBottom)
		userBevel:SetState("raised", pal.BorderSubtle)
	end)
	self.UserFooter = userFooter

	-- ============================================================
	-- 2. RIGHT PANEL (Raised 3D Embossed Crimson-to-Dark Glass Frame)
	-- ============================================================
	local rightPanel = Utility.Create("Frame", {
		Name = "RightPanel",
		AnchorPoint = Vector2.new(1, 0),
		Size = UDim2.new(0, 344, 1, -26),
		Position = UDim2.new(1, -16, 0, 12),
		BackgroundTransparency = theme:Get("GlassTransparency"),
		BorderSizePixel = 0,
		ClipsDescendants = false,
		ZIndex = 2,
		Parent = root,
	})
	Utility.AddCorner(rightPanel, 14)
	Utility.AddDockShadow(rightPanel, 14)
	local rightBevel = Utility.AddGlassBevel(rightPanel, {
		TopColor = theme:Get("SurfaceTop"),
		BottomColor = theme:Get("SurfaceBottom"),
		LightColor = theme:Get("BorderSubtle"),
		State = "raised",
		Thickness = 1.35,
		ZIndex = 10,
	})
	self.RightBevel = rightBevel

	-- Dense Neon CMatrix Background Layer inside Right Panel (follows theme, turns Neon Purple on Premium Tab!)
	if deps.CMatrix then
		self.RightMatrix = deps.CMatrix.new(rightPanel, 24, theme:Get("MatrixNeon") or theme:Get("AccentSoft"), signals, self, 14)
		self.RightMatrix:SetEnabled(self.MatrixEnabled)
	end

	-- Special Purple Glass Left-to-Right Shimmer Layer inside Right Panel (active ONLY on Premium Tab!)
	local rightShimmerWrap = Utility.Create("Frame", {
		Name = "PremiumRightShimmer",
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		Visible = false,
		ZIndex = 2,
		Parent = rightPanel,
	})
	Utility.AddCorner(rightShimmerWrap, 14)

	local rightShimmerBar = Utility.Create("Frame", {
		Name = "ShimmerSweep",
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundColor3 = Color3.fromHex("#F0ABFC"),
		BackgroundTransparency = 0.12,
		BorderSizePixel = 0,
		ZIndex = 2,
		Parent = rightShimmerWrap,
	})
	Utility.AddCorner(rightShimmerBar, 14)

	local rightShimmerGrad = Utility.Create("UIGradient", {
		Rotation = -20,
		Offset = Vector2.new(-1.35, 0),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0.00, 1.00),
			NumberSequenceKeypoint.new(0.32, 1.00),
			NumberSequenceKeypoint.new(0.46, 0.80),
			NumberSequenceKeypoint.new(0.50, 0.56),
			NumberSequenceKeypoint.new(0.54, 0.80),
			NumberSequenceKeypoint.new(0.68, 1.00),
			NumberSequenceKeypoint.new(1.00, 1.00),
		}),
		Parent = rightShimmerBar,
	})
	self.RightShimmerWrap = rightShimmerWrap
	self.RightShimmerBar = rightShimmerBar

	local rShimElapsed = 0
	local rShimAccum = 0
	signals:Connect(Utility.Services.RunService.Heartbeat, function(dt)
		if not rightShimmerWrap.Visible or not self.Visible then
			return
		end
		if self:IsMobile() then
			rShimAccum = rShimAccum + dt
			if rShimAccum < 0.036 then
				return
			end
			dt = rShimAccum
			rShimAccum = 0
		end
		rShimElapsed = (rShimElapsed + dt) % 2.90
		if rShimElapsed <= 1.70 then
			local p = rShimElapsed / 1.70
			local eased = p < 0.5 and (2 * p * p) or (1 - ((-2 * p + 2) ^ 2) / 2)
			rightShimmerGrad.Offset = Vector2.new(-1.35 + (2.70 * eased), 0)
		else
			rightShimmerGrad.Offset = Vector2.new(1.35, 0)
		end
	end)

	theme:OnChanged(function()
		self:_updateRightPanelStyle()
	end)
	self.RightPanel = rightPanel

	-- Top Section Bar ("tombol section" — horizontal scrollable pill buttons)
	local sectionBarWrap = Utility.Create("Frame", {
		Name = "SectionBarWrap",
		Size = UDim2.new(1, 0, 0, 50),
		BackgroundTransparency = 1,
		ZIndex = 3,
		Parent = rightPanel,
	})
	self.SectionBarWrap = sectionBarWrap

	local sectionScroll = Utility.Create("ScrollingFrame", {
		Name = "SectionBar",
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 2,
		ScrollBarImageColor3 = theme:Get("AccentSoft"),
		ScrollBarImageTransparency = 0.45,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.None,
		ScrollingDirection = Enum.ScrollingDirection.X,
		ElasticBehavior = Enum.ElasticBehavior.WhenScrollable,
		Parent = sectionBarWrap,
	})
	Utility.AddPadding(sectionScroll, 9, 12, 9, 12)
	local sectionLayout = Utility.Create("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 7),
		Parent = sectionScroll,
	})
	local function updateSectionCanvas()
		local sc = (uiScale and uiScale.Scale > 0) and uiScale.Scale or 1
		sectionScroll.CanvasSize = UDim2.fromOffset(math.ceil(sectionLayout.AbsoluteContentSize.X / sc) + 24, 0)
	end
	signals:Connect(sectionLayout:GetPropertyChangedSignal("AbsoluteContentSize"), updateSectionCanvas)
	task.defer(updateSectionCanvas)
	theme:Bind(sectionScroll, "ScrollBarImageColor3", "AccentSoft")
	self.SectionBarScroll = sectionScroll
	self.SectionDragScroll = Utility.EnableDragScroll(sectionScroll, "X", signals)
	self._updateSectionCanvas = updateSectionCanvas

	-- Divider between Section Bar and Section Content
	local rightDiv = Utility.Create("Frame", {
		Name = "Divider",
		Size = UDim2.new(1, -24, 0, 1),
		Position = UDim2.new(0, 12, 0, 50),
		BackgroundColor3 = theme:Get("BorderSubtle"),
		BackgroundTransparency = 0.84,
		BorderSizePixel = 0,
		Parent = rightPanel,
	})
	theme:Bind(rightDiv, "BackgroundColor3", "BorderSubtle")

	-- Main Content Holder ("Isi dari section")
	local contentHolder = Utility.Create("Frame", {
		Name = "ContentHolder",
		Size = UDim2.new(1, 0, 1, -51),
		Position = UDim2.new(0, 0, 0, 51),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		ZIndex = 3,
		Parent = rightPanel,
	})
	self.ContentHolder = contentHolder

	-- ============================================================
	-- 3. BOTTOM UTILITY BAR (Icon-Only: Settings, Theme, Search, Hide [Red])
	-- ============================================================
	self.BottomBar = BottomBarModule.new(self, {
		OnSettings = function()
			if self.SettingsPanel then
				self.SettingsPanel:Toggle()
			end
		end,
		OnTheme = function()
			local nextTheme = theme:CycleTheme()
			if self.Notifications then
				self.Notifications:Notify({
					Title = "Theme Switched",
					Content = "Tema aktif sekarang: " .. nextTheme,
					Duration = 2.5,
					Type = "Info",
				})
			end
		end,
		OnSearch = function()
			if self.SearchPanel then
				self.SearchPanel:Toggle()
			end
		end,
		OnHide = function()
			self:SetVisible(false, true)
		end,
	})

	-- Special New Year 2027 FX (Top Snow Drift Caps + Snowfall + Fireworks + Gold Shimmer)
	if deps.NewYearFX then
		self.NewYearFX = deps.NewYearFX.new(self)
	end

	local function syncSpecialTheme(pal)
		local isNY = pal and pal.IsNewYear2027 == true
		if self.LeftMatrix then
			self.LeftMatrix:SetGlyphMode(isNY and "newyear2027" or "default")
		end
		if self.NewYearFX then
			self.NewYearFX:SetActive(isNY)
		end
		self:_updateRightPanelStyle()
	end

	syncSpecialTheme(theme.Palette)
	theme:OnChanged(function(_, pal)
		syncSpecialTheme(pal)
	end)

	-- Systems (Notifications, Watermark, ConfigManager, SearchPanel, SettingsPanel)
	if deps.Systems then
		if deps.Systems.Notification then
			self.Notifications = deps.Systems.Notification.new(self)
		end
		if deps.Systems.Watermark then
			self.Watermark = deps.Systems.Watermark.new(self)
		end
		if deps.Systems.ConfigManager then
			self.ConfigManager = deps.Systems.ConfigManager.new(self)
		end
		if deps.Systems.SearchPanel then
			self.SearchPanel = deps.Systems.SearchPanel.new(self)
		end
		if deps.Systems.SettingsPanel then
			self.SettingsPanel = deps.Systems.SettingsPanel.new(self)
		end
	end

	-- ============================================================
	-- 4. MOBILE FLOATING TOGGLE + PC KEYBIND
	-- ============================================================
	self.MobileToggle = MobileToggleModule.new(self, config.MobileButton)

	local uis = Utility.Services.UserInputService
	signals:Connect(uis.InputBegan, function(input, gameProcessed)
		if gameProcessed or self:IsMobile() then
			return
		end
		if input.UserInputType ~= Enum.UserInputType.Keyboard then
			return
		end
		-- Jangan buka/tutup UI saat user sedang mengetik di Chat atau TextBox mana pun
		if uis:GetFocusedTextBox() ~= nil then
			return
		end
		-- Jangan toggle saat sedang rebind tombol ToggleKey atau Keybind komponen
		if (self.SettingsPanel and self.SettingsPanel._listeningKey) or os.clock() < (self._rebindSuppressUntil or 0) then
			return
		end
		for _, meta in ipairs(self.Elements) do
			if meta.Type == "Keybind" and meta.Object and meta.Object.Listening then
				return
			end
		end
		if self.ToggleKey and input.KeyCode == self.ToggleKey then
			self:Toggle()
		end
	end)

	-- ============================================================
	-- 5. RESPONSIVE PC / MOBILE LAYOUT ADAPTER (with Safe Area & Gap Centering)
	-- ============================================================
	self._layoutMetrics = {
		marginX = 16,
		marginTop = 14,
		marginBottom = 14,
		leftWidth = 184,
		rightWidth = 336,
		gapCenterX = 0,
		gapWidth = 310,
	}

	local function applyResponsiveLayout()
		local cam = workspace.CurrentCamera
		local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
		local isCompact = vp.X <= 960 or vp.Y <= 520

		-- Smoothly scale UI down on compact mobile screens so cards, sliders & toasts fit comfortably
		local scale = 1
		if isCompact then
			scale = math.clamp(math.min(vp.X / 1000, vp.Y / 500), 0.72, 0.92)
		end
		uiScale.Scale = scale

		-- Effective logical screen dimensions after UIScale & SafeInsets
		local guiSize = screenGui.AbsoluteSize
		local effW = (guiSize.X > 0 and guiSize.X or vp.X) / scale
		local effH = (guiSize.Y > 0 and guiSize.Y or vp.Y) / scale

		local mX = isCompact and 10 or 16
		local mTop = isCompact and 8 or 12
		local mBot = isCompact and 8 or 14
		local lW = isCompact and math.clamp(math.floor(effW * 0.21), 150, 180) or 192
		local rW = isCompact and math.clamp(math.floor(effW * 0.35), 260, 315) or 344

		-- Exact bounds of the open gameplay gap between LeftDock and RightPanel
		local leftEdge = mX + lW
		local rightEdge = effW - mX - rW
		local gapW = math.max(180, rightEdge - leftEdge - 16)

		-- Keep BottomBar dead-center (0.5) whenever it fits cleanly in the open gap; only nudge on very narrow screens
		local barHalfW = 90
		local centerX = effW * 0.5
		local clampedBarX = math.clamp(centerX, leftEdge + barHalfW + 8, math.max(leftEdge + barHalfW + 8, rightEdge - barHalfW - 8))
		local useTrueCenterForBar = (not isCompact) or (math.abs(clampedBarX - centerX) <= 2)

		local bottomPos = useTrueCenterForBar
			and UDim2.new(0.5, 0, 1, -mBot)
			or UDim2.new(0, math.floor(clampedBarX), 1, -mBot)
		local bottomHiddenPos = useTrueCenterForBar
			and UDim2.new(0.5, 0, 1, 70)
			or UDim2.new(0, math.floor(clampedBarX), 1, 70)

		-- Toast & Watermark centering: dead-center (0.5) on PC; clamped inside open gap on Mobile
		local toastW = math.clamp(math.floor(gapW - 12), 180, 300)
		local toastHalfW = toastW * 0.5
		local clampedToastX = math.clamp(centerX, leftEdge + toastHalfW + 8, math.max(leftEdge + toastHalfW + 8, rightEdge - toastHalfW - 8))
		local useTrueCenterForToast = (not isCompact) or (math.abs(clampedToastX - centerX) <= 2)

		local wmOffset = (self.Watermark and self.Watermark.Enabled and not self.Watermark._userDragged) and 36 or 0
		local wmPos = useTrueCenterForToast
			and UDim2.new(0.5, 0, 0, mTop)
			or UDim2.new(0, math.floor(clampedToastX), 0, mTop)
		local toastPos = useTrueCenterForToast
			and UDim2.new(0.5, 0, 0, mTop + wmOffset)
			or UDim2.new(0, math.floor(clampedToastX), 0, mTop + wmOffset)

		self._layoutMetrics = {
			marginX = mX,
			marginTop = mTop,
			marginBottom = mBot,
			leftWidth = lW,
			rightWidth = rW,
			bottomPos = bottomPos,
			bottomHiddenPos = bottomHiddenPos,
		}

		leftDock.Size = UDim2.new(0, lW, 1, -(mTop + mBot))
		rightPanel.Size = UDim2.new(0, rW, 1, -(mTop + mBot))

		if self.Visible then
			leftDock.Position = UDim2.new(0, mX, 0, mTop)
			rightPanel.Position = UDim2.new(1, -mX, 0, mTop)
			self.BottomBar.Container.Position = bottomPos
		end

		if self.Watermark and self.Watermark.UpdateLayout then
			self.Watermark:UpdateLayout(wmPos)
		end

		if self.Notifications and self.Notifications.UpdateLayout then
			self.Notifications:UpdateLayout(toastPos, toastW)
		end

		self:_syncPlatformVisibility()
		task.defer(function()
			updateTabCanvas()
			updateSectionCanvas()
		end)
	end

	self._applyResponsiveLayout = applyResponsiveLayout
	applyResponsiveLayout()
	self:SetOpacity(self.BgOpacity)
	signals:Connect(screenGui:GetPropertyChangedSignal("AbsoluteSize"), applyResponsiveLayout)
	local cam = workspace.CurrentCamera
	if cam then
		signals:Connect(cam:GetPropertyChangedSignal("ViewportSize"), applyResponsiveLayout)
	end

	-- Entrance animation on creation
	self:PlayOpenAnimation()

	-- Register cleanup so game UI (map HUDs, TouchGui, CoreGui) is ALWAYS restored on Destroy/Unload
	signals:AddCleanup(function()
		self:_restoreGameUI(true)
	end)

	-- Terapkan Auto Hide Game UI awal saat UI pertama kali terbuka
	task.defer(function()
		if self.Visible and self.AutoHideGameUI and self.ScreenGui and self.ScreenGui.Parent then
			self:_syncGameUIHidden()
		end
	end)

	return self
end

function Window:RegisterElement(meta)
	table.insert(self.Elements, meta)
	if meta.Flag and meta.Object then
		self.FlagControls[meta.Flag] = meta.Object
	end
end

function Window:SetTitle(newTitle)
	self.Title = tostring(newTitle or "")
	if self.HeaderTitle then
		self.HeaderTitle.Text = self.Title
	end
	if self.Watermark and self.Watermark.SetTitle then
		self.Watermark:SetTitle(self.Title)
	end
end

function Window:AddTab(config)
	local tab = self._TabModule.new(self, config, self._SectionModule)
	table.insert(self.Tabs, tab)

	if tab.IsPremium then
		self._premiumTabCount = (self._premiumTabCount or 0) + 1
		tab.Button.LayoutOrder = 10000 + self._premiumTabCount
		if self.PremiumDivider then
			self.PremiumDivider.Visible = true
		end
	elseif tab.IsSpecial then
		self._specialTabCount = (self._specialTabCount or 0) + 1
		tab.Button.LayoutOrder = 20000 + self._specialTabCount
		if self.SpecialDivider then
			self.SpecialDivider.Visible = true
		end
	else
		self._normalTabCount = (self._normalTabCount or 0) + 1
		tab.Button.LayoutOrder = self._normalTabCount
		if self.NormalDivider then
			self.NormalDivider.Visible = true
		end
	end

	if self._updateTabCanvas then
		task.defer(self._updateTabCanvas)
	end

	if not self.ActiveTab then
		self:SelectTab(tab, true)
	end

	return tab
end

-- Special callable Premium Tab: Purple Frosted Glass with left-to-right shimmer animation
function Window:Premium(config)
	config = type(config) == "table" and table.clone(config) or { Title = type(config) == "string" and config or "Premium" }
	config.Premium = true
	config.Title = config.Title or "Premium"
	config.Icon = config.Icon or "crown"
	return self:AddTab(config)
end

Window.AddPremiumTab = Window.Premium

-- Special callable Golden Tab: Golden Yellow Frosted Glass with left-to-right shimmer animation
function Window:Special(config)
	config = type(config) == "table" and table.clone(config) or { Title = type(config) == "string" and config or "Special" }
	config.Special = true
	config.Title = config.Title or "Special"
	config.Icon = config.Icon or "star"
	return self:AddTab(config)
end

Window.AddSpecialTab = Window.Special

function Window:SelectTab(tab, instant)
	if not tab then
		return
	end
	-- Close overlays when user clicks any tab
	if self.SettingsPanel and self.SettingsPanel.Open then
		self.SettingsPanel:SetOpen(false)
	end
	if self.SearchPanel and self.SearchPanel.Open then
		self.SearchPanel:SetOpen(false)
	end
	if self.ActiveTab == tab and tab.Active then
		return
	end

	local prevTab = self.ActiveTab
	local prevSec = prevTab and prevTab.ActiveSection

	-- Play glass Tab SFX
	if not instant and prevTab ~= tab and self.Sound then
		self.Sound:Play("Tab")
	end

	local oldOrder = (prevTab and prevTab.Button and prevTab.Button.LayoutOrder) or 1
	local newOrder = (tab.Button and tab.Button.LayoutOrder) or 1
	local enterDir = (newOrder >= oldOrder) and 1 or -1

	-- Update Tab dock visual states immediately (snappy inverted bevel press!)
	for _, t in ipairs(self.Tabs) do
		t:SetVisualState(t == tab, instant)
	end
	self.ActiveTab = tab
	self:_updateRightPanelStyle()

	if instant then
		for _, t in ipairs(self.Tabs) do
			if t ~= tab then
				for _, sec in ipairs(t.Sections) do
					sec.Button.Visible = false
					sec.Content.Visible = false
					sec:ResetCardPositions()
				end
			end
		end
		for _, sec in ipairs(tab.Sections) do
			sec.Button.Visible = true
		end
		local targetSec = tab.ActiveSection or tab.Sections[1]
		if targetSec then
			tab:SelectSection(targetSec, true, true)
		end
		if self.SectionBarScroll then
			self.SectionBarScroll.CanvasPosition = Vector2.new(0, 0)
		end
		if self._updateSectionCanvas then
			task.defer(self._updateSectionCanvas)
		end
		return
	end

	-- Bump generation so rapid tab clicking never glitches
	self._transitionGen = (self._transitionGen or 0) + 1
	local myGen = self._transitionGen

	-- Swap Section Bar buttons with crisp directional slide animation!
	for _, t in ipairs(self.Tabs) do
		if t ~= tab then
			for _, sec in ipairs(t.Sections) do
				sec.Button.Visible = false
				if sec ~= prevSec then
					sec._animGen += 1
					sec.Content.Visible = false
					sec:ResetCardPositions()
				end
			end
		end
	end

	for _, sec in ipairs(tab.Sections) do
		sec.Button.Visible = true
	end
	local targetSec = tab.ActiveSection or tab.Sections[1]
	if targetSec then
		for _, sec in ipairs(tab.Sections) do
			sec:SetButtonVisual(sec == targetSec, false)
		end
		tab.ActiveSection = targetSec
	end

	if self.SectionBarScroll then
		self.SectionBarScroll.CanvasPosition = Vector2.new(0, 0)
		self.SectionBarScroll.Position = UDim2.new(0, enterDir * 16, 0, 0)
		self.Animator:Tween(self.SectionBarScroll, { Position = UDim2.new(0, 0, 0, 0) }, "TabSwitch")
	end
	if self._updateSectionCanvas then
		task.defer(self._updateSectionCanvas)
	end

	-- Staggered Slide-Out of outgoing Tab's active section -> Staggered Slide-In of new Tab's active section!
	if prevSec and prevSec.Content.Visible then
		prevSec:AnimateOut(-enterDir, function()
			if self._transitionGen == myGen and self.ActiveTab == tab and targetSec then
				targetSec:AnimateIn(enterDir)
			end
		end)
	elseif targetSec then
		targetSec:AnimateIn(enterDir)
	end
end

function Window:PlayOpenAnimation()
	local m = self._layoutMetrics
	local anim = self.Animator

	self.Root.Visible = true
	self.LeftDock.Position = UDim2.new(0, -(m.leftWidth + 40), 0, m.marginTop)
	self.RightPanel.Position = UDim2.new(1, m.rightWidth + 40, 0, m.marginTop)
	self.BottomBar.Container.Position = m.bottomHiddenPos or UDim2.new(0.5, 0, 1, 70)

	anim:Tween(self.LeftDock, { Position = UDim2.new(0, m.marginX, 0, m.marginTop) }, "OpenDock")
	anim:Tween(self.RightPanel, { Position = UDim2.new(1, -m.marginX, 0, m.marginTop) }, "OpenDock")
	anim:Tween(self.BottomBar.Container, { Position = m.bottomPos or UDim2.new(0.5, 0, 1, -m.marginBottom) }, "OpenDock")
end

function Window:SetVisible(state, notifyHide)
	if self.Visible == state or self._animating then
		return
	end
	self.Visible = state
	self._animating = true

	local m = self._layoutMetrics
	local anim = self.Animator

	if state then
		-- Lepaskan fokus TextBox yang tertinggal saat membuka UI
		local focused = self.Utility.Services.UserInputService:GetFocusedTextBox()
		if focused then
			pcall(function() focused:ReleaseFocus() end)
		end
		if self.Sound then self.Sound:Play("Open") end
		self.MobileToggle:SetVisible(false)
		self:_syncGameUIHidden()
		self:PlayOpenAnimation()
		task.delay(0.28, function()
			self._animating = false
		end)
	else
		-- Lepaskan fokus TextBox milik UI saat disembunyikan agar tidak tetap bisa diketik saat tertutup
		local focused = self.Utility.Services.UserInputService:GetFocusedTextBox()
		if focused and self.ScreenGui and focused:IsDescendantOf(self.ScreenGui) then
			pcall(function() focused:ReleaseFocus() end)
		end
		if self.Sound then self.Sound:Play("Close") end
		self:_syncGameUIHidden()
		anim:Tween(self.LeftDock, { Position = UDim2.new(0, -(m.leftWidth + 40), 0, m.marginTop) }, "CloseDock")
		anim:Tween(self.RightPanel, { Position = UDim2.new(1, m.rightWidth + 40, 0, m.marginTop) }, "CloseDock")
		anim:Tween(self.BottomBar.Container, { Position = m.bottomHiddenPos or UDim2.new(0.5, 0, 1, 70) }, "CloseDock")
		task.delay(0.23, function()
			if not self.Visible and self.Root then
				self.Root.Visible = false
				local showFloat = self:IsMobile() or self.ShowFloatingOnPC
				self.MobileToggle:SetVisible(showFloat)
				-- Notifikasi hide hanya muncul jika ditekan dari tombol Hide di BottomBar (bukan via keybind K)
				if notifyHide == true and self.Notifications then
					local keyName = self.ToggleKey and self.ToggleKey.Name or "K"
					local msg
					if self:IsMobile() then
						msg = "Ketuk tombol melayang untuk membuka UI kembali."
					elseif showFloat then
						msg = "Tekan tombol [" .. keyName .. "] atau tombol melayang untuk membuka UI kembali."
					else
						msg = "Tekan tombol [" .. keyName .. "] untuk membuka UI kembali."
					end
					self.Notifications:Notify({
						Title = "UI Disembunyikan",
						Content = msg,
						Duration = 2.8,
						Type = "Info",
					})
				end
			end
			self._animating = false
		end)
	end
end

function Window:IsMobile()
	return self.Utility.IsMobile()
end

function Window:SetShowFloatingOnPC(state)
	self.ShowFloatingOnPC = state == true
	if not self.Visible then
		self.MobileToggle:SetVisible(self:IsMobile() or self.ShowFloatingOnPC)
	end
end

function Window:_syncPlatformVisibility()
	local mobile = self:IsMobile()
	if not self.Visible and self.MobileToggle then
		self.MobileToggle:SetVisible(mobile or self.ShowFloatingOnPC)
	end
	if self.SettingsPanel and self.SettingsPanel.UpdatePlatformVisibility then
		self.SettingsPanel:UpdatePlatformVisibility()
	end
	for _, meta in ipairs(self.Elements) do
		if meta.Type == "Keybind" and meta.Object and meta.Object.UpdatePlatformVisibility then
			meta.Object:UpdatePlatformVisibility()
		end
	end
end

function Window:Toggle()
	self:SetVisible(not self.Visible, false)
end

function Window:SetMatrixEnabled(state)
	self.MatrixEnabled = state == true
	if self.LeftMatrix then self.LeftMatrix:SetEnabled(self.MatrixEnabled) end
	if self.RightMatrix then self.RightMatrix:SetEnabled(self.MatrixEnabled) end
end

-- ============================================================
-- AUTO HIDE GAME UI (Map ScreenGuis + Mobile TouchGui + CoreGui)
-- Tetap menampilkan ESC Roblox, tombol burger Unibar, dan Mic!
-- Mendukung dynamic Exempt API agar fitur seperti Pengurang Koin tidak bentrok.
-- ============================================================
local HIDDEN_CORE_GUI_TYPES = {
	Enum.CoreGuiType.Backpack,
	Enum.CoreGuiType.PlayerList,
	Enum.CoreGuiType.EmotesMenu,
	Enum.CoreGuiType.Health,
	Enum.CoreGuiType.Chat,
}

function Window:_isGuiExempt(gui)
	if not gui or not gui:IsA("ScreenGui") then
		return true
	end
	if gui == self.ScreenGui then
		return true
	end
	local name = tostring(gui.Name or "")
	if string.sub(string.lower(name), 1, 5) == "kuroo" then
		return true
	end
	if self._exemptGuis[gui] or self._exemptGuis[name] then
		return true
	end
	local globalExempt = rawget(_G, "__KurooUI_ExemptGuis")
	if type(globalExempt) == "table" and (globalExempt[gui] or globalExempt[name]) then
		return true
	end
	return false
end

function Window:_hideSingleMapGui(gui)
	if not gui or not gui.Parent or not gui:IsA("ScreenGui") then
		return
	end
	if self:_isGuiExempt(gui) then
		return
	end
	if self._savedMapGuis[gui] == nil then
		self._savedMapGuis[gui] = gui.Enabled
	end
	pcall(function()
		gui.Enabled = false
	end)
	if not self._mapGuiPropConns[gui] then
		local ok, conn = pcall(function()
			return gui:GetPropertyChangedSignal("Enabled"):Connect(function()
				if not self._gameUiHidden then
					return
				end
				if self:_isGuiExempt(gui) then
					return
				end
				if gui.Parent and gui.Enabled then
					-- Catat bahwa map ingin UI ini aktif agar dikembalikan menyala saat UI kita ditutup
					self._savedMapGuis[gui] = true
					pcall(function()
						gui.Enabled = false
					end)
				end
			end)
		end)
		if ok and conn then
			self._mapGuiPropConns[gui] = conn
		end
	end
end

function Window:_releaseSingleMapGui(gui, forceEnableIfTrue)
	if not gui then
		return
	end
	local conn = self._mapGuiPropConns[gui]
	if conn then
		pcall(function() conn:Disconnect() end)
		self._mapGuiPropConns[gui] = nil
	end
	local orig = self._savedMapGuis[gui]
	self._savedMapGuis[gui] = nil
	if gui.Parent then
		if orig ~= nil then
			pcall(function() gui.Enabled = orig end)
		elseif forceEnableIfTrue then
			pcall(function() gui.Enabled = true end)
		end
	end
end

function Window:_applyHideGameUI()
	if self._gameUiHidden then
		return
	end
	if self._autoHideSuppressed or rawget(_G, "__KurooHUB_DroneHideUiActive") == true then
		return
	end
	self._gameUiHidden = true

	local starterGui = game:GetService("StarterGui")
	if not self._savedCoreGui then
		self._savedCoreGui = {}
		for _, cgType in ipairs(HIDDEN_CORE_GUI_TYPES) do
			local ok, cur = pcall(function()
				return starterGui:GetCoreGuiEnabled(cgType)
			end)
			self._savedCoreGui[cgType] = (ok and cur == true)
		end
	end
	for _, cgType in ipairs(HIDDEN_CORE_GUI_TYPES) do
		pcall(function()
			starterGui:SetCoreGuiEnabled(cgType, false)
		end)
	end

	local lp = self.Utility.Services.Players.LocalPlayer
	local pgui = lp and lp:FindFirstChildOfClass("PlayerGui")
	if pgui then
		for _, child in ipairs(pgui:GetChildren()) do
			if child:IsA("ScreenGui") then
				self:_hideSingleMapGui(child)
			end
		end
		if not self._mapGuiAddedConn then
			local ok, conn = pcall(function()
				return pgui.ChildAdded:Connect(function(ch)
					if self._gameUiHidden and ch:IsA("ScreenGui") then
						task.defer(function()
							if self._gameUiHidden and ch and ch.Parent then
								self:_hideSingleMapGui(ch)
							end
						end)
					end
				end)
			end)
			if ok and conn then
				self._mapGuiAddedConn = conn
			end
		end
	end
end

function Window:_restoreGameUI(forceRestore)
	if not self._gameUiHidden and not self._savedCoreGui and next(self._savedMapGuis) == nil then
		return
	end
	self._gameUiHidden = false

	if self._mapGuiAddedConn then
		pcall(function() self._mapGuiAddedConn:Disconnect() end)
		self._mapGuiAddedConn = nil
	end
	for gui, conn in pairs(self._mapGuiPropConns) do
		pcall(function() conn:Disconnect() end)
		self._mapGuiPropConns[gui] = nil
	end

	local skipVisualRestore = (not forceRestore) and (rawget(_G, "__KurooHUB_DroneHideUiActive") == true)
	if not skipVisualRestore then
		local starterGui = game:GetService("StarterGui")
		if self._savedCoreGui then
			for cgType, wasOn in pairs(self._savedCoreGui) do
				pcall(function()
					starterGui:SetCoreGuiEnabled(cgType, wasOn)
				end)
			end
		end
		for gui, wasOn in pairs(self._savedMapGuis) do
			if gui and gui.Parent then
				pcall(function()
					gui.Enabled = wasOn
				end)
			end
		end
	end

	self._savedCoreGui = nil
	table.clear(self._savedMapGuis)
end

function Window:_syncGameUIHidden()
	if self.Visible and self.AutoHideGameUI and not self._autoHideSuppressed then
		self:_applyHideGameUI()
	else
		self:_restoreGameUI(false)
	end
end

function Window:SetAutoHideGameUI(state)
	self.AutoHideGameUI = state == true
	self:_syncGameUIHidden()
	if self.SettingsPanel and self.SettingsPanel._refreshAutoHideSwitch then
		self.SettingsPanel._refreshAutoHideSwitch(true)
	end
end

function Window:SetAutoHideSuppressed(suppressed)
	local nextVal = suppressed == true
	if self._autoHideSuppressed == nextVal then
		return
	end
	if nextVal then
		-- Kembalikan dulu UI game ke kondisi asli sebelum sistem lain (misal Drone Hide UI) mengambil snapshot
		self:_restoreGameUI(true)
		self._autoHideSuppressed = true
	else
		self._autoHideSuppressed = false
		self:_syncGameUIHidden()
	end
end

function Window:SetGuiExempt(guiOrName, exempt)
	if guiOrName == nil then
		return
	end
	local isExempt = exempt == true
	self._exemptGuis[guiOrName] = isExempt and true or nil

	local lp = self.Utility.Services.Players.LocalPlayer
	local pgui = lp and lp:FindFirstChildOfClass("PlayerGui")
	if not pgui then
		return
	end

	local targetGui = nil
	if typeof(guiOrName) == "Instance" and guiOrName:IsA("ScreenGui") then
		targetGui = guiOrName
	elseif type(guiOrName) == "string" then
		targetGui = pgui:FindFirstChild(guiOrName)
	end

	if targetGui and targetGui:IsA("ScreenGui") then
		if isExempt then
			self:_releaseSingleMapGui(targetGui, true)
		elseif self._gameUiHidden then
			self:_hideSingleMapGui(targetGui)
		end
	end
end

function Window:SetWatermarkEnabled(state)
	self.WatermarkEnabled = state == true
	if self.Watermark then
		self.Watermark:SetEnabled(self.WatermarkEnabled)
	end
	if self._applyResponsiveLayout then
		self._applyResponsiveLayout()
	end
	if self.SettingsPanel and self.SettingsPanel._refreshWatermarkSwitch then
		self.SettingsPanel._refreshWatermarkSwitch(true)
	end
end

function Window:SetOpacity(opacity)
	local clamped = math.clamp(tonumber(opacity) or 0.92, 0.20, 1.00)
	self.BgOpacity = clamped
	local dockTrans = math.clamp(1 - clamped, 0, 0.80)

	if self.LeftDock then
		self.LeftDock.BackgroundTransparency = dockTrans
	end
	if self.RightPanel then
		self.RightPanel.BackgroundTransparency = dockTrans
	end
	if self.BottomBar and self.BottomBar.GlassBar then
		self.BottomBar.GlassBar.BackgroundTransparency = dockTrans
	end
	if self.Watermark and self.Watermark.SetOpacity then
		self.Watermark:SetOpacity(clamped)
	end
	if self.SettingsPanel and self.SettingsPanel._refreshOpacitySlider then
		self.SettingsPanel._refreshOpacitySlider()
	end
end

-- Switch Right Panel between Active Theme Glass, VIP Purple Glass + Shimmer (Premium), and Golden Glass + Shimmer (Special)
function Window:_updateRightPanelStyle()
	if not self.RightBevel then
		return
	end
	local overlayOpen = (self.SettingsPanel and self.SettingsPanel.Open) or (self.SearchPanel and self.SearchPanel.Open)
	local isPremiumRight = (not overlayOpen) and self.ActiveTab and self.ActiveTab.IsPremium == true
	local isSpecialRight = (not overlayOpen) and (not isPremiumRight) and self.ActiveTab and self.ActiveTab.IsSpecial == true

	if isPremiumRight then
		self.RightBevel:SetGradient(Color3.fromHex("#4C1D95"), Color3.fromHex("#120526"))
		self.RightBevel:SetState("raised", Color3.fromHex("#E9D5FF"))
		if self.RightShimmerBar then
			self.RightShimmerBar.BackgroundColor3 = Color3.fromHex("#F0ABFC")
		end
		if self.RightShimmerWrap then
			self.RightShimmerWrap.Visible = true
		end
		if self.RightMatrix then
			self.RightMatrix:SetGlyphMode("default")
			self.RightMatrix:SetColor(Color3.fromHex("#E040FB"), self.Animator)
		end
		if self.NewYearFX then
			self.NewYearFX:SetRightSuppressed(true)
		end
	elseif isSpecialRight then
		self.RightBevel:SetGradient(Color3.fromHex("#7A5406"), Color3.fromHex("#170F02"))
		self.RightBevel:SetState("raised", Color3.fromHex("#FEF08A"))
		if self.RightShimmerBar then
			self.RightShimmerBar.BackgroundColor3 = Color3.fromHex("#FEF08A")
		end
		if self.RightShimmerWrap then
			self.RightShimmerWrap.Visible = true
		end
		if self.RightMatrix then
			self.RightMatrix:SetGlyphMode("default")
			self.RightMatrix:SetColor(Color3.fromHex("#FFE600"), self.Animator)
		end
		if self.NewYearFX then
			self.NewYearFX:SetRightSuppressed(true)
		end
	else
		local pal = self.Theme.Palette
		local isNY = pal and pal.IsNewYear2027 == true
		self.RightBevel:SetGradient(pal.SurfaceTop, pal.SurfaceBottom)
		self.RightBevel:SetState("raised", pal.BorderSubtle)
		if self.RightShimmerWrap then
			self.RightShimmerWrap.Visible = false
		end
		if self.RightMatrix then
			self.RightMatrix:SetGlyphMode(isNY and "newyear2027" or "default")
			self.RightMatrix:SetColor(pal.MatrixNeon or pal.AccentSoft, self.Animator)
		end
		if self.NewYearFX then
			self.NewYearFX:SetRightSuppressed(false)
		end
	end
end

function Window:SetTheme(themeName)
	return self.Theme:SetTheme(themeName, true)
end

function Window:RegisterTheme(name, palette)
	self.Theme:RegisterTheme(name, palette)
end

function Window:Notify(config)
	if self.Notifications then
		return self.Notifications:Notify(config)
	end
	return nil
end

function Window:ResetAllToggles(silent)
	for _, meta in ipairs(self.Elements) do
		if meta.Type == "Toggle" and meta.Object and type(meta.Object.Set) == "function" then
			meta.Object:Set(false, silent)
		end
	end
end

function Window:ResetAll(silent)
	for _, meta in ipairs(self.Elements) do
		if meta.Object and type(meta.Object.Reset) == "function" then
			meta.Object:Reset(silent)
		end
	end
end

function Window:SaveConfig(name)
	if self.ConfigManager then
		return self.ConfigManager:Save(name)
	end
	return false, "ConfigManager tidak tersedia."
end

function Window:LoadConfig(name)
	if self.ConfigManager then
		return self.ConfigManager:Load(name)
	end
	return false, "ConfigManager tidak tersedia."
end

function Window:LoadAutoloadConfig()
	if self.ConfigManager then
		return self.ConfigManager:LoadAutoload()
	end
	return false, "ConfigManager tidak tersedia."
end

function Window:Destroy()
	self:_restoreGameUI(true)
	self.Signals:Destroy()
end

return Window
end

-- ============================================================
-- ENTRY POINT
-- ============================================================
local Deps = {
    Signals = __require("Core/Signals"),
    Utility = __require("Core/Utility"),
    Animator = __require("Core/Animator"),
    Theme = __require("Core/Theme"),
    Icons = __require("Core/Icons"),
    Sound = __require("Core/Sound"),
    CMatrix = __require("Core/CMatrix"),
    NewYearFX = __require("Core/NewYearFX"),
    Section = __require("Layout/Section"),
    Tab = __require("Layout/Tab"),
    BottomBar = __require("Layout/BottomBar"),
    MobileToggle = __require("Layout/MobileToggle"),
    Window = __require("Layout/Window"),
    Components = {
        Button = __require("Components/Button"),
        Toggle = __require("Components/Toggle"),
        Slider = __require("Components/Slider"),
        Dropdown = __require("Components/Dropdown"),
        Input = __require("Components/Input"),
        Keybind = __require("Components/Keybind"),
        ColorPicker = __require("Components/ColorPicker"),
        Paragraph = __require("Components/Paragraph"),
        Divider = __require("Components/Divider"),
        IconGrid = __require("Components/IconGrid"),
    },
    Systems = {
        Notification = __require("Systems/Notification"),
        Watermark = __require("Systems/Watermark"),
        ConfigManager = __require("Systems/ConfigManager"),
        SearchPanel = __require("Systems/SearchPanel"),
        SettingsPanel = __require("Systems/SettingsPanel"),
    },
}

local KurooUI = {
    Version = "3.0.0",
    ActiveWindow = nil,
}

function KurooUI:CreateWindow(config)
    local win = Deps.Window.new(Deps, config)
    self.ActiveWindow = win
    return win
end

function KurooUI:Notify(config)
    if self.ActiveWindow then
        return self.ActiveWindow:Notify(config)
    end
    return nil
end

return KurooUI
