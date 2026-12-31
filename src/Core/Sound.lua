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
