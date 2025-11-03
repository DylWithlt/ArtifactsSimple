local SoundService = game:GetService("SoundService")

return function(sfxName, params)
	local sound = SoundService:FindFirstChild(sfxName, true)
	if not sound then return end
	sound = sound:Clone()
	sound.Stopped:Once(function()
		sound:Destroy()
	end)
	sound.Ended:Once(function()
		sound:Destroy()
	end)
	sound:Play()
	sound.Parent = SoundService

	return sound
end
