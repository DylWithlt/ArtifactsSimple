local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ServerScriptService = game:GetService("ServerScriptService")

local IsAdmin = require(ReplicatedStorage.Shared.Modules.IsAdmin)

return function(registry)
	registry:RegisterHook("BeforeRun", function(context)
		if not IsAdmin(context.Executor) then
			return "You don't have permission to run this command"
		end

		return
	end)
end
