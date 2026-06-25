local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local PlayerService = require(ServerScriptService.Feature.Player.PlayerService)
local Quests = require(ReplicatedStorage.Shared.Modules.Quests)

local GetQuestProgressFunction: RemoteFunction = ReplicatedStorage.Remotes.GetQuestProgressFunction
local ClaimQuestFunction: RemoteFunction = ReplicatedStorage.Remotes.ClaimQuestFunction
local QuestProgressEvent: RemoteEvent = ReplicatedStorage.Remotes.QuestProgressEvent


local QuestService = {}

function QuestService.Init(player: Player) 
    local quest = PlayerService.GetQuest(player, "DailyQuest")
    local today = os.date("%Y-%m-%d")

    if quest.Date ~= today then 
        PlayerService.ResetQuest(player, today, "DailyQuest")
    end
end

function QuestService.GetDailyQuest(): { Quests.Quest }
	local date = os.date("*t")
	local seed = date.year * 10000 + date.month * 100 + date.day
	math.randomseed(seed)

	local pool = table.clone(Quests)
	local selected = {}

	for _ = 1, 3 do
		local index = math.random(1, #pool)
		table.insert(selected, pool[index])
		table.remove(pool, index)
	end

	return selected
end

function QuestService.GetDailyQuestProgress(player: Player) 
    local data = PlayerService.GetQuest(player, "DailyQuest")
    local quests = QuestService.GetDailyQuest()
    local result = {}

    for _, quest in quests do 
        table.insert(result, {
            Quest = quest,
            Progress = data.Progress[quest.Id] or 0,
            Claimed = data.Claimed[quest.Id] or false
        })
    end

    return result
end

function QuestService.ClaimDailyQuest(player: Player, questId :string) 
    local data = PlayerService.GetQuest(player, "DailyQuest")
    local quests = QuestService.GetDailyQuest()

    for _, quest in quests do 
        if quest.Id ~= questId then continue end
        if data.Claimed[quest.Id] then continue end

        if data.Progress[questId] >= quest.Target then 
            PlayerService.UpdateGold(player, quest.Reward.Gold)
            PlayerService.UpdateQuestProgress(player, "DailyQuest" , questId, data.Progress[questId] or 0, true)

            return true
        end
    end

    return false
end

function QuestService.UpdateProgress(player: Player, questTargetType: Quests.QuestType, amount : number?) 
    local questData = PlayerService.GetQuest(player, "DailyQuest")
    local today = os.date("%Y-%m-%d")

    if questData.Date ~= today then 
        QuestService.Init(player)
    end

    local quests = QuestService.GetDailyQuest() 
    local increment = amount or 1

    for _, quest in quests do 
        if quest.TargetType ~= questTargetType then continue end
        if questData.Claimed[quest.Id] then continue end

        local progress = questData.Progress[quest.Id] or 0
        local newProgress = math.min(progress + increment, quest.Target)

        PlayerService.UpdateQuestProgress(player, "DailyQuest", quest.Id, newProgress, questData.Claimed[quest.Id] or false)
        QuestProgressEvent:FireClient(player, quest.Id, newProgress, quest.Target)
    end
end

GetQuestProgressFunction.OnServerInvoke = function(player: Player) 
    return QuestService.GetDailyQuestProgress(player)
end

ClaimQuestFunction.OnServerInvoke = function(player: Player, questId: string) 
    return QuestService.ClaimDailyQuest(player, questId)
end

return QuestService
