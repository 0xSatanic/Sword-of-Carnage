local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Weapons = require(ReplicatedStorage.Shared.Modules.Weapons)
local PlayerService = require(ServerScriptService.Feature.Player.PlayerService)

local BuyWeaponEvent: RemoteEvent = ReplicatedStorage.Remotes.BuyWeaponEvent

local DevProd: { [number]: (Player) -> () } = {}

for _, weapon in Weapons do
	DevProd[weapon.DeveloperProductId] = function(player: Player)
		PlayerService.AddToInventory(player, weapon.Id)

		BuyWeaponEvent:FireClient(player, weapon.Id)

		return true
	end
end

return DevProd
