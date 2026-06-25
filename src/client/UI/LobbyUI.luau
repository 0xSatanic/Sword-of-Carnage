local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Weapons = require(ReplicatedStorage.Shared.Modules.Weapons)

local RoundEvent: RemoteEvent = RS.Remotes.RoundEvent
local GetInventoryFunction: RemoteFunction = RS.Remotes.GetInventoryFunction
local GetQuestProgressFunction: RemoteFunction = RS.Remotes.GetQuestProgressFunction
local ClaimQuestFunction: RemoteFunction = RS.Remotes.ClaimQuestFunction
local GetDailyStoreFunction: RemoteFunction = RS.Remotes.GetDailyStoreFunction
local QuestProgressEvent: RemoteEvent = RS.Remotes.QuestProgressEvent
local BuyWeaponEvent: RemoteEvent = RS.Remotes.BuyWeaponEvent
local EquipWeaponEvent: RemoteEvent = RS.Remotes.EquipWeaponEvent
local MapVoteEvent: RemoteEvent = RS.Remotes.MapVoteEvent

local player = Players.LocalPlayer

local ui = {} :: {
	Gui: ScreenGui,
	Play: Frame,
	SideBar: Frame,
	Shop: Frame,
	Inventory: Frame,
	Quest: Frame,
	MapVote: Frame,
	Gold: TextLabel,
}

local shopUi = {} :: {
	Close: TextButton,
	DailyStore: Frame,
	DailyScroll: ScrollingFrame,
	DailyItemTemplate: Frame,
}

local inventoryUi = {} :: {
	Close: TextButton,
	InventoryScroll: Frame,
	ItemTemplate: TextButton,
}

local questUi = {} :: {
	Close: TextButton,
	DailyQuestScroll: Frame,
	QuestTemplate: Frame,
}

local mapVoteUi = {} :: {
	Vote: Frame,
	Close: TextButton,
	MapVoteTemplate: ImageButton,
	MapVoteInit: boolean,
}

local LobbyUI = {}

local equippedWeapon

local function closeAll()
	ui.Shop.Visible = false
	ui.Inventory.Visible = false
	ui.Quest.Visible = false
end

