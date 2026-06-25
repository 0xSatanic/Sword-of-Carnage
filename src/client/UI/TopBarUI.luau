local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local SocialService = game:GetService("SocialService")
local TopBarPlus = require(RS.Packages.topbarplus)

local player = Players.LocalPlayer

local TopBarUI = {}

function TopBarUI.Init()
	local inviteIcon = TopBarPlus.new():setLabel("Invite Friends"):align("Right")

	inviteIcon.selected:Connect(function()
		local _, result = pcall(function()
			return SocialService:CanSendGameInviteAsync(player)
		end)

		if result == true then
			SocialService:PromptGameInvite(player)
		end
	end)
end

return TopBarUI
