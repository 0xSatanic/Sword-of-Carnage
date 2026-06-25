--!strict
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SSS = game:GetService("ServerScriptService")
local ServerScriptService = game:GetService("ServerScriptService")
local Maps = require(ReplicatedStorage.Shared.Modules.Maps)
local CombatService = require(SSS.Feature.Combat.CombatService)
local PlayerService = require(ServerScriptService.Feature.Player.PlayerService)
local QuestService = require(ServerScriptService.Feature.Quest.QuestService)

local RoundEvent: RemoteEvent = RS.Remotes.RoundEvent
local KillEvent: BindableEvent = RS.Remotes.KillEvent
local MapVoteEvent: RemoteEvent = RS.Remotes.MapVoteEvent
local SpectateEvent: RemoteEvent = RS.Remotes.SpectateEvent

local RoundDataFunction: RemoteFunction = RS.Remotes.RoundDataFunction

local RoundService = {}

local Config = {
	RoundDuration = 300,
	IntermissionDuration = 10,
	VotingDuration = 15,
	MinPlayers = RunService:IsStudio() and 1 or 2,
	RoundParticipationGold = 40,
	RoundWinnerGold = 80,
	KillGold = 15,
}

local CurrentRound = {
	Status = "Waiting Player",
	MapName = "",
	Players = {},
	Kills = {},
	KillStreak = {},
	StartTime = 0,
}

function RoundService.Init()
	task.spawn(function()
		while true do
			if #Players:GetPlayers() >= Config.MinPlayers then
				RoundService.StartMapVoting()
				RoundService.StartRound()
				RoundService.StartIntermission()
			else
				print("Waiting for other players")
				workspace:SetAttribute("Status", "Waiting Player")
				CurrentRound.Status = "Waiting Player"
				task.wait(1)
			end
		end
	end)
end

function RoundService.BroadcastRoundData()
	RoundEvent:FireAllClients(CurrentRound)
end

function RoundService.StartRound()
	CurrentRound.Status = "Game"
	CurrentRound.StartTime = time()
	CurrentRound.Players = {}
	CurrentRound.Kills = {}
	CurrentRound.KillStreak = {}

	Players.CharacterAutoLoads = false
	workspace:SetAttribute("Status", "Game")

	RoundService.BroadcastRoundData()
	for i = Config.RoundDuration, 1, -1 do
		workspace:SetAttribute("Clock", i)
		task.wait(1)
	end
end

function RoundService.StartIntermission()
	Players.CharacterAutoLoads = true

	local winnerId = nil
	local highestKills = -1

	for userId, kills: number in CurrentRound.Kills :: { [number]: number } do
		if kills > highestKills then
			highestKills = kills
			winnerId = userId
		end
	end

	for userId in pairs(CurrentRound.Players) do
		QuestService.UpdateProgress(Players:GetPlayerByUserId(userId), "Play", 1)
		PlayerService.UpdateGold(Players:GetPlayerByUserId(userId), Config.RoundParticipationGold)

		if userId == winnerId then
			PlayerService.UpdateGold(Players:GetPlayerByUserId(userId), Config.RoundWinnerGold)
			PlayerService.UpdateWin(Players:GetPlayerByUserId(userId))
			QuestService.UpdateProgress(Players:GetPlayerByUserId(userId), "Win", 1)
		end
	end

	for _, player: Player in Players:GetPlayers() do
		CombatService.CleanUp(player)

		local char = player.Character or player.CharacterAdded:Wait()
		if not char then
			continue
		end

		local humanoid = char:WaitForChild("Humanoid") :: Humanoid
		humanoid.Health = humanoid.MaxHealth
		char:PivotTo(game.Workspace.Lobby.SpawnLocation.CFrame * CFrame.new(0, 2, 0))
	end

	local activeMap: Model = game.Workspace:FindFirstChild("ActiveMap")
	if activeMap then
		activeMap:Destroy()
	end

	CurrentRound.Status = "Intermission"
	CurrentRound.Players = {}
	CurrentRound.Kills = {}
	CurrentRound.KillStreak = {}
	CurrentRound.StartTime = 0
	CurrentRound.MapName = ""

	workspace:SetAttribute("Status", "Intermission")

	for i = Config.IntermissionDuration, 1, -1 do
		workspace:SetAttribute("Clock", i)
		task.wait(1)
	end
