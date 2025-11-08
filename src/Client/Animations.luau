local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer

local Animations = {}
local LoadedAnimations = {}

local trackedAnimatorDestroyer = nil

function Animations.LoadAnimation(
	Animation: Animation,
	Priority,
	Looped,
	ShouldCancel,
	ForcePlay
)
	if not player then return end

	local character = player.Character
	if not character then return end

	local humanoid = character:FindFirstChildWhichIsA("Humanoid") :: Humanoid
	if not humanoid then return end

	local animator = humanoid:FindFirstChild("Animator") :: Animator
	if not animator then return end
	if not trackedAnimatorDestroyer then
		trackedAnimatorDestroyer = animator.AncestryChanged:Connect(function()
			LoadedAnimations = {}
			trackedAnimatorDestroyer = nil
		end)
	end

	local loadedAnimation = LoadedAnimations[Animation]
	if loadedAnimation then
		if ForcePlay then
			loadedAnimation:Play()
			return
		end
		if loadedAnimation.IsPlaying then
			loadedAnimation:Stop()
		else
			if not ShouldCancel then loadedAnimation:Play() end
		end

		return
	end
	if ShouldCancel then return end
	loadedAnimation = animator:LoadAnimation(Animation)
	LoadedAnimations[Animation] = loadedAnimation

	loadedAnimation.Priority = Priority or Enum.AnimationPriority.Movement
	loadedAnimation.Looped = Looped ~= nil and Looped or false

	loadedAnimation:Play()
end

function Animations.StopLoadedAnimation(anim)
	if LoadedAnimations[anim] then LoadedAnimations[anim]:Stop() end
end

return Animations
