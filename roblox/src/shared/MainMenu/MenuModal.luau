--!strict
-- Modal dialog shell + all 12 modal views matching MenuModal.tsx and the Godot port.

local TweenService = game:GetService("TweenService")

local Theme = require(script.Parent.Theme)
local PixelBox = require(script.Parent.PixelBox)
local PixelSprites = require(script.Parent.PixelSprites)

local MenuModal = {}

local function makeStyledButton(
	parent: Instance,
	text: string,
	normalBg: Color3, hoverBg: Color3, borderCol: Color3,
	textCol: Color3, font: Font, textSize: number,
	size: UDim2?
): TextButton
	local btn = Instance.new("TextButton")
	btn.BorderSizePixel = 0
	btn.AutoButtonColor = false
	btn.BackgroundColor3 = normalBg
	btn.FontFace = font
	btn.Text = text
	btn.TextSize = textSize
	btn.TextColor3 = textCol
	btn.Size = size or UDim2.fromOffset(128, 34)
	btn.ZIndex = 12
	btn.Parent = parent

	local st = Instance.new("UIStroke")
	st.Color = borderCol
	st.Thickness = 2
	st.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	st.Parent = btn

	btn.MouseEnter:Connect(function()
		btn.BackgroundColor3 = hoverBg
	end)
	btn.MouseLeave:Connect(function()
		btn.BackgroundColor3 = normalBg
	end)
	return btn
end

local function makeReturnFooter(parent: Instance, onClose: () -> ())
	local row = Instance.new("Frame")
	row.BackgroundTransparency = 1
	row.Size = UDim2.new(1, 0, 0, 36)
	row.ZIndex = 10
	row.Parent = parent

	local btn = makeStyledButton(
		row,
		"Return to Menu",
		Color3.fromHex("#282544"), Color3.fromHex("#36325C"),
		Color3.fromHex("#CBD5E1"), Color3.new(1, 1, 1),
		Theme.Fonts.SemiBold, 13,
		UDim2.fromOffset(132, 32)
	)
	btn.AnchorPoint = Vector2.new(1, 0.5)
	btn.Position = UDim2.fromScale(1, 0.5)
	btn.Activated:Connect(onClose)
end

