local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")

local Artifacts = require(ReplicatedStorage.Shared.Data.Artifacts)
return function(model: Model, artifactinfo)
	local Root = model:FindFirstChild("Root")
	if not Root then return end

	local modification = ReplicatedStorage.Assets.EnchantEffects:FindFirstChild(
		`{artifactinfo.Modifier} Modification`
	)
	if not modification then return end
	modification = modification:Clone()
	modification.Parent = Root

	for _, v: ParticleEmitter in modification:GetChildren() do
		if v:IsA("ParticleEmitter") then
			v.Enabled = true
			v.Parent = Root
		end
	end

	if artifactinfo.Modifier ~= "None" then
		for _, v in model:GetDescendants() do
			if
				not (
					(v:IsA("MeshPart") or v:IsA("BasePart"))
					and v.Name == "ModifierColorPart1"
				)
			then
				continue
			end

			v.Color = Artifacts.PrimaryModifiers[artifactinfo.Modifier].Color
			v.Material =
				Artifacts.PrimaryModifiers[artifactinfo.Modifier].Material
		end
	end

	local ModifierSound = SoundService.Master.SFX.Modifiers:FindFirstChild(
		artifactinfo.Modifier
	) :: Sound
	if ModifierSound then
		--print("playing")
		ModifierSound = ModifierSound:Clone()
		ModifierSound.Parent = Root
		ModifierSound.Looped = true
		ModifierSound:Play()
	end

	for _, modifier in artifactinfo.Secondary do
		local mod_sound =
			SoundService.Master.SFX.Modifiers:FindFirstChild(modifier) :: Sound
		if not mod_sound then continue end

		mod_sound = mod_sound:Clone()
		mod_sound.Parent = Root
		mod_sound.Looped = true
		mod_sound:Play()
	end
end
