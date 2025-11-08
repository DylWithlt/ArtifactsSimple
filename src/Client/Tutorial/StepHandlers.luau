local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local RunService = game:GetService("RunService")
local StarterPlayer = game:GetService("StarterPlayer")

local Fusion = require(ReplicatedStorage.Packages.Fusion)
local GoldValue =
	require(StarterPlayer.StarterPlayerScripts.Client.Gold.GoldValue)
local Janitor = require(ReplicatedStorage.Packages.Janitor)
local MinigameState =
	require(StarterPlayer.StarterPlayerScripts.Client.Digging.MinigameState)
local Net = require(ReplicatedStorage.Packages.Net)
local PlotInfo =
	require(StarterPlayer.StarterPlayerScripts.Client.Plot.PlotInfo)

local player = Players.LocalPlayer

local scope = Fusion.scoped(Fusion)
local AdvanceStepRE = Net:RemoteEvent("AdvanceStep")

local ui = player.PlayerGui:WaitForChild("UI")

local function EncourageLocation(target: Instance)
	local jan = Janitor.new()

	local character = player.Character
	if not character then return jan end

	local beam = jan:Add(ReplicatedStorage.Assets.Tutorial.ArrowBeam:Clone())

	local a1 = jan:Add(Instance.new("Attachment"))
	a1.Parent = target
	local a2 = jan:Add(Instance.new("Attachment"))
	a2.Parent = character.PrimaryPart

	beam.Attachment0 = a1
	beam.Attachment1 = a2
	beam.Parent = character.PrimaryPart

	return jan
end

local function EncourageUIButton(button)
	local jan = Janitor.new()

	local frame = jan:Add(ReplicatedStorage.Assets.Tutorial.Arrow:Clone())
	frame.Position = UDim2.fromOffset(
		button.AbsolutePosition.X + button.AbsoluteSize.X / 2,
		button.AbsolutePosition.Y + button.AbsoluteSize.Y * 0.5
	)
	frame.Visible = true
	frame.Parent = player.PlayerGui.UI.HUD

	local controlSpring = scope:Spring(scope:Value(0.5), 15, 0)

	scope:Hydrate(frame.Arrow) {
		Position = scope:Computed(function(use)
			local spr = use(controlSpring)
			return UDim2.fromScale(0.5, spr)
		end),
		Size = scope:Computed(function(use)
			local spr = use(controlSpring)
			local scale = math.clamp(1 * spr, 0.2, 1)
			return UDim2.fromScale(scale, scale)
		end),
	}
	controlSpring:addVelocity(0.5)

	return jan
end

local function overheadText(text)
	local frame = ReplicatedStorage.Assets.Tutorial.TutorialProgress:Clone()
	frame.Text = text
	frame.Parent = ui.HUD
	return frame
end

