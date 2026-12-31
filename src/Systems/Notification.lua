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
