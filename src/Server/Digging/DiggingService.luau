local CollectionService = game:GetService("CollectionService")
local ServerScriptService = game:GetService("ServerScriptService")

local ArtifactGen = require(ServerScriptService.Server.Artifacts.ArtifactGen)
local DiggingSessionComponent = require(
	ServerScriptService.Server.Digging.Components.DiggingSessionComponent
)
local GrantArtifact =
	require(ServerScriptService.Server.Artifacts.GrantArtifact)
local InventoryComponent =
	require(ServerScriptService.Server.Player.Components.InventoryComponent)
local ShovelComponent =
	require(ServerScriptService.Server.Player.Components.ShovelComponent)

local DiggingService = {}

function DiggingService.BeginDig(player)
	-- create artifact

	local character = player.Character
	if not character then return end

	local artifactInfo = ArtifactGen.GenerateArtifactForPlayer(player)

	local raycastParams = RaycastParams.new()
	raycastParams.FilterType = Enum.RaycastFilterType.Include
	raycastParams.FilterDescendantsInstances =
		CollectionService:GetTagged("Ground")

	local cf: unknown = character:GetPivot()
	local groundCFrame = character.PrimaryPart.CFrame * CFrame.new(0, 0, 3)
		+ Vector3.new(0, -5, 0)
	local ray =
		workspace:Raycast(cf.Position, Vector3.new(0, -5, 0), raycastParams)
	if not ray then
		warn("no ground found!")
		return
	end

	local diff
	if artifactInfo.Name == "Excalibur" then
		diff = cf * CFrame.new(0, 0, 2).Position - cf.Position
	else
		diff = cf * CFrame.new(0, 0, 5).Position - cf.Position
	end
	diff -= Vector3.new(0, diff.Y, 0)

	groundCFrame = CFrame.new(ray.Position) - diff

	DiggingSessionComponent.add(player, artifactInfo)

	return {
		artifactInfo = artifactInfo,
		equippedShovel = ShovelComponent.get(player).Equipped,
		cframe = groundCFrame,
	}
end

function DiggingService.EndDig(player, success)
	local comp = DiggingSessionComponent.get(player)
	DiggingSessionComponent.remove(player)
	if comp and success then
		-- do reward
		print("rewarding")
		GrantArtifact(player, comp.artifactData, true)
	end
end

return DiggingService
