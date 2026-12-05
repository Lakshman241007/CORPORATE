--!strict
-- Independent Ambient Music Loop & UI SFX manager for Roblox Studio / Client.

local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")

local AudioConfig = require(script.Parent.AudioConfig)

local AudioManager = {}
AudioManager.__index = AudioManager

local TARGET_MUSIC_VOLUME = 0.28
local TARGET_SFX_VOLUME = 0.35

function AudioManager.new(parent: Instance?)
	local self = setmetatable({}, AudioManager)
	self.sfxEnabled = true
	self.musicEnabled = true

	local folder = Instance.new("Folder")
	folder.Name = "CorporateMenuAudio"
	folder.Parent = parent or SoundService
	self._folder = folder

	local musicGroup = Instance.new("SoundGroup")
	musicGroup.Name = "Music"
	musicGroup.Volume = 1
	musicGroup.Parent = folder
	self._musicGroup = musicGroup

	local sfxGroup = Instance.new("SoundGroup")
	sfxGroup.Name = "SFX"
	sfxGroup.Volume = 1
	sfxGroup.Parent = folder
	self._sfxGroup = sfxGroup

	local music = Instance.new("Sound")
	music.Name = "AmbientMusicPlayer"
	music.SoundId = AudioConfig.AmbientLoop
	music.Looped = true
	music.Volume = 0
	music.SoundGroup = musicGroup
	music.Parent = folder
	self._music = music
	self._musicTween = nil :: Tween?

	self._sfxSounds = {} :: { [string]: Sound }
	local sfxMap = {
		hover_primary = AudioConfig.HoverPrimary,
		hover = AudioConfig.Hover,
		dock_hover = AudioConfig.DockHover,
		click = AudioConfig.Click,
		play_start = AudioConfig.PlayStart,
		close = AudioConfig.Close,
	}

	for name, assetId in pairs(sfxMap) do
		local s = Instance.new("Sound")
		s.Name = "Sfx_" .. name
		s.SoundId = assetId
		s.Volume = TARGET_SFX_VOLUME
		s.SoundGroup = sfxGroup
		s.Parent = folder
		self._sfxSounds[name] = s
	end

	return self
end

function AudioManager:SetEnabled(enabled: boolean)
	self.sfxEnabled = enabled
	self.musicEnabled = enabled
	if enabled then
		self:StartMusic()
	else
		self:StopMusic()
	end
end

function AudioManager:StartMusic()
	if self._music.SoundId == "" then
		return
	end
	if self._musicTween then
		self._musicTween:Cancel()
		self._musicTween = nil
	end
	if not self._music.IsPlaying then
		self._music.Volume = 0
		self._music:Play()
	end
	local tw = TweenService:Create(
		self._music,
		TweenInfo.new(0.65, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
		{ Volume = TARGET_MUSIC_VOLUME }
	)
	self._musicTween = tw
	tw:Play()
end

function AudioManager:StopMusic()
	if not self._music.IsPlaying then
		return
	end
	if self._musicTween then
		self._musicTween:Cancel()
		self._musicTween = nil
	end
	local tw = TweenService:Create(
		self._music,
		TweenInfo.new(0.26, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
		{ Volume = 0 }
	)
	self._musicTween = tw
	tw.Completed:Connect(function(playbackState)
		if playbackState == Enum.PlaybackState.Completed and not (self.musicEnabled and self.sfxEnabled) then
			self._music:Stop()
		end
	end)
	tw:Play()
end

function AudioManager:_playSfx(key: string)
	if not self.sfxEnabled then
		return
	end
	local s = self._sfxSounds[key]
	if s and s.SoundId ~= "" then
		s:Play()
	end
end

function AudioManager:PlayHover(isPrimary: boolean)
	self:_playSfx(if isPrimary then "hover_primary" else "hover")
end

function AudioManager:PlayDockHover()
	self:_playSfx("dock_hover")
end

function AudioManager:PlayClick()
	self:_playSfx("click")
end

function AudioManager:PlayStart()
	self:_playSfx("play_start")
end

function AudioManager:PlayClose()
	self:_playSfx("close")
end

function AudioManager:Destroy()
	if self._musicTween then
		self._musicTween:Cancel()
	end
	self._folder:Destroy()
end

return AudioManager