function LobbyUI.Init()
	local playerGui = player:WaitForChild("PlayerGui")
	ui.Gui = playerGui:WaitForChild("LobbyUI")
	ui.Play = ui.Gui:WaitForChild("Play")
	ui.SideBar = ui.Gui:WaitForChild("SideBar")
	ui.Shop = ui.Gui:WaitForChild("Shop")
	ui.Quest = ui.Gui:WaitForChild("Quest")
	ui.MapVote = ui.Gui:WaitForChild("MapVote")
	ui.Gold = ui.Gui:WaitForChild("Gold")
	ui.Inventory = ui.Gui:WaitForChild("Inventory")

	task.spawn(function()
		ui.Gold.Text = "$" .. player:WaitForChild("leaderstats").Gold.Value
	end)

	ui.Play.Visible = workspace:GetAttribute("Status") == "Game"

	ui.SideBar.Shop.MouseButton1Click:Connect(function()
		local isOpen = ui.Shop.Visible
		closeAll()
		ui.Shop.Visible = not isOpen

		if ui.Shop.Visible then
			local items = GetDailyStoreFunction:InvokeServer()
			LobbyUI.RenderDailyStore(items)
		end
	end)

	ui.SideBar.Inventory.MouseButton1Click:Connect(function()
		local isOpen = ui.Inventory.Visible
		closeAll()
		ui.Inventory.Visible = not isOpen

		if ui.Inventory.Visible then
			local inventory = GetInventoryFunction:InvokeServer()

			equippedWeapon = inventory.EquippedWeapon
			LobbyUI.RenderInventory(inventory.Weapons)
		end
	end)

	ui.SideBar.Quest.MouseButton1Click:Connect(function()
		local isOpen = ui.Quest.Visible
		closeAll()
		ui.Quest.Visible = not isOpen
	end)

	ui.Play.Button.MouseButton1Click:Connect(function()
		RoundEvent:FireServer()
		closeAll()
		ui.Gui.Enabled = false
	end)

	shopUi.Close = ui.Shop:WaitForChild("Navbar"):WaitForChild("Close")
	shopUi.DailyStore = ui.Shop:WaitForChild("DailyStore")
	shopUi.DailyScroll = shopUi.DailyStore:WaitForChild("DailyScroll")
	shopUi.DailyItemTemplate = shopUi.DailyScroll:WaitForChild("DailyItemTemplate")

	shopUi.Close.MouseButton1Click:Connect(function()
		ui.Shop.Visible = false
	end)

	inventoryUi.Close = ui.Inventory:WaitForChild("Navbar"):WaitForChild("Close")
	inventoryUi.InventoryScroll = ui.Inventory:WaitForChild("InventoryScroll")
	inventoryUi.ItemTemplate = inventoryUi.InventoryScroll:WaitForChild("ItemTemplate")

	inventoryUi.Close.MouseButton1Click:Connect(function()
		ui.Inventory.Visible = false
	end)

	questUi.Close = ui.Quest:WaitForChild("Navbar"):WaitForChild("Close")
	questUi.DailyQuestScroll = ui.Quest:WaitForChild("DailyQuestScroll")
	questUi.QuestTemplate = questUi.DailyQuestScroll:WaitForChild("QuestTemplate")

	questUi.Close.MouseButton1Click:Connect(function()
		ui.Quest.Visible = false
	end)

	local quests = GetQuestProgressFunction:InvokeServer()

	for _, questProgress in quests do
		local questItem = questUi.QuestTemplate:Clone()
		questItem.Quest.Text = questProgress.Quest.DisplayName
		questItem.Reward.Text = "+ " .. questProgress.Quest.Reward.Gold .. "$"
		questItem.ProgressBackground.ProgressText.Text = questProgress.Progress .. " / " .. questProgress.Quest.Target
		questItem.ProgressBackground.Progress.Size =
			UDim2.fromScale(questProgress.Progress / questProgress.Quest.Target, 1)

		if questProgress.Claimed then
			questItem.Claim.Text = "Claimmed"
		end

		questItem.Claim.MouseButton1Click:Connect(function()
			local success = ClaimQuestFunction:InvokeServer(questProgress.Quest.Id)

			if success then
				questItem.Claim.Text = "Claimmed"
			end
		end)

		questItem.Name = questProgress.Quest.Id
		questItem.Visible = true
		questItem.Parent = questUi.DailyQuestScroll
	end

	mapVoteUi.Close = ui.MapVote:WaitForChild("Close")
	mapVoteUi.Vote = ui.MapVote:WaitForChild("Vote")
	mapVoteUi.MapVoteTemplate = mapVoteUi.Vote:WaitForChild("MapVoteTemplate")

	mapVoteUi.Close.MouseButton1Click:Connect(function()
		ui.MapVote.Visible = false
	end)

	MapVoteEvent.OnClientEvent:Connect(function(mapVote)
		if mapVoteUi.MapVoteInit then
			for _, map in mapVote do
				local mapVoteButton = mapVoteUi.Vote:FindFirstChild(map.MapId)
				mapVoteButton.VoteAmount.Text = map.Vote
			end
		else
			for _, child in mapVoteUi.Vote:GetChildren() do
				if child.Name ~= "MapVoteTemplate" and child:IsA("ImageButton") then
					child:Destroy()
				end
			end

			for _, map in mapVote do
				local mapVoteButton = mapVoteUi.MapVoteTemplate:Clone()
				mapVoteButton.Parent = mapVoteUi.Vote
				mapVoteButton.Image = map.MapImage
				mapVoteButton.VoteAmount.Text = map.Vote
				mapVoteButton.Visible = true
				mapVoteButton.Name = map.MapId

				mapVoteButton.MouseButton1Click:Connect(function()
					MapVoteEvent:FireServer(map.MapId)
				end)
			end
		end

		ui.MapVote.Visible = true
		mapVoteUi.MapVoteInit = true
	end)
