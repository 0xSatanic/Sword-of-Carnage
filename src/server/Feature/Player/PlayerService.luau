--!strict
local RS = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local LeaderboardService = require(ServerScriptService.Feature.Leaderboard.LeaderboardService)
local PlayerData = require(ServerScriptService.Feature.Player.PlayerData)
local PlayerClass = require(script.Parent.PlayerClass)

local GetInventoryFunction: RemoteFunction = RS.Remotes.GetInventoryFunction
local EquipWeaponEvent: RemoteEvent = RS.Remotes.EquipWeaponEvent
local RespawnEvent: RemoteEvent = RS.Remotes.RespawnEvent

local PlayerService = {}
local Players: { [number]: PlayerClass.PlayerClass } = {}

function PlayerService.Init(player: Player)
	local data = PlayerData.GetData(player.UserId)

	local playerObj = PlayerClass.new(player, data)

	Players[player.UserId] = playerObj
end

function PlayerService.CleanUp(player: Player)
	Players[player.UserId] = nil
end

function PlayerService.ResetQuest(player: Player, Date: string, questType: PlayerData.QuestType)
	Players[player.UserId]:ResetQuest(questType, Date)
end

function PlayerService.UpdateQuestProgress(
	player: Player,
	questType: PlayerData.QuestType,
	id: string,
	progress: number,
	claimed: boolean
)
	Players[player.UserId]:UpdateQuestProgress(questType, id, progress, claimed)
end

function PlayerService.GetQuest(player: Player, questType)
	return Players[player.UserId]:GetQuest(questType)
end

function PlayerService.GetInventory(player: Player)
	return Players[player.UserId]:GetInventory()
end

function PlayerService.AddToInventory(player: Player, weaponId: string)
	return Players[player.UserId]:AddItemToInventory(weaponId)
end

function PlayerService.EquipWeapon(player: Player, weaponId: string)
	return Players[player.UserId]:EquipWeapon(weaponId)
end

function PlayerService.GetEquippedWeapon(player: Player) : string
	return Players[player.UserId]:GetEquippedWeapon()
end

function PlayerService.GetGold(player: Player): number
	return Players[player.UserId]:GetGold()
end

function PlayerService.UpdateGold(player: Player, amount: number)
	local playerObj = Players[player.UserId]
	local currentGold = playerObj:GetGold()

	-- if current gold + amount less than zero (the money is not enough)
	if amount < 0 and currentGold + amount < 0 then
		return
	end

	playerObj:UpdateGold(amount)
end

function PlayerService.UpdateKill(player: Player)
	local playerObj = Players[player.UserId]
	playerObj:UpdateKill()
	LeaderboardService.UpdateKillScore(player.UserId, playerObj.Data.Kill)
end

function PlayerService.UpdateWin(player: Player)
	local playerObj = Players[player.UserId]
	playerObj:UpdateWin()
	LeaderboardService.UpdateWinScore(player.UserId, playerObj.Data.Win)
end

GetInventoryFunction.OnServerInvoke = function(player: Player)
	return {
		Weapons = PlayerService.GetInventory(player),
		EquippedWeapon = PlayerService.GetEquippedWeapon(player),
	}
end

EquipWeaponEvent.OnServerEvent:Connect(function(player: Player, weaponId: string)
	PlayerService.EquipWeapon(player, weaponId)
end)

RespawnEvent.OnServerEvent:Connect(function(player: Player)
	player:LoadCharacterAsync()
end)

return PlayerService
