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