end

function RoundService.StartMapVoting()
	workspace:SetAttribute("Status", "Map Voting")
	CurrentRound.Status = "Map Voting"

	local PlayerVote: { [number]: string } = {}
	local votes: { [string]: number } = {}

	local pool = table.clone(Maps)
	local mapCandidates = {}

	for _ = 1, 3 do
		local index = math.random(1, #pool)
		table.insert(mapCandidates, pool[index])
		table.remove(pool, index)
	end

	for _, map in mapCandidates do
		votes[map.Id] = 0
	end

	local function BroadcastVotes() 
		local data = {}
		
		for _, map in mapCandidates do 
			table.insert(data, {
				MapId = map.Id,
				MapImage = map.Image,
				Vote = votes[map.Id],
			})
		end
		
		MapVoteEvent:FireAllClients(data)
	end

	BroadcastVotes() 

	local VoteConnection = MapVoteEvent.OnServerEvent:Connect(function(player: Player, mapId: string)
		local isValid = false
		for _, map in mapCandidates do
			if map.Id == mapId then
				isValid = true
				break
			end
		end

		if not isValid then
			return
		end

		if PlayerVote[player.UserId] then
			votes[PlayerVote[player.UserId]] -= 1
		end

		PlayerVote[player.UserId] = mapId
		votes[mapId] += 1

		BroadcastVotes() 
	end)

	for i = Config.VotingDuration, 1, -1 do
		workspace:SetAttribute("Clock", i)
		task.wait(1)
	end

	VoteConnection:Disconnect()

	local WinnerMap
	local highestVote = -1

	for mapName, voteCount in votes do 
		if voteCount > highestVote then 
			WinnerMap = mapName
			highestVote = voteCount
		end
	end

	local selectedMap:Model = game:GetService('ServerStorage').Maps[WinnerMap]:Clone()
	
	selectedMap.Name = "ActiveMap"
	selectedMap.Parent = game.Workspace

	CurrentRound.MapName = WinnerMap
end

function RoundService.JoinRound(player: Player)
	if CurrentRound.Status ~= "Game" then
		return
	end

	if not CurrentRound.Players[player.UserId] then
		CurrentRound.Players[player.UserId] = true
		CurrentRound.Kills[player.UserId] = 0
		CurrentRound.KillStreak[player.UserId] = 0
	end

	local spawnFolder: Folder = game.Workspace["ActiveMap"].Spawn

	local spawnPoint: Part = spawnFolder:FindFirstChild(tostring(math.random(1, #spawnFolder:GetChildren()))) :: Part

	local char = player.Character or player.CharacterAdded:Wait()

	char:PivotTo(spawnPoint.CFrame)

	CombatService.Init(player)

	RoundService.BroadcastRoundData()
end

function RoundService.KillPeople(killer: Player, victim: Player)
	if not CurrentRound.Players[killer.UserId] or CurrentRound.Status ~= "Game" then
		return
	end

	CurrentRound.Kills[killer.UserId] += 1
	CurrentRound.KillStreak[killer.UserId] += 1

	CurrentRound.KillStreak[victim.UserId] = 0

	PlayerService.UpdateGold(killer, Config.KillGold)
	PlayerService.UpdateKill(killer)

	CombatService.CleanUp(victim)

	QuestService.UpdateProgress(killer, "Kill", 1)

	SpectateEvent:FireClient(victim, killer, PlayerService.GetEquippedWeapon(killer))

	task.delay(2, function()
		local char = victim.Character

		if char then 
			char:Destroy()
		end
	end)

	RoundService.BroadcastRoundData()
end

RoundEvent.OnServerEvent:Connect(function(player: Player)
	RoundService.JoinRound(player)
end)

KillEvent.Event:Connect(function(killer: Player, victim: Player)
	RoundService.KillPeople(killer, victim)
end)

RoundDataFunction.OnServerInvoke = function()
	return CurrentRound
end

Players.PlayerRemoving:Connect(function(player: Player)
	if CurrentRound.Players[player.UserId] then
		CurrentRound.Players[player.UserId] = nil
		CurrentRound.Kills[player.UserId] = nil
		CurrentRound.KillStreak[player.UserId] = nil

		RoundService.BroadcastRoundData()
	end
end)

return RoundService