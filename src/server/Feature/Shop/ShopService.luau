local MarketplaceService = game:GetService("MarketplaceService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local Rarities = require(ReplicatedStorage.Shared.Modules.Rarities)
local PlayerService = require(ServerScriptService.Feature.Player.PlayerService)
local Weapons = require(ReplicatedStorage.Shared.Modules.Weapons)

local BuyWeaponEvent : RemoteEvent = ReplicatedStorage.Remotes.BuyWeaponEvent 
local GetDailyStoreFunction : RemoteFunction = ReplicatedStorage.Remotes.GetDailyStoreFunction 

local ShopService = {}

function ShopService.Init() 
    GetDailyStoreFunction.OnServerInvoke = function(player: Player) 
        local inventory = PlayerService.GetInventory(player)
        local store = ShopService.GetDailyStore()
        local result = {}

        for _, weapon in store do 
            local rarity = Rarities[weapon.Rarity]
            table.insert(result, {
                Weapon = weapon,
                Rarity = rarity,
                Owned = table.find(inventory, weapon.Id) ~= nil
            })
        end

        return result
    end

    BuyWeaponEvent.OnServerEvent:Connect(function(player: Player, weaponId: string, currency: "Gold" | "Robux")
        ShopService.BuyWeapon(player, weaponId, currency)
    end)
end

function ShopService.GetDailyStore() 
    local date = os.date("*t")
    local seed = date.year * 10000 + date.month * 100 + date.day
    math.randomseed(seed)
    
    local pool = {}

    for _, weapon in Weapons do 
        if weapon.InDailyStore then 
            table.insert(pool, weapon)
        end
    end

    local selected = {}
    local count = math.min(10, #pool)

    for _ = 1, count do 
        local index = math.random(1, #pool)
        table.insert(selected, pool[index])
        table.remove(pool, index)
    end

    return selected
end

function ShopService.BuyWeapon(player: Player, weaponId: string, currency: "Gold" | "Robux")
    if currency ~= "Gold" and currency ~= "Robux" then return end

    local weapon = Weapons[weaponId]
    if not weapon then return end
    
    local rarity = Rarities[weapon.Rarity]
    if not rarity then return end
    
    local inventory = PlayerService.GetInventory(player)
    if table.find(inventory, weapon.Id) then return end

    if currency == "Gold" then 
        local gold = PlayerService.GetGold(player)
        if gold < rarity.Price then return end
        PlayerService.UpdateGold(player, -rarity.Price)
    elseif currency == "Robux" then
        MarketplaceService:PromptProductPurchase(player, weapon.DeveloperProductId)

        return
    end

    PlayerService.AddToInventory(player, weaponId)

    BuyWeaponEvent:FireClient(player, weaponId)
end

return ShopService