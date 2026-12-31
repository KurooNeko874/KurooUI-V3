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
