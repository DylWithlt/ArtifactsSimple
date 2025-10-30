-- ReplicatedStorage.CameraController
local RunService = game:GetService("RunService")
local Camera = workspace.CurrentCamera
local player = game.Players.LocalPlayer

local CameraController = {}
CameraController.__index = CameraController

function CameraController.new()
	local self = setmetatable({}, CameraController)

	self.shakeTrauma = 0
	self.shakeDecay = 1.5 -- how fast trauma decays
	self.shakeMagnitude = 1

	self.originalCFrame = nil
	self.connection = nil

	self.zoomTweenTime = 0
	self.zoomTweenDuration = 0
	self.zoomStart = 0
	self.targetZoom = 0
	self.zoomDistance = 0
	self.zoomOvershoot = 0
	self.tweeningZoom = false

	return self
end

function CameraController:Init()
	if self.connection then return end

	self.connection = RunService:BindToRenderStep(
		"CameraShake",
		Enum.RenderPriority.Camera.Value + 1,
		function(dt)
			self:Update(dt)
		end
	)
end

function CameraController:AddShake(amount, decay, magnitude)
	self.shakeTrauma = math.clamp(self.shakeTrauma + amount, 0, 1)
	self.shakeDecay = decay or self.shakeDecay
	self.shakeMagnitude = magnitude or self.shakeMagnitude
end

function CameraController:Update(dt)
	if self.shakeTrauma and self.shakeTrauma > 0 then
		if not self.originalCFrame then self.originalCFrame = Camera.CFrame end

		local trauma = self.shakeTrauma ^ 2
		local function noise()
			return (math.random() - 0.5) * 2
		end
		local offset = Vector3.new(noise(), noise(), noise())
			* trauma
			* self.shakeMagnitude

		Camera.CFrame = self.originalCFrame * CFrame.new(offset)

		self.shakeTrauma -= self.shakeDecay * dt
	elseif self.tweeningZoom then
		self.zoomTweenTime += dt
		local t = self.zoomTweenTime / self.zoomTweenDuration

		if t >= 1 then
			if self.zoomOvershoot > 0 then
				self.zoomStart = self.zoomDistance
				self.targetZoom = 0
				self.zoomTweenTime = 0
				self.zoomTweenDuration *= 0.6
				self.zoomOvershoot = 0
			else
				self.zoomDistance = 0
				self.tweeningZoom = false
			end
		else
			local progress = t * t * (3 - 2 * t) -- smoothstep
			self.zoomDistance = self.zoomStart
				+ (self.targetZoom - self.zoomStart) * progress
		end

		Camera.CFrame *= CFrame.new(0, 0, -self.zoomDistance)
	else
		if self.connection then
			self.connection:Disconnect()
			self.connection = nil
		end
		if self.originalCFrame then
			Camera.CFrame = self.originalCFrame
			self.originalCFrame = nil
		end
	end
end

function CameraController:TweenZoom(amount, duration, overshoot)
	self.zoomStart = self.zoomDistance
	self.targetZoom = amount
	self.zoomTweenTime = 0
	self.zoomTweenDuration = duration
	self.zoomOvershoot = overshoot or 0
	self.tweeningZoom = true
end

function CameraController:Destroy()
	if self.connection then
		self.connection:Disconnect()
		self.connection = nil
	end
	table.clear(self)
	self = nil
end

return CameraController.new()
