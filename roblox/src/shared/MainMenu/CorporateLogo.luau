--!strict
-- Handcrafted pixel-art CORPORATE logo lockup for Roblox UI matching CorporateLogo.tsx.

local RunService = game:GetService("RunService")
local TextService = game:GetService("TextService")

local Theme = require(script.Parent.Theme)
local PixelBox = require(script.Parent.PixelBox)

local CorporateLogo = {}

local function px(parent: Instance, x: number, y: number, w: number, h: number, hex: string, z: number?): Frame
	local f = Instance.new("Frame")
	f.BorderSizePixel = 0
	f.BackgroundColor3 = Color3.fromHex(hex)
	f.Position = UDim2.fromOffset(x, y)
	f.Size = UDim2.fromOffset(w, h)
	if z then
		f.ZIndex = z
	end
	f.Parent = parent
	return f
end

type GlyphPlacement = {
	char: string,
	x: number,
	width: number,
}

local function measureGlyphWidth(ch: string, fontFace: Font, textSize: number): number
	if ch == " " then
		return math.max(4, math.round(textSize * 0.34))
	end
	local ok, bounds = pcall(function()
		local params = Instance.new("GetTextBoundsParams")
		params.Text = ch
		params.Font = fontFace
		params.Size = textSize
		params.Width = 1000
		return TextService:GetTextBoundsAsync(params)
	end)
	if ok and bounds and bounds.X > 0 then
		return bounds.X
	end
	return math.round(textSize * 0.68)
end

