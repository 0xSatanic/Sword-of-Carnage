local player = game:GetService("Players").LocalPlayer
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local MobileControllEvent: BindableEvent = ReplicatedStorage.Remotes.MobileControllEvent

local ui = {} :: {
	Gui: ScreenGui,
	Attack: TextButton,
	Block: TextButton,
}

local MobileControllUI = {}

local function setUpCharacter(char)
	if not UserInputService.TouchEnabled then
		return
	end

	char.ChildAdded:Connect(function(child: Instance)
		if child:IsA("Tool") then
			ui.Gui.Enabled = true
		end
	end)

	char.ChildRemoved:Connect(function(child: Instance)
		if child:IsA("Tool") then
			ui.Gui.Enabled = false
		end
	end)
end

function MobileControllUI.Init()
	local playerGui = player:WaitForChild("PlayerGui")
	ui.Gui = playerGui:WaitForChild("MobileControllUI")
	ui.Attack = ui.Gui:WaitForChild("Attack")
	ui.Block = ui.Gui:WaitForChild("Block")

	ui.Attack.MouseButton1Down:Connect(function()
		MobileControllEvent:Fire("Attacking")
	end)

	ui.Block.MouseButton1Down:Connect(function()
		MobileControllEvent:Fire("Blocking")
	end)

	ui.Block.MouseButton1Up:Connect(function()
		MobileControllEvent:Fire("UnBlocking")
	end)
end

player.CharacterAdded:Connect(setUpCharacter)

player.CharacterRemoving:Connect(function()
	ui.Gui.Enabled = false
end)

if player.Character then
	setUpCharacter(player.Character)
end

return MobileControllUI
