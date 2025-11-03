local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Net = require(ReplicatedStorage.Packages.Net)

local function ToolMotor6D(motor6D, rightArm)
	motor6D.Part0 = rightArm

	for _, child in ipairs(rightArm:GetChildren()) do
		if child:IsA("Weld") and child.Name == "RightGrip" then
			child:Destroy()
		end
	end
end

local ToolMotor6DRF: RemoteEvent = Net:RemoteFunction("ToolMotor6D")

function ToolMotor6DRF.OnServerInvoke(player)
	if not player then return end
	local character = player.Character
	if not character then return end
	local equippedTool = character:FindFirstChildOfClass("Tool")
	if not equippedTool then return end
	local handle = equippedTool:FindFirstChild("Handle")
	if not handle then return end
	local motor6D = handle:FindFirstChild("Handle")
	if not motor6D or not motor6D:IsA("Motor6D") then return end
	local rightArm = character:FindFirstChild("Right Arm")
	if not rightArm then return end

	ToolMotor6D(motor6D, rightArm)
	return true
end
