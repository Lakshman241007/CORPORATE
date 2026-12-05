--!strict
-- Client entrypoint mounted in StarterPlayerScripts.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local MainMenuController = require(Shared:WaitForChild("MainMenu"):WaitForChild("MainMenuController"))

MainMenuController.mount()
