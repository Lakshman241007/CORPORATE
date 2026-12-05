--!strict
-- Server bootstrap for CORPORATE Main Menu experience.
-- Ensures character auto-loading stays disabled while on the main menu.

local Players = game:GetService("Players")

Players.CharacterAutoLoads = false
