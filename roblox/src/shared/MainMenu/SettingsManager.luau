--!strict
-- Manages client-side main menu settings (sfxEnabled, parallaxEnabled, reducedMotion).

export type GameSettings = {
	sfxEnabled: boolean,
	parallaxEnabled: boolean,
	reducedMotion: boolean,
}

local SettingsManager = {}
SettingsManager.__index = SettingsManager

function SettingsManager.new()
	local self = setmetatable({}, SettingsManager)
	self._values = {
		sfxEnabled = true,
		parallaxEnabled = true,
		reducedMotion = false,
	} :: GameSettings
	self._listeners = {} :: { (GameSettings) -> () }
	return self
end

function SettingsManager:Get(): GameSettings
	return {
		sfxEnabled = self._values.sfxEnabled,
		parallaxEnabled = self._values.parallaxEnabled,
		reducedMotion = self._values.reducedMotion,
	}
end

function SettingsManager:Update(key: string, value: boolean)
	if key == "sfxEnabled" then
		self._values.sfxEnabled = value
	elseif key == "parallaxEnabled" then
		self._values.parallaxEnabled = value
	elseif key == "reducedMotion" then
		self._values.reducedMotion = value
	else
		return
	end
	local snapshot = self:Get()
	for _, cb in ipairs(self._listeners) do
		cb(snapshot)
	end
end

function SettingsManager:OnChanged(callback: (GameSettings) -> ())
	table.insert(self._listeners, callback)
end

return SettingsManager
