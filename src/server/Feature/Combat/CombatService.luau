local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerScriptService = game:GetService("ServerScriptService")
local PlayerService = require(ServerScriptService.Feature.Player.PlayerService)
local CombatClass = require(script.Parent.CombatClass)
local CombatEvent: RemoteEvent = RS.Remotes.CombatEvent
local CombatInitEvent: RemoteEvent = RS.Remotes.CombatInitEvent
local HitEvent: RemoteEvent = RS.Remotes.HitEvent
local KillEvent: BindableEvent = RS.Remotes.KillEvent

local tempConfig = {
	HitboxDelay = 0.25,
	HitCooldownTime = 0.6,
	AttackDuration = 0.4,
	FinalHitCooldownTime = 1.25,
	ComboTimeout = 1.5,
	BlockHitReset = 1.5,
	ComboLength = 3,
	Damage = 20,
	WalkSpeed = 19,
	BlockWalkSpeed = 6,
}

local CombatService = {}
local Combats: { [number]: CombatClass.CombatClass } = {}

function CombatService.Init(player: Player)
	local combatObj = CombatClass.new(player)
	Combats[player.UserId] = combatObj

	local equippedSword = PlayerService.GetEquippedWeapon(player)

	local sword: Tool = RS.Assets.Weapon:FindFirstChild(equippedSword)

	if not sword then
		return
	end

	local char = player.Character or player.CharacterAdded:Wait()

	if char:FindFirstChildOfClass("Tool") then
		char:FindFirstChildOfClass("Tool"):Destroy()
	end

	local tool = sword:Clone()
	tool.Parent = char

	combatObj:UpdateMovementSpeed(tempConfig.WalkSpeed)

	CombatInitEvent:FireClient(player)
end

function CombatService.CleanUp(player: Player)
	if Combats[player.UserId] then
		CombatService.UnBlock(player)
		Combats[player.UserId]:UpdateMovementSpeed(16)
	end

	Combats[player.UserId] = nil

	local char = player.Character or player.CharacterAdded:Wait()

	if char:FindFirstChildOfClass("Tool") then
		char:FindFirstChildOfClass("Tool"):Destroy()
	end
end

function CombatService.Attack(player: Player)
	local combatObj = Combats[player.UserId]

	if combatObj:GetAttackOnCooldown() then
		return
	end
	combatObj:SetAttackOnCooldown(true)
	combatObj:SetState("Attacking")
	combatObj:UpdateMovementSpeed(tempConfig.BlockWalkSpeed)
	local currentCombo = combatObj:GetCombo()
	local now = tick()

	if now - combatObj.LastAttackTime > tempConfig.ComboTimeout then
		combatObj:SetCombo(1)
		currentCombo = 1
	end

	CombatEvent:FireClient(player, "Attacking", currentCombo)
	combatObj:SetLastAttackTime(now)

	-- make the damage taken by the enemy perfectly timed when the hit land
	task.delay(tempConfig.HitboxDelay, function()
		CombatService.SpawnHitbox(combatObj)
	end)

	task.delay(tempConfig.AttackDuration, function()
		combatObj:UpdateMovementSpeed(tempConfig.WalkSpeed)
		combatObj:SetState(nil)

		if combatObj.BufferedAction == "Blocking" then
			combatObj.BufferedAction = nil
			CombatService.Block(combatObj.Player)
		end
	end)

	local cooldown = currentCombo == tempConfig.ComboLength and tempConfig.FinalHitCooldownTime
		or tempConfig.HitCooldownTime

	task.delay(cooldown, function()
		if currentCombo < tempConfig.ComboLength then
			combatObj:SetCombo(currentCombo + 1)
		else
			combatObj:SetCombo(1)
		end
		combatObj:SetAttackOnCooldown(false)
	end)
end