function MenuModal.create(
	parent: Instance,
	audio: any,
	onUpdateSetting: (string, boolean) -> (),
	onClosed: () -> ()
)
	local overlay = Instance.new("Frame")
	overlay.Name = "MenuModal"
	overlay.BackgroundTransparency = 1
	overlay.BorderSizePixel = 0
	overlay.Size = UDim2.fromScale(1, 1)
	overlay.Visible = false
	overlay.ZIndex = 50
	overlay.Parent = parent

	-- Dark backdrop (click outside to close)
	local backdrop = Instance.new("TextButton")
	backdrop.Name = "Backdrop"
	backdrop.BorderSizePixel = 0
	backdrop.AutoButtonColor = false
	backdrop.Text = ""
	backdrop.BackgroundColor3 = Color3.fromHex("#07060F")
	backdrop.BackgroundTransparency = 0.25
	backdrop.Size = UDim2.fromScale(1, 1)
	backdrop.ZIndex = 50
	backdrop.Parent = overlay

	-- Centered modal container
	local cardHolder = Instance.new("Frame")
	cardHolder.Name = "ModalCard"
	cardHolder.BackgroundTransparency = 1
	cardHolder.BorderSizePixel = 0
	cardHolder.AnchorPoint = Vector2.new(0.5, 0.5)
	cardHolder.Position = UDim2.fromScale(0.5, 0.5)
	cardHolder.Size = UDim2.fromOffset(540, 320)
	cardHolder.ZIndex = 55
	cardHolder.Parent = overlay

	local cardScale = Instance.new("UIScale")
	cardScale.Scale = 1
	cardScale.Parent = cardHolder

	local box = PixelBox.create(cardHolder, 3, {
		ink = Color3.fromHex("#080710"),
		rimTop = Color3.fromHex("#FEF08A"),
		rimMid = Color3.fromHex("#E5A048"),
		rimBot = Color3.fromHex("#9B5B1E"),
		bodyTop = Color3.fromHex("#1A182D"),
		bodyMid = Color3.fromHex("#151426"),
		bodyBot = Color3.fromHex("#100F1E"),
		dropShadowOffset = 8,
	})

	-- Absorb clicks inside modal card so backdrop doesn't fire
	local cardBlocker = Instance.new("TextButton")
	cardBlocker.BackgroundTransparency = 1
	cardBlocker.Text = ""
	cardBlocker.AutoButtonColor = false
	cardBlocker.Size = UDim2.fromScale(1, 1)
	cardBlocker.ZIndex = 6
	cardBlocker.Parent = box.content

	-- Header bar
	local header = Instance.new("Frame")
	header.Name = "Header"
	header.BorderSizePixel = 0
	header.BackgroundColor3 = Color3.fromHex("#211E38")
	header.BackgroundTransparency = 0.25
	header.Size = UDim2.new(1, 0, 0, 60)
	header.ZIndex = 10
	header.Parent = box.content

	local hdrBorder = Instance.new("Frame")
	hdrBorder.BorderSizePixel = 0
	hdrBorder.AnchorPoint = Vector2.new(0, 1)
	hdrBorder.Position = UDim2.fromScale(0, 1)
	hdrBorder.Size = UDim2.new(1, 0, 0, 2)
	hdrBorder.BackgroundColor3 = Color3.fromHex("#2D2A4A")
	hdrBorder.ZIndex = 11
	hdrBorder.Parent = header

	local iconSlot = Instance.new("Frame")
	iconSlot.BorderSizePixel = 0
	iconSlot.AnchorPoint = Vector2.new(0, 0.5)
	iconSlot.Position = UDim2.new(0, 22, 0.5, 0)
	iconSlot.Size = UDim2.fromOffset(32, 32)
	iconSlot.BackgroundColor3 = Color3.fromHex("#121120")
	iconSlot.ZIndex = 11
	iconSlot.Parent = header
	local slotStroke = Instance.new("UIStroke")
	slotStroke.Color = Color3.fromHex("#47426B")
	slotStroke.Thickness = 2
	slotStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	slotStroke.Parent = iconSlot

	local titleLabel = Instance.new("TextLabel")
	titleLabel.BackgroundTransparency = 1
	titleLabel.Position = UDim2.fromOffset(68, 0)
	titleLabel.Size = UDim2.new(1, -148, 1, 0)
	titleLabel.FontFace = Theme.Fonts.Bold
	titleLabel.Text = ""
	titleLabel.TextSize = 18
	titleLabel.TextColor3 = Color3.fromHex("#FEF08A")
	titleLabel.TextXAlignment = Enum.TextXAlignment.Left
	titleLabel.TextTruncate = Enum.TextTruncate.AtEnd
	titleLabel.ZIndex = 11
	titleLabel.Parent = header

	local escBtn = makeStyledButton(
		header,
		"ESC",
		Color3.fromHex("#2A2644"), Color3.fromHex("#3A355E"),
		Color3.fromHex("#94A3B8"), Color3.new(1, 1, 1),
		Theme.Fonts.Bold, 13,
		UDim2.fromOffset(58, 32)
	)
	escBtn.AnchorPoint = Vector2.new(1, 0.5)
	escBtn.Position = UDim2.new(1, -22, 0.5, 0)
	escBtn.ZIndex = 12

	-- Body scroll container
	local bodyScroll = Instance.new("ScrollingFrame")
	bodyScroll.Name = "BodyScroll"
	bodyScroll.BackgroundTransparency = 1
	bodyScroll.BorderSizePixel = 0
	bodyScroll.Position = UDim2.fromOffset(0, 60)
	bodyScroll.Size = UDim2.new(1, 0, 1, -60)
	bodyScroll.CanvasSize = UDim2.fromOffset(0, 0)
	bodyScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	bodyScroll.ScrollBarThickness = 6
	bodyScroll.ScrollBarImageColor3 = Color3.fromHex("#E5A048")
	bodyScroll.ZIndex = 10
	bodyScroll.Parent = box.content

	local bodyPad = Instance.new("Frame")
	bodyPad.BackgroundTransparency = 1
	bodyPad.Size = UDim2.new(1, 0, 0, 0)
	bodyPad.AutomaticSize = Enum.AutomaticSize.Y
	bodyPad.ZIndex = 10
	bodyPad.Parent = bodyScroll

	local pad = Instance.new("UIPadding")
	pad.PaddingLeft = UDim.new(0, 24)
	pad.PaddingRight = UDim.new(0, 24)
	pad.PaddingTop = UDim.new(0, 20)
	pad.PaddingBottom = UDim.new(0, 22)
	pad.Parent = bodyPad

	local bodyList = Instance.new("UIListLayout")
	bodyList.FillDirection = Enum.FillDirection.Vertical
	bodyList.SortOrder = Enum.SortOrder.LayoutOrder
	bodyList.Padding = UDim.new(0, 14)
	bodyList.Parent = bodyPad

	local self = {
		root = overlay,
		currentModalId = "",
		reducedMotion = false,
		_headerSprite = nil :: any,
		_settingsButtons = {} :: { [string]: TextButton },
		_currentSettings = { sfxEnabled = true, parallaxEnabled = true, reducedMotion = false },
		_lastVp = Vector2.new(1280, 720),
		_scaleTween = nil :: Tween?,
	}

	local function closeModal()
		if not overlay.Visible then
			return
		end
		if audio then
			audio:PlayClose()
		end
		overlay.Visible = false
		self.currentModalId = ""
		if self._headerSprite then
			self._headerSprite.destroy()
			self._headerSprite = nil
		end
		onClosed()
	end

	escBtn.Activated:Connect(closeModal)
	backdrop.Activated:Connect(closeModal)

	local function applyFittedHeight()
		if not overlay.Visible then
			return
		end
		local targetW = math.min(540, math.max(280, self._lastVp.X - 32))
		local contentH = bodyList.AbsoluteContentSize.Y + 42
		local neededH = 60 + contentH + 12
		local maxH = math.max(180, self._lastVp.Y - 40)
		cardHolder.Size = UDim2.fromOffset(targetW, math.min(neededH, maxH))
	end

	local function fitCardSize(vpSize: Vector2)
		self._lastVp = vpSize
		local targetW = math.min(540, math.max(280, vpSize.X - 32))
		cardHolder.Size = UDim2.fromOffset(targetW, 300)
		task.defer(applyFittedHeight)
	end

	local contentSizeConn = bodyList:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(applyFittedHeight)

	local function clearBody()
		for _, ch in ipairs(bodyPad:GetChildren()) do
			if ch:IsA("GuiObject") then
				ch:Destroy()
			end
		end
		table.clear(self._settingsButtons)
	end

	local function buildPlayBody()
		local selectedSlot = "continue"
		local cardW = math.min(540, math.max(280, self._lastVp.X - 32))
		local isStacked = cardW < 440

		local slotsRow = Instance.new("Frame")
		slotsRow.BackgroundTransparency = 1
		slotsRow.Size = UDim2.new(1, 0, 0, if isStacked then 184 else 88)
		slotsRow.ZIndex = 10
		slotsRow.Parent = bodyPad

		local function makeSlotCard(name: string, index: number, titleTxt: string, subTxt: string, metaTxt: string)
			local btn = Instance.new("TextButton")
			btn.Name = name
			btn.BorderSizePixel = 0
			btn.AutoButtonColor = false
			btn.Text = ""
			if isStacked then
				btn.Position = UDim2.fromOffset(0, if index == 1 then 0 else 96)
				btn.Size = UDim2.new(1, 0, 0, 88)
			else
				btn.Position = UDim2.new(if index == 2 then 0.5 else 0, if index == 2 then 6 else 0, 0, 0)
				btn.Size = UDim2.new(0.5, -6, 1, 0)
			end
			btn.ZIndex = 11
			btn.Parent = slotsRow

			local st = Instance.new("UIStroke")
			st.Thickness = 2
			st.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			st.Parent = btn

			local tLbl = Instance.new("TextLabel")
			tLbl.BackgroundTransparency = 1
			tLbl.Position = UDim2.fromOffset(14, 12)
			tLbl.Size = UDim2.new(1, -28, 0, 20)
			tLbl.FontFace = Theme.Fonts.Bold
			tLbl.Text = titleTxt
			tLbl.TextSize = 14
			tLbl.TextXAlignment = Enum.TextXAlignment.Left
			tLbl.TextTruncate = Enum.TextTruncate.AtEnd
			tLbl.ZIndex = 12
			tLbl.Parent = btn

			local sLbl = Instance.new("TextLabel")
			sLbl.BackgroundTransparency = 1
			sLbl.Position = UDim2.fromOffset(14, 36)
			sLbl.Size = UDim2.new(1, -28, 0, 18)
			sLbl.FontFace = Theme.Fonts.Medium
			sLbl.Text = subTxt
			sLbl.TextSize = 12
			sLbl.TextColor3 = Color3.fromHex("#C6CBE3")
			sLbl.TextXAlignment = Enum.TextXAlignment.Left
			sLbl.TextTruncate = Enum.TextTruncate.AtEnd
			sLbl.ZIndex = 12
			sLbl.Parent = btn

			local mLbl = Instance.new("TextLabel")
			mLbl.BackgroundTransparency = 1
			mLbl.Position = UDim2.fromOffset(14, 56)
			mLbl.Size = UDim2.new(1, -28, 0, 18)
			mLbl.FontFace = Theme.Fonts.Medium
			mLbl.Text = metaTxt
			mLbl.TextSize = 12
			mLbl.TextColor3 = Color3.fromHex("#94A3B8")
			mLbl.TextXAlignment = Enum.TextXAlignment.Left
			mLbl.TextTruncate = Enum.TextTruncate.AtEnd
			mLbl.ZIndex = 12
			mLbl.Parent = btn

			return btn, st, tLbl
		end

		local contBtn, contSt, contTitle = makeSlotCard("ContinueCard", 1, "Continue Career", "Founders HQ · Year 3, Q2", "Valuation: $420M · 64 Staff")
		local newBtn, newSt, newTitle = makeSlotCard("NewCard", 2, "New Company", "Start from a 1-desk garage", "Seed Capital: $250,000")

		local feedbackBox = Instance.new("Frame")
		feedbackBox.BorderSizePixel = 0
		feedbackBox.BackgroundColor3 = Color3.fromHex("#1D2B24")
		feedbackBox.Size = UDim2.new(1, 0, 0, 40)
		feedbackBox.Visible = false
		feedbackBox.ZIndex = 10
		feedbackBox.Parent = bodyPad
		local fbStroke = Instance.new("UIStroke")
		fbStroke.Color = Color3.fromHex("#4ADE80")
		fbStroke.Thickness = 2
		fbStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		fbStroke.Parent = feedbackBox

		local fbLbl = Instance.new("TextLabel")
		fbLbl.BackgroundTransparency = 1
		fbLbl.Position = UDim2.fromOffset(12, 0)
		fbLbl.Size = UDim2.new(1, -24, 1, 0)
		fbLbl.FontFace = Theme.Fonts.Medium
		fbLbl.Text = ""
		fbLbl.TextSize = 13
		fbLbl.TextColor3 = Color3.fromHex("#BBF7D0")
		fbLbl.TextWrapped = true
		fbLbl.TextXAlignment = Enum.TextXAlignment.Left
		fbLbl.ZIndex = 11
		fbLbl.Parent = feedbackBox

		local actions = Instance.new("Frame")
		actions.BackgroundTransparency = 1
		actions.Size = UDim2.new(1, 0, 0, 38)
		actions.ZIndex = 10
		actions.Parent = bodyPad

		local backBtn = makeStyledButton(
			actions, "Back",
			Color3.fromHex("#1D1B30"), Color3.fromHex("#2A2745"),
			Color3.fromHex("#64748B"), Color3.new(1, 1, 1),
			Theme.Fonts.SemiBold, 13, UDim2.fromOffset(82, 34)
		)
		backBtn.AnchorPoint = Vector2.new(1, 0.5)
		backBtn.Position = UDim2.new(1, -150, 0.5, 0)

		local launchBtn = makeStyledButton(
			actions, "Load Office",
			Color3.fromHex("#F5A81B"), Color3.fromHex("#FDE047"),
			Color3.fromHex("#FEF08A"), Color3.fromHex("#1E130A"),
			Theme.Fonts.ExtraBold, 14, UDim2.fromOffset(138, 34)
		)
		launchBtn.AnchorPoint = Vector2.new(1, 0.5)
		launchBtn.Position = UDim2.new(1, 0, 0.5, 0)

		local function refreshPlayCards()
			local isCont = (selectedSlot == "continue")
			contBtn.BackgroundColor3 = Color3.fromHex(if isCont then "#282446" else "#171628")
			contSt.Color = Color3.fromHex(if isCont then "#FACC15" else "#383459")
			contTitle.TextColor3 = Color3.fromHex("#FEF08A")

			newBtn.BackgroundColor3 = Color3.fromHex(if not isCont then "#282446" else "#171628")
			newSt.Color = Color3.fromHex(if not isCont then "#FACC15" else "#383459")
			newTitle.TextColor3 = Color3.new(1, 1, 1)

			launchBtn.Text = if isCont then "Load Office" else "Launch Venture"
		end

		contBtn.Activated:Connect(function()
			if audio then audio:PlayClick() end
			selectedSlot = "continue"
			feedbackBox.Visible = false
			refreshPlayCards()
			fitCardSize(self._lastVp)
		end)
		newBtn.Activated:Connect(function()
			if audio then audio:PlayClick() end
			selectedSlot = "new"
			feedbackBox.Visible = false
			refreshPlayCards()
			fitCardSize(self._lastVp)
		end)
		backBtn.Activated:Connect(closeModal)
		launchBtn.Activated:Connect(function()
			if audio then audio:PlayStart() end
			fbLbl.Text = if selectedSlot == "continue"
				then "Loaded Founders HQ (Year 3, Q2). Ready in the executive suite."
				else "Incorporated new venture with $250,000 seed capital."
			feedbackBox.Visible = true
			fitCardSize(self._lastVp)
		end)

		refreshPlayCards()
	end

	local function buildCompanyBody()
		local intro = Instance.new("TextLabel")
		intro.BackgroundTransparency = 1
		intro.Size = UDim2.new(1, 0, 0, 0)
		intro.AutomaticSize = Enum.AutomaticSize.Y
		intro.FontFace = Theme.Fonts.Medium
		intro.Text = "Review your executive headquarters, active product divisions, and quarterly cash flow before stepping into the boardroom."
		intro.TextSize = 14
		intro.TextColor3 = Color3.fromHex("#D4D8EE")
		intro.TextWrapped = true
		intro.TextXAlignment = Enum.TextXAlignment.Left
		intro.ZIndex = 10
		intro.Parent = bodyPad

		local grid = Instance.new("Frame")
		grid.BackgroundTransparency = 1
		grid.Size = UDim2.new(1, 0, 0, 68)
		grid.ZIndex = 10
		grid.Parent = bodyPad

		local stats = {
			{ key = "Valuation", val = "$420M", col = "#FEF08A" },
			{ key = "Employees", val = "64", col = "#FFFFFF" },
			{ key = "HQ Floor", val = "42F", col = "#7DD3FC" },
		}
		for i, stInfo in ipairs(stats) do
			local card = Instance.new("Frame")
			card.BorderSizePixel = 0
			card.BackgroundColor3 = Color3.fromHex("#17162A")
			card.Position = UDim2.new((i - 1) / 3, if i > 1 then 4 else 0, 0, 0)
			card.Size = UDim2.new(1 / 3, if i == 2 then -8 else -4, 1, 0)
			card.ZIndex = 11
			card.Parent = grid
			local s = Instance.new("UIStroke")
			s.Color = Color3.fromHex("#343154")
			s.Thickness = 2
			s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			s.Parent = card

			local kl = Instance.new("TextLabel")
			kl.BackgroundTransparency = 1
			kl.Position = UDim2.fromOffset(0, 12)
			kl.Size = UDim2.new(1, 0, 0, 16)
			kl.FontFace = Theme.Fonts.Medium
			kl.Text = stInfo.key
			kl.TextSize = 12
			kl.TextColor3 = Color3.fromHex("#9AA3C2")
			kl.ZIndex = 12
			kl.Parent = card

			local vl = Instance.new("TextLabel")
			vl.BackgroundTransparency = 1
			vl.Position = UDim2.fromOffset(0, 32)
			vl.Size = UDim2.new(1, 0, 0, 24)
			vl.FontFace = Theme.Fonts.Bold
			vl.Text = stInfo.val
			vl.TextSize = 17
			vl.TextColor3 = Color3.fromHex(stInfo.col)
			vl.ZIndex = 12
			vl.Parent = card
		end

		local note = Instance.new("TextLabel")
		note.BackgroundTransparency = 1
		note.Size = UDim2.new(1, 0, 0, 0)
		note.AutomaticSize = Enum.AutomaticSize.Y
		note.FontFace = Theme.Fonts.Medium
		note.Text = "Local preview profile — live simulation systems connect during Early Access gameplay."
		note.TextSize = 12
		note.TextColor3 = Color3.fromHex("#94A3B8")
		note.TextWrapped = true
		note.TextXAlignment = Enum.TextXAlignment.Left
		note.ZIndex = 10
		note.Parent = bodyPad

		makeReturnFooter(bodyPad, closeModal)
	end

	local function buildLeaderboardBody()
		local notice = Instance.new("Frame")
		notice.BorderSizePixel = 0
		notice.BackgroundColor3 = Color3.fromHex("#17162A")
		notice.Size = UDim2.new(1, 0, 0, 42)
		notice.ZIndex = 10
		notice.Parent = bodyPad
		local ns = Instance.new("UIStroke")
		ns.Color = Color3.fromHex("#343154")
		ns.Thickness = 2
		ns.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		ns.Parent = notice

		local nl = Instance.new("TextLabel")
		nl.BackgroundTransparency = 1
		nl.Position = UDim2.fromOffset(12, 0)
		nl.Size = UDim2.new(1, -24, 1, 0)
		nl.FontFace = Theme.Fonts.Medium
		nl.Text = "Offline Preview Standings — Live Global CEO Leaderboards require online backend sync (not yet connected)."
		nl.TextSize = 12
		nl.TextColor3 = Color3.fromHex("#A2ABD0")
		nl.TextWrapped = true
		nl.TextXAlignment = Enum.TextXAlignment.Left
		nl.ZIndex = 11
		nl.Parent = notice

		local tbl = Instance.new("Frame")
		tbl.BackgroundTransparency = 1
		tbl.Size = UDim2.new(1, 0, 0, 0)
		tbl.AutomaticSize = Enum.AutomaticSize.Y
		tbl.ZIndex = 10
		tbl.Parent = bodyPad
		local tl = Instance.new("UIListLayout")
		tl.SortOrder = Enum.SortOrder.LayoutOrder
		tl.Parent = tbl

		local function addRow(cells: { string }, textCol: Color3, bgCol: Color3?, bgAlpha: number?, isHdr: boolean)
			local rf = Instance.new("Frame")
			rf.BorderSizePixel = 0
			rf.BackgroundColor3 = bgCol or Color3.new(0, 0, 0)
			rf.BackgroundTransparency = if bgAlpha ~= nil then (1 - bgAlpha) else 1
			rf.Size = UDim2.new(1, 0, 0, 30)
			rf.ZIndex = 10
			rf.Parent = tbl

			local xOffsets = { 0.00, 0.08, 0.42, 0.72, 0.90 }
			local widths = { 0.08, 0.34, 0.30, 0.18, 0.10 }
			for i = 1, 5 do
				local cell = Instance.new("TextLabel")
				cell.BackgroundTransparency = 1
				cell.Position = UDim2.fromScale(xOffsets[i], 0)
				cell.Size = UDim2.fromScale(widths[i], 1)
				cell.FontFace = if isHdr then Theme.Fonts.SemiBold elseif (i == 1 or i == 4) then Theme.Fonts.Bold else Theme.Fonts.Medium
				cell.Text = cells[i]
				cell.TextSize = if isHdr then 12 else 13
				cell.TextColor3 = textCol
				cell.TextXAlignment = if i >= 4 then Enum.TextXAlignment.Right else Enum.TextXAlignment.Left
				cell.TextTruncate = Enum.TextTruncate.AtEnd
				cell.ZIndex = 11
				cell.Parent = rf
			end

			if isHdr then
				local b = Instance.new("Frame")
				b.BorderSizePixel = 0
				b.AnchorPoint = Vector2.new(0, 1)
				b.Position = UDim2.fromScale(0, 1)
				b.Size = UDim2.new(1, 0, 0, 2)
				b.BackgroundColor3 = Color3.fromHex("#333052")
				b.ZIndex = 11
				b.Parent = rf
			end
		end

		addRow({ "#", "CEO", "Company", "Valuation", "Staff" }, Color3.fromHex("#A2ABD0"), nil, 0, true)
		for _, r in ipairs(Theme.LEADERBOARD_ROWS) do
			addRow(
				{ r.rank, r.ceo, r.company, r.valuation, r.staff },
				Color3.fromHex(if r.highlight then "#FEF08A" else "#E4E7F5"),
				if r.highlight then Color3.fromHex("#2A2444") else nil,
				if r.highlight then 0.8 else 0,
				false
			)
		end

		makeReturnFooter(bodyPad, closeModal)
	end

	local function buildUpdatesBody()
		local sub = Instance.new("TextLabel")
		sub.BackgroundTransparency = 1
		sub.Size = UDim2.new(1, 0, 0, 20)
		sub.FontFace = Theme.Fonts.SemiBold
		sub.Text = "Version 1.0 Early Access · Executive Suite Update"
		sub.TextSize = 13
		sub.TextColor3 = Color3.fromHex("#FACC15")
		sub.TextXAlignment = Enum.TextXAlignment.Left
		sub.ZIndex = 10
		sub.Parent = bodyPad

		local items = {
			"Rebuilt the sunset CEO penthouse with modern HD pixel-art lighting, skyline traffic, and animated props.",
			"Added handcrafted multi-frame pixel sprite animations across all navigation and pillar buttons.",
			"Expanded rival CEO market AI and quarterly product launch milestones.",
		}
		for _, txt in ipairs(items) do
			local row = Instance.new("Frame")
			row.BackgroundTransparency = 1
			row.Size = UDim2.new(1, 0, 0, 0)
			row.AutomaticSize = Enum.AutomaticSize.Y
			row.ZIndex = 10
			row.Parent = bodyPad

			local bul = Instance.new("TextLabel")
			bul.BackgroundTransparency = 1
			bul.Size = UDim2.fromOffset(16, 20)
			bul.FontFace = Theme.Fonts.Bold
			bul.Text = "▪"
			bul.TextSize = 14
			bul.TextColor3 = Color3.fromHex("#FACC15")
			bul.ZIndex = 11
			bul.Parent = row

			local tl = Instance.new("TextLabel")
			tl.BackgroundTransparency = 1
			tl.Position = UDim2.fromOffset(18, 0)
			tl.Size = UDim2.new(1, -18, 0, 0)
			tl.AutomaticSize = Enum.AutomaticSize.Y
			tl.FontFace = Theme.Fonts.Medium
			tl.Text = txt
			tl.TextSize = 13
			tl.TextColor3 = Color3.fromHex("#DCE0F2")
			tl.TextWrapped = true
			tl.TextXAlignment = Enum.TextXAlignment.Left
			tl.ZIndex = 11
			tl.Parent = row
		end

		makeReturnFooter(bodyPad, closeModal)
	end

	local function styleToggleButton(btn: TextButton, on: boolean)
		btn.Text = if on then "ON" else "OFF"
		btn.BackgroundColor3 = Color3.fromHex(if on then "#F59E0B" else "#23213A")
		btn.TextColor3 = Color3.fromHex(if on then "#1E130A" else "#B6BEDA")
		local st = btn:FindFirstChildOfClass("UIStroke")
		if st then
			st.Color = Color3.fromHex(if on then "#FEF08A" else "#5C5880")
		end
	end

	local function buildSettingsBody()
		local rows = {
			{ key = "sfxEnabled", label = "Music & Pixel Sound Effects", desc = "Ambient sunset lounge loop, hover ticks, and confirm chimes" },
			{ key = "parallaxEnabled", label = "Office Depth Parallax", desc = "Subtle pixel-snapped skyline & desk camera shift" },
			{ key = "reducedMotion", label = "Reduced Motion", desc = "Pause idle shimmer sweeps and ambient scene motion" },
		}
		for _, opt in ipairs(rows) do
			local card = Instance.new("Frame")
			card.Name = "SettingCard_" .. opt.key
			card.BorderSizePixel = 0
			card.BackgroundColor3 = Color3.fromHex("#17162A")
			card.Size = UDim2.new(1, 0, 0, 62)
			card.ZIndex = 10
			card.Parent = bodyPad
			local cs = Instance.new("UIStroke")
			cs.Color = Color3.fromHex("#302D50")
			cs.Thickness = 2
			cs.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			cs.Parent = card

			local lbl = Instance.new("TextLabel")
			lbl.BackgroundTransparency = 1
			lbl.Position = UDim2.fromOffset(14, 10)
			lbl.Size = UDim2.new(1, -86, 0, 20)
			lbl.FontFace = Theme.Fonts.SemiBold
			lbl.Text = opt.label
			lbl.TextSize = 14
			lbl.TextColor3 = Color3.new(1, 1, 1)
			lbl.TextXAlignment = Enum.TextXAlignment.Left
			lbl.ZIndex = 11
			lbl.Parent = card

			local desc = Instance.new("TextLabel")
			desc.BackgroundTransparency = 1
			desc.Position = UDim2.fromOffset(14, 32)
			desc.Size = UDim2.new(1, -86, 0, 24)
			desc.FontFace = Theme.Fonts.Medium
			desc.Text = opt.desc
			desc.TextSize = 11
			desc.TextColor3 = Color3.fromHex("#9EA7C9")
			desc.TextXAlignment = Enum.TextXAlignment.Left
			desc.TextYAlignment = Enum.TextYAlignment.Top
			desc.TextWrapped = true
			desc.ZIndex = 11
			desc.Parent = card

			local btn = Instance.new("TextButton")
			btn.Name = "Toggle_" .. opt.key
			btn.BorderSizePixel = 0
			btn.AutoButtonColor = false
			btn.AnchorPoint = Vector2.new(1, 0.5)
			btn.Position = UDim2.new(1, -12, 0.5, 0)
			btn.Size = UDim2.fromOffset(56, 32)
			btn.FontFace = Theme.Fonts.Bold
			btn.TextSize = 12
			btn.ZIndex = 12
			btn.Parent = card
			local bs = Instance.new("UIStroke")
			bs.Thickness = 2
			bs.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			bs.Parent = btn

			local val = (self._currentSettings :: any)[opt.key] == true
			styleToggleButton(btn, val)
			self._settingsButtons[opt.key] = btn

			btn.Activated:Connect(function()
				local nextVal = not ((self._currentSettings :: any)[opt.key] == true)
				onUpdateSetting(opt.key, nextVal)
				if opt.key ~= "sfxEnabled" or nextVal then
					if audio then audio:PlayClick() end
				end
			end)
		end

		makeReturnFooter(bodyPad, closeModal)
	end

	local function buildCreditsBody()
		local card = Instance.new("Frame")
		card.BorderSizePixel = 0
		card.BackgroundColor3 = Color3.fromHex("#17162A")
		card.Size = UDim2.new(1, 0, 0, 126)
		card.ZIndex = 10
		card.Parent = bodyPad
		local cs = Instance.new("UIStroke")
		cs.Color = Color3.fromHex("#302D50")
		cs.Thickness = 2
		cs.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		cs.Parent = card

		local entries = {
			{ k = "Game Direction", v = "CORPORATE Studio", col = "#FFFFFF" },
			{ k = "Modern HD Pixel Art", v = "Pixel Craft Team", col = "#FEF08A" },
			{ k = "Audio & Synth FX", v = "Chiptune Desk Labs", col = "#FFFFFF" },
			{ k = "Roblox Port", v = "Native Luau · Rojo", col = "#7DD3FC" },
		}
		for i, ent in ipairs(entries) do
			local y = 12 + (i - 1) * 26
			local kl = Instance.new("TextLabel")
			kl.BackgroundTransparency = 1
			kl.Position = UDim2.fromOffset(14, y)
			kl.Size = UDim2.new(0.5, -14, 0, 20)
			kl.FontFace = Theme.Fonts.Medium
			kl.Text = ent.k
			kl.TextSize = 13
			kl.TextColor3 = Color3.fromHex("#A5AED1")
			kl.TextXAlignment = Enum.TextXAlignment.Left
			kl.ZIndex = 11
			kl.Parent = card

			local vl = Instance.new("TextLabel")
			vl.BackgroundTransparency = 1
			vl.Position = UDim2.new(0.5, 0, 0, y)
			vl.Size = UDim2.new(0.5, -14, 0, 20)
			vl.FontFace = Theme.Fonts.SemiBold
			vl.Text = ent.v
			vl.TextSize = 13
			vl.TextColor3 = Color3.fromHex(ent.col)
			vl.TextXAlignment = Enum.TextXAlignment.Right
			vl.ZIndex = 11
			vl.Parent = card
		end

		makeReturnFooter(bodyPad, closeModal)
	end

	local function buildEarlyAccessBody()
		for i, txt in ipairs({
			"Build your company, hire your team, grow your business, and compete with other CEOs!",
			"Early Access v1.0 includes the complete headquarters simulation, talent recruitment, software & hardware R&D trees, IPO milestones, and seasonal CEO leaderboards.",
		}) do
			local p = Instance.new("TextLabel")
			p.BackgroundTransparency = 1
			p.Size = UDim2.new(1, 0, 0, 0)
			p.AutomaticSize = Enum.AutomaticSize.Y
			p.FontFace = Theme.Fonts.Medium
			p.Text = txt
			p.TextSize = if i == 1 then 14 else 13
			p.TextColor3 = Color3.fromHex(if i == 1 then "#E0E4F5" else "#B4BCD9")
			p.TextWrapped = true
			p.TextXAlignment = Enum.TextXAlignment.Left
			p.ZIndex = 10
			p.Parent = bodyPad
		end
		makeReturnFooter(bodyPad, closeModal)
	end

	local function buildPillarBody(pillarId: string)
		local p = Instance.new("TextLabel")
		p.BackgroundTransparency = 1
		p.Size = UDim2.new(1, 0, 0, 0)
		p.AutomaticSize = Enum.AutomaticSize.Y
		p.FontFace = Theme.Fonts.Medium
		p.Text = Theme.PILLAR_COPY[pillarId] or ""
		p.TextSize = 14
		p.TextColor3 = Color3.fromHex("#E0E4F5")
		p.TextWrapped = true
		p.TextXAlignment = Enum.TextXAlignment.Left
		p.ZIndex = 10
		p.Parent = bodyPad
		makeReturnFooter(bodyPad, closeModal)
	end

	function self.open(modalId: string, settings: { sfxEnabled: boolean, parallaxEnabled: boolean, reducedMotion: boolean }, vpSize: Vector2)
		local meta = (Theme.MODAL_META :: any)[modalId]
		if not meta then
			return
		end
		self.currentModalId = modalId
		self._currentSettings = {
			sfxEnabled = settings.sfxEnabled,
			parallaxEnabled = settings.parallaxEnabled,
			reducedMotion = settings.reducedMotion,
		}
		self.reducedMotion = settings.reducedMotion

		titleLabel.Text = meta.title
		if self._headerSprite then
			self._headerSprite.destroy()
		end
		local sp = PixelSprites.create(iconSlot, meta.sprite, 20, 5)
		sp.root.AnchorPoint = Vector2.new(0.5, 0.5)
		sp.root.Position = UDim2.fromScale(0.5, 0.5)
		sp.root.ZIndex = 12
		sp.setAnimate(not self.reducedMotion, 5)
		self._headerSprite = sp

		clearBody()
		if modalId == "play" then
			buildPlayBody()
		elseif modalId == "company" then
			buildCompanyBody()
		elseif modalId == "leaderboards" then
			buildLeaderboardBody()
		elseif modalId == "updates" then
			buildUpdatesBody()
		elseif modalId == "settings" then
			buildSettingsBody()
		elseif modalId == "credits" then
			buildCreditsBody()
		elseif modalId == "early-access" then
			buildEarlyAccessBody()
		else
			buildPillarBody(modalId)
		end

		overlay.Visible = true
		fitCardSize(vpSize)

		if self._scaleTween then
			self._scaleTween:Cancel()
			self._scaleTween = nil
		end
		if self.reducedMotion then
			cardScale.Scale = 1
		else
			cardScale.Scale = 0.97
			local tw = TweenService:Create(
				cardScale,
				TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
				{ Scale = 1 }
			)
			self._scaleTween = tw
			tw:Play()
		end
	end

	function self.updateSettings(settings: { sfxEnabled: boolean, parallaxEnabled: boolean, reducedMotion: boolean })
		self._currentSettings = {
			sfxEnabled = settings.sfxEnabled,
			parallaxEnabled = settings.parallaxEnabled,
			reducedMotion = settings.reducedMotion,
		}
		self.reducedMotion = settings.reducedMotion
		if self._headerSprite then
			self._headerSprite.setAnimate(overlay.Visible and not self.reducedMotion, 5)
		end
		for key, btn in pairs(self._settingsButtons) do
			styleToggleButton(btn, (self._currentSettings :: any)[key] == true)
		end
	end

	function self.onViewportChanged(vpSize: Vector2)
		if overlay.Visible then
			fitCardSize(vpSize)
		else
			self._lastVp = vpSize
		end
	end

	self.close = closeModal

	function self.destroy()
		contentSizeConn:Disconnect()
		if self._scaleTween then
			self._scaleTween:Cancel()
			self._scaleTween = nil
		end
		if self._headerSprite then
			self._headerSprite.destroy()
			self._headerSprite = nil
		end
		overlay:Destroy()
	end

	return self
end

return MenuModal