local function computeTrackedGlyphs(text: string, fontFace: Font, textSize: number, tracking: number, targetMaxWidth: number?): ({ GlyphPlacement }, number, number)
	local widths = {} :: { number }
	local rawSum = 0
	local chars = {} :: { string }
	for i = 1, #text do
		local ch = string.sub(text, i, i)
		table.insert(chars, ch)
		local w = measureGlyphWidth(ch, fontFace, textSize)
		table.insert(widths, w)
		rawSum += w
	end

	local effectiveTracking = tracking
	if targetMaxWidth and #chars > 1 then
		local totalWithTrack = rawSum + tracking * (#chars - 1)
		if totalWithTrack > targetMaxWidth then
			effectiveTracking = math.max(0.5, (targetMaxWidth - rawSum) / (#chars - 1))
		end
	end

	local totalW = rawSum + effectiveTracking * math.max(0, #chars - 1)
	local placements = {} :: { GlyphPlacement }
	local cursor = 0
	for i, ch in ipairs(chars) do
		table.insert(placements, {
			char = ch,
			x = cursor,
			width = widths[i],
		})
		cursor += widths[i] + effectiveTracking
	end
	return placements, totalW, effectiveTracking
end

function CorporateLogo.create(parent: Instance)
	local root = Instance.new("Frame")
	root.Name = "CorporateLogo"
	root.BackgroundTransparency = 1
	root.BorderSizePixel = 0
	root.Size = UDim2.fromOffset(454, 200)
	root.Parent = parent

	local compactScale = Instance.new("UIScale")
	compactScale.Scale = 1
	compactScale.Parent = root

	local floatRoot = Instance.new("Frame")
	floatRoot.Name = "FloatRoot"
	floatRoot.BackgroundTransparency = 1
	floatRoot.BorderSizePixel = 0
	floatRoot.Size = UDim2.fromOffset(454, 200)
	floatRoot.Parent = root

	-- 1. Top Pixel Cityscape + Rising Gold Arrow Emblem (122x46 virtual pixels scaled cleanly to ~236x89)
	local emblemWrap = Instance.new("Frame")
	emblemWrap.Name = "Emblem"
	emblemWrap.BackgroundTransparency = 1
	emblemWrap.BorderSizePixel = 0
	emblemWrap.AnchorPoint = Vector2.new(0.5, 0)
	emblemWrap.Position = UDim2.fromOffset(227, 0)
	emblemWrap.Size = UDim2.fromOffset(122, 46)
	emblemWrap.ZIndex = 7
	emblemWrap.Parent = floatRoot

	local emblemScale = Instance.new("UIScale")
	emblemScale.Scale = 236 / 122
	emblemScale.Parent = emblemWrap

	-- Neon magenta-lavender outer halos + dark navy fills
	px(emblemWrap, 44, 12, 23, 30, "#F080C8")
	px(emblemWrap, 46, 10, 21, 2, "#F080C8")
	px(emblemWrap, 48, 8, 17, 2, "#F080C8")
	px(emblemWrap, 51, 6, 12, 2, "#F080C8")
	px(emblemWrap, 54, 4, 7, 2, "#F080C8")
	px(emblemWrap, 57, 2, 4, 2, "#F080C8")
	px(emblemWrap, 45, 13, 21, 29, "#0D173A")
	px(emblemWrap, 47, 11, 19, 2, "#0D173A")
	px(emblemWrap, 49, 9, 15, 2, "#0D173A")
	px(emblemWrap, 52, 7, 10, 2, "#0D173A")
	px(emblemWrap, 55, 5, 5, 2, "#0D173A")
	px(emblemWrap, 57, 4, 3, 1, "#0D173A")

	px(emblemWrap, 23, 30, 22, 12, "#EC7AC4")
	px(emblemWrap, 26, 28, 19, 2, "#EC7AC4")
	px(emblemWrap, 29, 26, 16, 2, "#EC7AC4")
	px(emblemWrap, 32, 24, 13, 2, "#EC7AC4")
	px(emblemWrap, 35, 22, 10, 2, "#EC7AC4")
	px(emblemWrap, 39, 20, 6, 2, "#EC7AC4")
	px(emblemWrap, 25, 31, 20, 11, "#0E1940")
	px(emblemWrap, 28, 29, 17, 2, "#0E1940")
	px(emblemWrap, 31, 27, 14, 2, "#0E1940")
	px(emblemWrap, 34, 25, 11, 2, "#0E1940")
	px(emblemWrap, 37, 23, 8, 2, "#0E1940")
	px(emblemWrap, 41, 22, 4, 1, "#0E1940")

	px(emblemWrap, 66, 17, 5, 25, "#EC7AC4")
	px(emblemWrap, 71, 19, 3, 23, "#EC7AC4")
	px(emblemWrap, 74, 21, 3, 21, "#EC7AC4")
	px(emblemWrap, 77, 23, 3, 19, "#EC7AC4")
	px(emblemWrap, 67, 19, 4, 23, "#0E1940")
	px(emblemWrap, 71, 21, 3, 21, "#0E1940")
	px(emblemWrap, 74, 23, 3, 19, "#0E1940")
	px(emblemWrap, 77, 25, 2, 17, "#0E1940")

	-- Left tower & windows
	px(emblemWrap, 27, 31, 16, 11, "#132559")
	px(emblemWrap, 33, 25, 10, 17, "#132559")
	local w2List, w1List, w3List = {}, {}, {}
	table.insert(w2List, px(emblemWrap, 29, 34, 2, 2, "#E2EEFF"))
	px(emblemWrap, 33, 34, 2, 2, "#E2EEFF")
	px(emblemWrap, 37, 34, 2, 2, "#E2EEFF")
	px(emblemWrap, 29, 38, 2, 2, "#E2EEFF")
	table.insert(w1List, px(emblemWrap, 33, 38, 2, 2, "#E2EEFF"))
	px(emblemWrap, 37, 38, 2, 2, "#E2EEFF")
	px(emblemWrap, 35, 30, 2, 2, "#E2EEFF")
	px(emblemWrap, 39, 28, 2, 2, "#E2EEFF")

	-- Center tower facets
	for y = 6, 41 do
		local lx = if y < 14 then 60 - math.floor((y - 6) * 14 / 8) else 46
		local rx = if y < 11 then 60 + math.ceil((y - 6) * 6 / 5) else 66
		px(emblemWrap, lx, y, 60 - lx, 1, "#162A64")
		px(emblemWrap, 60, y, rx - 60, 1, "#0B1538")
	end
	px(emblemWrap, 57, 6, 3, 1, "#A5B4FC")
	px(emblemWrap, 54, 8, 3, 1, "#818CF8")
	px(emblemWrap, 51, 10, 3, 1, "#818CF8")
	px(emblemWrap, 48, 12, 3, 1, "#818CF8")

	for _, wg in ipairs({
		{ 48, 16, "w1" }, { 52, 14, "#FFFFFF" }, { 56, 12, "#FFFFFF" },
		{ 48, 20, "#FFFFFF" }, { 52, 18, "w2" }, { 56, 16, "#FFFFFF" },
		{ 48, 24, "#FFFFFF" }, { 52, 22, "#FFFFFF" }, { 56, 20, "w3" },
		{ 48, 28, "w3" }, { 52, 26, "#FFFFFF" }, { 56, 24, "#FFFFFF" },
		{ 48, 32, "#FFFFFF" }, { 52, 30, "#FFFFFF" }, { 56, 28, "w1" },
		{ 48, 36, "#FFFFFF" }, { 52, 34, "w2" }, { 56, 32, "#FFFFFF" },
		{ 48, 40, "#C8DDF8" }, { 52, 38, "#FFFFFF" }, { 56, 36, "#FFFFFF" },
	}) do
		local f = px(emblemWrap, wg[1], wg[2], 3, 2, if string.sub(wg[3], 1, 1) == "#" then wg[3] else "#E2EEFF")
		if wg[3] == "w1" then
			table.insert(w1List, f)
		elseif wg[3] == "w2" then
			table.insert(w2List, f)
		elseif wg[3] == "w3" then
			table.insert(w3List, f)
		end
	end

	-- Right tower windows
	px(emblemWrap, 69, 23, 2, 2, "#93C5FD")
	table.insert(w1List, px(emblemWrap, 73, 25, 2, 2, "#E2EEFF"))
	px(emblemWrap, 69, 27, 2, 2, "#93C5FD")
	px(emblemWrap, 73, 29, 2, 2, "#93C5FD")
	table.insert(w2List, px(emblemWrap, 69, 31, 2, 2, "#E2EEFF"))
	px(emblemWrap, 73, 33, 2, 2, "#93C5FD")
	px(emblemWrap, 69, 35, 2, 2, "#93C5FD")

	-- Rising golden bars + upward arrow backing silhouette matching CorporateLogo.tsx path
	px(emblemWrap, 78, 28, 27, 13, "#0B122E")
	px(emblemWrap, 83, 26, 22, 2, "#0B122E")
	px(emblemWrap, 88, 24, 17, 2, "#0B122E")
	px(emblemWrap, 92, 22, 13, 2, "#0B122E")
	px(emblemWrap, 96, 20, 9, 2, "#0B122E")
	px(emblemWrap, 97, 15, 9, 5, "#0B122E")
	px(emblemWrap, 103, 18, 3, 4, "#0B122E")
	for _, b in ipairs({
		{ 80, 37, 4, "#F59E0B", "#FEF08A" },
		{ 85, 35, 6, "#F59E0B", "#FEF08A" },
		{ 90, 32, 9, "#FBBF24", "#FEF08A" },
		{ 95, 29, 12, "#FBBF24", "#FEF08A" },
		{ 100, 26, 15, "#FACC15", "#FEF9C3" },
	}) do
		px(emblemWrap, b[1], b[2], 3, b[3], b[4])
		px(emblemWrap, b[1], b[2], 3, 1, b[5])
	end
	local arrowGlowParts = {
		px(emblemWrap, 79, 33, 4, 2, "#FACC15"),
		px(emblemWrap, 83, 32, 4, 2, "#FACC15"),
		px(emblemWrap, 87, 30, 4, 2, "#FACC15"),
		px(emblemWrap, 91, 28, 4, 2, "#FACC15"),
		px(emblemWrap, 94, 25, 4, 3, "#FACC15"),
		px(emblemWrap, 97, 22, 4, 3, "#FACC15"),
		px(emblemWrap, 98, 19, 6, 2, "#FACC15"),
	}
	px(emblemWrap, 96, 17, 8, 2, "#FEF08A")
	px(emblemWrap, 101, 21, 3, 3, "#F59E0B")
	px(emblemWrap, 102, 24, 2, 1, "#D97706")

	-- 2. Wordmark + Stepped Subtitle Ribbon (-15px overlap under emblem)
	local wordmarkBox = Instance.new("Frame")
	wordmarkBox.Name = "WordmarkBox"
	wordmarkBox.BackgroundTransparency = 1
	wordmarkBox.BorderSizePixel = 0
	wordmarkBox.ClipsDescendants = false
	wordmarkBox.Position = UDim2.fromOffset(0, 72)
	wordmarkBox.Size = UDim2.fromOffset(454, 92)
	wordmarkBox.ZIndex = 2
	wordmarkBox.Parent = floatRoot

	-- Stepped Dark-Navy Subtitle Ribbon (490x98 coords scaled by 454/490)
	local sx = 454 / 490
	local sy = 92 / 98
	local function rpx(x: number, y: number, w: number, h: number, hex: string, z: number)
		return px(wordmarkBox, math.round(x * sx), math.round(y * sy), math.round(w * sx), math.max(1, math.round(h * sy)), hex, z)
	end
	rpx(40, 58, 410, 29, "#080E26", 1)
	rpx(44, 60, 402, 25, "#0C163B", 2)
	rpx(46, 61, 398, 1, "#2A4078", 3)
	rpx(46, 84, 398, 2, "#1C2D5E", 3)
	rpx(46, 87, 398, 4, "#09112E", 1)
	rpx(52, 91, 386, 2, "#060A1E", 1)
	rpx(52, 71, 3, 3, "#FACC15", 6)
	rpx(52, 71, 2, 1, "#FEF08A", 7)
	rpx(435, 71, 3, 3, "#FACC15", 6)
	rpx(435, 71, 2, 1, "#FEF08A", 7)

	-- Tracked Bold Subtitle: "COMPANY MANAGEMENT SIMULATOR"
	local subGlyphs, subTotalW = computeTrackedGlyphs("COMPANY MANAGEMENT SIMULATOR", Theme.Fonts.ExtraBold, 14, 3.0, 336)
	local subStartX = math.round(227 - subTotalW * 0.5)
	local subY = math.round(61 * sy)
	local subH = math.round(22 * sy)
	for _, g in ipairs(subGlyphs) do
		if g.char ~= " " then
			local sl = Instance.new("TextLabel")
			sl.BackgroundTransparency = 1
			sl.Position = UDim2.fromOffset(math.round(subStartX + g.x) - 2, subY)
			sl.Size = UDim2.fromOffset(math.ceil(g.width) + 4, subH)
			sl.FontFace = Theme.Fonts.ExtraBold
			sl.Text = g.char
			sl.TextSize = 14
			sl.TextColor3 = Color3.fromHex("#F8FAFC")
			sl.ZIndex = 7
			sl.Parent = wordmarkBox
		end
	end

	-- 3D-Extruded Slanted Italic "CORPORATE" Wordmark with Heavy Navy Contour
	local titleSize = 62
	local titleGlyphs, titleTotalW = computeTrackedGlyphs("CORPORATE", Theme.Fonts.BlackItalic, titleSize, 3.0, 434)
	local titleStartX = math.round(227 - titleTotalW * 0.5)
	local titleY = -6

	local titleGradColors = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromHex("#FFFFFF")),
		ColorSequenceKeypoint.new(0.48, Color3.fromHex("#F2F7FF")),
		ColorSequenceKeypoint.new(0.50, Color3.fromHex("#D6E4F7")),
		ColorSequenceKeypoint.new(1, Color3.fromHex("#9AB5D9")),
	})

	local contourOffsets = {
		{ 0, 3 },
		{ 5, 3 },
		{ 0, 7 },
		{ 5, 7 },
		{ 2, 5 },
		{ 3, 2 },
	}

	local function spawnGlyph(ch: string, x: number, y: number, w: number, fill: Color3, strokeCol: Color3, strokeThick: number, z: number, useGrad: boolean)
		local lbl = Instance.new("TextLabel")
		lbl.BackgroundTransparency = 1
		lbl.Position = UDim2.fromOffset(x - 8, y)
		lbl.Size = UDim2.fromOffset(math.ceil(w) + 18, 64)
		lbl.FontFace = Theme.Fonts.BlackItalic
		lbl.Text = ch
		lbl.TextSize = titleSize
		lbl.TextColor3 = fill
		lbl.ZIndex = z
		lbl.Parent = wordmarkBox

		local st = Instance.new("UIStroke")
		st.Color = strokeCol
		st.Thickness = strokeThick
		st.LineJoinMode = Enum.LineJoinMode.Round
		st.Parent = lbl

		if useGrad then
			local g = Instance.new("UIGradient")
			g.Rotation = 90
			g.Color = titleGradColors
			g.Parent = lbl
		end
	end

	for _, g in ipairs(titleGlyphs) do
		local gx = math.round(titleStartX + g.x)
		-- Deep navy heavy contour silhouette hugging CORPORATE
		for _, off in ipairs(contourOffsets) do
			spawnGlyph(g.char, gx + off[1], titleY + off[2], g.width, Color3.fromHex("#08112E"), Color3.fromHex("#08112E"), 8.0, 4, false)
		end
		-- Mid steel-blue 3D extrude
		spawnGlyph(g.char, gx + 1, titleY + 2, g.width, Color3.fromHex("#3B5286"), Color3.fromHex("#0D1A45"), 3.2, 5, false)
		-- Ice-white beveled foreground
		spawnGlyph(g.char, gx, titleY, g.width, Color3.new(1, 1, 1), Color3.fromHex("#0A1333"), 1.6, 6, true)
	end

	-- Glint sweep bar clipped cleanly to the title band
	local glintClip = Instance.new("Frame")
	glintClip.Name = "GlintClip"
	glintClip.BackgroundTransparency = 1
	glintClip.BorderSizePixel = 0
	glintClip.ClipsDescendants = true
	glintClip.Position = UDim2.fromOffset(8, -2)
	glintClip.Size = UDim2.fromOffset(438, 64)
	glintClip.ZIndex = 8
	glintClip.Parent = wordmarkBox

	local glintBar = Instance.new("Frame")
	glintBar.Name = "GlintSweep"
	glintBar.BorderSizePixel = 0
	glintBar.BackgroundColor3 = Color3.new(1, 1, 1)
	glintBar.BackgroundTransparency = 0.72
	glintBar.Position = UDim2.fromOffset(-80, -8)
	glintBar.Size = UDim2.fromOffset(42, 80)
	glintBar.Rotation = 16
	glintBar.Visible = false
	glintBar.ZIndex = 8
	glintBar.Parent = glintClip
	local glintGrad = Instance.new("UIGradient")
	glintGrad.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.5, 0.25),
		NumberSequenceKeypoint.new(1, 1),
	})
	glintGrad.Parent = glintBar

	-- 3. Version Line: ──■ [ ■ v1.0  EARLY ACCESS ■ ] ■──
	local versionRow = Instance.new("Frame")
	versionRow.Name = "VersionRow"
	versionRow.BackgroundTransparency = 1
	versionRow.BorderSizePixel = 0
	versionRow.Position = UDim2.fromOffset(0, 171)
	versionRow.Size = UDim2.fromOffset(454, 28)
	versionRow.Parent = floatRoot

	local vLayout = Instance.new("UIListLayout")
	vLayout.FillDirection = Enum.FillDirection.Horizontal
	vLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	vLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	vLayout.SortOrder = Enum.SortOrder.LayoutOrder
	vLayout.Padding = UDim.new(0, 16)
	vLayout.Parent = versionRow

	local function makeRule(name: string, order: number, studFirst: boolean)
		local r = Instance.new("Frame")
		r.Name = name
		r.BackgroundTransparency = 1
		r.Size = UDim2.fromOffset(48, 4)
		r.LayoutOrder = order
		r.Parent = versionRow
		local line = px(r, if studFirst then 4 else 0, 1, 44, 2, "#E2E8F0")
		line.ZIndex = 2
		local stud = px(r, if studFirst then 0 else 44, 0, 4, 4, "#FACC15")
		stud.ZIndex = 3
	end

	makeRule("LeftRule", 1, false)

	local badgeHolder = Instance.new("Frame")
	badgeHolder.Name = "VersionBadge"
	badgeHolder.BackgroundTransparency = 1
	badgeHolder.Size = UDim2.fromOffset(216, 28)
	badgeHolder.LayoutOrder = 2
	badgeHolder.Parent = versionRow

	local badgeBox = PixelBox.create(badgeHolder, 2, {
		ink = Color3.fromHex("#090A14"),
		rimTop = Color3.fromHex("#FEF08A"),
		rimMid = Color3.fromHex("#F5B942"),
		rimBot = Color3.fromHex("#B4691E"),
		bodyTop = Color3.fromHex("#5E351E"),
		bodyMid = Color3.fromHex("#472516"),
		bodyBot = Color3.fromHex("#331910"),
		dropShadowOffset = 3,
	})
	px(badgeBox.content, 4, 0, 200, 1, "#FEF08A", 6).BackgroundTransparency = 0.65

	local badgeRow = Instance.new("Frame")
	badgeRow.BackgroundTransparency = 1
	badgeRow.Size = UDim2.fromScale(1, 1)
	badgeRow.ZIndex = 8
	badgeRow.Parent = badgeBox.content
	local brLayout = Instance.new("UIListLayout")
	brLayout.FillDirection = Enum.FillDirection.Horizontal
	brLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	brLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	brLayout.SortOrder = Enum.SortOrder.LayoutOrder
	brLayout.Padding = UDim.new(0, 10)
	brLayout.Parent = badgeRow

	local dL = Instance.new("Frame")
	dL.BorderSizePixel = 0
	dL.BackgroundColor3 = Color3.fromHex("#FDE047")
	dL.Size = UDim2.fromOffset(4, 4)
	dL.LayoutOrder = 1
	dL.Parent = badgeRow

	local vGlyphs, vTotalW = computeTrackedGlyphs("v1.0  EARLY ACCESS", Theme.Fonts.ExtraBold, 11.5, 1.8, 166)
	local vTextWrap = Instance.new("Frame")
	vTextWrap.BackgroundTransparency = 1
	vTextWrap.Size = UDim2.fromOffset(math.ceil(vTotalW), 16)
	vTextWrap.LayoutOrder = 2
	vTextWrap.Parent = badgeRow
	for _, g in ipairs(vGlyphs) do
		if g.char ~= " " then
			local sh = Instance.new("TextLabel")
			sh.BackgroundTransparency = 1
			sh.Position = UDim2.fromOffset(math.round(g.x) - 2, 1)
			sh.Size = UDim2.fromOffset(math.ceil(g.width) + 4, 16)
			sh.FontFace = Theme.Fonts.ExtraBold
			sh.Text = g.char
			sh.TextSize = 11.5
			sh.TextColor3 = Color3.fromHex("#1A0C06")
			sh.ZIndex = 8
			sh.Parent = vTextWrap

			local vt = Instance.new("TextLabel")
			vt.BackgroundTransparency = 1
			vt.Position = UDim2.fromOffset(math.round(g.x) - 2, 0)
			vt.Size = UDim2.fromOffset(math.ceil(g.width) + 4, 16)
			vt.FontFace = Theme.Fonts.ExtraBold
			vt.Text = g.char
			vt.TextSize = 11.5
			vt.TextColor3 = Color3.fromHex("#FEF08A")
			vt.ZIndex = 9
			vt.Parent = vTextWrap
		end
	end

	local dR = Instance.new("Frame")
	dR.BorderSizePixel = 0
	dR.BackgroundColor3 = Color3.fromHex("#FDE047")
	dR.Size = UDim2.fromOffset(4, 4)
	dR.LayoutOrder = 3
	dR.Parent = badgeRow

	makeRule("RightRule", 3, true)

	local self = {
		root = root,
		reducedMotion = false,
		_tick = 0,
		_tickAccum = 0,
		_floatAccum = 0,
		_glintAccum = 0,
	}

	local function applyTick(tk: number)
		local c1 = Color3.fromHex(if tk % 4 == 0 then "#FEF08A" else "#E2EEFF")
		local c2 = Color3.fromHex(if tk % 5 == 2 then "#7DD3FC" else "#E2EEFF")
		local c3 = Color3.fromHex(if tk % 6 == 3 then "#FEF08A" else "#C8DDF8")
		local ag = Color3.fromHex(if tk % 8 < 2 then "#FEF9C3" else "#FACC15")
		for _, f in ipairs(w1List) do
			f.BackgroundColor3 = c1
		end
		for _, f in ipairs(w2List) do
			f.BackgroundColor3 = c2
		end
		for _, f in ipairs(w3List) do
			f.BackgroundColor3 = c3
		end
		for _, f in ipairs(arrowGlowParts) do
			f.BackgroundColor3 = ag
		end
	end

	function self.setCompact(isCompact: boolean, maxWidth: number?)
		local s = 1.0
		if isCompact then
			local capW = maxWidth or 386
			s = math.min(0.85, capW / 454)
		end
		compactScale.Scale = s
		root.Size = UDim2.fromOffset(math.round(454 * s), math.round(200 * s))
	end

	function self.setReducedMotion(reduced: boolean)
		self.reducedMotion = reduced
		if reduced then
			self._tick = 0
			applyTick(0)
			floatRoot.Position = UDim2.fromOffset(0, 0)
			glintBar.Visible = false
		end
	end

	local conn = RunService.RenderStepped:Connect(function(dt)
		if self.reducedMotion then
			return
		end
		self._tickAccum += dt
		if self._tickAccum >= 0.38 then
			self._tickAccum %= 0.38
			self._tick = (self._tick + 1) % 16
			applyTick(self._tick)
		end

		self._floatAccum = (self._floatAccum + dt) % 3.2
		floatRoot.Position = UDim2.fromOffset(0, if self._floatAccum >= 1.6 then -2 else 0)

		self._glintAccum = (self._glintAccum + dt) % 4.6
		local frac = self._glintAccum / 4.6
		if frac >= 0.72 then
			local p = math.floor(((frac - 0.72) / 0.28) * 14) / 14
			glintBar.Visible = true
			glintBar.Position = UDim2.fromOffset(math.round(-60 + 574 * p), -8)
		else
			glintBar.Visible = false
		end
	end)

	function self.destroy()
		conn:Disconnect()
		root:Destroy()
	end

	return self
end

return CorporateLogo
