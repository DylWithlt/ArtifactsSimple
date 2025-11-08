local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local StarterPlayer = game:GetService("StarterPlayer")
local UserInputService = game:GetService("UserInputService")

local Animations = require(StarterPlayer.StarterPlayerScripts.Client.Animations)
local Artifacts = require(ReplicatedStorage.Shared.Artifacts)
local DiggingMinigame = require(
	StarterPlayer.StarterPlayerScripts.Client.Digging.minigames.DiggingMinigame
)
local Fusion = require(ReplicatedStorage.Packages.Fusion)
local Net = require(ReplicatedStorage.Packages.Net)
local PlaySFX = require(StarterPlayer.StarterPlayerScripts.Client.PlaySFX)
local PlotInfo =
	require(StarterPlayer.StarterPlayerScripts.Client.Plot.PlotInfo)
local ToolFactory =
	require(StarterPlayer.StarterPlayerScripts.Client.ToolFactory)
local useAttribute = require(ReplicatedStorage.Vendor.FusionUtil.useAttribute)

local player = Players.LocalPlayer

local function mouseRay(params: RaycastParams)
	local mousePos = UserInputService:GetMouseLocation()
	local ray =
		workspace.CurrentCamera:ViewportPointToRay(mousePos.X, mousePos.Y)
	return workspace:Raycast(ray.Origin, ray.Direction * 1000, params)
end

ToolFactory {
	activated = function(tool, jan) end,
	filter = function(tool)
		return tool:HasTag("ArtifactTool")
	end,
	equipped = function(tool, jan)
		-- connect mouse for preview
		local scope = Fusion.scoped(Fusion)
		jan:Add(scope, "doCleanup")

		local plotModel = PlotInfo.plot
		if not plotModel then return end

		local artifactSpots = {}
		for _, v in plotModel:GetDescendants() do
			if not v:HasTag("ArtifactSpot") then continue end
			if not v:GetAttribute("Placeable") then continue end

			table.insert(artifactSpots, v)
		end

		for _, v in artifactSpots do
			local prompt = jan:Add(Instance.new("ProximityPrompt"))
			prompt.ActionText = "Place"
			-- if v:GetAttribute("Occupied") then continue end
			local _occupied = useAttribute(scope, v, "Occupied")
			scope:Hydrate(prompt) {
				RequiresLineOfSight = false,
				Enabled = scope:Computed(function(use)
					return not use(_occupied)
				end),
			}
			prompt.Triggered:Connect(function()
				Net:RemoteEvent("PlaceArtifact")
					:FireServer(tool:GetAttribute("ID"), v)
				PlaySFX("Place Item")
			end)
			prompt.Parent = v.PrimaryPart
		end

		local artifactData = Artifacts.Data[tool:GetAttribute("Name")]
		if artifactData then
			local anim = artifactData.equipAnim
			-- or ReplicatedStorage.Assets.Animations["8ballIdle"]
			if anim then
				Animations.LoadAnimation(
					anim,
					Enum.AnimationPriority.Idle,
					true,
					false
				)
				jan:Add(function()
					Animations.StopLoadedAnimation(anim)
				end)
			end
		end
	end,
	unequipped = function(tool, jan)
		jan:Cleanup()
	end,
}
