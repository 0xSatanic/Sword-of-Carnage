export type QuestType = "Kill" | "Win" | "Play"

export type Quest = {
	Id: string,
	DisplayName: string,
	TargetType: QuestType,
	Target: number,
	Reward: {
		Gold: number,
	},
}

local Quests: { Quest } = {

	-- kill quest
	{
		Id = "Kill_5",
		DisplayName = "Get 5 Kills",
		TargetType = "Kill",
		Target = 5,
		Reward = {
			Gold = 80,
		},
	},
	{
		Id = "Kill_10",
		DisplayName = "Get 10 Kills",
		TargetType = "Kill",
		Target = 10,
		Reward = {
			Gold = 150,
		},
	},
	{
		Id = "Kill_20",
		DisplayName = "Get 20 Kills",
		TargetType = "Kill",
		Target = 20,
		Reward = {
			Gold = 275,
		},
	},

	-- win quest
	{
		Id = "Win_2",
		DisplayName = "Win 2 Rounds",
		TargetType = "Win",
		Target = 2,
		Reward = {
			Gold = 130,
		},
	},
	{
		Id = "Win_4",
		DisplayName = "Win 4 Rounds",
		TargetType = "Win",
		Target = 4,
		Reward = {
			Gold = 240,
		},
	},
	{
		Id = "Win_6",
		DisplayName = "Win 6 Rounds",
		TargetType = "Win",
		Target = 6,
		Reward = {
			Gold = 350,
		},
	},

	-- play quest
	{
		Id = "Play_3",
		DisplayName = "Play 3 Rounds",
		TargetType = "Play",
		Target = 3,
		Reward = {
			Gold = 75,
		},
	},
	{
		Id = "Play_5",
		DisplayName = "Play 5 Rounds",
		TargetType = "Play",
		Target = 5,
		Reward = {
			Gold = 120,
		},
	},
	{
		Id = "Play_8",
		DisplayName = "Play 8 Rounds",
		TargetType = "Play",
		Target = 8,
		Reward = {
			Gold = 180,
		},
	},
}

return Quests
