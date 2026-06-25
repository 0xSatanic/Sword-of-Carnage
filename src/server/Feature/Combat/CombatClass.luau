local CombatClass = {}
CombatClass.__index = CombatClass

export type CombatClass = typeof(setmetatable(
	{} :: {
		Player: Player,
		Character: Model,
		Humanoid: Humanoid,
		Hrp: Part,
		Combo: number,
		State: string?,
		LastAttackTime: number,
		LastBlockTime: number,
		AttackOnCooldown: boolean,
		BlockHit: number,
		BufferedAction: string?,
		HitCD: { [number]: boolean },
	},
	CombatClass
))

function CombatClass.new(player: Player): CombatClass
	local self = setmetatable({}, CombatClass)
	self.Player = player
	self.Character = player.Character or player.CharacterAdded:Wait()
	self.Humanoid = self.Character:WaitForChild("Humanoid")
	self.Hrp = self.Character:WaitForChild("HumanoidRootPart")
	self.Combo = 1
	self.State = nil
	self.LastAttackTime = 0
	self.LastBlockTime = 0
	self.AttackOnCooldown = false
	self.BlockHit = 0
	self.BufferedAction = nil
	self.HitCD = {}

	return self
end

function CombatClass.GetState(self: CombatClass): string | nil
	return self.State
end

function CombatClass.SetState(self: CombatClass, state: string)
	self.State = state
end

function CombatClass.GetHitCD(self: CombatClass, userId: number)
	return self.HitCD[userId]
end

function CombatClass.SetHitCD(self: CombatClass, userId: number, value: boolean)
	self.HitCD[userId] = value
end

function CombatClass.GetCombo(self: CombatClass): number
	return self.Combo
end

function CombatClass.SetCombo(self: CombatClass, number: number)
	self.Combo = number
end

function CombatClass.GetLastAttackTime(self: CombatClass): number
	return self.LastAttackTime
end

function CombatClass.SetLastAttackTime(self: CombatClass, time: number)
	self.LastAttackTime = time
end

function CombatClass.GetLastBlockTime(self: CombatClass): number
	return self.LastBlockTime
end

function CombatClass.SetLastBlockTime(self: CombatClass, time: number)
	self.LastBlockTime = time
end

function CombatClass.GetBlockHit(self: CombatClass): number
	return self.BlockHit
end

function CombatClass.SetBlockHit(self: CombatClass, number: number)
	self.BlockHit = number
end

function CombatClass.GetAttackOnCooldown(self: CombatClass): boolean
	return self.AttackOnCooldown
end

function CombatClass.SetAttackOnCooldown(self: CombatClass)
	self.AttackOnCooldown = not self.AttackOnCooldown
end

function CombatClass.GetBufferedAction(self: CombatClass): string?
	return self.BufferedAction
end

function CombatClass.SetBufferedAction(self: CombatClass, action: string)
	self.BufferedAction = action
end

function CombatClass.GetHumanoid(self: CombatClass): Humanoid
	return self.Humanoid 
end

function CombatClass.TakeDamage(self: CombatClass, damage: number)
	self.Humanoid:TakeDamage(damage)
end

function CombatClass.UpdateMovementSpeed(self: CombatClass, speed: number)
	self.Humanoid.WalkSpeed = speed
end

return CombatClass