end

function LobbyUI.OpenUI()
	ui.Gui.Enabled = true
end

function LobbyUI.RenderInventory(inventory)
	for _, child in inventoryUi.InventoryScroll:GetChildren() do
		if child.Name ~= "ItemTemplate" and child:IsA("TextButton") then
			child:Destroy()
		end
	end

	for _, item in inventory do
		local weapon = Weapons[item]

		local card = inventoryUi.ItemTemplate:Clone()
		card.ItemImage.Image = weapon.Icon
		card.Name = item
		card.ItemName.Text = weapon.DisplayName
		card.Visible = true
		card.Parent = inventoryUi.InventoryScroll

		if weapon.Id == equippedWeapon then
			card.BorderColor3 = Color3.fromRGB(255, 157, 0)
		end

		card.MouseButton1Click:Connect(function()
			local oldEquippedWeaponCard: TextButton = inventoryUi.InventoryScroll:FindFirstChild(equippedWeapon)
			oldEquippedWeaponCard.BorderColor3 = Color3.fromRGB(255, 255, 255)

			card.BorderColor3 = Color3.fromRGB(255, 157, 0)

			EquipWeaponEvent:FireServer(weapon.Id)

			equippedWeapon = weapon.Id
		end)
	end
end

function LobbyUI.RenderDailyStore(items)
	for _, child in shopUi.DailyScroll:GetChildren() do
		if child:IsA("Frame") and child.Name ~= "DailyItemTemplate" then
			child:Destroy()
		end
	end

	for _, item in items do
		local card = shopUi.DailyItemTemplate:Clone()
		card.GoldBuy.Text = "$" .. item.Rarity.Price
		card.RobuxBuy.Text = "" .. item.Rarity.RobuxPrice
		card.ItemImage.Image = item.Weapon.Icon
		card.ItemName.Text = item.Weapon.DisplayName
		card.ItemRarity.Text = item.Rarity.DisplayName
		card.ItemRarity.BackgroundColor3 = item.Rarity.Color
		card.Visible = true
		card.Name = item.Weapon.Id
		card.Parent = shopUi.DailyScroll

		if item.Owned then
			card.GoldBuy.Text = "Owned"
			card.RobuxBuy.Text = "Owned"
			card.GoldBuy.Active = false
			card.RobuxBuy.Active = false
		else
			card.GoldBuy.MouseButton1Click:Connect(function()
				BuyWeaponEvent:FireServer(item.Weapon.Id, "Gold")
			end)

			card.RobuxBuy.MouseButton1Click:Connect(function()
				BuyWeaponEvent:FireServer(item.Weapon.Id, "Robux")
			end)
		end
	end
end

workspace:GetAttributeChangedSignal("Status"):Connect(function()
	if not ui.Gui then
		return
	end

	ui.Gui.Enabled = true
	ui.MapVote.Visible = workspace:GetAttribute("Status") == "Map Voting"
	ui.Play.Visible = workspace:GetAttribute("Status") == "Game"
end)

player:WaitForChild("leaderstats").Gold.Changed:Connect(function(newValue)
	ui.Gold.Text = "$" .. newValue
end)

QuestProgressEvent.OnClientEvent:Connect(function(id: string, progress: number, target: number)
	local questItem = questUi.DailyQuestScroll:FindFirstChild(id)

	questItem.ProgressBackground.ProgressText.Text = progress .. " / " .. target
	questItem.ProgressBackground.Progress.Size = UDim2.fromScale(progress / target, 1)
end)

BuyWeaponEvent.OnClientEvent:Connect(function(weaponId: string)
	for _, child in shopUi.DailyScroll:GetChildren() do
		if child:IsA("Frame") and child.Name == weaponId then
			child.GoldBuy.Text = "Owned"
			child.RobuxBuy.Text = "Owned"
			child.GoldBuy.Active = false
			child.RobuxBuy.Active = false
		end
	end
end)

return LobbyUI
