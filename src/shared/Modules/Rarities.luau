--!strict

export type Rarity = {
	DisplayName: string,
	Color: Color3,
	Price: number,
	RobuxPrice: number,
}

local Rarities: { [string]: Rarity } = {
	Common = {
		DisplayName = "Common",
		Color = Color3.fromRGB(116, 107, 117),
		Price = 500,
		RobuxPrice = 40,
	},
	Rare = {
		DisplayName = "Rare",
		Color = Color3.fromRGB(50, 65, 234),
		Price = 2000,
		RobuxPrice = 100,
	},
	Epic = {
		DisplayName = "Epic",
		Color = Color3.fromRGB(197, 27, 215),
		Price = 6500,
		RobuxPrice = 200,
	},
	Legendary = {
		DisplayName = "Legendary",
		Color = Color3.fromRGB(255, 213, 0),
		Price = 12000,
		RobuxPrice = 350,
	},
}

return Rarities
