return function(part: Instance, enabled: boolean)
	for _, v in part:GetDescendants() do
		if v:IsA("ParticleEmitter") then v.Enabled = enabled end
	end
	if part:IsA("ParticleEmitter") then part.Enabled = enabled end
end
