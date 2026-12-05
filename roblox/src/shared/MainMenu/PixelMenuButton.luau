--!strict
-- Reusable handcrafted pixel-art menu button matching PixelMenuButton.tsx.

local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Theme = require(script.Parent.Theme)
local PixelBox = require(script.Parent.PixelBox)
local PixelSprites = require(script.Parent.PixelSprites)

local PixelMenuButton = {}

export type MenuButtonConfig = {
	id: string,
	label: string,
	sprite: string,
	primary: boolean?,
	audio: any,
	onActivated: (string) -> (),
	onHoverChange: ((boolean) -> ())?,
}

function PixelMenuButton.create(parent: Instance, cfg: MenuButtonConfig)
	local isPrimary = cfg.primary == true
	local contentH = if isPrimary then 46 else 43
	local totalH = contentH + 12

	local wrapper = Instance.new("Frame")
	wrapper.Name = "MenuBtn_" .. cfg.id
	wrapper.BackgroundTransparency = 1
	wrapper.BorderSizePixel = 0
	wrapper.Size = UDim2.new(1, 0, 0, totalH)
	wrapper.Parent = parent

	local offsetRoot = Instance.new("Frame")
	offsetRoot.Name = "OffsetRoot"
	offsetRoot.BackgroundTransparency = 1
	offsetRoot.BorderSizePixel = 0
	offsetRoot.Size = UDim2.fromScale(1, 1)
	offsetRoot.Parent = wrapper

	local box = PixelBox.create(offsetRoot, 3, {
		rimTop = Color3.fromHex("#D8E0F2"),
		rimMid = Color3.fromHex("#96A0BE"),
		rimBot = Color3.fromHex("#5E6784"),
		bodyTop = Color3.fromHex("#1C1E33"),
		bodyMid = Color3.fromHex("#151728"),
		bodyBot = Color3.fromHex("#0F111F"),
		dropShadowOffset = 4,
	})

	-- Inner bevel highlights & accent bar
	local topBevel = Instance.new("Frame")
	topBevel.BorderSizePixel = 0
	topBevel.Position = UDim2.fromOffset(4, 0)
	topBevel.Size = UDim2.new(1, -8, 0, 2)
	topBevel.ZIndex = 8
	topBevel.Parent = box.content

	local botBevel = Instance.new("Frame")
	botBevel.BorderSizePixel = 0
	botBevel.AnchorPoint = Vector2.new(0, 1)
	botBevel.Position = UDim2.new(0, 4, 1, 0)
	botBevel.Size = UDim2.new(1, -8, 0, 2)
	botBevel.BackgroundColor3 = if isPrimary then Color3.fromHex("#8F4205") else Color3.new(0, 0, 0)
	botBevel.BackgroundTransparency = if isPrimary then 0.25 else 0.4
	botBevel.ZIndex = 8
	botBevel.Parent = box.content

	local accentBar = Instance.new("Frame")
	accentBar.BorderSizePixel = 0
	accentBar.Position = UDim2.fromOffset(0, 6)
	accentBar.Size = UDim2.new(0, 2, 1, -12)
	accentBar.ZIndex = 8
	accentBar.Parent = box.content

	-- Shine sweep overlay
	local shineBar = Instance.new("Frame")
	shineBar.BorderSizePixel = 0
	shineBar.BackgroundColor3 = Color3.new(1, 1, 1)
	shineBar.Size = UDim2.new(0, 42, 1, 20)
	shineBar.Position = UDim2.fromOffset(-60, -10)
	shineBar.Rotation = 16
	shineBar.Visible = false
	shineBar.ZIndex = 9
	shineBar.Parent = box.content
	local shineGrad = Instance.new("UIGradient")
	shineGrad.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.5, 0.35),
		NumberSequenceKeypoint.new(1, 1),
	})
	shineGrad.Parent = shineBar

	-- Content row
	local row = Instance.new("Frame")
	row.BackgroundTransparency = 1
	row.Position = UDim2.fromOffset(14, 0)
	row.Size = UDim2.new(1, -28, 1, 0)
	row.ZIndex = 10
	row.Parent = box.content

	local iconSlot = Instance.new("Frame")
	iconSlot.BorderSizePixel = 0
	iconSlot.AnchorPoint = Vector2.new(0, 0.5)
	iconSlot.Position = UDim2.fromScale(0, 0.5)
	iconSlot.Size = UDim2.fromOffset(28, 28)
	iconSlot.ZIndex = 10
	iconSlot.Parent = row
	local slotStroke = Instance.new("UIStroke")
	slotStroke.Thickness = 1
	slotStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	slotStroke.Parent = iconSlot

	local sprite = PixelSprites.create(iconSlot, cfg.sprite, if isPrimary then 22 else 21, if cfg.sprite == "settings" then 9 else 8)
	sprite.root.AnchorPoint = Vector2.new(0.5, 0.5)
	sprite.root.Position = UDim2.fromScale(0.5, 0.5)
	sprite.root.ZIndex = 11

	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Position = UDim2.fromOffset(42, 0)
	label.Size = UDim2.new(1, -56, 1, 0)
	label.FontFace = if isPrimary then Theme.Fonts.ExtraBold else Theme.Fonts.SemiBold
	label.Text = cfg.label
	label.TextSize = if isPrimary then 19 else 15
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.ZIndex = 10
	label.Parent = row

	-- Right pixel chevron + blinking cursor
	local chevDot = Instance.new("Frame")
	chevDot.BorderSizePixel = 0
	chevDot.AnchorPoint = Vector2.new(1, 0.5)
	chevDot.Position = UDim2.new(1, -5, 0.5, 0)
	chevDot.Size = UDim2.fromOffset(3, 3)
	chevDot.BackgroundColor3 = if isPrimary then Color3.fromHex("#3D220B") else Color3.fromHex("#FACC15")
	chevDot.ZIndex = 10
	chevDot.Parent = row

	local chevBar = Instance.new("Frame")
	chevBar.BorderSizePixel = 0
	chevBar.AnchorPoint = Vector2.new(1, 0.5)
	chevBar.Position = UDim2.new(1, 0, 0.5, 0)
	chevBar.Size = UDim2.fromOffset(3, 7)
	chevBar.BackgroundColor3 = if isPrimary then Color3.fromHex("#1E130A") else Color3.fromHex("#FEF08A")
	chevBar.ZIndex = 10
	chevBar.Parent = row

	-- Restrained corner sparks anchored strictly inside the button chrome (icon rim & chevron edge)
	local sparkL = Instance.new("Frame")
	sparkL.BorderSizePixel = 0
	sparkL.Size = UDim2.fromOffset(2, 2)
	sparkL.BackgroundColor3 = Color3.fromHex(if isPrimary then "#FFFCE0" else "#FDE047")
	sparkL.Visible = false
	sparkL.ZIndex = 12
	sparkL.Parent = iconSlot

	local sparkR = Instance.new("Frame")
	sparkR.BorderSizePixel = 0
	sparkR.Size = UDim2.fromOffset(2, 2)
	sparkR.BackgroundColor3 = Color3.fromHex(if isPrimary then "#FEF08A" else "#BAE6FD")
	sparkR.Visible = false
	sparkR.ZIndex = 12
	sparkR.Parent = row

	-- Hit button
	local hit = Instance.new("TextButton")
	hit.Name = "HitButton"
	hit.BackgroundTransparency = 1
	hit.Text = ""
	hit.AutoButtonColor = false
	hit.Size = UDim2.fromScale(1, 1)
	hit.ZIndex = 30
	hit.Parent = offsetRoot

	local self = {
		root = wrapper,
		id = cfg.id,
		reducedMotion = false,
		focusedByKb = false,
		_hovered = false,
		_pressed = false,
		_shineTimer = -1,
		_idleGlint = 0,
		_sparkAccum = 0,
		_cursorAccum = 0,
		_posTween = nil :: Tween?,
	}

	local function refreshVisuals()
		local active = self._hovered or self.focusedByKb
		local pal: PixelBox.PixelBoxPalette

		if isPrimary then
			pal = {
				rimTop = Color3.fromHex(if active then "#FFFDE7" else "#FEF08A"),
				rimMid = Color3.fromHex(if active then "#FDE047" else "#F5B932"),
				rimBot = Color3.fromHex(if active then "#D97706" else "#B45309"),
				bodyTop = Color3.fromHex(if self._pressed then "#DF8E12" elseif active then "#FEF08A" else "#FDE047"),
				bodyMid = Color3.fromHex(if self._pressed then "#F5A81B" elseif active then "#FBBF24" else "#FBB024"),
				bodyBot = Color3.fromHex(if self._pressed then "#FACC15" elseif active then "#EA8D0E" else "#E08410"),
				glowColor = Color3.fromHex("#FACC15"),
				glowAlpha = if (not self._pressed and active) then 0.48 else 0,
				dropShadowOffset = if self._pressed then 1 else 4,
			}
		else
			pal = {
				rimTop = Color3.fromHex(if active then "#FEF08A" else "#D8E0F2"),
				rimMid = Color3.fromHex(if active then "#DF9E42" else "#96A0BE"),
				rimBot = Color3.fromHex(if active then "#8C5A1E" else "#5E6784"),
				bodyTop = Color3.fromHex(if self._pressed then "#0C0E1A" elseif active then "#252845" else "#1C1E33"),
				bodyMid = Color3.fromHex(if self._pressed then "#131526" elseif active then "#1B1E36" else "#151728"),
				bodyBot = Color3.fromHex(if self._pressed then "#1A1D33" elseif active then "#131528" else "#0F111F"),
				glowColor = Color3.fromHex("#F5B946"),
				glowAlpha = if (not self._pressed and active) then 0.28 else 0,
				dropShadowOffset = if self._pressed then 1 else 4,
			}
		end
		box.setPalette(pal)

		if self._pressed then
			topBevel.BackgroundColor3 = Color3.new(0, 0, 0)
			topBevel.BackgroundTransparency = 0.85
		elseif isPrimary then
			topBevel.BackgroundColor3 = Color3.fromHex("#FFFDE7")
			topBevel.BackgroundTransparency = 0.1
		elseif active then
			topBevel.BackgroundColor3 = Color3.fromHex("#FEF08A")
			topBevel.BackgroundTransparency = 0.55
		else
			topBevel.BackgroundColor3 = Color3.new(1, 1, 1)
			topBevel.BackgroundTransparency = 0.82
		end

		if isPrimary then
			accentBar.Visible = true
			accentBar.BackgroundColor3 = Color3.fromHex("#FFFDE7")
			accentBar.BackgroundTransparency = 0.3
			iconSlot.BackgroundColor3 = Color3.fromHex("#D97706")
			iconSlot.BackgroundTransparency = 0.7
			slotStroke.Color = Color3.fromHex("#92400E")
			slotStroke.Transparency = 0.55
			label.TextColor3 = Color3.fromHex("#1C1007")
		else
			accentBar.Visible = active
			accentBar.BackgroundColor3 = Color3.fromHex("#FACC15")
			accentBar.BackgroundTransparency = 0
			if active then
				iconSlot.BackgroundColor3 = Color3.fromHex("#121426")
				iconSlot.BackgroundTransparency = 0.1
				slotStroke.Color = Color3.fromHex("#F5B942")
				slotStroke.Transparency = 0.45
				label.TextColor3 = Color3.fromHex("#FEF3C7")
			else
				iconSlot.BackgroundColor3 = Color3.fromHex("#0D0F1D")
				iconSlot.BackgroundTransparency = 0.2
				slotStroke.Color = Color3.fromHex("#2B2F4C")
				slotStroke.Transparency = 0
				label.TextColor3 = Color3.fromHex("#F1F5FF")
			end
		end

		local chevShow = active or isPrimary
		chevDot.Visible = chevShow
		chevBar.Visible = chevShow
		local chevTrans = if active then 0 elseif isPrimary then 0.45 else 1
		chevDot.BackgroundTransparency = chevTrans
		chevBar.BackgroundTransparency = chevTrans

		sprite.setAnimate(active and not self.reducedMotion)

		local targetPos = if self._pressed
			then UDim2.fromOffset(2, 2)
			elseif active and not self.reducedMotion then UDim2.fromOffset(4, 0)
			else UDim2.fromOffset(0, 0)

		if self._posTween then
			self._posTween:Cancel()
		end
		if self.reducedMotion then
			offsetRoot.Position = targetPos
		else
			self._posTween = TweenService:Create(
				offsetRoot,
				TweenInfo.new(0.10, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
				{ Position = targetPos }
			)
			self._posTween:Play()
		end
	end

	local function triggerShine()
		if not self.reducedMotion then
			self._shineTimer = 0
		end
	end

	hit.MouseEnter:Connect(function()
		self._hovered = true
		triggerShine()
		if cfg.onHoverChange then
			cfg.onHoverChange(true)
		end
		if cfg.audio then
			cfg.audio:PlayHover(isPrimary)
		end
		refreshVisuals()
	end)

	hit.MouseLeave:Connect(function()
		self._hovered = false
		self._pressed = false
		if cfg.onHoverChange then
			cfg.onHoverChange(false)
		end
		refreshVisuals()
	end)

	hit.MouseButton1Down:Connect(function()
		self._pressed = true
		refreshVisuals()
	end)

	hit.MouseButton1Up:Connect(function()
		self._pressed = false
		refreshVisuals()
	end)

	hit.Activated:Connect(function()
		if cfg.audio then
			if isPrimary then
				cfg.audio:PlayStart()
			else
				cfg.audio:PlayClick()
			end
		end
		cfg.onActivated(cfg.id)
	end)

	function self.setFocusedByKb(focused: boolean)
		if self.focusedByKb == focused then
			return
		end
		self.focusedByKb = focused
		if focused then
			triggerShine()
		end
		refreshVisuals()
	end

	function self.setReducedMotion(reduced: boolean)
		self.reducedMotion = reduced
		if reduced then
			self._shineTimer = -1
			shineBar.Visible = false
			sparkL.Visible = false
			sparkR.Visible = false
		end
		refreshVisuals()
	end

	local conn = RunService.RenderStepped:Connect(function(dt)
		if self.reducedMotion then
			return
		end
		local active = self._hovered or self.focusedByKb
		local w = box.content.AbsoluteSize.X

		if self._shineTimer >= 0 then
			self._shineTimer += dt
			if self._shineTimer >= 0.52 then
				self._shineTimer = -1
				shineBar.Visible = false
			else
				local p = math.floor((self._shineTimer / 0.52) * 12) / 12
				shineBar.Visible = true
				shineBar.BackgroundColor3 = if isPrimary then Color3.new(1, 1, 1) else Color3.fromHex("#FEF08A")
				shineBar.BackgroundTransparency = if isPrimary then 0.35 else 0.72
				shineBar.Position = UDim2.fromOffset(math.round(-45 + (w + 90) * p), -10)
			end
		elseif isPrimary and not active then
			self._idleGlint = (self._idleGlint + dt) % 4.6
			local frac = self._idleGlint / 4.6
			if frac >= 0.72 then
				local p = math.floor(((frac - 0.72) / 0.28) * 14) / 14
				shineBar.Visible = true
				shineBar.BackgroundColor3 = Color3.fromHex("#FFFCE0")
				shineBar.BackgroundTransparency = 0.5
				shineBar.Position = UDim2.fromOffset(math.round(-45 + (w + 90) * p), -10)
			else
				shineBar.Visible = false
			end
		else
			shineBar.Visible = false
		end

		if active then
			self._cursorAccum = (self._cursorAccum + dt) % 0.9
			chevBar.Visible = self._cursorAccum < 0.45

			self._sparkAccum = (self._sparkAccum + dt) % 0.84
			local s1 = math.floor((self._sparkAccum / 0.84) * 6)
			if s1 == 1 or s1 == 2 then
				sparkL.Visible = true
				sparkL.Position = UDim2.fromOffset(if s1 == 1 then 23 else 24, if s1 == 1 then 2 else 1)
			else
				sparkL.Visible = false
			end
			local p2 = ((self._sparkAccum + 0.28) % 0.84) / 0.84
			local s2 = math.floor(p2 * 6)
			if s2 == 1 or s2 == 2 then
				sparkR.Visible = true
				local rw = row.AbsoluteSize.X
				sparkR.Position = UDim2.fromOffset(math.max(48, rw - 11), if s2 == 1 then 10 else 8)
			else
				sparkR.Visible = false
			end
		else
			sparkL.Visible = false
			sparkR.Visible = false
			chevBar.Visible = isPrimary
		end
	end)

	refreshVisuals()

	function self.destroy()
		conn:Disconnect()
		if self._posTween then
			self._posTween:Cancel()
			self._posTween = nil
		end
		sprite.destroy()
		wrapper:Destroy()
	end

	return self
end

return PixelMenuButton
