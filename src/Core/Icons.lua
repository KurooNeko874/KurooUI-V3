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
