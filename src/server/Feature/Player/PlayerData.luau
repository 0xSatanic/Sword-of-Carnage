--!strict

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ServerScriptService = game:GetService("ServerScriptService")

local Profilestore = require(ServerScriptService.ServerPackages.profilestore)

export type QuestType = "DailyQuest" | "WeeklyQuest"

export type playerDataTemplate = {
	Gold: number,
	Kill: number,
	Win: number,
	Inventory: { string },
	EquippedWeapon: string,
	DailyQuest: {
		Date: string,
		Progress: { [string]: number },
		Claimed: { [string]: boolean },
	},
}

local template: playerDataTemplate = {
	Gold = 0,
	Kill = 0,
	Win = 0,
	Inventory = {},
	EquippedWeapon = "",
	DailyQuest = {
		Date = "",
		Progress = {},
		Claimed = {},
	},
}

local PlayerStore = Profilestore.New(RunService:IsStudio() and "Test" or "PlayerData", template)
local PlayerData = {}
local Profiles = {}

function PlayerData.Init(player: Player)
	local profile = PlayerStore:StartSessionAsync("Player_" .. player.UserId, {
		Cancel = function()
			return player.Parent ~= Players
		end,
	})

	if profile == nil then
		player:Kick("Data error occured. Please rejoin")
		return
	end

	profile.OnSessionEnd:Connect(function()
		player:Kick("Data error occured. Please rejoin")
		Profiles[player.UserId] = nil
	end)

	if player.Parent ~= Players then
		profile:EndSession()
	end

	profile:AddUserId(player.UserId)
	profile:Reconcile()

	if #profile.Data.Inventory == 0 then
		table.insert(profile.Data.Inventory, "BasicKatana")
		profile.Data.EquippedWeapon = "BasicKatana"
	end

	Profiles[player.UserId] = profile
end

function PlayerData.CleanUp(player: Player)
	local profile = Profiles[player.UserId]

	if not profile then
		return
	end

	Profiles[player.UserId] = nil
	profile:EndSession()
end

function PlayerData.GetData(userId: number)
	return Profiles[userId].Data
end

return PlayerData
