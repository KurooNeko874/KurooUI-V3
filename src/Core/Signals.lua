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
