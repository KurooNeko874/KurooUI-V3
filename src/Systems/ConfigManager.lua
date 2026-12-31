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
