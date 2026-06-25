local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local LeaderboardFunction : BindableFunction = ReplicatedStorage.Remotes.LeaderboardFunction

local KillStore = DataStoreService:GetOrderedDataStore(RunService:IsStudio() and "Leaderboard_Kills_Test" or "Leaderboard_Kills")
local WinStore = DataStoreService:GetOrderedDataStore(RunService:IsStudio() and "Leaderboard_Wins_Test" or "Leaderboard_Wins")

local size = 50

local LeaderboardService = {}

function LeaderboardService.Init() 
    LeaderboardFunction.OnInvoke = function() 
        return LeaderboardService.GetTopPlayer()
    end
end

function LeaderboardService.UpdateKillScore(userId: number, kills: number) 
    pcall(function()
        KillStore:SetAsync(tostring(userId), kills)
    end)
end

function LeaderboardService.UpdateWinScore(userId: number, wins: number) 
    pcall(function()
        WinStore:SetAsync(tostring(userId), wins)
    end)
end

function LeaderboardService.GetTopPlayer() 
    local result = {
        Kills = {},
        Wins = {}
    }

    if RunService:IsStudio() then 
        return result
    end

    local ok, killPages = pcall(function()
        return KillStore:GetSortedAsync(false, size)
    end)

    if not ok then 
        warn("[LeaderboardService] Gagal fetch leaderboard:", killPages)
		return result
    end
    
    local winOk, winPages = pcall(function()
        return WinStore:GetSortedAsync(false, size)
    end)

    if not winOk then 
        warn("[LeaderboardService] Gagal fetch leaderboard:", winPages)
        return result
    end

    for rank, entry in killPages:GetCurrentPage() do  
        table.insert(result.Kills, {
            Rank = rank,
            PlayerName = Players:GetNameFromUserIdAsync(tonumber(entry.key)),
            Value = entry.value
        })
    end

    for rank, entry in winPages:GetCurrentPage() do 
        table.insert(result.Wins, {
            Rank = rank,
            PlayerName = Players:GetNameFromUserIdAsync(tonumber(entry.key)),
            Value = entry.value
        })
    end

    return result
end

return LeaderboardService
