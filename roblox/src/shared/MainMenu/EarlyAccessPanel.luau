--!strict
-- Floating Early Access information panel matching EarlyAccessPanel.tsx.

local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Theme = require(script.Parent.Theme)
local PixelBox = require(script.Parent.PixelBox)
local PixelSprites = require(script.Parent.PixelSprites)

local EarlyAccessPanel = {}

local SKYLINE_LIGHTS = {
	{ 16, 24, 0, "#FDE047" },
	{ 26, 19, 2, "#FDBA74" },
	{ 34, 21, 1, "#FEF08A" },
	{ 37, 16, 3, "#FDE047" },
	{ 50, 23, 2, "#FDBA74" },
	{ 63, 25, 0, "#FEF08A" },
	{ 80, 18, 1, "#FDE047" },
	{ 83, 13, 3, "#FEF08A" },
	{ 83, 22, 0, "#FDBA74" },
	{ 94, 21, 2, "#FDE047" },
	{ 102, 15, 1, "#FEF08A" },
	{ 105, 20, 0, "#FDE047" },
	{ 113, 22, 3, "#FDBA74" },
}

function EarlyAccessPanel.create(parent: Instance, audio: any, onActivated: () -> ())
	local root = Instance.new("Frame")
	root.Name = "EarlyAccessPanel"
	root.BackgroundTransparency = 1
	root.BorderSizePixel = 0
	root.Size = UDim2.fromOffset(256, 214)
	root.Parent = parent

	local offsetRoot = Instance.new("Frame")
	offsetRoot.Name = "OffsetRoot"
	offsetRoot.BackgroundTransparency = 1
	offsetRoot.Size = UDim2.fromScale(1, 1)
	offsetRoot.Parent = root

	local box = PixelBox.create(offsetRoot, 3, {
		ink = Color3.fromHex("#080710"),
		rimTop = Color3.fromHex("#FEF08A"),
		rimMid = Color3.fromHex("#E5A045"),
		rimBot = Color3.fromHex("#9E5B1B"),
		bodyTop = Color3.fromHex("#19162C"),
		bodyMid = Color3.fromHex("#1F1934"),
		bodyBot = Color3.fromHex("#2D1C38"),
		dropShadowOffset = 5,
	})

	local topSpecular = Instance.new("Frame")
	topSpecular.BorderSizePixel = 0
	topSpecular.Position = UDim2.fromOffset(4, 0)
	topSpecular.Size = UDim2.new(1, -8, 0, 2)
	topSpecular.ZIndex = 8
	topSpecular.Parent = box.content

	-- Header row
	local header = Instance.new("Frame")
	header.BackgroundTransparency = 1
	header.Position = UDim2.fromOffset(16, 12)
	header.Size = UDim2.new(1, -32, 0, 34)
	header.ZIndex = 8
	header.Parent = box.content

	local iconSlot = Instance.new("Frame")
	iconSlot.BorderSizePixel = 0
	iconSlot.Position = UDim2.fromOffset(0, 1)
	iconSlot.Size = UDim2.fromOffset(26, 26)
	iconSlot.ZIndex = 8
	iconSlot.Parent = header
	local iconStroke = Instance.new("UIStroke")
	iconStroke.Thickness = 1
	iconStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	iconStroke.Parent = iconSlot

	local crown = PixelSprites.create(iconSlot, "crown", 20, 2.5)
	crown.root.AnchorPoint = Vector2.new(0.5, 0.5)
	crown.root.Position = UDim2.fromScale(0.5, 0.5)
	crown.root.ZIndex = 9
	crown.setAnimate(true, 2.5)

	local title = Instance.new("TextLabel")
	title.BackgroundTransparency = 1
	title.Position = UDim2.fromOffset(36, 0)
	title.Size = UDim2.new(1, -84, 0, 28)
	title.FontFace = Theme.Fonts.ExtraBold
	title.Text = "Early Access"
	title.TextSize = 16
	title.TextColor3 = Color3.fromHex("#FDE047")
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.ZIndex = 8
	title.Parent = header

	local infoBadge = Instance.new("Frame")
	infoBadge.BorderSizePixel = 0
	infoBadge.AnchorPoint = Vector2.new(1, 0)
	infoBadge.Position = UDim2.new(1, 0, 0, 4)
	infoBadge.Size = UDim2.fromOffset(40, 20)
	infoBadge.ZIndex = 8
	infoBadge.Parent = header
	local infoStroke = Instance.new("UIStroke")
	infoStroke.Thickness = 1
	infoStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	infoStroke.Parent = infoBadge

	local infoLabel = Instance.new("TextLabel")
	infoLabel.BackgroundTransparency = 1
	infoLabel.Size = UDim2.fromScale(1, 1)
	infoLabel.FontFace = Theme.Fonts.Bold
	infoLabel.Text = "INFO"
	infoLabel.TextSize = 10
	infoLabel.ZIndex = 9
	infoLabel.Parent = infoBadge

	local headerRule = Instance.new("Frame")
	headerRule.BorderSizePixel = 0
	headerRule.Position = UDim2.fromOffset(16, 52)
	headerRule.Size = UDim2.new(1, -32, 0, 2)
	headerRule.BackgroundColor3 = Color3.fromHex("#382D52")
	headerRule.BackgroundTransparency = 0.1
	headerRule.ZIndex = 8
	headerRule.Parent = box.content

	local copy = Instance.new("TextLabel")
	copy.BackgroundTransparency = 1
	copy.Position = UDim2.fromOffset(16, 62)
	copy.Size = UDim2.new(1, -32, 0, 68)
	copy.FontFace = Theme.Fonts.Medium
	copy.Text = "Build your company, hire your team, grow your business, and compete with other CEOs!"
	copy.TextSize = 13
	copy.TextColor3 = Color3.fromHex("#EFEFF9")
	copy.TextWrapped = true
	copy.TextXAlignment = Enum.TextXAlignment.Left
	copy.TextYAlignment = Enum.TextYAlignment.Top
	copy.LineHeight = 1.25
	copy.ZIndex = 8
	copy.Parent = box.content

	-- Bottom 56px Sunset City Skyline Silhouette
	local skyBox = Instance.new("Frame")
	skyBox.Name = "SkylineBox"
	skyBox.BackgroundTransparency = 1
	skyBox.BorderSizePixel = 0
	skyBox.ClipsDescendants = true
	skyBox.AnchorPoint = Vector2.new(0, 1)
	skyBox.Position = UDim2.fromScale(0, 1)
	skyBox.Size = UDim2.new(1, 0, 0, 56)
	skyBox.ZIndex = 7
	skyBox.Parent = box.content

	local skyTopLine = Instance.new("Frame")
	skyTopLine.BorderSizePixel = 0
	skyTopLine.Size = UDim2.new(1, 0, 0, 1)
	skyTopLine.BackgroundColor3 = Color3.fromHex("#3B2848")
	skyTopLine.BackgroundTransparency = 0.55
	skyTopLine.ZIndex = 8
	skyTopLine.Parent = skyBox

	local glowBg = Instance.new("Frame")
	glowBg.BorderSizePixel = 0
	glowBg.AnchorPoint = Vector2.new(0, 1)
	glowBg.Position = UDim2.fromScale(0, 1)
	glowBg.Size = UDim2.new(1, 0, 0, 46)
	glowBg.ZIndex = 7
	glowBg.Parent = skyBox
	local gGrad = Instance.new("UIGradient")
	gGrad.Rotation = 90
	gGrad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromHex("#C25D7B")),
		ColorSequenceKeypoint.new(1, Color3.fromHex("#F59E6C")),
	})
	gGrad.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.4, 0.65),
		NumberSequenceKeypoint.new(1, 0.35),
	})
	gGrad.Parent = glowBg

	local function spx(x: number, y: number, w: number, h: number, hex: string, alpha: number?, z: number?): Frame
		local f = Instance.new("Frame")
		f.BorderSizePixel = 0
		f.BackgroundColor3 = Color3.fromHex(hex)
		f.BackgroundTransparency = if alpha ~= nil then (1 - alpha) else 0
		f.Position = UDim2.fromScale(x / 128, y / 32)
		f.Size = UDim2.fromScale(w / 128, h / 32)
		f.ZIndex = z or 8
		f.Parent = skyBox
		return f
	end

	for _, b in ipairs({ { 6, 18, 10, 14 }, { 44, 15, 9, 17 }, { 68, 16, 11, 16 }, { 108, 14, 12, 18 } }) do
		spx(b[1], b[2], b[3], b[4], "#3B2349", 1, 8)
	end
	for _, s in ipairs({
		{ 0, 27, 128, 5 }, { 2, 24, 8, 8 }, { 14, 21, 9, 11 }, { 24, 17, 7, 15 },
		{ 35, 9, 1, 4 }, { 34, 13, 3, 3 }, { 32, 16, 9, 16 }, { 47, 20, 10, 12 },
		{ 60, 22, 10, 10 }, { 78, 11, 9, 21 }, { 81, 8, 3, 3 }, { 82, 5, 1, 3 },
		{ 92, 18, 7, 14 }, { 100, 12, 8, 20 }, { 103, 9, 2, 3 }, { 110, 19, 10, 13 }, { 121, 23, 7, 9 },
	}) do
		spx(s[1], s[2], s[3], s[4], "#120D1E", 1, 9)
	end

	local beacon = spx(82, 4, 1, 1, "#FB7185", 1, 10)
	spx(14, 20, 9, 1, "#FDBA74", 0.6, 10)
	spx(32, 15, 9, 1, "#FDBA74", 0.7, 10)
	spx(78, 10, 9, 1, "#FDE047", 0.65, 10)
	spx(100, 11, 8, 1, "#FDBA74", 0.65, 10)

	local skyLights = {}
	for _, lt in ipairs(SKYLINE_LIGHTS) do
		local lf = spx(lt[1], lt[2], 2, 2, lt[4], 0.95, 10)
		lf.Size = UDim2.fromOffset(3, 3)
		table.insert(skyLights, {
			f = lf,
			phase = lt[3],
		})
	end

	local hit = Instance.new("TextButton")
	hit.BackgroundTransparency = 1
	hit.Text = ""
	hit.AutoButtonColor = false
	hit.Size = UDim2.fromScale(1, 1)
	hit.ZIndex = 30
	hit.Parent = offsetRoot

	local self = {
		root = root,
		reducedMotion = false,
		_hovered = false,
		_pressed = false,
		_tick = 0,
		_tickAccum = 0,
		_posTween = nil :: Tween?,
	}

	local function refreshVisuals()
		box.setPalette({
			ink = Color3.fromHex("#080710"),
			rimTop = Color3.fromHex(if self._hovered then "#FFFDE7" else "#FEF08A"),
			rimMid = Color3.fromHex(if self._hovered then "#FACC15" else "#E5A045"),
			rimBot = Color3.fromHex(if self._hovered then "#D97706" else "#9E5B1B"),
			bodyTop = Color3.fromHex("#19162C"),
			bodyMid = Color3.fromHex("#1F1934"),
			bodyBot = Color3.fromHex("#2D1C38"),
			glowColor = Color3.fromHex("#FACC15"),
			glowAlpha = if self._hovered then 0.32 else 0,
			dropShadowOffset = if self._pressed then 2 else 5,
		})

		topSpecular.BackgroundColor3 = Color3.fromHex(if self._hovered then "#FEF08A" else "#FFE4B5")
		topSpecular.BackgroundTransparency = if self._hovered then 0.55 else 0.78

		iconSlot.BackgroundColor3 = Color3.fromHex(if self._hovered then "#2C213B" else "#131022")
		iconStroke.Color = Color3.fromHex(if self._hovered then "#FACC15" else "#3F345C")
		iconStroke.Transparency = if self._hovered then 0.3 else 0

		infoBadge.BackgroundColor3 = Color3.fromHex(if self._hovered then "#FACC15" else "#131022")
		infoStroke.Color = Color3.fromHex(if self._hovered then "#FEF08A" else "#3E345B")
		infoLabel.TextColor3 = Color3.fromHex(if self._hovered then "#1C1106" else "#C8C2E4")

		crown.setAnimate(not self.reducedMotion, if self._hovered then 7 else 2.5)

		local targetPos = if self._pressed
			then UDim2.fromOffset(0, 1)
			elseif self._hovered and not self.reducedMotion then UDim2.fromOffset(0, -2)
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

	local function applyTick(tk: number)
		beacon.BackgroundColor3 = Color3.fromHex(if tk % 2 == 0 then "#FB7185" else "#881337")
		for _, sl in ipairs(skyLights) do
			local bright = ((tk + sl.phase) % 4) ~= 0
			sl.f.BackgroundTransparency = if bright then 0.05 else 0.72
		end
	end

	hit.MouseEnter:Connect(function()
		self._hovered = true
		if audio then
			audio:PlayHover(false)
		end
		refreshVisuals()
	end)
	hit.MouseLeave:Connect(function()
		self._hovered = false
		self._pressed = false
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
		if audio then
			audio:PlayClick()
		end
		onActivated()
	end)

	function self.setReducedMotion(reduced: boolean)
		self.reducedMotion = reduced
		if reduced then
			self._tick = 0
			applyTick(0)
		end
		refreshVisuals()
	end

	local conn = RunService.RenderStepped:Connect(function(dt)
		if self.reducedMotion then
			return
		end
		self._tickAccum += dt
		if self._tickAccum >= 0.52 then
			self._tickAccum %= 0.52
			self._tick = (self._tick + 1) % 8
			applyTick(self._tick)
		end
	end)

	refreshVisuals()
	applyTick(0)

	function self.destroy()
		conn:Disconnect()
		if self._posTween then
			self._posTween:Cancel()
			self._posTween = nil
		end
		crown.destroy()
		root:Destroy()
	end

	return self
end

return EarlyAccessPanel
