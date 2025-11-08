local MarketPlaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local TextChatService = game:GetService("TextChatService")
local VIPGamepass = 1391001209

local groupId = game.CreatorId

local tags = {
	Owner = "<font color='#9a00d6'>[⚡Owner]</font><font color='#9a00d6'> ",
	Producer = "<font color='#00999c'>[🔨Producer]</font><font color='#00999c'> ",
	Developer = "<font color='#780000'>[🔨Developer]</font><font color='#780000'> ",
	QA = "<font color='#0581ab'>[🛠️QA Tester]</font><font color='#0581ab'> ",
	["Content Creator"] = "<font color='#ff002f'>[⭐️CC]</font><font color='#ff002f'> ",
	Member = "<font color='#b3b6b7'>[Member]</font><font color='#b3b6b7'> ",
	VIP = "<font color='#ffd900'>[✨VIP]</font> ",
}

TextChatService.OnIncomingMessage = function(message: TextChatMessage)
	local props = Instance.new("TextChatMessageProperties")

	if message.TextSource then
		local player = Players:GetPlayerByUserId(message.TextSource.UserId)
		local rank = player:GetRoleInGroup(groupId)

		local isVip = player:GetAttribute("VIP") and tags["VIP"] or ""

		if tags[rank] then
			props.PrefixText = tags[rank]
				.. isVip
				.. message.PrefixText
				.. "</font>"
		end
	end

	return props
end
