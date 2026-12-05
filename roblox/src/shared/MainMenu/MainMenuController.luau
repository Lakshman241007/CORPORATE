--!strict
-- Root controller for the CORPORATE Main Menu in Roblox:
-- - Proportional 1280x720 desktop stage vs adapted compact/mobile layout
-- - 6-button keyboard navigation (Up/Down/Enter) + Escape modal closing
-- - Settings synchronization across AudioManager, OfficeBackground, and UI animations

local Players = game:GetService("Players")
local StarterGui = game:GetService("StarterGui")
local UserInputService = game:GetService("UserInputService")

local Theme = require(script.Parent.Theme)
local SettingsManager = require(script.Parent.SettingsManager)
local AudioManager = require(script.Parent.AudioManager)
local OfficeBackground = require(script.Parent.OfficeBackground)
local CorporateLogo = require(script.Parent.CorporateLogo)
local PixelMenuButton = require(script.Parent.PixelMenuButton)
local EarlyAccessPanel = require(script.Parent.EarlyAccessPanel)
local BottomDock = require(script.Parent.BottomDock)
local MenuModal = require(script.Parent.MenuModal)

local MainMenuController = {}

function MainMenuController.mount()
	local localPlayer = Players.LocalPlayer
	local playerGui = localPlayer:WaitForChild("PlayerGui")

	local existing = playerGui:FindFirstChild("CorporateMainMenuGui")
	if existing then
		existing:Destroy()
	end

	pcall(function()
		StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.All, false)
	end)

	local screenGui = Instance.new("ScreenGui")
	screenGui.Name = "CorporateMainMenuGui"
	screenGui.IgnoreGuiInset = true
	screenGui.ResetOnSpawn = false
	screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	screenGui.DisplayOrder = 10
	screenGui.Parent = playerGui

	local settingsMgr = SettingsManager.new()
	local audioMgr = AudioManager.new()
	local officeBg = OfficeBackground.create(screenGui)

	-- Desktop 1280x720 Stage
	local desktopStage = Instance.new("Frame")
	desktopStage.Name = "DesktopStage"
	desktopStage.BackgroundTransparency = 1
	desktopStage.BorderSizePixel = 0
	desktopStage.AnchorPoint = Vector2.new(0.5, 0.5)
	desktopStage.Position = UDim2.fromScale(0.5, 0.5)
	desktopStage.Size = UDim2.fromOffset(Theme.STAGE_W, Theme.STAGE_H)
	desktopStage.ZIndex = 10
	desktopStage.Parent = screenGui

	local desktopScale = Instance.new("UIScale")
	desktopScale.Scale = 1
	desktopScale.Parent = desktopStage

	-- Compact Responsive Scrim & ScrollContainer
	local compactScrim = Instance.new("Frame")
	compactScrim.Name = "CompactScrim"
	compactScrim.BorderSizePixel = 0
	compactScrim.BackgroundColor3 = Color3.fromHex("#080712")
	compactScrim.BackgroundTransparency = 0.65
	compactScrim.Size = UDim2.fromScale(1, 1)
	compactScrim.Visible = false
	compactScrim.ZIndex = 10
	compactScrim.Parent = screenGui

	local compactScroll = Instance.new("ScrollingFrame")
	compactScroll.Name = "CompactScroll"
	compactScroll.BackgroundTransparency = 1
	compactScroll.BorderSizePixel = 0
	compactScroll.Size = UDim2.fromScale(1, 1)
	compactScroll.CanvasSize = UDim2.fromOffset(0, 0)
	compactScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	compactScroll.ScrollBarThickness = 6
	compactScroll.ScrollBarImageColor3 = Color3.fromHex("#E5A048")
	compactScroll.Parent = compactScrim

	local compactVBox = Instance.new("Frame")
	compactVBox.Name = "CompactVBox"
	compactVBox.BackgroundTransparency = 1
	compactVBox.Size = UDim2.new(1, 0, 0, 0)
	compactVBox.AutomaticSize = Enum.AutomaticSize.Y
	compactVBox.Parent = compactScroll

	local cPad = Instance.new("UIPadding")
	cPad.PaddingLeft = UDim.new(0, 24)
	cPad.PaddingRight = UDim.new(0, 24)
	cPad.PaddingTop = UDim.new(0, 20)
	cPad.PaddingBottom = UDim.new(0, 24)
	cPad.Parent = compactVBox

	local cList = Instance.new("UIListLayout")
	cList.FillDirection = Enum.FillDirection.Vertical
	cList.HorizontalAlignment = Enum.HorizontalAlignment.Center
	cList.SortOrder = Enum.SortOrder.LayoutOrder
	cList.Padding = UDim.new(0, 20)
	cList.Parent = compactVBox

	local compactLogoSlot = Instance.new("Frame")
	compactLogoSlot.Name = "CompactLogoSlot"
	compactLogoSlot.BackgroundTransparency = 1
	compactLogoSlot.Size = UDim2.fromOffset(386, 168)
	compactLogoSlot.LayoutOrder = 1
	compactLogoSlot.Parent = compactVBox

	local compactMidGrid = Instance.new("Frame")
	compactMidGrid.Name = "CompactMidGrid"
	compactMidGrid.BackgroundTransparency = 1
	compactMidGrid.Size = UDim2.new(1, 0, 0, 0)
	compactMidGrid.AutomaticSize = Enum.AutomaticSize.Y
	compactMidGrid.LayoutOrder = 2
	compactMidGrid.Parent = compactVBox

	local compactNavSlot = Instance.new("Frame")
	compactNavSlot.Name = "CompactNavSlot"
	compactNavSlot.BackgroundTransparency = 1
	compactNavSlot.Size = UDim2.fromOffset(228, 396)
	compactNavSlot.Parent = compactMidGrid

	local compactEaSlot = Instance.new("Frame")
	compactEaSlot.Name = "CompactEaSlot"
	compactEaSlot.BackgroundTransparency = 1
	compactEaSlot.Size = UDim2.fromOffset(256, 214)
	compactEaSlot.Parent = compactMidGrid

	local compactDockSlot = Instance.new("Frame")
	compactDockSlot.Name = "CompactDockSlot"
	compactDockSlot.BackgroundTransparency = 1
	compactDockSlot.Size = UDim2.fromOffset(560, 102)
	compactDockSlot.LayoutOrder = 3
	compactDockSlot.Parent = compactVBox

	-- Desktop Slots
	local desktopLogoSlot = Instance.new("Frame")
	desktopLogoSlot.BackgroundTransparency = 1
	desktopLogoSlot.Position = UDim2.fromOffset(437, 14)
	desktopLogoSlot.Size = UDim2.fromOffset(454, 198)
	desktopLogoSlot.ZIndex = 20
	desktopLogoSlot.Parent = desktopStage

	local desktopNavSlot = Instance.new("Frame")
	desktopNavSlot.BackgroundTransparency = 1
	desktopNavSlot.Position = UDim2.fromOffset(46, 214)
	desktopNavSlot.Size = UDim2.fromOffset(228, 405)
	desktopNavSlot.ZIndex = 20
	desktopNavSlot.Parent = desktopStage

	local desktopEaSlot = Instance.new("Frame")
	desktopEaSlot.BackgroundTransparency = 1
	desktopEaSlot.Position = UDim2.fromOffset(1000, 138)
	desktopEaSlot.Size = UDim2.fromOffset(256, 214)
	desktopEaSlot.ZIndex = 20
	desktopEaSlot.Parent = desktopStage

	local desktopDockSlot = Instance.new("Frame")
	desktopDockSlot.BackgroundTransparency = 1
	desktopDockSlot.Position = UDim2.fromOffset(304, 572)
	desktopDockSlot.Size = UDim2.fromOffset(748, 102)
	desktopDockSlot.ZIndex = 20
	desktopDockSlot.Parent = desktopStage

	-- Core UI Components (shared single instances reparented smoothly between Desktop and Compact)
	local logo = CorporateLogo.create(desktopLogoSlot)

	local navStack = Instance.new("Frame")
	navStack.Name = "NavStack"
	navStack.BackgroundTransparency = 1
	navStack.Size = UDim2.new(1, 0, 0, 405)
	navStack.Parent = desktopNavSlot

	local navLayout = Instance.new("UIListLayout")
	navLayout.FillDirection = Enum.FillDirection.Vertical
	navLayout.SortOrder = Enum.SortOrder.LayoutOrder
	navLayout.Padding = UDim.new(0, 14)
	navLayout.Parent = navStack

	local focusedIndex: number? = nil
	local menuButtons = {} :: { any }

	local function getViewportSize(): Vector2
		local cam = workspace.CurrentCamera
		if cam then
			return cam.ViewportSize
		end
		return Vector2.new(1280, 720)
	end

	local modal: any
	local dock: any

	local function openModal(modalId: string)
		local isPillar = modalId == "build" or modalId == "hire" or modalId == "develop" or modalId == "grow" or modalId == "compete"
		dock.setActiveId(if isPillar then modalId else "")
		modal.open(modalId, settingsMgr:Get(), getViewportSize())
	end

	modal = MenuModal.create(
		screenGui,
		audioMgr,
		function(key: string, val: boolean)
			settingsMgr:Update(key, val)
		end,
		function()
			dock.setActiveId("")
		end
	)

	local eaPanel = EarlyAccessPanel.create(desktopEaSlot, audioMgr, function()
		openModal("early-access")
	end)

	dock = BottomDock.create(desktopDockSlot, audioMgr, function(pillarId: string)
		openModal(pillarId)
	end)

	local function setFocusedIndex(idx: number?)
		focusedIndex = idx
		for i, btn in ipairs(menuButtons) do
			btn.setFocusedByKb(idx ~= nil and i == idx)
		end
	end

	for i, item in ipairs(Theme.LEFT_MENU_ITEMS) do
		local btn = PixelMenuButton.create(navStack, {
			id = item.id,
			label = item.label,
			sprite = item.sprite,
			primary = item.primary,
			audio = audioMgr,
			onActivated = function(id)
				openModal(id)
			end,
			onHoverChange = function(isHovered)
				if isHovered and focusedIndex ~= nil then
					setFocusedIndex(nil)
				end
			end,
		})
		btn.root.LayoutOrder = i
		table.insert(menuButtons, btn)
	end

	-- Settings synchronization
	local function applySettings(s: SettingsManager.GameSettings)
		audioMgr:SetEnabled(s.sfxEnabled)
		officeBg.parallaxEnabled = s.parallaxEnabled
		officeBg.reducedMotion = s.reducedMotion
		logo.setReducedMotion(s.reducedMotion)
		eaPanel.setReducedMotion(s.reducedMotion)
		dock.setReducedMotion(s.reducedMotion)
		for _, btn in ipairs(menuButtons) do
			btn.setReducedMotion(s.reducedMotion)
		end
		modal.updateSettings(s)
	end

	settingsMgr:OnChanged(applySettings)
	applySettings(settingsMgr:Get())

	-- Responsive Desktop vs Compact Layout
	local isCompact = false
	local function updateLayout()
		local vp = getViewportSize()
		officeBg.updateCoverScale(vp)
		modal.onViewportChanged(vp)

		local aspect = vp.X / math.max(1, vp.Y)
		local nextCompact = (vp.X < 740) or (aspect < 1.02)

		if nextCompact ~= isCompact then
			isCompact = nextCompact
			if isCompact then
				logo.root.Parent = compactLogoSlot
				navStack.Parent = compactNavSlot
				eaPanel.root.Parent = compactEaSlot
				dock.root.Parent = compactDockSlot
			else
				logo.setCompact(false)
				logo.root.Parent = desktopLogoSlot
				navStack.Parent = desktopNavSlot
				eaPanel.root.Parent = desktopEaSlot
				dock.root.Parent = desktopDockSlot
			end
		end

		desktopStage.Visible = not isCompact
		compactScrim.Visible = isCompact

		if not isCompact then
			desktopScale.Scale = math.min(vp.X / Theme.STAGE_W, vp.Y / Theme.STAGE_H)
			eaPanel.root.Size = UDim2.fromOffset(256, 214)
			dock.root.Size = UDim2.fromOffset(748, 102)
			dock.setCompactWidth(748)
		else
			local innerW = math.clamp(vp.X - 48, 260, 560)
			cPad.PaddingTop = UDim.new(0, if vp.X < 640 then 48 else 20)
			logo.setCompact(true, innerW)
			compactLogoSlot.Size = logo.root.Size
			local twoCol = vp.X >= 580
			if twoCol then
				local colW = math.floor((innerW - 20) * 0.5)
				compactMidGrid.Size = UDim2.fromOffset(innerW, 405)
				compactNavSlot.Position = UDim2.fromOffset(0, 0)
				compactNavSlot.Size = UDim2.fromOffset(colW, 405)
				compactEaSlot.Position = UDim2.fromOffset(colW + 20, 0)
				compactEaSlot.Size = UDim2.fromOffset(colW, 214)
				eaPanel.root.Size = UDim2.fromOffset(colW, 214)
			else
				compactMidGrid.Size = UDim2.fromOffset(innerW, 405 + 20 + 214)
				compactNavSlot.Position = UDim2.fromOffset(0, 0)
				compactNavSlot.Size = UDim2.fromOffset(innerW, 405)
				compactEaSlot.Position = UDim2.fromOffset(0, 425)
				compactEaSlot.Size = UDim2.fromOffset(innerW, 214)
				eaPanel.root.Size = UDim2.fromOffset(innerW, 214)
			end
			local dockW = math.clamp(vp.X - 32, 288, 700)
			compactDockSlot.Size = UDim2.fromOffset(dockW, 102)
			dock.root.Size = UDim2.fromOffset(dockW, 102)
			dock.setCompactWidth(dockW)
		end
	end

	local camConn: RBXScriptConnection? = nil
	local function bindCamera()
		if camConn then
			camConn:Disconnect()
			camConn = nil
		end
		local cam = workspace.CurrentCamera
		if cam then
			camConn = cam:GetPropertyChangedSignal("ViewportSize"):Connect(updateLayout)
			updateLayout()
		end
	end
	local camChangedConn = workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(bindCamera)
	bindCamera()

	-- Keyboard navigation (ArrowDown, ArrowUp, Enter, Escape)
	local inputConn = UserInputService.InputBegan:Connect(function(input: InputObject, gameProcessed: boolean)
		if input.UserInputType ~= Enum.UserInputType.Keyboard then
			return
		end
		if modal.root.Visible then
			if input.KeyCode == Enum.KeyCode.Escape then
				modal.close()
			end
			return
		end
		if gameProcessed then
			return
		end

		local n = #Theme.LEFT_MENU_ITEMS
		if input.KeyCode == Enum.KeyCode.Down then
			local nextIdx = if focusedIndex == nil then 1 else (focusedIndex % n) + 1
			setFocusedIndex(nextIdx)
			audioMgr:PlayHover(nextIdx == 1)
		elseif input.KeyCode == Enum.KeyCode.Up then
			local prevIdx = if focusedIndex == nil then n else ((focusedIndex - 2 + n) % n) + 1
			setFocusedIndex(prevIdx)
			audioMgr:PlayHover(prevIdx == 1)
		elseif (input.KeyCode == Enum.KeyCode.Return or input.KeyCode == Enum.KeyCode.KeypadEnter) and focusedIndex ~= nil then
			local item = Theme.LEFT_MENU_ITEMS[focusedIndex]
			if item.primary then
				audioMgr:PlayStart()
			else
				audioMgr:PlayClick()
			end
			openModal(item.id)
		end
	end)

	screenGui.Destroying:Connect(function()
		if camConn then
			camConn:Disconnect()
			camConn = nil
		end
		camChangedConn:Disconnect()
		inputConn:Disconnect()
		for _, btn in ipairs(menuButtons) do
			btn.destroy()
		end
		dock.destroy()
		eaPanel.destroy()
		logo.destroy()
		modal.destroy()
		officeBg.destroy()
		audioMgr:Destroy()
	end)
end

return MainMenuController
