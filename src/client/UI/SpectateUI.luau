local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local LobbyUI = require(script.Parent.LobbyUI)
local Weapons = require(ReplicatedStorage.Shared.Modules.Weapons)

local player = Players.LocalPlayer
local camera = game.Workspace.CurrentCamera

local SpectateEvent: RemoteEvent = ReplicatedStorage.Remotes.SpectateEvent
local RoundEvent: RemoteEvent = ReplicatedStorage.Remotes.RoundEvent
local RespawnEvent: RemoteEvent = ReplicatedStorage.Remotes.RespawnEvent

local ui = {} :: {
	Gui: ScreenGui,
	KillerInformation: Frame,
	WeaponFrame: Frame,
	WeaponImage: ImageLabel,
	WeaponName: TextLabel,
	KillerImage: ImageLabel,
	KillerDisplayName: TextLabel,
	KillerUsername: TextLabel,
	LobbyButton: TextButton,
	RespawnButton: TextButton,
}

local SpectateUI = {}

local spectateConnection: RBXScriptConnection? = nil

function SpectateUI.Init()
	local playerGui = player:WaitForChild("PlayerGui")
	ui.Gui = playerGui:WaitForChild("SpectateUI")
	ui.KillerInformation = ui.Gui:WaitForChild("KillerInformation")
	ui.WeaponFrame = ui.KillerInformation:WaitForChild("WeaponFrame")
	ui.WeaponImage = ui.WeaponFrame:WaitForChild("WeaponImage")
	ui.WeaponName = ui.WeaponFrame:WaitForChild("WeaponName")
	ui.KillerImage = ui.KillerInformation:WaitForChild("KillerImage")
	ui.KillerDisplayName = ui.KillerInformation:WaitForChild("KillerDisplayName")
	ui.KillerUsername = ui.KillerInformation:WaitForChild("KillerUsername")
	ui.LobbyButton = ui.Gui:WaitForChild("LobbyButton")
	ui.RespawnButton = ui.Gui:WaitForChild("RespawnButton")

	ui.LobbyButton.MouseButton1Click:Connect(function()
		RespawnEvent:FireServer()
        SpectateUI.StopSpectating()
        LobbyUI.OpenUI()
	end)
    
	ui.RespawnButton.MouseButton1Click:Connect(function()
		RespawnEvent:FireServer()
		RoundEvent:FireServer()
        SpectateUI.StopSpectating()
	end)
end

function SpectateUI.StartSpectating(killer: Player, killerWeaponId: string)
	ui.Gui.Enabled = true

	local thumbnail, _ =
		Players:GetUserThumbnailAsync(killer.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size60x60)
	local weapon = Weapons[killerWeaponId]

	ui.KillerDisplayName = killer.DisplayName
	ui.KillerUsername = killer.Name
	ui.KillerImage = thumbnail

	ui.WeaponImage = weapon.Icon
	ui.WeaponName = weapon.DisplayName

	local killerChar = killer.Character

	if not killerChar then
		SpectateUI.StopSpectating()
		return
	end

	local humanoid = killerChar:FindFirstChild("Humanoid") :: Humanoid?

	if not humanoid then
		SpectateUI.StopSpectating()
		return
	end

	camera.CameraType = Enum.CameraType.Custom
	camera.CameraSubject = humanoid

	spectateConnection = humanoid.Died:Connect(function()
		SpectateUI.StopSpectating()
	end)
end

function SpectateUI.StopSpectating()
	ui.Gui.Enabled = false

	if spectateConnection then
		spectateConnection:Disconnect()
		spectateConnection = nil
	end

	camera.CameraType = Enum.CameraType.Custom
	camera.CameraSubject = player.Character:FindFirstChild("Humanoid")
end

SpectateEvent.OnClientEvent:Connect(function(killer: Player, killerWeaponId: string)
	SpectateUI.StartSpectating(killer, killerWeaponId)
end)

player.CharacterAdded:Connect(function(char: Model)
    local humanoid = char:FindFirstChild("Humanoid") :: Humanoid
	humanoid.Died:Connect(function()
        task.wait(3)
        if ui.Gui.Enabled then
			return
		end

		RespawnEvent:FireServer()
	end)
end)

return SpectateUI
