local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local Cmdr = require(ServerStorage.ServerPackages.Cmdr)

Cmdr:RegisterDefaultCommands()
Cmdr:RegisterHooksIn(script.Parent.Hooks)
Cmdr:RegisterHooksIn(script.Parent.Types)

local commandsChildren = script.Parent.Commands:GetChildren()
-- print("commandsChildren", commandsChildren)
for _, commandFolder in commandsChildren do
	-- print("registering command...", commandFolder)
	Cmdr:RegisterCommandsIn(commandFolder)
end
