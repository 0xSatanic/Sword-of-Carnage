local StarterPlayer = game:GetService("StarterPlayer")
local UI = require(StarterPlayer.StarterPlayerScripts.UI)
local StarterGui = game:GetService("StarterGui")
require(script.Parent.Combat)

UI.Init()

StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, false)