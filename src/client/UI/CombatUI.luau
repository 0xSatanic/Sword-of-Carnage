-- strict

local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local _StarterGui = game:GetService("StarterGui")
local UserInputService = game:GetService("UserInputService")
local RoundEvent: RemoteEvent = RS.Remotes.RoundEvent
local RoundDataFunction: RemoteFunction = RS.Remotes.RoundDataFunction
local player = Players.LocalPlayer

local ui = {} :: {
	Gui: typeof(_StarterGui.CombatUI),
	KillCount: Frame,
	KillStreak: Frame,
	Leaderboard: Frame,
	RoundTimer: Frame,
	PlayerDataTemplate: Frame,
	ControllInformation: Frame
}

local CombatUI = {}

function CombatUI.Init()
	local playerGui = player:WaitForChild("PlayerGui")
	ui.Gui = playerGui:WaitForChild("CombatUI") :: typeof(_StarterGui.CombatUI)
	ui.KillCount = ui.Gui:WaitForChild("KillCount")
	ui.KillStreak = ui.Gui:WaitForChild("KillStreak")
	ui.Leaderboard = ui.Gui:WaitForChild("Leaderboard")
	ui.RoundTimer = ui.Gui:WaitForChild("RoundTimer")
	ui.PlayerDataTemplate = ui.Leaderboard:WaitForChild("PlayerDataTemplate")
	ui.ControllInformation = ui.Gui:WaitForChild("ControllInformation")

	local roundData = RoundDataFunction:InvokeServer()

	for userId: number, joinRound: boolean in pairs(roundData.Players) do
		if not joinRound then
			continue
		end

		local userData = Players:GetPlayerByUserId(userId)
		local thumbnail, _ =
			Players:GetUserThumbnailAsync(userId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size60x60)

		local playerData = ui.PlayerDataTemplate:Clone()
        playerData.Visible = true
		playerData.Name = userId
		playerData.Image.ImageLabel.Image = thumbnail
		playerData.Kill.Text = roundData.Kills[userId]
		playerData.PlayerName.Text = userData.Name
		playerData.Parent = ui.Leaderboard
	end

	if not UserInputService.TouchEnabled then
		ui.ControllInformation.Visible = true
	end
end

function CombatUI.UpdateTimer()
	if not ui.Gui then return end
	local status = workspace:GetAttribute("Status")
	local clock = workspace:GetAttribute("Clock")

	if status ~= "Waiting Player" then
		local m = math.floor(clock / 60)
		local s = clock % 60

		ui.RoundTimer.TextLabel.Text = string.format("%d : %02d", m, s)
	else
		ui.RoundTimer.TextLabel.Text = "Waiting other player"
	end
end

workspace:GetAttributeChangedSignal("Status"):Connect(CombatUI.UpdateTimer)
workspace:GetAttributeChangedSignal("Clock"):Connect(CombatUI.UpdateTimer)

RoundEvent.OnClientEvent:Connect(function(roundData)
	if not ui.Gui then return end
	for userId: number, joinRound: boolean in pairs(roundData.Players) do
		if not joinRound then
			continue
		end

		local userData = Players:GetPlayerByUserId(userId)
		
		local playerData
		if not ui.Leaderboard:FindFirstChild(userId) then

			local thumbnail, _ = Players:GetUserThumbnailAsync(userId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size60x60)

			playerData = ui.PlayerDataTemplate:Clone()
            playerData.Visible = true
			playerData.Name = userId
			playerData.Image.ImageLabel.Image = thumbnail
			playerData.PlayerName.Text = userData.Name
			playerData.Parent = ui.Leaderboard
        else 
            playerData = ui.Leaderboard:FindFirstChild(userId)
        end

        playerData.Kill.Text = roundData.Kills[userId]
	end

	local cards = {}

	for _, child in ui.Leaderboard:GetChildren() do 
		if child:IsA("Frame") and child.Name ~= "PlayerDataTemplate" then
			if not roundData.Players[child.Name] then 
				child:Destroy()
			else 
				table.insert(cards, child)
			end
		end
	end

	table.sort(cards, function(a, b)
		local killsA = roundData.Kills[a.Name] or 0
		local killsB = roundData.Kills[b.Name] or 0
		return killsA > killsB
	end)

	for i, card in cards do 
		card.LayoutOrder = i
	end

	if roundData.Players[tostring(player.UserId)] then	
		ui.KillStreak.TextLabel.Text = "🔥 " .. roundData.KillStreak[tostring(player.UserId)]
		ui.KillCount.TextLabel.Text = "⚔ " .. roundData.Kills[tostring(player.UserId)]
	end
end)

return CombatUI
