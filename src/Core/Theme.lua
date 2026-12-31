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
