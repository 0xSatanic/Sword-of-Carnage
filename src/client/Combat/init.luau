--!strict

local UIS = game:GetService("UserInputService")
local RS = game:GetService("ReplicatedStorage")
local player = game.Players.LocalPlayer
local CombatEvent: RemoteEvent = RS.Remotes.CombatEvent
local CombatInitEvent: RemoteEvent = RS.Remotes.CombatInitEvent
local HitEvent: RemoteEvent = RS.Remotes.HitEvent
local MobileControllEvent: BindableEvent = RS.Remotes.MobileControllEvent
local AnimationFolder: Folder = RS.Assets.Animations
local SwingSound: Sound = RS.Assets.Sounds.Swing

local HitSound: Sound = RS.Assets.Sounds.Hit
local HitVFX: Attachment = RS.Assets.VFX.Hit
local BlockSound: Sound = RS.Assets.Sounds.Block
local BlockVFX: Attachment = RS.Assets.VFX.Block
local GuardBreakSound: Sound = RS.Assets.Sounds.GuardBreak
local GuardBreakVFX: Attachment = RS.Assets.VFX.GuardBreak

local char: Model
local tool: Tool
local hum: Humanoid
local animator: Animator

local Combat = {}
local tracks = {}
local useWeapon = false
local connections: { RBXScriptConnection } = {}

function Combat.CleanUp()
	for _, c in connections do
		c:Disconnect()
	end
	table.clear(connections)
end

function Combat.Init()
	Combat.CleanUp()
	for _, v in pairs(AnimationFolder:GetChildren()) do
		if v:IsA("Animation") then 
			tracks[v.Name] = animator:LoadAnimation(v :: Animation)
		end
	end

	local BlockAudio = BlockSound:Clone()
	local HitAudio = HitSound:Clone()
	local GuardBreakAudio = GuardBreakSound:Clone()

	Combat.InitWeapon()

	if UIS.TouchEnabled then
		table.insert(
			connections,
			MobileControllEvent.Event:Connect(function(state: string)
				CombatEvent:FireServer(state)
			end)
		)
	else
		table.insert(
			connections,
			UIS.InputBegan:Connect(function(i, e: boolean)
				if e or not useWeapon then
					return
				end

				if i.UserInputType == Enum.UserInputType.MouseButton1 then
					CombatEvent:FireServer("Attacking")
				end

				if i.KeyCode == Enum.KeyCode.Q then
					CombatEvent:FireServer("Blocking")
				end
			end)
		)

		table.insert(
			connections,
			UIS.InputEnded:Connect(function(i, e: boolean)
				if e or not useWeapon then
					return
				end

				if i.KeyCode == Enum.KeyCode.Q then
					CombatEvent:FireServer("UnBlocking")
				end
			end)
		)
	end

	table.insert(
		connections,
		CombatEvent.OnClientEvent:Connect(function(state: string, combo: number)
			if state == "Attacking" then
				tracks["M" .. combo]:Play()

				local swing = SwingSound:Clone()
				swing.Parent = tool
				SwingSound:Play()

				game.Debris:AddItem(swing, 2)
			elseif state == "Blocking" then
				tracks["Block"]:Play()
			elseif state == "UnBlocking" then
				tracks["Block"]:Stop()
			end
		end)
	)

	table.insert(
		connections,
		HitEvent.OnClientEvent:Connect(function(hrp: Part, hitResult: "Hit" | "Blocked" | "GuardBreak")
			local VFX

			if hitResult == "Blocked" then
				BlockAudio.Parent = hrp
				BlockAudio:Play()
				VFX = BlockVFX:Clone()
			elseif hitResult == "GuardBreak" then
				GuardBreakAudio.Parent = hrp
				GuardBreakAudio:Play()
				VFX = GuardBreakVFX:Clone()
			else 
				HitAudio.Parent = hrp
				HitAudio:Play()
				VFX = HitVFX:Clone()
			end

			VFX.Parent = hrp

			for _, v in VFX:GetChildren() do
				if v:IsA("ParticleEmitter") then
					v:Emit(v:GetAttribute("EmitCount") :: number)
				end
			end

			game.Debris:AddItem(VFX, 1)
		end)
	)
end

function Combat.InitWeapon()
	table.insert(
		connections,
		tool.Equipped:Connect(function()
			useWeapon = true
			tracks["Idle"]:Play()
		end)
	)

	table.insert(
		connections,
		tool.Unequipped:Connect(function()
			useWeapon = false
			tracks["Idle"]:Stop()
		end)
	)
end

CombatInitEvent.OnClientEvent:Connect(function()
	char = player.Character or player.CharacterAdded:Wait()
	tool = char:FindFirstChildOfClass("Tool") :: Tool
	if not tool then
		return
	end
	hum = char:WaitForChild("Humanoid") :: Humanoid
	animator = hum:WaitForChild("Animator") :: Animator

	Combat.Init()
end)

return Combat
