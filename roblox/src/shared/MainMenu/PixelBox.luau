--!strict
-- Bulletproof stepped-corner notched pixel-art frame for Roblox UI matching PixelBox.tsx.

export type PixelBoxPalette = {
	ink: Color3?,
	rimTop: Color3,
	rimMid: Color3,
	rimBot: Color3,
	bodyTop: Color3,
	bodyMid: Color3,
	bodyBot: Color3,
	glowColor: Color3?,
	glowAlpha: number?,
	dropShadowOffset: number?,
}

local PixelBox = {}

local function makeRect(parent: Instance, name: string, z: number): Frame
	local f = Instance.new("Frame")
	f.Name = name
	f.BorderSizePixel = 0
	f.BackgroundColor3 = Color3.new(1, 1, 1)
	f.ZIndex = z
	f.Parent = parent
	return f
end

local function makeGradient(parent: Frame): UIGradient
	local g = Instance.new("UIGradient")
	g.Rotation = 90
	g.Parent = parent
	return g
end

local function applySteppedRects(container: Frame, s: number, s2: number, color: Color3, trans: number)
	local a = makeRect(container, "V", container.ZIndex)
	a.Position = UDim2.fromOffset(s2, 0)
	a.Size = UDim2.new(1, -s2 * 2, 1, 0)
	a.BackgroundColor3 = color
	a.BackgroundTransparency = trans

	local b = makeRect(container, "M", container.ZIndex)
	b.Position = UDim2.fromOffset(s, s)
	b.Size = UDim2.new(1, -s * 2, 1, -s * 2)
	b.BackgroundColor3 = color
	b.BackgroundTransparency = trans

	local c = makeRect(container, "H", container.ZIndex)
	c.Position = UDim2.fromOffset(0, s2)
	c.Size = UDim2.new(1, 0, 1, -s2 * 2)
	c.BackgroundColor3 = color
	c.BackgroundTransparency = trans
	return { a, b, c }
end

function PixelBox.create(parent: Instance, stepSize: number?, palette: PixelBoxPalette)
	local s = stepSize or 3
	local s2 = s * 2

	local root = Instance.new("Frame")
	root.Name = "PixelBox"
	root.BackgroundTransparency = 1
	root.BorderSizePixel = 0
	root.Size = UDim2.fromScale(1, 1)
	root.Parent = parent

	-- Optional outer glow halo
	local glowFrame = makeRect(root, "Glow", 1)
	glowFrame.Position = UDim2.fromOffset(0, 0)
	glowFrame.Size = UDim2.fromScale(1, 1)
	glowFrame.BackgroundTransparency = 1
	glowFrame.Visible = false
	local glowStroke = Instance.new("UIStroke")
	glowStroke.Thickness = 3
	glowStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	glowStroke.Parent = glowFrame

	-- Drop shadow layer
	local shadowHolder = Instance.new("Frame")
	shadowHolder.Name = "DropShadow"
	shadowHolder.BackgroundTransparency = 1
	shadowHolder.BorderSizePixel = 0
	shadowHolder.Size = UDim2.fromScale(1, 1)
	shadowHolder.ZIndex = 2
	shadowHolder.Parent = root
	local shadowRects = applySteppedRects(shadowHolder, s, s2, Color3.fromHex("#05040C"), 0.15)

	-- Outer dark pixel ink outline
	local inkHolder = Instance.new("Frame")
	inkHolder.Name = "InkOutline"
	inkHolder.BackgroundTransparency = 1
	inkHolder.BorderSizePixel = 0
	inkHolder.Size = UDim2.fromScale(1, 1)
	inkHolder.ZIndex = 3
	inkHolder.Parent = root
	local inkRects = applySteppedRects(inkHolder, s, s2, palette.ink or Color3.fromHex("#0B0A14"), 0)

	-- Stepped metallic/golden rim
	local rimV = makeRect(root, "RimV", 4)
	rimV.Position = UDim2.fromOffset(s2, s)
	rimV.Size = UDim2.new(1, -s2 * 2, 1, -s * 2)
	local rimVGrad = makeGradient(rimV)

	local rimH = makeRect(root, "RimH", 4)
	rimH.Position = UDim2.fromOffset(s, s2)
	rimH.Size = UDim2.new(1, -s * 2, 1, -s2 * 2)
	local rimHGrad = makeGradient(rimH)

	-- Inner pixel body fill & clipped content
	local content = makeRect(root, "Body", 5)
	content.Position = UDim2.fromOffset(s2, s2)
	content.Size = UDim2.new(1, -s2 * 2, 1, -s2 * 2)
	content.ClipsDescendants = true
	local bodyGrad = makeGradient(content)

	-- 4 tiny inner stepped corner pixels
	local cTL = makeRect(content, "CornerTL", 20)
	cTL.Position = UDim2.fromOffset(0, 0)
	cTL.Size = UDim2.fromOffset(s, s)

	local cTR = makeRect(content, "CornerTR", 20)
	cTR.AnchorPoint = Vector2.new(1, 0)
	cTR.Position = UDim2.fromScale(1, 0)
	cTR.Size = UDim2.fromOffset(s, s)

	local cBL = makeRect(content, "CornerBL", 20)
	cBL.AnchorPoint = Vector2.new(0, 1)
	cBL.Position = UDim2.fromScale(0, 1)
	cBL.Size = UDim2.fromOffset(s, s)

	local cBR = makeRect(content, "CornerBR", 20)
	cBR.AnchorPoint = Vector2.new(1, 1)
	cBR.Position = UDim2.fromScale(1, 1)
	cBR.Size = UDim2.fromOffset(s, s)

	local self = {
		root = root,
		content = content,
	}

	function self.setPalette(p: PixelBoxPalette)
		local inkCol = p.ink or Color3.fromHex("#0B0A14")
		for _, r in ipairs(inkRects) do
			r.BackgroundColor3 = inkCol
		end

		local rimSeq = ColorSequence.new({
			ColorSequenceKeypoint.new(0, p.rimTop),
			ColorSequenceKeypoint.new(0.5, p.rimMid),
			ColorSequenceKeypoint.new(1, p.rimBot),
		})
		rimVGrad.Color = rimSeq
		rimHGrad.Color = rimSeq

		bodyGrad.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, p.bodyTop),
			ColorSequenceKeypoint.new(0.5, p.bodyMid),
			ColorSequenceKeypoint.new(1, p.bodyBot),
		})

		cTL.BackgroundColor3 = p.rimTop
		cTR.BackgroundColor3 = p.rimTop
		cBL.BackgroundColor3 = p.rimBot
		cBR.BackgroundColor3 = p.rimBot

		local off = p.dropShadowOffset
		if off ~= nil then
			shadowHolder.Visible = off > 0
			shadowHolder.Position = UDim2.fromOffset(0, off)
			for _, r in ipairs(shadowRects) do
				r.BackgroundTransparency = 0.15
			end
		end

		if p.glowColor and p.glowAlpha and p.glowAlpha > 0 then
			glowFrame.Visible = true
			glowStroke.Color = p.glowColor
			glowStroke.Transparency = 1 - p.glowAlpha
		else
			glowFrame.Visible = false
		end
	end

	self.setPalette(palette)
	return self
end

return PixelBox
