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
