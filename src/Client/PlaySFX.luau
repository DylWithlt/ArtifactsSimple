local SoundService = game:GetService("SoundService")

return function(sfxName, params)
	local sound: Sound? = SoundService:FindFirstChild(sfxName, true)
	if not sound then return end
	-- sound = sound:Clone()
	-- sound.PlayOnRemove = true
	-- sound.Looped = false
	-- sound.Stopped:Once(function()
	-- 	sound:Destroy()
	-- end)
	-- sound.Ended:Once(function()
	-- 	sound:Destroy()
	-- end)
	-- sound.Parent = SoundService

	SoundService:PlayLocalSound(sound)

	return sound
end