function CombatService.TakeDamage(
	attackerObj: CombatClass.CombatClass,
	victimObj: CombatClass.CombatClass,
	damage: number
)
	if not attackerObj or not victimObj then 
		return 
	end

	if victimObj:GetState() == "Blocking" then
		local blockHit = victimObj:GetBlockHit() + 1

		victimObj:SetBlockHit(blockHit)

		if blockHit >= 3 then
			HitEvent:FireAllClients(victimObj.Hrp, "GuardBreak")

			CombatService.UnBlock(victimObj.Player)
			victimObj:SetState("Break Guard")
			victimObj:UpdateMovementSpeed(tempConfig.BlockWalkSpeed)

			task.delay(1.5, function()
				victimObj:SetState(nil)
				victimObj:UpdateMovementSpeed(tempConfig.WalkSpeed)
			end)
		else
			HitEvent:FireAllClients(victimObj.Hrp, "Blocked")
		end
	else
		HitEvent:FireAllClients(victimObj.Hrp, "Hit")
		victimObj:TakeDamage(damage)

		local humanoid = victimObj:GetHumanoid()

		if humanoid.Health <= 0 then
			KillEvent:Fire(attackerObj.Player, victimObj.Player)
		end
	end
end

function CombatService.Block(player: Player)
	local combatObj = Combats[player.UserId]

	local now = tick()

	if now - combatObj:GetLastBlockTime() > tempConfig.BlockHitReset then
		combatObj:SetBlockHit(0)
	end

	CombatEvent:FireClient(player, "Blocking")
	combatObj:UpdateMovementSpeed(tempConfig.BlockWalkSpeed)
	combatObj:SetState("Blocking")
end

function CombatService.UnBlock(player: Player)
	local combatObj = Combats[player.UserId]

	if combatObj:GetState() ~= "Blocking" then
		return
	end

	CombatEvent:FireClient(player, "UnBlocking")
	combatObj:SetLastBlockTime(tick())
	combatObj:UpdateMovementSpeed(tempConfig.WalkSpeed)
	combatObj:SetState(nil)
end

function CombatService.SpawnHitbox(attackerObj: CombatClass.CombatClass)
	local Hitbox = Instance.new("Part")
	Hitbox.Parent = workspace
	Hitbox.Size = Vector3.new(6, 6, 5)
	Hitbox.Anchored = true
	Hitbox.CanCollide = false
	Hitbox.CFrame = attackerObj.Hrp.CFrame * CFrame.new(0, 0, -3)
	Hitbox.Transparency = 1

	-- only for development purpose
	local npcHitCD = false

	Hitbox.Touched:Connect(function(hit)
		if hit.Parent.Name == attackerObj.Player.Name or not hit.Parent:FindFirstChild("Humanoid") then
			return
		end

		local enemy = Players:GetPlayerFromCharacter(hit.Parent)

		if not enemy or not enemy.UserId then
			-- only for development purpose
			if RunService:IsStudio() then
				if npcHitCD then
					return
				end
				npcHitCD = true
				if hit.Parent:GetAttribute("state") == "Blocking" then
					HitEvent:FireAllClients(hit.Parent.HumanoidRootPart, "Blocked")
				else
					HitEvent:FireAllClients(hit.Parent.HumanoidRootPart, "Hit")
				end
				hit.Parent.Humanoid:TakeDamage(tempConfig.Damage)

				task.delay(0.8, function()
					npcHitCD = false
				end)
			end

			return
		end

		local victimObj = Combats[Players:GetPlayerFromCharacter(hit.Parent).UserId]
		
		if not victimObj then
			return
		end

		if attackerObj:GetHitCD(enemy.UserId) then
			return
		end

		attackerObj:SetHitCD(enemy.UserId, true)
		
		CombatService.TakeDamage(attackerObj, victimObj, tempConfig.Damage)

		task.delay(tempConfig.HitCooldownTime, function()
			attackerObj:SetHitCD(enemy.UserId, false)
		end)
	end)

	game.Debris:AddItem(Hitbox, tempConfig.HitCooldownTime)
end

CombatEvent.OnServerEvent:Connect(function(player: Player, state: string)
	local combatObj = Combats[player.UserId]

	if not combatObj then
		return
	end

	local currentState = combatObj:GetState()
	if currentState ~= nil then
		if currentState == "Blocking" then
			if state == "UnBlocking" then
				CombatService.UnBlock(player)
			end
		else
			if state == "Blocking" then
				combatObj:SetBufferedAction("Blocking")
			else
				combatObj:SetBufferedAction(nil)
			end
		end
		return
	end

	if state == "Attacking" then
		CombatService.Attack(player)
	end

	if state == "Blocking" then
		CombatService.Block(player)
	end
end)

return CombatService
