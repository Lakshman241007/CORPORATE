--!strict
-- Five-pillar Bottom Dock integrated into the mahogany desk fascia.

local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Theme = require(script.Parent.Theme)
local PixelBox = require(script.Parent.PixelBox)
local PixelSprites = require(script.Parent.PixelSprites)

local BottomDock = {}

function BottomDock.create(parent: Instance, audio: any, onSelect: (string) -> ())
	local root = Instance.new("Frame")
	root.Name = "BottomDock"
	root.BackgroundTransparency = 1
	root.BorderSizePixel = 0
	root.Size = UDim2.fromOffset(748, 102)
	root.Parent = parent

	-- Recessed Mahogany Desk Mounting Bezel
	local bezel = Instance.new("Frame")
	bezel.Name = "MahoganyBezel"
	bezel.BorderSizePixel = 0
	bezel.BackgroundColor3 = Color3.fromHex("#1C0D12")
	bezel.BackgroundTransparency = 0.1
	bezel.Size = UDim2.fromScale(1, 1)
	bezel.Parent = root

	local bezelStroke = Instance.new("UIStroke")
	bezelStroke.Color = Color3.fromHex("#542622")
	bezelStroke.Thickness = 2
	bezelStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	bezelStroke.Parent = bezel

	local topLed = Instance.new("Frame")
	topLed.BorderSizePixel = 0
	topLed.Position = UDim2.new(0, 16, 0, -2)
	topLed.Size = UDim2.new(1, -32, 0, 2)
	topLed.BackgroundColor3 = Color3.fromHex("#FDE047")
	topLed.ZIndex = 10
	topLed.Parent = bezel
	local ledGrad = Instance.new("UIGradient")
	ledGrad.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.5, 0.45),
		NumberSequenceKeypoint.new(1, 1),
	})
	ledGrad.Parent = topLed

	local innerHolder = Instance.new("Frame")
	innerHolder.BackgroundTransparency = 1
	innerHolder.Position = UDim2.fromOffset(3, 3)
	innerHolder.Size = UDim2.new(1, -6, 1, -6)
	innerHolder.Parent = bezel

	local box = PixelBox.create(innerHolder, 3, {
		ink = Color3.fromHex("#080710"),
		rimTop = Color3.fromHex("#FEF08A"),
		rimMid = Color3.fromHex("#DF9B47"),
		rimBot = Color3.fromHex("#9E5E1F"),
		bodyTop = Color3.fromHex("#181628"),
		bodyMid = Color3.fromHex("#131220"),
		bodyBot = Color3.fromHex("#0D0C17"),
		dropShadowOffset = 4,
	})

	local topHl = Instance.new("Frame")
	topHl.BorderSizePixel = 0
	topHl.Position = UDim2.fromOffset(12, 0)
	topHl.Size = UDim2.new(1, -24, 0, 1)
	topHl.BackgroundColor3 = Color3.fromHex("#FEF08A")
	topHl.BackgroundTransparency = 0.7
	topHl.ZIndex = 8
	topHl.Parent = box.content

	local botSh = Instance.new("Frame")
	botSh.BorderSizePixel = 0
	botSh.AnchorPoint = Vector2.new(0, 1)
	botSh.Position = UDim2.new(0, 12, 1, 0)
	botSh.Size = UDim2.new(1, -24, 0, 2)
	botSh.BackgroundColor3 = Color3.new(0, 0, 0)
	botSh.BackgroundTransparency = 0.45
	botSh.ZIndex = 8
	botSh.Parent = box.content

	local grid = Instance.new("Frame")
	grid.BackgroundTransparency = 1
	grid.Size = UDim2.fromScale(1, 1)
	grid.ZIndex = 7
	grid.Parent = box.content

	local self = {
		root = root,
		reducedMotion = false,
		activeId = "",
		_hoveredId = "",
		_pressedId = "",
		_slots = {} :: { [string]: any },
	}

	local count = #Theme.DOCK_ITEMS
	for idx, item in ipairs(Theme.DOCK_ITEMS) do
		local pid = item.id
		local slot = Instance.new("Frame")
		slot.Name = "Pillar_" .. pid
		slot.BackgroundTransparency = 1
		slot.BorderSizePixel = 0
		slot.ClipsDescendants = true
		slot.Position = UDim2.fromScale((idx - 1) / count, 0)
		slot.Size = UDim2.fromScale(1 / count, 1)
		slot.ZIndex = 7
		slot.Parent = grid

		local hoverBg = Instance.new("Frame")
		hoverBg.BorderSizePixel = 0
		hoverBg.Size = UDim2.fromScale(1, 1)
		hoverBg.Visible = false
		hoverBg.ZIndex = 7
		hoverBg.Parent = slot
		local hGrad = Instance.new("UIGradient")
		hGrad.Rotation = 90
		hGrad.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromHex("#FACC15")),
			ColorSequenceKeypoint.new(0.5, Color3.fromHex("#26223F")),
			ColorSequenceKeypoint.new(1, Color3.fromHex("#17152B")),
		})
		hGrad.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.86),
			NumberSequenceKeypoint.new(0.5, 0.05),
			NumberSequenceKeypoint.new(1, 0),
		})
		hGrad.Parent = hoverBg

		if idx > 1 then
			local sepA = Instance.new("Frame")
			sepA.BorderSizePixel = 0
			sepA.Position = UDim2.fromOffset(0, 8)
			sepA.Size = UDim2.new(0, 1, 1, -16)
			sepA.BackgroundColor3 = Color3.fromHex("#090812")
			sepA.ZIndex = 9
			sepA.Parent = slot

			local sepB = Instance.new("Frame")
			sepB.BorderSizePixel = 0
			sepB.Position = UDim2.fromOffset(1, 8)
			sepB.Size = UDim2.new(0, 1, 1, -16)
			sepB.BackgroundColor3 = Color3.fromHex("#353152")
			sepB.ZIndex = 9
			sepB.Parent = slot
		end

		local topBar = Instance.new("Frame")
		topBar.BorderSizePixel = 0
		topBar.Position = UDim2.fromOffset(12, 0)
		topBar.Size = UDim2.new(1, -24, 0, 3)
		topBar.BackgroundColor3 = Color3.fromHex("#FACC15")
		topBar.Visible = false
		topBar.ZIndex = 10
		topBar.Parent = slot

		local botBar = Instance.new("Frame")
		botBar.BorderSizePixel = 0
		botBar.AnchorPoint = Vector2.new(0, 1)
		botBar.Position = UDim2.new(0, 16, 1, 0)
		botBar.Size = UDim2.new(1, -32, 0, 2)
		botBar.BackgroundColor3 = Color3.fromHex("#FEF08A")
		botBar.Visible = false
		botBar.ZIndex = 10
		botBar.Parent = slot

		local shine = Instance.new("Frame")
		shine.BorderSizePixel = 0
		shine.BackgroundColor3 = Color3.fromHex("#FEF08A")
		shine.BackgroundTransparency = 0.78
		shine.Size = UDim2.new(0, 36, 1, 20)
		shine.Position = UDim2.fromOffset(-50, -10)
		shine.Rotation = 16
		shine.Visible = false
		shine.ZIndex = 9
		shine.Parent = slot

		local iconWrap = Instance.new("Frame")
		iconWrap.BackgroundTransparency = 1
		iconWrap.AnchorPoint = Vector2.new(0.5, 0)
		iconWrap.Position = UDim2.new(0.5, 0, 0, 12)
		iconWrap.Size = UDim2.fromOffset(30, 30)
		iconWrap.ZIndex = 10
		iconWrap.Parent = slot

		local spark = Instance.new("Frame")
		spark.BorderSizePixel = 0
		spark.BackgroundColor3 = Color3.fromHex("#FEF08A")
		spark.Size = UDim2.fromOffset(2, 2)
		spark.Visible = false
		spark.ZIndex = 11
		spark.Parent = iconWrap

		local sprite = PixelSprites.create(iconWrap, item.sprite, 24, 7)
		sprite.root.AnchorPoint = Vector2.new(0.5, 0.5)
		sprite.root.Position = UDim2.fromScale(0.5, 0.5)
		sprite.root.ZIndex = 10

		local lbl = Instance.new("TextLabel")
		lbl.BackgroundTransparency = 1
		lbl.AnchorPoint = Vector2.new(0.5, 1)
		lbl.Position = UDim2.new(0.5, 0, 1, -11)
		lbl.Size = UDim2.new(1, -8, 0, 18)
		lbl.FontFace = Theme.Fonts.Bold
		lbl.Text = item.label
		lbl.TextSize = 13
		lbl.TextColor3 = Color3.fromHex("#EEF2FF")
		lbl.ZIndex = 10
		lbl.Parent = slot

		local hit = Instance.new("TextButton")
		hit.BackgroundTransparency = 1
		hit.Text = ""
		hit.AutoButtonColor = false
		hit.Size = UDim2.fromScale(1, 1)
		hit.ZIndex = 20
		hit.Parent = slot

		self._slots[pid] = {
			slot = slot,
			hoverBg = hoverBg,
			topBar = topBar,
			botBar = botBar,
			shine = shine,
			spark = spark,
			sprite = sprite,
			lbl = lbl,
			shineTimer = -1,
			sparkAccum = 0,
			tween = nil :: Tween?,
		}

		local function refreshSlot()
			local entry = self._slots[pid]
			local isHov = (self._hoveredId == pid) or (self.activeId == pid)
			local isPrs = (self._pressedId == pid)

			entry.hoverBg.Visible = isHov
			entry.topBar.Visible = isHov
			entry.botBar.Visible = isHov
			entry.lbl.TextColor3 = Color3.fromHex(if isHov then "#FEF08A" else "#EEF2FF")
			entry.sprite.setAnimate(isHov and not self.reducedMotion)

			local targetY = if isPrs then 2 elseif (isHov and not self.reducedMotion) then -2 else 0
			if entry.tween then
				entry.tween:Cancel()
			end
			if self.reducedMotion then
				entry.sprite.root.Position = UDim2.new(0.5, 0, 0.5, targetY)
			else
				entry.tween = TweenService:Create(
					entry.sprite.root,
					TweenInfo.new(0.10, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
					{ Position = UDim2.new(0.5, 0, 0.5, targetY) }
				)
				entry.tween:Play()
			end
		end

		hit.MouseEnter:Connect(function()
			self._hoveredId = pid
			if not self.reducedMotion then
				self._slots[pid].shineTimer = 0
			end
			if audio then
				audio:PlayDockHover()
			end
			refreshSlot()
		end)
		hit.MouseLeave:Connect(function()
			if self._hoveredId == pid then
				self._hoveredId = ""
			end
			if self._pressedId == pid then
				self._pressedId = ""
			end
			refreshSlot()
		end)
		hit.MouseButton1Down:Connect(function()
			self._pressedId = pid
			refreshSlot()
		end)
		hit.MouseButton1Up:Connect(function()
			if self._pressedId == pid then
				self._pressedId = ""
			end
			refreshSlot()
		end)
		hit.Activated:Connect(function()
			if audio then
				audio:PlayClick()
			end
			onSelect(pid)
		end)
	end

	local function refreshAll()
		for pid, entry in pairs(self._slots) do
			local isHov = (self._hoveredId == pid) or (self.activeId == pid)
			entry.hoverBg.Visible = isHov
			entry.topBar.Visible = isHov
			entry.botBar.Visible = isHov
			entry.lbl.TextColor3 = Color3.fromHex(if isHov then "#FEF08A" else "#EEF2FF")
			entry.sprite.setAnimate(isHov and not self.reducedMotion)
			if not isHov or self.reducedMotion then
				entry.shine.Visible = false
				entry.spark.Visible = false
			end
		end
	end

	function self.setActiveId(id: string)
		self.activeId = id
		refreshAll()
	end

	function self.setReducedMotion(reduced: boolean)
		self.reducedMotion = reduced
		refreshAll()
	end

	function self.setCompactWidth(dockWidth: number)
		local sz = if dockWidth < 430 then 11 elseif dockWidth < 560 then 12 else 13
		for _, entry in pairs(self._slots) do
			entry.lbl.TextSize = sz
		end
	end

	local conn = RunService.RenderStepped:Connect(function(dt)
		if self.reducedMotion then
			return
		end
		for pid, entry in pairs(self._slots) do
			local isHov = (self._hoveredId == pid) or (self.activeId == pid)
			local w = entry.slot.AbsoluteSize.X
			if entry.shineTimer >= 0 then
				entry.shineTimer += dt
				if entry.shineTimer >= 0.52 then
					entry.shineTimer = -1
					entry.shine.Visible = false
				else
					local p = math.floor((entry.shineTimer / 0.52) * 12) / 12
					entry.shine.Visible = true
					entry.shine.Position = UDim2.fromOffset(math.round(-40 + (w + 80) * p), -10)
				end
			else
				entry.shine.Visible = false
			end
			if isHov then
				entry.sparkAccum = (entry.sparkAccum + dt) % 0.84
				local stepIdx = math.floor((entry.sparkAccum / 0.84) * 6)
				if stepIdx == 1 or stepIdx == 2 then
					entry.spark.Visible = true
					entry.spark.Position = UDim2.fromOffset(if stepIdx == 1 then 26 else 27, if stepIdx == 1 then 1 else 0)
				else
					entry.spark.Visible = false
				end
			else
				entry.spark.Visible = false
			end
		end
	end)

	function self.destroy()
		conn:Disconnect()
		for _, entry in pairs(self._slots) do
			if entry.tween then
				entry.tween:Cancel()
				entry.tween = nil
			end
			entry.sprite.destroy()
		end
		root:Destroy()
	end

	return self
end

return BottomDock
