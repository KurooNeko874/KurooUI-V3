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
