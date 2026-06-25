--!strict
local ServerScriptService = game:GetService("ServerScriptService")
local PlayerData = require(ServerScriptService.Feature.Player.PlayerData)

local PlayerClass = {}
PlayerClass.__index = PlayerClass

export type PlayerClass = typeof(setmetatable(
	{} :: {
		Player: Player,
		Data: PlayerData.playerDataTemplate,
		Leaderstats: Folder,
	},
	PlayerClass
))

function PlayerClass.new(player: Player, data: PlayerData.playerDataTemplate): PlayerClass
	local self = setmetatable({}, PlayerClass)

	local leaderstats = Instance.new("Folder")
	leaderstats.Parent = player
	leaderstats.Name = "leaderstats"

	local Gold = Instance.new("IntValue")
	Gold.Parent = leaderstats
	Gold.Name = "Gold"
	Gold.Value = data.Gold

	local Kill = Instance.new("IntValue")
	Kill.Parent = leaderstats
	Kill.Name = "Kill"
	Kill.Value = data.Kill

	local Win = Instance.new("IntValue")
	Win.Parent = leaderstats
	Win.Name = "Win"
	Win.Value = data.Win

	self.Player = player
	self.Data = data
	self.Leaderstats = leaderstats

	return self
end

function PlayerClass.AddItemToInventory(self: PlayerClass, weaponId: string)
	if table.find(self.Data.Inventory, weaponId) then
		return
	end

	table.insert(self.Data.Inventory, weaponId)
end

function PlayerClass.EquipWeapon(self: PlayerClass, weaponId: string)
	if not table.find(self.Data.Inventory, weaponId) then
		return
	end

	self.Data.EquippedWeapon = weaponId
end

function PlayerClass.GetInventory(self: PlayerClass)
	return self.Data.Inventory
end

function PlayerClass.GetQuest(self: PlayerClass, questType: PlayerData.QuestType)
	return self.Data[questType]
end

function PlayerClass.GetGold(self: PlayerClass): number
	return self.Data.Gold
end

function PlayerClass.GetKill(self: PlayerClass): number
	return self.Data.Kill
end

function PlayerClass.GetEquippedWeapon(self: PlayerClass): string
	return self.Data.EquippedWeapon
end

function PlayerClass.UpdateGold(self: PlayerClass, amount: number): number
	self.Data.Gold += amount

	local Gold = self.Leaderstats:WaitForChild("Gold") :: IntValue
	Gold.Value = self.Data.Gold

	return self.Data.Gold
end

function PlayerClass.UpdateKill(self: PlayerClass): number
	self.Data.Kill += 1

	local Kill = self.Leaderstats:WaitForChild("Kill") :: IntValue
	Kill.Value = self.Data.Kill

	return self.Data.Kill
end

function PlayerClass.UpdateWin(self: PlayerClass): number
	self.Data.Win += 1

	local Win = self.Leaderstats:WaitForChild("Win") :: IntValue
	Win.Value = self.Data.Win

	return self.Data.Win
end

function PlayerClass.UpdateQuestProgress(self: PlayerClass, questType : PlayerData.QuestType, id: string, progress: number, claimed: boolean)
	self.Data[questType].Claimed[id] = claimed
	self.Data[questType].Progress[id] = progress
end

function PlayerClass.ResetQuest(self: PlayerClass, questType : PlayerData.QuestType , Date: string)
	self.Data[questType].Date = Date
	self.Data[questType].Progress = {}
	self.Data[questType].Claimed = {}
end

return PlayerClass