return {
	{
		Step = 1,
		TrackStep = function(jan)
			jan:Add(overheadText("Go to Digsite [1/5]"))

			local _jan = jan:Add(Janitor.new())

			local active = false
			local function activate(target)
				if active then return end
				active = true

				print("activated")
				_jan:Add(EncourageLocation(target))

				-- local ui = player.PlayerGui:WaitForChild("UI")
				-- _jan:Add(EncourageUIButton(ui.HUD.TeleportButtons.Mine))
			end

			local function deactivate()
				if not active then return end
				active = false
				print("deactivated")

				_jan:Cleanup()
			end

			jan:Add(
				RunService.PreSimulation:Connect(function()
					local character = player.Character
					if not character then
						deactivate()
						return
					end

					local teleportPoints =
						workspace:FindFirstChild("TeleportPoints")
					if not teleportPoints then
						deactivate()
						return
					end

					local target =
						teleportPoints:FindFirstChild("MineTeleportPoint")
					if not target then
						deactivate()
						return
					end

					local params = OverlapParams.new()
					params.FilterDescendantsInstances =
						CollectionService:GetTagged("DigZone")
					params.FilterType = Enum.RaycastFilterType.Include

					local query = workspace:GetPartBoundsInRadius(
						character:GetPivot().Position,
						1,
						params
					)
					if #query > 0 then
						deactivate()
						return
					end

					local dist = (
						character:GetPivot().Position
						- target:GetPivot().Position
					).Magnitude
					if dist < 30 then
						deactivate()
						AdvanceStepRE:FireServer()
						jan:Cleanup()
						return
					end

					activate(target)
					-- activate
				end),
				"Disconnect"
			)
		end,
	},
	{
		Step = 2,
		TrackStep = function(jan)
			jan:Add(overheadText("Equip shovel and Dig [2/5]"))

			do -- display tooltip during dig.
				local _jan = jan:Add(Janitor.new())

				local active = false
				local function activate(target)
					if active then return end
					active = true

					-- print("activated dig tooltip")

					local tooltip = _jan:Add(
						ReplicatedStorage.Assets.Tutorial.TutorialTooltip:Clone()
					)
					tooltip.Visible = true
					tooltip.RichText = true
					tooltip.Text =
						`Dig when marker is on <font color="rgb(255,255,255)">white</font> or <font color="rgb(0,255,0)">green</font>!`
					tooltip.Parent = ui.HUD

					local keybind = _jan:Add(
						ReplicatedStorage.Assets.Tutorial.KeybindFrame:Clone()
					)
					keybind.Visible = true
					keybind.Parent = ui.HUD
				end

				local function deactivate()
					if not active then return end
					active = false

					_jan:Cleanup()
				end

				jan:Add(
					RunService.PreSimulation:Connect(function()
						if MinigameState.activeSession then
							activate()
						else
							deactivate()
						end
					end),
					"Disconnect"
				)
			end

			do -- shovel equipped
				local _jan = jan:Add(Janitor.new())

				local active = false
				local function activate(target)
					if active then return end
					active = true

					local ui = player.PlayerGui:WaitForChild("UI")
					_jan:Add(
						EncourageUIButton(ui.HUD.Hotbar.Toolbar.ShovelSpot)
					)
				end

				local function deactivate()
					if not active then return end
					active = false

					_jan:Cleanup()
				end

				jan:Add(
					RunService.PreSimulation:Connect(function()
						local character = player.Character
						if not character then
							deactivate()
							return
						end

						local tool = character:FindFirstChildWhichIsA("Tool")
						if not tool then
							activate()
							return
						end

						if tool:HasTag("DiggingTool") then
							deactivate()
							return
						end

						activate()
					end),
					"Disconnect"
				)
			end

			do -- encourage dig zone
				local _jan = jan:Add(Janitor.new())

				local active = false
				local function activate(target)
					if active then return end
					active = true

					print("activated")
					_jan:Add(EncourageLocation(target))

					-- local ui = player.PlayerGui:WaitForChild("UI")
					-- _jan:Add(EncourageUIButton(ui.HUD.TeleportButtons.Mine))
				end

				local function deactivate()
					if not active then return end
					active = false
					print("deactivated")

					_jan:Cleanup()
				end

				jan:Add(
					RunService.PreSimulation:Connect(function()
						local character = player.Character
						if not character then
							deactivate()
							return
						end

						local teleportPoints =
							workspace:FindFirstChild("TeleportPoints")
						if not teleportPoints then
							deactivate()
							return
						end

						local target =
							teleportPoints:FindFirstChild("MineTeleportPoint")
						if not target then
							deactivate()
							return
						end

						local params = OverlapParams.new()
						params.FilterDescendantsInstances =
							CollectionService:GetTagged("DigZone")
						params.FilterType = Enum.RaycastFilterType.Include

						local query = workspace:GetPartBoundsInRadius(
							character:GetPivot().Position,
							1,
							params
						)
						if #query > 0 then
							deactivate()
							return
						end

						local dist = (
							character:GetPivot().Position
							- target:GetPivot().Position
						).Magnitude
						if dist < 30 then
							deactivate()
							return
						end

						activate(target)
						-- activate
					end),
					"Disconnect"
				)
			end
		end,
	},
	{
		Step = 3,
		TrackStep = function(jan)
			jan:Add(overheadText("Go back home [3/5]"))

			do
				local _jan = jan:Add(Janitor.new())

				local active = false
				local function activate(target)
					if active then return end
					active = true

					_jan:Add(EncourageLocation(target))

					local ui = player.PlayerGui:WaitForChild("UI")
					_jan:Add(EncourageUIButton(ui.HUD.TeleportButtons.Home))
				end

				local function deactivate()
					if not active then return end
					active = false

					_jan:Cleanup()
				end

				jan:Add(
					RunService.PreSimulation:Connect(function()
						local character = player.Character
						if not character then
							deactivate()
							return
						end

						local plot = PlotInfo.plot
						if not plot then
							deactivate()
							return
						end

						local target = plot:FindFirstChild("Spawn")
						if not target then
							deactivate()
							return
						end

						local dist = (
							character:GetPivot().Position
							- target:GetPivot().Position
						).Magnitude
						if dist < 30 then
							deactivate()
							AdvanceStepRE:FireServer()
							jan:Cleanup()
							return
						end

						activate(target)
						-- activate
					end),
					"Disconnect"
				)
			end
		end,
	},
	{
		Step = 4,
		TrackStep = function(jan)
			jan:Add(overheadText("Place artifact in slot [4/5]"))

			do
				local _jan = jan:Add(Janitor.new())

				local active = false
				local function activate(target)
					if active then return end
					active = true

					_jan:Add(EncourageLocation(target))

					local ui = player.PlayerGui:WaitForChild("UI")
					_jan:Add(EncourageUIButton(ui.HUD.TeleportButtons.Home))
				end

				local function deactivate()
					if not active then return end
					active = false

					_jan:Cleanup()
				end

				jan:Add(
					RunService.PreSimulation:Connect(function()
						local character = player.Character
						if not character then
							deactivate()
							return
						end

						local plot = PlotInfo.plot
						if not plot then
							deactivate()
							return
						end

						local artifactSpot =
							plot:FindFirstChild("ArtifactSpot1", true)
						if not artifactSpot then
							deactivate()
							return
						end

						local placementArea = artifactSpot.PrimaryPart
						if not placementArea then
							deactivate()
							return
						end

						local dist = (
							character:GetPivot().Position
							- placementArea:GetPivot().Position
						).Magnitude
						if dist < 15 then
							deactivate()
							-- AdvanceStepRE:FireServer()
							-- jan:Cleanup()
							return
						end

						activate(placementArea)
						-- activate
					end),
					"Disconnect"
				)
			end
		end,
	},
	{
		Step = 5,
		TrackStep = function(jan)
			jan:Add(
				overheadText(
					"Collect gold to upgrade your shovel and get better artifacts [5/5]"
				)
			)

			do
				local _jan = jan:Add(Janitor.new())

				local active = false
				local function activate(target)
					if active then return end
					active = true

					_jan:Add(EncourageLocation(target))

					local ui = player.PlayerGui:WaitForChild("UI")
					_jan:Add(EncourageUIButton(ui.HUD.TeleportButtons.Home))
				end

				local function deactivate()
					if not active then return end
					active = false

					_jan:Cleanup()
				end

				jan:Add(
					RunService.PreSimulation:Connect(function()
						local character = player.Character
						if not character then
							deactivate()
							return
						end

						local plot = PlotInfo.plot
						if not plot then
							deactivate()
							return
						end

						local artifactSpot =
							plot:FindFirstChild("ArtifactSpot1", true)
						if not artifactSpot then
							deactivate()
							return
						end

						local placementArea =
							artifactSpot:FindFirstChild("ClaimPart")
						if not placementArea then
							deactivate()
							return
						end

						local dist = (
							character:GetPivot().Position
							- placementArea:GetPivot().Position
						).Magnitude
						if dist < 15 then
							deactivate()
							-- AdvanceStepRE:FireServer()
							-- jan:Cleanup()
							return
						end

						activate(placementArea)
						-- activate
					end),
					"Disconnect"
				)
			end
		end,
	},
	{
		Step = 6,
		TrackStep = function(jan)
			do -- display tooltip during dig.
				local _jan = jan:Add(Janitor.new())

				local active = false
				local function activate(target)
					if active then return end
					active = true

					local tooltip = _jan:Add(
						ReplicatedStorage.Assets.Tutorial.TutorialTooltip:Clone()
					)
					tooltip.Visible = true
					tooltip.Text = "You can buy a new shovel!"
					tooltip.Parent = ui.HUD
				end

				local function deactivate()
					if not active then return end
					active = false

					_jan:Cleanup()
				end

				jan:Add(
					RunService.PreSimulation:Connect(function()
						if Fusion.peek(GoldValue) >= 15_000 then
							activate()
						else
							deactivate()
						end
					end),
					"Disconnect"
				)
			end

			do
				local _jan = jan:Add(Janitor.new())

				local active = false
				local function activate(target)
					if active then return end
					active = true

					_jan:Add(EncourageLocation(target))

					local ui = player.PlayerGui:WaitForChild("UI")
					_jan:Add(EncourageUIButton(ui.HUD.TeleportButtons.Mine))
				end

				local function deactivate()
					if not active then return end
					active = false

					_jan:Cleanup()
				end

				jan:Add(
					RunService.PreSimulation:Connect(function()
						local character = player.Character
						if not character then
							deactivate()
							return
						end

						local teleportPoints =
							workspace:FindFirstChild("ShovelMerchantNPC")
						if not teleportPoints then
							deactivate()
							return
						end

						local target = teleportPoints.PrimaryPart
						if not target then
							deactivate()
							return
						end

						local dist = (
							character:GetPivot().Position
							- target:GetPivot().Position
						).Magnitude
						if dist < 30 then
							deactivate()
							return
						end

						if Fusion.peek(GoldValue) < 15_000 then
							deactivate()
							return
						end

						activate(target)
						-- activate
					end),
					"Disconnect"
				)
			end
		end,
	},
}
