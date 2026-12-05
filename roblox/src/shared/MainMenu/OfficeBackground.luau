--!strict
-- Handcrafted 640x360 modern HD pixel-art executive office rendered natively
-- with crisp integer-aligned Frame primitives, parallax skyline, and animated props.

local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local BASE_W = 640
local BASE_H = 360
local WIN_LEFT = 176
local WIN_W = BASE_W - WIN_LEFT
local HORIZON_Y = 224

local OfficeBackground = {}

local function hash2d(x: number, y: number, seedVal: number): number
	local n = bit32.band(x * 374761393 + y * 668265263 + seedVal * 1442695041, 0xFFFFFFFF)
	n = bit32.bxor(n, bit32.rshift(n, 13))
	n = bit32.band(n * 1274126177, 0xFFFFFFFF)
	n = bit32.bxor(n, bit32.rshift(n, 16))
	return n / 4294967295
end

local function makePx(parent: Instance, x: number, y: number, w: number, h: number, color: Color3, alpha: number?, z: number?): Frame
	local f = Instance.new("Frame")
	f.BorderSizePixel = 0
	f.BackgroundColor3 = color
	f.BackgroundTransparency = if alpha ~= nil then (1 - alpha) else 0
	f.Position = UDim2.fromOffset(math.round(x), math.round(y))
	f.Size = UDim2.fromOffset(math.max(1, math.round(w)), math.max(1, math.round(h)))
	if z then
		f.ZIndex = z
	end
	f.Parent = parent
	return f
end

local function makeCircle(parent: Instance, cx: number, cy: number, r: number, color: Color3, alpha: number?, z: number?): { Frame }
	local list = {}
	local r2 = r * r
	for dy = -r, r do
		local dxMax = math.floor(math.sqrt(math.max(0, r2 - dy * dy)))
		table.insert(list, makePx(parent, cx - dxMax, cy + dy, dxMax * 2 + 1, 1, color, alpha, z))
	end
	return list
end

local function makeLine(parent: Instance, x0: number, y0: number, x1: number, y1: number, color: Color3, thickness: number?, alpha: number?)
	local t = thickness or 1
	local steps = math.max(math.abs(x1 - x0), math.abs(y1 - y0), 1)
	for i = 0, steps do
		local frac = i / steps
		local x = math.round(x0 + (x1 - x0) * frac)
		local y = math.round(y0 + (y1 - y0) * frac)
		makePx(parent, x, y, t, t, color, alpha)
	end
end

local function buildSkyLayer(parent: Frame)
	local winClip = Instance.new("Frame")
	winClip.Name = "PanoramicWindowClip"
	winClip.BackgroundTransparency = 1
	winClip.BorderSizePixel = 0
	winClip.ClipsDescendants = true
	winClip.Position = UDim2.fromOffset(WIN_LEFT, 16)
	winClip.Size = UDim2.fromOffset(WIN_W, HORIZON_Y - 16 + 8)
	winClip.ZIndex = 1
	winClip.Parent = parent

	-- Sunset sky bands with pixel-stepped dithered transitions
	local bands = {
		{ y = 16, col = Color3.fromHex("#171E52") },
		{ y = 44, col = Color3.fromHex("#24296B") },
		{ y = 74, col = Color3.fromHex("#3F327C") },
		{ y = 102, col = Color3.fromHex("#6E3C8B") },
		{ y = 128, col = Color3.fromHex("#B04D84") },
		{ y = 150, col = Color3.fromHex("#E26F72") },
		{ y = 170, col = Color3.fromHex("#F69A5E") },
		{ y = 190, col = Color3.fromHex("#FDCF74") },
		{ y = 210, col = Color3.fromHex("#FFE79E") },
	}
	for i = 1, #bands - 1 do
		local y0 = bands[i].y - 16
		local y1 = bands[i + 1].y - 16
		local span = y1 - y0
		makePx(winClip, 0, y0, WIN_W, span, bands[i].col)
		local ditherH = math.min(10, span)
		for dy = 0, ditherH - 1 do
			local frac = (dy + 1) / (ditherH + 1)
			local ry = y1 - ditherH + dy
			if dy % 2 == 0 then
				makePx(winClip, 0, ry, WIN_W, 1, bands[i + 1].col, frac * 0.78)
			else
				makePx(winClip, 1, ry, WIN_W - 1, 1, bands[i + 1].col, frac * 0.42)
			end
		end
	end
	makePx(winClip, 0, 210 - 16, WIN_W, 22, Color3.fromHex("#FFE69A"))

	-- Stars (static positions, animated twinkle)
	local stars = {}
	for s = 0, 25 do
		local sx = 10 + math.floor(hash2d(s, 3, 91) * (WIN_W - 20))
		local sy = 4 + math.floor(hash2d(s, 9, 47) * 58)
		local col = if s % 3 == 0 then Color3.fromHex("#E2EEFF") else Color3.fromHex("#93A8E8")
		table.insert(stars, { f = makePx(winClip, sx, sy, 1, 1, col, 1, 2), idx = s })
	end

	-- Sun parallax group (0.4x skyShiftX)
	local sunGroup = Instance.new("Frame")
	sunGroup.Name = "SunGroup"
	sunGroup.BackgroundTransparency = 1
	sunGroup.BorderSizePixel = 0
	sunGroup.Size = UDim2.fromOffset(WIN_W, HORIZON_Y - 16)
	sunGroup.ZIndex = 3
	sunGroup.Parent = winClip
	local sunX = 404 - WIN_LEFT
	local sunY = 160 - 16
	makeCircle(sunGroup, sunX, sunY, 26, Color3.fromRGB(255, 218, 128), 0.16)
	makeCircle(sunGroup, sunX, sunY, 18, Color3.fromRGB(255, 232, 156), 0.28)
	makeCircle(sunGroup, sunX, sunY, 11, Color3.fromHex("#FDE68A"))
	makeCircle(sunGroup, sunX, sunY, 8, Color3.fromHex("#FFF8D6"))
	makeCircle(sunGroup, sunX, sunY, 5, Color3.new(1, 1, 1))

	-- Parallax container for clouds, jetliner, far towers, mid towers
	local skyParallax = Instance.new("Frame")
	skyParallax.Name = "SkyParallax"
	skyParallax.BackgroundTransparency = 1
	skyParallax.BorderSizePixel = 0
	skyParallax.Size = UDim2.fromOffset(WIN_W, HORIZON_Y - 16)
	skyParallax.ZIndex = 4
	skyParallax.Parent = winClip

	-- Clouds
	local cloudSpecs = {
		{ base = 190, speed = 0.45, mod = 460, off = -50, y = 118 - 16, w = 68, h = 14, hi = "#F5A58E", mid = "#C35A84", low = "#693B7E" },
		{ base = 310, speed = 0.32, mod = 460, off = -70, y = 134 - 16, w = 84, h = 15, hi = "#FFCC8E", mid = "#DF7585", low = "#7B4284" },
		{ base = 480, speed = 0.40, mod = 460, off = -80, y = 102 - 16, w = 72, h = 13, hi = "#EA978E", mid = "#A84E84", low = "#55337A" },
		{ base = 540, speed = 0.28, mod = 440, off = -60, y = 68 - 16, w = 60, h = 11, hi = "#A5639B", mid = "#673B85", low = "#3B2C70" },
	}
	local clouds = {}
	for _, cs in ipairs(cloudSpecs) do
		local cHolder = Instance.new("Frame")
		cHolder.BackgroundTransparency = 1
		cHolder.BorderSizePixel = 0
		cHolder.Position = UDim2.fromOffset(cs.base - WIN_LEFT, cs.y)
		cHolder.Size = UDim2.fromOffset(cs.w + 20, cs.h + 4)
		cHolder.ZIndex = 4
		cHolder.Parent = skyParallax

		local hi, mid, low = Color3.fromHex(cs.hi), Color3.fromHex(cs.mid), Color3.fromHex(cs.low)
		local w, h = cs.w, cs.h
		makePx(cHolder, 0, math.floor(h * 0.48), w, math.ceil(h * 0.52), low)
		makePx(cHolder, 5, math.floor(h * 0.25), w - 10, math.ceil(h * 0.56), mid)
		makePx(cHolder, math.floor(w * 0.14), 0, math.floor(w * 0.34), math.ceil(h * 0.5), hi)
		makePx(cHolder, math.floor(w * 0.44), -2, math.floor(w * 0.26), math.ceil(h * 0.55), hi)
		makePx(cHolder, math.floor(w * 0.65), 2, math.floor(w * 0.22), math.ceil(h * 0.42), mid)
		makePx(cHolder, math.floor(w * 0.18), 0, math.floor(w * 0.26), 1, Color3.fromHex("#FFE8B0"))
		makePx(cHolder, -10, h - 3, 14, 2, low)
		makePx(cHolder, w - 4, h - 4, 16, 2, low)
		table.insert(clouds, { frame = cHolder, spec = cs })
	end

	-- Commercial Jetliner + Vapor Contrail
	local planeHolder = Instance.new("Frame")
	planeHolder.Name = "Jetliner"
	planeHolder.BackgroundTransparency = 1
	planeHolder.BorderSizePixel = 0
	planeHolder.Position = UDim2.fromOffset(520 - WIN_LEFT, 122 - 16)
	planeHolder.Size = UDim2.fromOffset(70, 12)
	planeHolder.ZIndex = 5
	planeHolder.Parent = skyParallax
	for c = 1, 26 do
		local cx = 14 + c * 2
		local cy = 2 - math.floor(c * 0.18)
		local alpha = math.max(0.05, 0.46 - c * 0.017)
		makePx(planeHolder, cx, cy, 3, if c > 12 then 2 else 1, Color3.fromRGB(255, 224, 210), alpha)
	end
	makePx(planeHolder, 1, 2, 14, 2, Color3.fromHex("#E8EEF8"))
	makePx(planeHolder, 3, 1, 10, 1, Color3.new(1, 1, 1))
	makePx(planeHolder, 0, 2, 2, 1, Color3.fromHex("#CBD5E1"))
	makePx(planeHolder, 2, 1, 2, 1, Color3.fromHex("#334155"))
	makePx(planeHolder, 5, 3, 7, 1, Color3.fromHex("#64748B"))
	makePx(planeHolder, 6, 4, 5, 2, Color3.fromHex("#94A3B8"))
	makePx(planeHolder, 12, -1, 3, 3, Color3.fromHex("#E2E8F0"))
	makePx(planeHolder, 13, -1, 2, 2, Color3.fromHex("#EF4444"))
	local planeStrobe = makePx(planeHolder, 8, 5, 1, 1, Color3.fromHex("#FF5C7A"))

	-- Far Atmospheric City Skyline
	local farTowers = {
		{ 184, 158, 18, 66 }, { 222, 146, 20, 78 }, { 268, 154, 22, 70 },
		{ 312, 144, 18, 80 }, { 356, 162, 24, 62 }, { 428, 156, 20, 68 },
		{ 468, 142, 22, 82 }, { 518, 154, 20, 70 }, { 572, 148, 24, 76 },
		{ 612, 160, 22, 64 },
	}
	local farBody, farRim, farWin = Color3.fromHex("#4C336E"), Color3.fromHex("#BC6F8B"), Color3.fromHex("#E2987C")
	for _, ft in ipairs(farTowers) do
		local fx, fy, fw, fh = ft[1] - WIN_LEFT, ft[2] - 16, ft[3], ft[4]
		makePx(skyParallax, fx, fy, fw, fh, farBody, 1, 6)
		makePx(skyParallax, fx, fy, fw, 1, farRim, 1, 6)
		for wy = ft[2] + 5, HORIZON_Y - 5, 6 do
			for wx = 3, fw - 4, 4 do
				if hash2d(wx + ft[1], wy, 19) > 0.52 then
					makePx(skyParallax, fx + wx, wy - 16, 2, 2, farWin, 1, 6)
				end
			end
		end
	end

	-- Midground Illuminated Skyscrapers
	local midTowers = {
		{ x = 192, y = 130, w = 26, h = 94, body = "#242352", shade = "#151536", rim = "#D97B7C", crownGlow = true, seed = 11 },
		{ x = 228, y = 154, w = 22, h = 70, body = "#2C2657", shade = "#19163A", rim = "#E58A72", seed = 23 },
		{ x = 256, y = 144, w = 20, h = 80, body = "#262354", shade = "#151436", rim = "#EB9272", seed = 37 },
		{ x = 292, y = 132, w = 24, h = 92, body = "#22214F", shade = "#131333", rim = "#F29D70", spire = true, beacon = true, seed = 47 },
		{ x = 322, y = 158, w = 26, h = 66, body = "#31295C", shade = "#1B173D", rim = "#F5AA78", seed = 59 },
		{ x = 356, y = 164, w = 22, h = 60, body = "#2E2759", shade = "#19163A", rim = "#F7B47C", seed = 71 },
		{ x = 428, y = 150, w = 24, h = 74, body = "#242352", shade = "#141434", rim = "#F7B47C", crownGlow = true, seed = 83 },
		{ x = 458, y = 162, w = 20, h = 62, body = "#2F2859", shade = "#1A163B", rim = "#EB9272", seed = 97 },
		{ x = 484, y = 136, w = 26, h = 88, body = "#222250", shade = "#131334", rim = "#F29E70", spire = true, beacon = true, seed = 109 },
		{ x = 518, y = 148, w = 24, h = 76, body = "#292556", shade = "#161538", rim = "#E68C72", seed = 127 },
		{ x = 552, y = 158, w = 22, h = 66, body = "#2D2757", shade = "#181539", rim = "#DC8074", seed = 139 },
		{ x = 582, y = 144, w = 26, h = 80, body = "#23214F", shade = "#141333", rim = "#D97B7C", crownGlow = true, seed = 151 },
		{ x = 614, y = 156, w = 24, h = 68, body = "#282454", shade = "#161436", rim = "#CF7378", seed = 163 },
	}
	local beacons = {}
	local twinkleWindows = {}
	local cCyan, cGold, cAmber = Color3.fromHex("#8CE3FF"), Color3.fromHex("#FFE07A"), Color3.fromHex("#F5A547")

	for _, mt in ipairs(midTowers) do
		local bx = mt.x - WIN_LEFT
		local my = mt.y - 16
		local body, shade, rim = Color3.fromHex(mt.body), Color3.fromHex(mt.shade), Color3.fromHex(mt.rim)
		makePx(skyParallax, bx, my, mt.w, mt.h, body, 1, 7)
		makePx(skyParallax, bx + mt.w - 5, my, 5, mt.h, shade, 1, 7)
		makePx(skyParallax, bx, my, 1, mt.h, rim, 1, 7)
		makePx(skyParallax, bx, my, mt.w - 4, 1, rim, 1, 7)

		if mt.spire then
			makePx(skyParallax, bx + 4, my - 6, mt.w - 8, 6, body, 1, 7)
			makePx(skyParallax, bx + 8, my - 12, mt.w - 16, 6, body, 1, 7)
			makePx(skyParallax, bx + math.floor(mt.w / 2), my - 22, 1, 10, Color3.fromHex("#5A4D85"), 1, 7)
			makePx(skyParallax, bx + 4, my - 6, 1, 6, rim, 1, 7)
		end
		if mt.crownGlow then
			makePx(skyParallax, bx + 3, my + 3, mt.w - 8, 4, Color3.fromHex("#FFE58F"), 1, 7)
			makePx(skyParallax, bx + 4, my + 4, mt.w - 10, 2, Color3.fromHex("#FFFBEB"), 1, 7)
		elseif mt.w >= 22 then
			-- Subtle rooftop mechanical penthouse silhouette
			makePx(skyParallax, bx + 5, my - 3, mt.w - 12, 3, shade, 1, 7)
			makePx(skyParallax, bx + 5, my - 3, 1, 3, rim, 0.7, 7)
		end
		if mt.beacon then
			local ax = bx + math.floor(mt.w / 2)
			local ay = if mt.spire then my - 23 else my - 11
			local core = makePx(skyParallax, ax, ay, 1, 1, Color3.fromHex("#FF4D6D"), 1, 8)
			local haloL = makePx(skyParallax, ax - 1, ay, 1, 1, Color3.fromRGB(255, 77, 109), 0.45, 8)
			local haloR = makePx(skyParallax, ax + 1, ay, 1, 1, Color3.fromRGB(255, 77, 109), 0.45, 8)
			table.insert(beacons, { core = core, haloL = haloL, haloR = haloR, seed = mt.seed })
		end

		local startY = if mt.crownGlow then mt.y + 10 else mt.y + 5
		for wy = startY, HORIZON_Y - 3, 5 do
			for wx = 3, mt.w - 7, 4 do
				local r = hash2d(wx, wy, mt.seed)
				if r > 0.32 then
					local wc = if r > 0.88 then cCyan elseif r > 0.58 then cGold else cAmber
					local wf = makePx(skyParallax, bx + wx, wy - 16, 2, 3, wc, 1, 7)
					if r > 0.86 then
						table.insert(twinkleWindows, { f = wf, wx = wx, wy = wy })
					end
				end
			end
		end
	end

	-- Window dust motes clipped strictly inside PanoramicWindowClip behind mullions and furniture
	local winMotesClip = Instance.new("Frame")
	winMotesClip.Name = "WindowDustMotes"
	winMotesClip.BackgroundTransparency = 1
	winMotesClip.BorderSizePixel = 0
	winMotesClip.ClipsDescendants = true
	winMotesClip.Position = UDim2.fromOffset(0, 0)
	winMotesClip.Size = UDim2.fromOffset(WIN_W, HORIZON_Y - 16)
	winMotesClip.ZIndex = 8
	winMotesClip.Parent = winClip

	local winMotes = {}
	for p = 0, 9 do
		local xSeed = 18 + math.floor(hash2d(p, 11, 73) * (WIN_W - 44))
		local ySeed = 16 + math.floor(hash2d(p, 29, 31) * (HORIZON_Y - 46))
		local col = if p % 2 == 0 then Color3.fromHex("#FFF6CF") else Color3.fromHex("#FDE68A")
		local mf = makePx(winMotesClip, xSeed, ySeed, 1, 1, col, 0.35, 8)
		table.insert(winMotes, { f = mf, x0 = xSeed, y0 = ySeed, idx = p })
	end

	return {
		sunGroup = sunGroup,
		skyParallax = skyParallax,
		winMotesClip = winMotesClip,
		winMotes = winMotes,
		stars = stars,
		clouds = clouds,
		planeHolder = planeHolder,
		planeStrobe = planeStrobe,
		beacons = beacons,
		twinkleWindows = twinkleWindows,
	}
end

local function buildWindowMullionsAndSill(parent: Frame)
	-- Diagonal glass reflections (subtle stepped streaks)
	local glassCol = Color3.fromRGB(255, 224, 240)
	for band = 0, 3 do
		local rx = 210 + band * 115
		for step = 0, 12 do
			local frac = step / 12
			local x = math.round(rx - frac * 58)
			local y = math.round(16 + frac * (HORIZON_Y - 16))
			makePx(parent, x, y, 26, 17, glassCol, 0.035, 9)
		end
	end

	local frameDark, frameMid, frameRim = Color3.fromHex("#110E20"), Color3.fromHex("#1E1A33"), Color3.fromHex("#5E405E")
	local mullionT = 5
	for _, hy in ipairs({ 16, 56, 100, 144, 188 }) do
		makePx(parent, WIN_LEFT, hy, WIN_W, mullionT, frameDark, 1, 10)
		makePx(parent, WIN_LEFT, hy + 1, WIN_W, 1, frameMid, 1, 10)
		makePx(parent, WIN_LEFT, hy + mullionT, WIN_W, 1, frameRim, 1, 10)
	end
	for vx = WIN_LEFT, BASE_W - 1, 42 do
		makePx(parent, vx, 16, mullionT, HORIZON_Y - 16, frameDark, 1, 10)
		makePx(parent, vx + 1, 16, 1, HORIZON_Y - 16, frameMid, 1, 10)
		makePx(parent, vx + mullionT, 16, 1, HORIZON_Y - 16, frameRim, 1, 10)
	end

	makePx(parent, WIN_LEFT, HORIZON_Y, WIN_W, 4, Color3.fromHex("#423557"), 1, 10)
	makePx(parent, WIN_LEFT, HORIZON_Y, WIN_W, 1, Color3.fromHex("#9E778B"), 1, 10)
	makePx(parent, WIN_LEFT, HORIZON_Y + 4, WIN_W, 6, Color3.fromHex("#151124"), 1, 10)
	makePx(parent, WIN_LEFT, HORIZON_Y + 10, WIN_W, 16, Color3.fromHex("#27203A"), 1, 10)
end

local function buildBookshelf(parent: Frame)
	local holder = Instance.new("Frame")
	holder.Name = "ExecutiveBookshelf"
	holder.BackgroundTransparency = 1
	holder.BorderSizePixel = 0
	holder.Size = UDim2.fromOffset(BASE_W, BASE_H)
	holder.ZIndex = 12
	holder.Parent = parent

	makePx(holder, 0, 16, 176, 344, Color3.fromHex("#241522"))
	for wx = 4, 173, 8 do
		makePx(holder, wx, 16, 2, 265, Color3.fromHex("#1B0F1A"))
		makePx(holder, wx + 2, 16, 1, 265, Color3.fromHex("#341E2B"))
	end
	makePx(holder, 172, 16, 5, 250, Color3.fromHex("#120C1C"))
	makePx(holder, 174, 16, 1, 250, Color3.fromHex("#4F3448"))

	local cabX, cabW, innerX, innerW = 12, 160, 24, 136
	makePx(holder, cabX - 2, 26, cabW + 4, 260, Color3.fromHex("#100810"))
	makePx(holder, innerX, 38, innerW, 240, Color3.fromHex("#1F111A"))

	makePx(holder, cabX - 2, 28, cabW + 4, 4, Color3.fromHex("#6E3629"))
	makePx(holder, cabX - 2, 28, cabW + 4, 1, Color3.fromHex("#C4774B"))
	makePx(holder, cabX, 32, cabW, 5, Color3.fromHex("#4A211F"))
	makePx(holder, cabX, 36, cabW, 2, Color3.fromHex("#130911"))

	makePx(holder, cabX, 37, 12, 246, Color3.fromHex("#4D2322"))
	makePx(holder, cabX + 2, 37, 3, 246, Color3.fromHex("#753B2C"))
	makePx(holder, cabX + 9, 37, 3, 246, Color3.fromHex("#261116"))
	makePx(holder, cabX + cabW - 12, 37, 12, 246, Color3.fromHex("#4D2322"))
	makePx(holder, cabX + cabW - 10, 37, 3, 246, Color3.fromHex("#753B2C"))
	makePx(holder, cabX + cabW - 3, 37, 3, 246, Color3.fromHex("#261116"))

	local spotlightsA = {}
	local spotlightsB = {}
	for _, cy in ipairs({ 38, 92, 140 }) do
		for _, cx in ipairs({ 47, 98, 143 }) do
			table.insert(spotlightsA, makePx(holder, cx - 18, cy + 2, 36, 44, Color3.fromRGB(255, 190, 96), 0.08))
			table.insert(spotlightsB, makePx(holder, cx - 11, cy + 2, 22, 30, Color3.fromRGB(255, 214, 128), 0.11))
			makePx(holder, cx - 6, cy, 12, 2, Color3.fromHex("#F59E0B"))
			makePx(holder, cx - 4, cy, 8, 2, Color3.fromHex("#FEF08A"))
			makePx(holder, cx - 2, cy, 4, 1, Color3.new(1, 1, 1))
		end
	end

	for _, rowTop in ipairs({ 38, 92 }) do
		makePx(holder, 70, rowTop, 3, 48, Color3.fromHex("#3B1B1D"))
		makePx(holder, 70, rowTop, 1, 48, Color3.fromHex("#6B362A"))
		makePx(holder, 124, rowTop, 3, 48, Color3.fromHex("#3B1B1D"))
		makePx(holder, 124, rowTop, 1, 48, Color3.fromHex("#6B362A"))
	end

	for _, sy in ipairs({ 86, 134, 182, 230 }) do
		makePx(holder, innerX, sy, innerW, 1, Color3.fromHex("#C47B4E"))
		makePx(holder, innerX, sy + 1, innerW, 3, Color3.fromHex("#6B3428"))
		makePx(holder, innerX, sy + 4, innerW, 2, Color3.fromHex("#2B1217"))
		makePx(holder, innerX, sy + 6, innerW, 3, Color3.fromRGB(10, 5, 14), 0.55)
	end

	local function drawBooks(startX: number, shelfY: number, specs: { any })
		local x = startX
		for _, bk in ipairs(specs) do
			local y = shelfY - bk.h
			makePx(holder, x, y, bk.w, bk.h, Color3.fromHex("#140A14"))
			makePx(holder, x + 1, y + 1, bk.w - 2, bk.h - 1, Color3.fromHex(bk.body))
			makePx(holder, x + 1, y + 1, 1, bk.h - 1, Color3.fromHex(bk.hi))
			if bk.band then
				local bc = Color3.fromHex(bk.band)
				makePx(holder, x + 1, y + 4, bk.w - 2, 1, bc)
				makePx(holder, x + 1, y + 6, bk.w - 2, 1, bc)
				makePx(holder, x + 1, shelfY - 5, bk.w - 2, 1, bc)
			end
			x += bk.w
		end
	end

	drawBooks(27, 86, {
		{ w = 7, h = 30, body = "#2B4275", hi = "#4A68A8", band = "#F5C451" },
		{ w = 6, h = 27, body = "#8C2F35", hi = "#BA4A4E", band = "#F5C451" },
		{ w = 7, h = 31, body = "#233661", hi = "#3E5B99", band = "#E5B454" },
		{ w = 6, h = 25, body = "#9C5E2D", hi = "#C78246", band = "#FCE18A" },
		{ w = 7, h = 29, body = "#2D524A", hi = "#4A7D70", band = "#F5C451" },
		{ w = 6, h = 26, body = "#3B2C5E", hi = "#5F4A8F", band = "#E5B454" },
	})

	-- Trophy
	local tx, ty = 98, 86
	makePx(holder, tx - 10, ty - 4, 20, 4, Color3.fromHex("#130B14"))
	makePx(holder, tx - 9, ty - 3, 18, 2, Color3.fromHex("#5C2C1A"))
	makePx(holder, tx - 7, ty - 5, 14, 2, Color3.fromHex("#D97706"))
	makePx(holder, tx - 6, ty - 5, 12, 1, Color3.fromHex("#FEF08A"))
	makePx(holder, tx - 3, ty - 11, 6, 6, Color3.fromHex("#B45309"))
	makePx(holder, tx - 2, ty - 11, 3, 6, Color3.fromHex("#FACC15"))
	makePx(holder, tx - 5, ty - 12, 10, 2, Color3.fromHex("#F59E0B"))
	makePx(holder, tx - 8, ty - 26, 16, 14, Color3.fromHex("#140C14"))
	makePx(holder, tx - 7, ty - 25, 14, 12, Color3.fromHex("#F59E0B"))
	makePx(holder, tx - 6, ty - 25, 6, 11, Color3.fromHex("#FDE047"))
	makePx(holder, tx - 5, ty - 24, 2, 8, Color3.fromHex("#FFFCE0"))
	makePx(holder, tx + 3, ty - 25, 4, 12, Color3.fromHex("#B45309"))
	makePx(holder, tx - 12, ty - 24, 4, 8, Color3.fromHex("#D97706"))
	makePx(holder, tx - 11, ty - 23, 3, 6, Color3.fromHex("#23131C"))
	makePx(holder, tx - 12, ty - 24, 2, 2, Color3.fromHex("#FDE047"))
	makePx(holder, tx + 8, ty - 24, 4, 8, Color3.fromHex("#B45309"))
	makePx(holder, tx + 8, ty - 23, 3, 6, Color3.fromHex("#23131C"))
	makePx(holder, tx + 10, ty - 24, 2, 2, Color3.fromHex("#F59E0B"))
	makePx(holder, tx, ty - 22, 1, 5, Color3.fromHex("#78350F"))
	makePx(holder, tx - 2, ty - 20, 5, 1, Color3.fromHex("#78350F"))
	local trophySp1 = makePx(holder, tx - 5, ty - 25, 1, 3, Color3.new(1, 1, 1))
	local trophySp2 = makePx(holder, tx - 6, ty - 24, 3, 1, Color3.new(1, 1, 1))

	-- Framed bar chart
	local fx, fy = 131, 56
	makePx(holder, fx, fy, 26, 30, Color3.fromHex("#120A14"))
	makePx(holder, fx + 1, fy + 1, 24, 28, Color3.fromHex("#C98A3A"))
	makePx(holder, fx + 1, fy + 1, 24, 1, Color3.fromHex("#FEF08A"))
	makePx(holder, fx + 3, fy + 3, 20, 24, Color3.fromHex("#181A33"))
	makePx(holder, fx + 5, fy + 21, 3, 4, Color3.fromHex("#F59E0B"))
	makePx(holder, fx + 9, fy + 18, 3, 7, Color3.fromHex("#FBBF24"))
	makePx(holder, fx + 13, fy + 14, 3, 11, Color3.fromHex("#FACC15"))
	makePx(holder, fx + 17, fy + 10, 3, 15, Color3.fromHex("#FDE047"))
	makePx(holder, fx + 17, fy + 10, 3, 1, Color3.new(1, 1, 1))
	makeLine(holder, fx + 6, fy + 17, fx + 18, fy + 7, Color3.fromHex("#FEF08A"), 1)
	makePx(holder, fx + 16, fy + 6, 4, 1, Color3.new(1, 1, 1))
	makePx(holder, fx + 19, fy + 6, 1, 4, Color3.new(1, 1, 1))

	drawBooks(27, 134, {
		{ w = 6, h = 27, body = "#8C2F35", hi = "#BA4A4E", band = "#F5C451" },
		{ w = 7, h = 30, body = "#253966", hi = "#4463A6", band = "#F5C451" },
		{ w = 6, h = 26, body = "#2D524A", hi = "#4A7D70", band = "#FCE18A" },
		{ w = 7, h = 29, body = "#9C5E2D", hi = "#C78246", band = "#FCE18A" },
		{ w = 6, h = 25, body = "#2B4275", hi = "#4A68A8", band = "#F5C451" },
		{ w = 6, h = 28, body = "#493166", hi = "#6F4E99", band = "#E5B454" },
	})

	-- Crystal award
	local cx, cy = 98, 134
	makePx(holder, cx - 8, cy - 4, 16, 4, Color3.fromHex("#130C18"))
	makePx(holder, cx - 7, cy - 3, 14, 2, Color3.fromHex("#64748B"))
	makePx(holder, cx - 6, cy - 3, 10, 1, Color3.fromHex("#E2E8F0"))
	for row = 0, 21 do
		local halfW = if row < 7 then math.max(1, math.round((row / 7) * 6)) else 6 - math.floor((row - 7) * 0.14)
		local y = cy - 26 + row
		makePx(holder, cx - halfW - 1, y, halfW * 2 + 2, 1, Color3.fromHex("#1A162D"))
		makePx(holder, cx - halfW, y, halfW, 1, Color3.fromHex(if row < 10 then "#E2F1FF" else "#94B8E0"))
		makePx(holder, cx, y, halfW, 1, Color3.fromHex(if row < 10 then "#7D9EC7" else "#4E6B94"))
	end
	makePx(holder, cx - 2, cy - 20, 2, 10, Color3.new(1, 1, 1))
	makePx(holder, cx - 1, cy - 23, 1, 3, Color3.new(1, 1, 1))
	local crysSp1 = makePx(holder, cx - 2, cy - 20, 1, 3, Color3.new(1, 1, 1))
	local crysSp2 = makePx(holder, cx - 3, cy - 19, 3, 1, Color3.new(1, 1, 1))

	-- Shelf globe
	local gx, gy = 144, 117
	makePx(holder, gx - 6, 131, 12, 3, Color3.fromHex("#140C14"))
	makePx(holder, gx - 5, 131, 10, 2, Color3.fromHex("#D97706"))
	makePx(holder, gx - 3, 131, 6, 1, Color3.fromHex("#FEF08A"))
	makePx(holder, gx - 1, 127, 2, 4, Color3.fromHex("#F59E0B"))
	makeCircle(holder, gx, gy, 10, Color3.fromHex("#140D1C"))
	makeCircle(holder, gx, gy, 9, Color3.fromHex("#F59E0B"))
	makeCircle(holder, gx, gy, 8, Color3.fromHex("#1D4ED8"))
	makeCircle(holder, gx - 1, gy - 1, 6, Color3.fromHex("#2563EB"))
	makePx(holder, gx - 5, gy - 4, 4, 3, Color3.fromHex("#FBBF24"))
	makePx(holder, gx - 3, gy, 3, 4, Color3.fromHex("#D97706"))
	makePx(holder, gx + 1, gy - 3, 5, 4, Color3.fromHex("#F59E0B"))
	makePx(holder, gx + 2, gy + 2, 3, 3, Color3.fromHex("#D97706"))
	makePx(holder, gx - 5, gy - 5, 2, 2, Color3.fromHex("#DBEAFE"))

	-- Shelf plant
	makePx(holder, 117, 126, 9, 8, Color3.fromHex("#140C16"))
	makePx(holder, 118, 127, 7, 6, Color3.fromHex("#9A5B3C"))
	makePx(holder, 118, 127, 3, 6, Color3.fromHex("#C47B54"))
	makePx(holder, 119, 114, 5, 13, Color3.fromHex("#1B5E32"))
	makePx(holder, 115, 116, 5, 9, Color3.fromHex("#2D8A47"))
	makePx(holder, 123, 117, 5, 8, Color3.fromHex("#2D8A47"))
	makePx(holder, 120, 110, 3, 9, Color3.fromHex("#62B84F"))
	makePx(holder, 117, 114, 2, 5, Color3.fromHex("#8CE063"))
	makePx(holder, 124, 115, 2, 4, Color3.fromHex("#8CE063"))

	drawBooks(126, 182, {
		{ w = 7, h = 28, body = "#253966", hi = "#4463A6", band = "#F5C451" },
		{ w = 6, h = 25, body = "#8C2F35", hi = "#BA4A4E", band = "#F5C451" },
		{ w = 7, h = 30, body = "#2D524A", hi = "#4A7D70", band = "#FCE18A" },
		{ w = 6, h = 27, body = "#9C5E2D", hi = "#C78246", band = "#FCE18A" },
		{ w = 6, h = 24, body = "#3B2C5E", hi = "#5F4A8F", band = "#E5B454" },
	})

	makePx(holder, innerX, 236, innerW, 44, Color3.fromHex("#2A141B"))
	makePx(holder, cabX - 2, 278, cabW + 4, 8, Color3.fromHex("#421E1F"))
	makePx(holder, cabX - 2, 278, cabW + 4, 1, Color3.fromHex("#9E5A3E"))
	makePx(holder, cabX - 2, 285, cabW + 4, 2, Color3.fromHex("#0E0710"))

	-- Trailing ivy container (sways)
	local ivyGroup = Instance.new("Frame")
	ivyGroup.Name = "IvyGroup"
	ivyGroup.BackgroundTransparency = 1
	ivyGroup.BorderSizePixel = 0
	ivyGroup.Size = UDim2.fromOffset(176, 120)
	ivyGroup.ZIndex = 13
	ivyGroup.Parent = holder
	local function addLeaf(lx: number, ly: number, r: number, bright: boolean)
		makeCircle(ivyGroup, lx, ly, r + 1, Color3.fromHex("#10261A"))
		makeCircle(ivyGroup, lx, ly, r, Color3.fromHex(if bright then "#3F8F3D" else "#256332"))
		makePx(ivyGroup, lx - math.floor(r * 0.4), ly - math.floor(r * 0.4), math.max(2, r), math.max(1, math.floor(r * 0.6)), Color3.fromHex(if bright then "#8AD95B" else "#5BB048"))
	end
	for _, c in ipairs({ { 32, 24, 8, false }, { 46, 18, 9, true }, { 62, 22, 8, false }, { 76, 17, 8, true }, { 92, 23, 7, false }, { 108, 25, 7, true }, { 120, 30, 5, false } }) do
		addLeaf(c[1], c[2], c[3], c[4])
	end
	for _, v in ipairs({ { 24, 36, 5, true }, { 28, 46, 4, false }, { 23, 56, 5, true }, { 27, 68, 4, false }, { 24, 80, 4, true }, { 26, 92, 3, false }, { 122, 40, 4, true }, { 124, 50, 3, false } }) do
		addLeaf(v[1], v[2], v[3], v[4])
	end

	return {
		spotlightsA = spotlightsA,
		spotlightsB = spotlightsB,
		trophySp1 = trophySp1,
		trophySp2 = trophySp2,
		crysSp1 = crysSp1,
		crysSp2 = crysSp2,
		ivyGroup = ivyGroup,
	}
end

local function buildCeilingFixtures(parent: Frame)
	makePx(parent, 0, 0, BASE_W, 14, Color3.fromHex("#151024"), 1, 14)
	makePx(parent, 0, 12, BASE_W, 2, Color3.fromHex("#2B2040"), 1, 14)
	makePx(parent, WIN_LEFT, 13, WIN_W, 1, Color3.fromHex("#4C365A"), 1, 14)
	makePx(parent, 0, 14, BASE_W, 2, Color3.fromHex("#0D0A18"), 1, 14)

	local glowBands = {}
	for _, cx in ipairs({ 180, 506 }) do
		for ring = 4, 1, -1 do
			local frac = ring / 4
			local rx = math.round(38 * frac)
			local ry = math.round(18 * frac)
			local baseAlpha = (1 - frac) * 0.14
			local f = makePx(parent, cx - rx, 16, rx * 2, ry, Color3.fromRGB(255, 200, 105), baseAlpha, 14)
			table.insert(glowBands, { f = f, baseAlpha = baseAlpha })
		end

		local topHW, botHW, height = 24, 19, 16
		for row = 0, height - 1 do
			local frac = row / (height - 1)
			local hw = math.round(topHW - frac * (topHW - botHW))
			local x, w = cx - hw, hw * 2
			makePx(parent, x - 1, row, w + 2, 1, Color3.fromHex("#0E0A16"), 1, 15)
			if row < 11 then
				local bc = Color3.fromHex(if row < 3 then "#5E3836" elseif row < 8 then "#4A2B2C" else "#382024")
				makePx(parent, x, row, w, 1, bc, 1, 15)
				makePx(parent, x, row, 3, 1, Color3.fromHex("#8C5647"), 1, 15)
				makePx(parent, x + w - 3, row, 3, 1, Color3.fromHex("#261419"), 1, 15)
				if row == 1 then
					makePx(parent, x + 3, row, w - 6, 1, Color3.fromHex("#7A4940"), 1, 15)
				end
			elseif row == 11 then
				makePx(parent, x, row, w, 1, Color3.fromHex("#9E5E2B"), 1, 15)
				makePx(parent, x + 2, row, w - 4, 1, Color3.fromHex("#E09F48"), 1, 15)
			else
				makePx(parent, x, row, w, 1, Color3.fromHex("#3B2224"), 1, 15)
				local pad = if row == 15 then 4 else 2
				local dw, dx = w - pad * 2, x + pad
				if row == 12 then
					makePx(parent, dx, row, dw, 1, Color3.fromHex("#F59E0B"), 1, 15)
				elseif row == 13 then
					makePx(parent, dx, row, dw, 1, Color3.fromHex("#FDE047"), 1, 15)
					makePx(parent, dx + 4, row, dw - 8, 1, Color3.fromHex("#FEF9C3"), 1, 15)
				elseif row == 14 then
					makePx(parent, dx, row, dw, 1, Color3.fromHex("#FEF08A"), 1, 15)
					makePx(parent, dx + 5, row, dw - 10, 1, Color3.new(1, 1, 1), 1, 15)
				else
					makePx(parent, dx, row, dw, 1, Color3.fromHex("#D97706"), 1, 15)
				end
			end
		end
	end
	return glowBands
end

local function buildPlant(parent: Frame, pxX: number, baseY: number, sc: number, z: number): Frame
	local potW = math.round(14 * sc)
	local potH = math.round(12 * sc)
	local potTopY = baseY - potH
	local halfPot = math.floor(potW / 2)
	makePx(parent, pxX - halfPot - 1, potTopY - 1, potW + 2, potH + 2, Color3.fromHex("#130D1C"), 1, z)
	makePx(parent, pxX - halfPot, potTopY, potW, potH, Color3.fromHex("#5C5475"), 1, z)
	makePx(parent, pxX - halfPot, potTopY, math.ceil(potW * 0.4), potH, Color3.fromHex("#887FA6"), 1, z)
	makePx(parent, pxX - halfPot - 1, potTopY - 1, potW + 2, 3, Color3.fromHex("#130D1C"), 1, z)
	makePx(parent, pxX - halfPot, potTopY, potW, 2, Color3.fromHex("#3B231E"), 1, z)

	local canopy = Instance.new("Frame")
	canopy.BackgroundTransparency = 1
	canopy.BorderSizePixel = 0
	canopy.Position = UDim2.fromOffset(0, 0)
	canopy.Size = UDim2.fromOffset(BASE_W, BASE_H)
	canopy.ZIndex = z
	canopy.Parent = parent

	local trunkH = math.round(18 * sc)
	makePx(canopy, pxX - 2, potTopY - trunkH, 4, trunkH + 1, Color3.fromHex("#120B14"))
	makePx(canopy, pxX - 1, potTopY - trunkH, 2, trunkH + 1, Color3.fromHex("#6E4230"))
	makePx(canopy, pxX - 1, potTopY - trunkH, 1, trunkH + 1, Color3.fromHex("#9C6549"))

	local fronds = {
		{ -10, -8, 5 }, { 10, -8, 5 }, { -8, -14, 6 }, { 8, -13, 6 },
		{ 0, -13, 6 }, { -5, -20, 7 }, { 5, -19, 7 }, { 0, -24, 7 },
	}
	for _, f in ipairs(fronds) do
		local fx = math.round(pxX + f[1] * sc)
		local fy = potTopY + math.round(f[2] * sc)
		local fr = math.max(2, math.round(f[3] * sc))
		makeCircle(canopy, fx, fy, fr + 1, Color3.fromHex("#10291B"))
		makeCircle(canopy, fx, fy, fr, Color3.fromHex(if f[2] < -18 then "#4EA844" else "#2A7039"))
		makePx(canopy, fx - 1, fy - math.floor(fr * 0.5), math.max(2, fr), 2, Color3.fromHex("#9BE864"))
	end
	return canopy
end

local function buildFloorLoungeChairAndDesk(parent: Frame)
	local floorTop = 248
	local floorBg = makePx(parent, 0, floorTop, BASE_W, BASE_H - floorTop, Color3.new(1, 1, 1), 1, 11)
	local fg = Instance.new("UIGradient")
	fg.Rotation = 90
	fg.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromHex("#44365C")),
		ColorSequenceKeypoint.new(0.5, Color3.fromHex("#594870")),
		ColorSequenceKeypoint.new(1, Color3.fromHex("#362D4D")),
	})
	fg.Parent = floorBg

	for _, ry in ipairs({ 254, 263, 274, 287, 303, 322, 344 }) do
		makePx(parent, 0, ry, BASE_W, 1, Color3.fromHex("#26203B"), 1, 11)
		makePx(parent, 0, ry + 1, BASE_W, 1, Color3.fromRGB(195, 175, 220), 0.12, 11)
	end
	local vpX, vpY = 336, 170
	for col = -9, 9 do
		local xBot = vpX + col * 58
		local xTop = vpX + math.round((xBot - vpX) * ((floorTop - vpY) / (BASE_H - vpY)))
		local lineHolder = Instance.new("Frame")
		lineHolder.BackgroundTransparency = 1
		lineHolder.Size = UDim2.fromOffset(BASE_W, BASE_H)
		lineHolder.ZIndex = 11
		lineHolder.Parent = parent
		makeLine(lineHolder, xTop, floorTop, xBot, BASE_H, Color3.fromRGB(34, 28, 54), 1, 0.65)
	end

	makePx(parent, 18, 286, 94, 42, Color3.fromRGB(248, 176, 128), 0.22, 11)
	makePx(parent, 36, 294, 58, 22, Color3.fromRGB(255, 214, 152), 0.24, 11)
	makePx(parent, 546, 258, 86, 48, Color3.fromRGB(248, 178, 118), 0.24, 11)
	makePx(parent, 566, 290, 68, 42, Color3.fromRGB(218, 158, 180), 0.18, 11)

	-- Braided Rug
	for dy = -11, 11 do
		local halfW = math.round(math.sqrt(math.max(0, 1 - (dy * dy) / 121)) * 54)
		local y = 264 + dy
		local col = Color3.fromHex(if dy > 8 then "#2A223D" elseif dy % 2 == 0 then "#6E6385" else "#584E6E")
		makePx(parent, 634 - halfW, y, halfW * 2, 1, col, 1, 12)
		if dy == -9 or dy == -7 then
			makePx(parent, 634 - halfW + 4, y, halfW * 2 - 8, 1, Color3.fromHex("#9E8EB0"), 1, 12)
		end
	end

	-- Lounge Plants behind sofa
	local plantA = buildPlant(parent, 534, 218, 0.82, 12)
	local plantB = buildPlant(parent, 632, 218, 0.9, 12)

	-- Charcoal Lounge Sofa
	makePx(parent, 542, 246, 98, 4, Color3.fromRGB(12, 8, 22), 0.65, 13)
	makePx(parent, 548, 241, 4, 7, Color3.fromHex("#1B1426"), 1, 13)
	makePx(parent, 549, 241, 1, 7, Color3.fromHex("#6B4845"), 1, 13)
	makePx(parent, 616, 241, 4, 7, Color3.fromHex("#1B1426"), 1, 13)
	makePx(parent, 540, 196, 100, 46, Color3.fromHex("#110D1C"), 1, 13)
	makePx(parent, 566, 194, 74, 28, Color3.fromHex("#110D1C"), 1, 13)
	makePx(parent, 568, 196, 34, 24, Color3.fromHex("#3F3A5C"), 1, 13)
	makePx(parent, 570, 196, 30, 3, Color3.fromHex("#6F6894"), 1, 13)
	makePx(parent, 568, 198, 2, 22, Color3.fromHex("#9E85A8"), 1, 13)
	makePx(parent, 604, 196, 36, 24, Color3.fromHex("#3A3554"), 1, 13)
	makePx(parent, 606, 196, 34, 3, Color3.fromHex("#6A638D"), 1, 13)
	makePx(parent, 584, 207, 2, 2, Color3.fromHex("#221E36"), 1, 13)
	makePx(parent, 620, 207, 2, 2, Color3.fromHex("#221E36"), 1, 13)
	makePx(parent, 542, 206, 22, 34, Color3.fromHex("#363252"), 1, 13)
	makePx(parent, 542, 206, 22, 3, Color3.fromHex("#726A99"), 1, 13)
	makePx(parent, 542, 208, 2, 32, Color3.fromHex("#B08596"), 1, 13)
	makePx(parent, 564, 219, 76, 13, Color3.fromHex("#4A446B"), 1, 13)
	makePx(parent, 566, 219, 34, 3, Color3.fromHex("#7F77A8"), 1, 13)
	makePx(parent, 602, 219, 38, 3, Color3.fromHex("#7971A1"), 1, 13)
	makePx(parent, 600, 220, 2, 11, Color3.fromHex("#26223B"), 1, 13)
	makePx(parent, 544, 232, 96, 9, Color3.fromHex("#2A2642"), 1, 13)
	makePx(parent, 544, 232, 96, 1, Color3.fromHex("#544E78"), 1, 13)
	-- Throw pillow on sofa (muted velvet taupe with warm sunset rim so focus stays on UI)
	makePx(parent, 596, 202, 20, 17, Color3.fromHex("#161124"), 1, 13)
	makePx(parent, 597, 203, 18, 15, Color3.fromHex("#59496B"), 1, 13)
	makePx(parent, 597, 203, 12, 11, Color3.fromHex("#736087"), 1, 13)
	makePx(parent, 597, 203, 2, 13, Color3.fromHex("#B88999"), 1, 13)
	makePx(parent, 608, 209, 6, 8, Color3.fromHex("#463856"), 1, 13)

	-- Floor Lantern + flicker glow (kept beneath sofa edge and rug trim)
	local lanternGlowA = makeCircle(parent, 629, 244, 20, Color3.fromRGB(255, 184, 72), 0.14, 12)
	local lanternGlowB = makeCircle(parent, 629, 242, 12, Color3.fromRGB(255, 220, 120), 0.22, 12)
	makePx(parent, 621, 216, 16, 34, Color3.fromHex("#140C14"), 1, 14)
	makePx(parent, 623, 220, 12, 26, Color3.fromHex("#F59E0B"), 1, 14)
	makePx(parent, 625, 221, 8, 24, Color3.fromHex("#FDE047"), 1, 14)
	makePx(parent, 627, 224, 4, 18, Color3.fromHex("#FFFCE6"), 1, 14)
	makePx(parent, 621, 216, 16, 4, Color3.fromHex("#2A1D29"), 1, 14)
	makePx(parent, 621, 246, 16, 4, Color3.fromHex("#2A1D29"), 1, 14)
	makePx(parent, 626, 220, 1, 26, Color3.fromHex("#2A1D29"), 1, 14)
	makePx(parent, 631, 220, 1, 26, Color3.fromHex("#2A1D29"), 1, 14)

	-- Left baseboard + plant
	makePx(parent, 0, 250, 16, 38, Color3.fromHex("#4F354C"), 1, 13)
	makePx(parent, 0, 250, 16, 2, Color3.fromHex("#8F6270"), 1, 13)
	local plantC = buildPlant(parent, 2, 286, 0.95, 14)

	-- CEO Executive Chair (centered x = 332)
	local chairH = Instance.new("Frame")
	chairH.Name = "CeoChair"
	chairH.BackgroundTransparency = 1
	chairH.Size = UDim2.fromOffset(BASE_W, BASE_H)
	chairH.ZIndex = 15
	chairH.Parent = parent
	local cx = 332
	makePx(chairH, cx - 46, 178, 92, 66, Color3.fromHex("#0E0A16"))
	makePx(chairH, cx - 40, 173, 80, 10, Color3.fromHex("#0E0A16"))
	makePx(chairH, cx - 32, 171, 64, 5, Color3.fromHex("#0E0A16"))
	makePx(chairH, cx - 38, 174, 76, 22, Color3.fromHex("#342636"))
	makePx(chairH, cx - 32, 173, 64, 4, Color3.fromHex("#5A4357"))
	makePx(chairH, cx - 30, 173, 60, 2, Color3.fromHex("#D99679"))
	makePx(chairH, cx - 38, 176, 3, 18, Color3.fromHex("#9E685C"))
	makePx(chairH, cx + 35, 176, 3, 18, Color3.fromHex("#8E5F5E"))
	makePx(chairH, cx - 24, 178, 48, 4, Color3.fromHex("#473649"))
	makePx(chairH, cx - 42, 196, 84, 3, Color3.fromHex("#130D1A"))
	makePx(chairH, cx - 31, 199, 62, 43, Color3.fromHex("#382A3A"))
	makePx(chairH, cx - 31, 199, 62, 3, Color3.fromHex("#523E52"))
	local tuftCol, tuftHi = Color3.fromHex("#1B1320"), Color3.fromHex("#5C465C")
	for offset = -36, 36, 18 do
		makeLine(chairH, cx + offset - 14, 201, cx + offset + 22, 239, tuftCol, 1)
		makeLine(chairH, cx + offset - 13, 201, cx + offset + 23, 239, tuftHi, 1)
		makeLine(chairH, cx + offset + 14, 201, cx + offset - 22, 239, tuftCol, 1)
	end
	makePx(chairH, cx - 45, 199, 13, 43, Color3.fromHex("#2B1F2E"))
	makePx(chairH, cx - 45, 199, 2, 41, Color3.fromHex("#9E6A5E"))
	makePx(chairH, cx - 41, 201, 4, 38, Color3.fromHex("#443347"))
	makePx(chairH, cx + 32, 199, 13, 43, Color3.fromHex("#271C2A"))
	makePx(chairH, cx + 43, 199, 2, 41, Color3.fromHex("#8A5C58"))
	makePx(chairH, cx + 34, 201, 4, 38, Color3.fromHex("#3E2E42"))
	for _, b in ipairs({ { cx - 18, 210 }, { cx, 210 }, { cx + 18, 210 }, { cx - 9, 222 }, { cx + 9, 222 }, { cx - 18, 233 }, { cx, 233 }, { cx + 18, 233 } }) do
		makePx(chairH, b[1] - 1, b[2] - 1, 3, 3, Color3.fromHex("#140D18"))
		makePx(chairH, b[1], b[2] - 2, 2, 1, Color3.fromHex("#755B73"))
	end
	makePx(chairH, cx - 52, 234, 12, 10, Color3.fromHex("#100B16"))
	makePx(chairH, cx - 50, 235, 9, 6, Color3.fromHex("#3B2C3E"))
	makePx(chairH, cx - 49, 235, 7, 2, Color3.fromHex("#73586E"))
	makePx(chairH, cx + 40, 234, 12, 10, Color3.fromHex("#100B16"))
	makePx(chairH, cx + 41, 235, 9, 6, Color3.fromHex("#3B2C3E"))
	makePx(chairH, cx + 42, 235, 7, 2, Color3.fromHex("#73586E"))

	-- Architectural Executive Mahogany Desk
	local deskH = Instance.new("Frame")
	deskH.Name = "ExecutiveDesk"
	deskH.BackgroundTransparency = 1
	deskH.Size = UDim2.fromOffset(BASE_W, BASE_H)
	deskH.ZIndex = 16
	deskH.Parent = parent

	local deskL, deskR = 112, 566
	local deskW = deskR - deskL
	makePx(deskH, deskL - 4, 349, deskW + 8, 6, Color3.fromRGB(9, 6, 18), 0.72)
	makePx(deskH, deskL, 256, deskW, 95, Color3.fromHex("#120911"))
	for row = 0, 19 do
		local frac = row / 19
		local xL = math.round(136 - frac * 24)
		local xR = math.round(542 + frac * 24)
		local y = 238 + row
		makePx(deskH, xL - 1, y, xR - xL + 2, 1, Color3.fromHex("#130A12"))
		if row == 0 then
			makePx(deskH, xL, y, xR - xL, 1, Color3.fromHex("#C47B56"))
		elseif row < 19 then
			local col = Color3.fromHex(if row < 6 then "#7D3B32" elseif row < 13 then "#692F2A" else "#572523")
			makePx(deskH, xL, y, xR - xL, 1, col)
		end
	end
	makePx(deskH, 142, 240, 84, 16, Color3.fromRGB(240, 154, 72), 0.34)
	makePx(deskH, 154, 243, 56, 11, Color3.fromRGB(254, 214, 118), 0.36)
	makePx(deskH, 168, 246, 28, 5, Color3.fromRGB(255, 242, 192), 0.32)
	makePx(deskH, 292, 241, 212, 14, Color3.fromRGB(186, 134, 168), 0.25)
	makePx(deskH, 320, 244, 156, 8, Color3.fromRGB(244, 192, 182), 0.22)
	makePx(deskH, 492, 242, 54, 13, Color3.fromRGB(196, 152, 206), 0.22)
	makePx(deskH, deskL - 2, 258, deskW + 4, 2, Color3.fromHex("#E59C68"))
	makePx(deskH, deskL - 2, 260, deskW + 4, 5, Color3.fromHex("#6B3028"))
	makePx(deskH, deskL - 2, 265, deskW + 4, 3, Color3.fromHex("#2D1318"))
	makePx(deskH, deskL, 268, deskW, 4, Color3.fromHex("#130911"))

	local function drawPedestal(pxX: number, w: number)
		makePx(deskH, pxX, 268, w, 82, Color3.fromHex("#3C1B1E"))
		makePx(deskH, pxX + 2, 268, 2, 82, Color3.fromHex("#7D3E31"))
		makePx(deskH, pxX + w - 4, 268, 2, 82, Color3.fromHex("#241014"))
		makePx(deskH, pxX + 6, 276, w - 12, 62, Color3.fromHex("#240F14"))
		makePx(deskH, pxX + 8, 278, w - 16, 58, Color3.fromHex("#4E2324"))
		makePx(deskH, pxX + 8, 278, w - 16, 2, Color3.fromHex("#8F4C38"))
		makePx(deskH, pxX - 3, 342, w + 6, 9, Color3.fromHex("#120911"))
		makePx(deskH, pxX - 2, 343, w + 4, 3, Color3.fromHex("#6E342A"))
		makePx(deskH, pxX - 2, 343, w + 4, 1, Color3.fromHex("#C47B52"))
		makePx(deskH, pxX - 2, 346, w + 4, 4, Color3.fromHex("#36181B"))
	end
	drawPedestal(deskL, 34)
	drawPedestal(deskR - 34, 34)

	local centerX, centerW = deskL + 34, deskW - 68
	makePx(deskH, centerX, 268, centerW, 82, Color3.fromHex("#36181C"))
	makePx(deskH, centerX + 4, 272, centerW - 8, 70, Color3.fromHex("#200D13"))
	makePx(deskH, centerX + 6, 274, centerW - 12, 66, Color3.fromHex("#421E21"))
	local ledGlowA = makePx(deskH, centerX + 4, 274, centerW - 8, 14, Color3.fromRGB(255, 178, 66), 0.22)
	local ledGlowB = makePx(deskH, centerX + 8, 274, centerW - 16, 7, Color3.fromRGB(255, 224, 128), 0.34)
	makePx(deskH, centerX + 2, 272, centerW - 4, 3, Color3.fromHex("#F59E0B"))
	makePx(deskH, centerX + 4, 272, centerW - 8, 2, Color3.fromHex("#FDE047"))
	makePx(deskH, centerX + 10, 273, centerW - 20, 1, Color3.fromHex("#FFFCE6"))
	makePx(deskH, centerX, 340, centerW, 10, Color3.fromHex("#2B1317"))
	makePx(deskH, centerX, 340, centerW, 2, Color3.fromHex("#8F4C36"))
	makePx(deskH, centerX, 348, centerW, 3, Color3.fromHex("#100810"))
	makePx(deskH, centerX + 9, 279, centerW - 18, 56, Color3.fromHex("#2D1418"))
	makePx(deskH, centerX + 10, 280, centerW - 20, 54, Color3.fromHex("#3B1A1E"))
	-- Subtle mahogany grain inlays on center fascia
	makePx(deskH, centerX + 14, 290, centerW - 28, 1, Color3.fromHex("#4F2526"))
	makePx(deskH, centerX + 14, 308, centerW - 28, 1, Color3.fromHex("#301418"))
	makePx(deskH, centerX + 14, 322, centerW - 28, 1, Color3.fromHex("#4A2224"))
	makePx(deskH, centerX + 9, 334, centerW - 18, 1, Color3.fromHex("#6E372B"))

	-- PROP 1: Articulated Brass & Black Executive Desk Lamp
	makePx(deskH, 138, 249, 28, 2, Color3.fromHex("#1A0B12"))
	makePx(deskH, 140, 244, 24, 6, Color3.fromHex("#130B14"))
	makePx(deskH, 142, 245, 20, 4, Color3.fromHex("#A6632C"))
	makePx(deskH, 145, 245, 14, 2, Color3.fromHex("#F5C451"))
	makePx(deskH, 148, 245, 7, 1, Color3.fromHex("#FEF9C3"))
	makePx(deskH, 150, 198, 5, 46, Color3.fromHex("#130B14"))
	makePx(deskH, 151, 198, 3, 46, Color3.fromHex("#B87333"))
	makePx(deskH, 152, 198, 1, 46, Color3.fromHex("#FDE047"))
	makeCircle(deskH, 152, 196, 4, Color3.fromHex("#130B14"))
	makeCircle(deskH, 152, 196, 3, Color3.fromHex("#D97706"))
	makePx(deskH, 151, 195, 2, 2, Color3.fromHex("#FEF08A"))
	makeLine(deskH, 154, 194, 194, 168, Color3.fromHex("#130B14"), 5)
	makeLine(deskH, 155, 194, 194, 169, Color3.fromHex("#C9843B"), 3)
	makeLine(deskH, 155, 193, 193, 168, Color3.fromHex("#FEF08A"), 1)
	local shadeRows = {
		{ 194, 14, 163 }, { 190, 21, 164 }, { 187, 27, 165 }, { 184, 32, 166 },
		{ 182, 36, 167 }, { 181, 38, 168 }, { 180, 40, 169 }, { 180, 41, 170 },
		{ 181, 41, 171 }, { 182, 41, 172 }, { 183, 40, 173 }, { 185, 38, 174 },
	}
	for i, sr in ipairs(shadeRows) do
		local sx, sw, sy = sr[1], sr[2], sr[3]
		makePx(deskH, sx - 1, sy, sw + 2, 1, Color3.fromHex("#0E0B18"))
		if i > 1 then
			makePx(deskH, sx, sy, sw, 1, Color3.fromHex(if i <= 3 then "#4C466B" elseif i <= 8 then "#2A2540" else "#1B182E"))
			if i >= 3 and i <= 7 then
				makePx(deskH, sx + sw - 10, sy, 5, 1, Color3.fromHex(if i <= 5 then "#8A84B0" else "#5D5782"))
			end
			makePx(deskH, sx, sy, 2, 1, Color3.fromHex("#C47D5C"))
		end
	end
	for i, br in ipairs({ { 186, 36, 175 }, { 185, 38, 176 }, { 187, 35, 177 }, { 190, 30, 178 }, { 194, 22, 179 }, { 199, 12, 180 } }) do
		local bx, bw, by = br[1], br[2], br[3]
		makePx(deskH, bx - 1, by, bw + 2, 1, Color3.fromHex("#130C18"))
		makePx(deskH, bx, by, bw, 1, Color3.fromHex(if i <= 2 then "#F59E0B" elseif i <= 4 then "#FDE047" else "#FFFBE6"))
		if i >= 2 and i <= 5 then
			makePx(deskH, bx + 5, by, math.max(4, bw - 10), 1, Color3.new(1, 1, 1))
		end
	end
	local lampCone = {}
	for row = 0, 13 do
		local frac = row / 13
		local lx = math.round(184 - frac * 30)
		local rx = math.round(224 + frac * 20)
		local y = 179 + row * 5
		table.insert(lampCone, makePx(deskH, lx, y, rx - lx, 5, Color3.fromRGB(255, 212, 110), 0.13))
	end
	local lampMotes = {}
	for m = 0, 6 do
		local col = Color3.fromHex(if m % 2 == 0 then "#FFF7C2" else "#FDE047")
		table.insert(lampMotes, {
			f = makePx(deskH, 195, 192, 1, 1, col, 0.35),
			idx = m,
			uFrac = 0.2 + 0.6 * hash2d(m, 7, 53),
		})
	end

	-- PROP 2: Three Stacked Books
	makePx(deskH, 164, 250, 49, 2, Color3.fromHex("#1A0B14"))
	makePx(deskH, 166, 240, 46, 10, Color3.fromHex("#120B16"))
	makePx(deskH, 168, 241, 42, 8, Color3.fromHex("#23243B"))
	makePx(deskH, 168, 241, 42, 2, Color3.fromHex("#3E4166"))
	makePx(deskH, 172, 244, 34, 2, Color3.fromHex("#F5C451"))
	makePx(deskH, 174, 244, 4, 2, Color3.fromHex("#23243B"))
	makePx(deskH, 184, 244, 2, 2, Color3.fromHex("#23243B"))
	makePx(deskH, 195, 244, 2, 2, Color3.fromHex("#23243B"))
	makePx(deskH, 165, 231, 46, 10, Color3.fromHex("#120B16"))
	makePx(deskH, 167, 232, 42, 8, Color3.fromHex("#2F2536"))
	makePx(deskH, 167, 232, 42, 2, Color3.fromHex("#574663"))
	makePx(deskH, 170, 235, 36, 2, Color3.fromHex("#FDE047"))
	makePx(deskH, 176, 235, 2, 2, Color3.fromHex("#2F2536"))
	makePx(deskH, 186, 235, 2, 2, Color3.fromHex("#2F2536"))
	makePx(deskH, 197, 235, 2, 2, Color3.fromHex("#2F2536"))
	makePx(deskH, 167, 221, 44, 10, Color3.fromHex("#120B16"))
	makePx(deskH, 169, 222, 40, 8, Color3.fromHex("#263866"))
	makePx(deskH, 169, 222, 40, 2, Color3.fromHex("#5473BA"))
	makePx(deskH, 170, 222, 34, 1, Color3.fromHex("#F6C992"))
	makePx(deskH, 174, 225, 30, 2, Color3.fromHex("#FEF08A"))
	makePx(deskH, 180, 225, 2, 2, Color3.fromHex("#263866"))
	makePx(deskH, 191, 225, 2, 2, Color3.fromHex("#263866"))

	-- PROP 3: 3/4 Perspective Metallic Executive Laptop
	makePx(deskH, 216, 249, 80, 2, Color3.fromHex("#1A0B14"))
	local lidH = 44
	for row = 0, lidH - 1 do
		local frac = row / (lidH - 1)
		local xL = math.round(209 + frac * 11)
		local xR = math.round(268 + frac * 11)
		local y = 200 + row
		local w = xR - xL
		makePx(deskH, xL - 1, y, w + 3, 1, Color3.fromHex("#100D1B"))
		if row == 0 then
			makePx(deskH, xL, y - 1, w + 1, 1, Color3.fromHex("#100D1B"))
		elseif row == 1 then
			makePx(deskH, xL, y, w, 1, Color3.fromHex("#F8D4A2"))
			makePx(deskH, xL + 22, y, w - 22, 1, Color3.fromHex("#C5C1E0"))
		elseif row < lidH - 1 then
			makePx(deskH, xL, y, w, 1, Color3.fromHex(if row < 15 then "#585373" elseif row < 30 then "#494563" else "#3C3854"))
			local sheenX = xL + math.round(10 + frac * 8)
			makePx(deskH, sheenX, y, 14, 1, Color3.fromHex(if row < 20 then "#676185" else "#565173"))
			makePx(deskH, xL, y, 2, 1, Color3.fromHex(if row < 26 then "#F0B684" else "#B57B6E"))
			makePx(deskH, xR - 1, y, 2, 1, Color3.fromHex(if row < 24 then "#9F9AC0" else "#7C779E"))
		end
	end
	local lx, ly = 237, 215
	makePx(deskH, lx, ly + 5, 5, 1, Color3.fromHex("#E8EEF8"))
	makePx(deskH, lx, ly + 5, 1, 8, Color3.fromHex("#E8EEF8"))
	makePx(deskH, lx + 1, ly + 6, 4, 6, Color3.fromHex("#433E5C"))
	makePx(deskH, lx + 2, ly + 7, 1, 1, Color3.fromHex("#CBD5E1"))
	makePx(deskH, lx + 2, ly + 9, 1, 1, Color3.fromHex("#CBD5E1"))
	makePx(deskH, lx + 7, ly, 2, 2, Color3.new(1, 1, 1))
	makePx(deskH, lx + 5, ly + 2, 6, 1, Color3.new(1, 1, 1))
	makePx(deskH, lx + 5, ly + 2, 1, 11, Color3.new(1, 1, 1))
	makePx(deskH, lx + 10, ly + 2, 1, 11, Color3.fromHex("#E8EEF8"))
	makePx(deskH, lx + 6, ly + 3, 4, 9, Color3.fromHex("#3E3957"))
	for _, wp in ipairs({ { 7, 4 }, { 9, 4 }, { 7, 6 }, { 9, 6 } }) do
		makePx(deskH, lx + wp[1], ly + wp[2], 1, 1, Color3.new(1, 1, 1))
	end
	makePx(deskH, lx + 7, ly + 8, 1, 1, Color3.fromHex("#E2E8F0"))
	makePx(deskH, lx + 9, ly + 8, 1, 1, Color3.fromHex("#E2E8F0"))
	makePx(deskH, lx + 7, ly + 10, 1, 1, Color3.fromHex("#CBD5E1"))
	makePx(deskH, lx + 9, ly + 10, 1, 1, Color3.fromHex("#CBD5E1"))
	makePx(deskH, lx + 11, ly + 6, 5, 1, Color3.fromHex("#E8EEF8"))
	makePx(deskH, lx + 15, ly + 6, 1, 7, Color3.fromHex("#E8EEF8"))
	makePx(deskH, lx + 11, ly + 7, 4, 5, Color3.fromHex("#433E5C"))
	makePx(deskH, lx + 12, ly + 8, 1, 1, Color3.fromHex("#CBD5E1"))
	makePx(deskH, lx + 12, ly + 10, 1, 1, Color3.fromHex("#CBD5E1"))
	makePx(deskH, lx - 1, ly + 13, 18, 1, Color3.fromHex("#F1F5FF"))

	makePx(deskH, 218, 243, 62, 6, Color3.fromHex("#100D1B"))
	makePx(deskH, 220, 244, 58, 2, Color3.fromHex("#8F8AB0"))
	makePx(deskH, 220, 244, 18, 1, Color3.fromHex("#E8B288"))
	makePx(deskH, 220, 246, 58, 2, Color3.fromHex("#474363"))
	makePx(deskH, 230, 246, 4, 1, Color3.fromHex("#161326"))
	makePx(deskH, 238, 246, 4, 1, Color3.fromHex("#161326"))
	local laptopLed = makePx(deskH, 225, 246, 1, 1, Color3.fromHex("#7DD3FC"))
	for s = 0, 19 do
		local kx = 278 + s
		local topY = math.round(244 - s * 0.18)
		local botY = math.round(249 - s * 0.14)
		makePx(deskH, kx, topY - 1, 1, 1, Color3.fromHex("#100D1B"))
		makePx(deskH, kx, botY, 1, 2, Color3.fromHex("#100D1B"))
		makePx(deskH, kx, topY, 1, 2, Color3.fromHex(if s < 4 then "#CBE4FF" elseif s < 16 then "#E2E2F4" else "#BEBBD9"))
		makePx(deskH, kx, topY + 2, 1, math.max(1, botY - (topY + 2)), Color3.fromHex("#545073"))
	end
	makePx(deskH, 298, 241, 1, 7, Color3.fromHex("#100D1B"))
	makePx(deskH, 280, 244, 6, 1, Color3.fromHex("#2B2742"))
	makePx(deskH, 287, 243, 6, 1, Color3.fromHex("#2B2742"))
	makePx(deskH, 277, 243, 2, 4, Color3.fromHex("#161326"))

	-- PROP 4: Coffee Mug + Animated Steam
	makePx(deskH, 296, 249, 26, 2, Color3.fromHex("#1A0B14"))
	makePx(deskH, 297, 246, 24, 4, Color3.fromHex("#131020"))
	makePx(deskH, 299, 247, 20, 2, Color3.fromHex("#E2E8F0"))
	makePx(deskH, 301, 247, 14, 1, Color3.new(1, 1, 1))
	makePx(deskH, 316, 235, 5, 9, Color3.fromHex("#131020"))
	makePx(deskH, 317, 236, 3, 7, Color3.fromHex("#CBD5E1"))
	makePx(deskH, 317, 238, 2, 3, Color3.fromHex("#131020"))
	makePx(deskH, 300, 232, 17, 15, Color3.fromHex("#131020"))
	makePx(deskH, 301, 233, 15, 13, Color3.fromHex("#E2E8F0"))
	makePx(deskH, 301, 233, 5, 13, Color3.new(1, 1, 1))
	makePx(deskH, 312, 233, 4, 13, Color3.fromHex("#94A3B8"))
	makePx(deskH, 301, 233, 15, 1, Color3.fromHex("#F8FAFC"))
	makePx(deskH, 306, 237, 5, 6, Color3.fromHex("#1E1B36"))
	makePx(deskH, 304, 239, 2, 4, Color3.fromHex("#1E1B36"))
	makePx(deskH, 311, 240, 2, 3, Color3.fromHex("#1E1B36"))
	for _, mw in ipairs({ { 307, 238 }, { 309, 238 }, { 307, 240 }, { 309, 240 } }) do
		makePx(deskH, mw[1], mw[2], 1, 1, Color3.new(1, 1, 1))
	end
	local steamWisps = {}
	for s = 0, 13 do
		table.insert(steamWisps, makePx(deskH, 308, 228, 2, 2, Color3.fromRGB(245, 245, 255), 0))
	end

	-- PROP 5: CEO Nameplate
	makePx(deskH, 320, 252, 66, 3, Color3.fromHex("#1A0B14"))
	makePx(deskH, 322, 249, 62, 4, Color3.fromHex("#140B10"))
	makePx(deskH, 324, 249, 58, 2, Color3.fromHex("#D97706"))
	makePx(deskH, 326, 249, 54, 1, Color3.fromHex("#FEF08A"))
	makePx(deskH, 325, 235, 56, 15, Color3.fromHex("#140B10"))
	makePx(deskH, 327, 236, 52, 13, Color3.fromHex("#F59E0B"))
	makePx(deskH, 327, 236, 52, 2, Color3.fromHex("#FEF08A"))
	makePx(deskH, 327, 247, 52, 2, Color3.fromHex("#B45309"))
	makePx(deskH, 329, 238, 48, 9, Color3.fromHex("#3B1C12"))
	makePx(deskH, 330, 239, 46, 2, Color3.fromHex("#572B1A"))
	local ceoPixels = {}
	for _, cp in ipairs({
		{ 339, 240, 5, 1 }, { 338, 241, 2, 3 }, { 339, 244, 5, 1 },
		{ 350, 240, 6, 1 }, { 350, 241, 2, 4 }, { 350, 242, 5, 1 }, { 350, 244, 6, 1 },
		{ 363, 240, 5, 1 }, { 362, 241, 2, 3 }, { 367, 241, 2, 3 }, { 363, 244, 5, 1 },
	}) do
		table.insert(ceoPixels, makePx(deskH, cp[1], cp[2], cp[3], cp[4], Color3.fromHex("#FCE7A2")))
	end

	-- PROP 6: Pen Holder + 2 Pens
	makePx(deskH, 387, 249, 18, 2, Color3.fromHex("#1A0B14"))
	makeLine(deskH, 392, 233, 396, 220, Color3.fromHex("#120C18"), 4)
	makeLine(deskH, 393, 233, 396, 221, Color3.fromHex("#F59E0B"), 2)
	makePx(deskH, 395, 219, 2, 2, Color3.fromHex("#FEF9C3"))
	makeLine(deskH, 398, 233, 403, 222, Color3.fromHex("#120C18"), 4)
	makeLine(deskH, 399, 233, 403, 223, Color3.fromHex("#3B82F6"), 2)
	makePx(deskH, 402, 221, 2, 2, Color3.fromHex("#E2E8F0"))
	makePx(deskH, 388, 232, 16, 18, Color3.fromHex("#130C16"))
	makePx(deskH, 389, 233, 14, 16, Color3.fromHex("#272038"))
	makePx(deskH, 390, 233, 4, 16, Color3.fromHex("#4A4063"))
	makePx(deskH, 389, 233, 14, 2, Color3.fromHex("#F59E0B"))
	makePx(deskH, 389, 247, 14, 2, Color3.fromHex("#B45309"))

	-- PROP 7: Flip Calendar
	makePx(deskH, 408, 249, 30, 2, Color3.fromHex("#1A0B14"))
	makePx(deskH, 409, 229, 28, 21, Color3.fromHex("#130E1C"))
	makePx(deskH, 411, 231, 24, 17, Color3.fromHex("#E8ECF8"))
	makePx(deskH, 411, 231, 24, 4, Color3.fromHex("#272442"))
	makePx(deskH, 411, 235, 24, 1, Color3.fromHex("#CBD5E1"))
	for rx = 413, 431, 4 do
		makePx(deskH, rx, 227, 2, 5, Color3.fromHex("#94A3B8"))
		makePx(deskH, rx, 227, 2, 2, Color3.new(1, 1, 1))
	end
	for gy = 238, 245, 3 do
		makePx(deskH, 413, gy, 20, 1, Color3.fromHex("#94A3B8"))
	end
	for gx = 417, 429, 4 do
		makePx(deskH, gx, 236, 1, 11, Color3.fromHex("#94A3B8"))
	end
	makePx(deskH, 422, 239, 3, 2, Color3.fromHex("#F59E0B"))

	-- PROP 8: Porcelain & Gold Vase + Animated Bouquet
	local vx = 454
	makePx(deskH, vx - 10, 248, 20, 2, Color3.fromHex("#1A0B14"))
	local bouquetSpecs = {
		{ startDx = -2, endDx = -8, baseTopY = 213, phase = 0.0, dark = "#9F1239", mid = "#FB7185", hi = "#FFE4E6", core = "#FDE047", r = 4 },
		{ startDx = 2, endDx = 8, baseTopY = 214, phase = 1.8, dark = "#4C1D95", mid = "#A78BFA", hi = "#EDE9FE", core = "#FEF08A", r = 4 },
		{ startDx = 0, endDx = 0, baseTopY = 207, phase = 0.9, dark = "#92400E", mid = "#F59E0B", hi = "#FEF08A", core = "#FFFFFF", r = 5 },
	}
	local bouquetHeads = {}
	for _, spec in ipairs(bouquetSpecs) do
		local stemSegs = {}
		local neckY = 226
		for y = neckY, spec.baseTopY, -1 do
			local seg = makePx(deskH, vx + spec.startDx - 1, y, 3, 1, Color3.fromHex("#0F2417"))
			makePx(seg, 1, 0, 2, 1, Color3.fromHex("#2E8B44"))
			makePx(seg, 1, 0, 1, 1, Color3.fromHex("#7CE868"))
			table.insert(stemSegs, { f = seg, y = y })
		end
		local head = Instance.new("Frame")
		head.BackgroundTransparency = 1
		head.Size = UDim2.fromOffset(1, 1)
		head.Position = UDim2.fromOffset(vx + spec.endDx, spec.baseTopY)
		head.Parent = deskH
		local r = spec.r
		makeCircle(head, 0, 0, r + 1, Color3.fromHex("#120B18"))
		makeCircle(head, 0, 0, r, Color3.fromHex(spec.mid))
		makePx(head, -r + 1, r - 2, (r - 1) * 2, 2, Color3.fromHex(spec.dark))
		makePx(head, -r + 1, -r + 1, r, 2, Color3.fromHex(spec.hi))
		makePx(head, -r + 1, -r + 2, 2, r - 1, Color3.fromHex(spec.hi))
		makePx(head, -1, -1, 3, 3, Color3.fromHex(spec.dark))
		makePx(head, -1, -1, 2, 2, Color3.fromHex(spec.core))
		table.insert(bouquetHeads, { spec = spec, stems = stemSegs, head = head })
	end

	-- Vase leaves
	local vaseLeafL = Instance.new("Frame")
	vaseLeafL.BackgroundTransparency = 1
	vaseLeafL.Position = UDim2.fromOffset(vx - 10, 223)
	vaseLeafL.Size = UDim2.fromOffset(10, 4)
	vaseLeafL.Parent = deskH
	makePx(vaseLeafL, 2, 0, 6, 3, Color3.fromHex("#0F2417"))
	makePx(vaseLeafL, 0, 1, 4, 2, Color3.fromHex("#0F2417"))
	makePx(vaseLeafL, 3, 1, 5, 2, Color3.fromHex("#2E8B44"))
	makePx(vaseLeafL, 1, 1, 4, 1, Color3.fromHex("#7CE868"))

	local vaseLeafR = Instance.new("Frame")
	vaseLeafR.BackgroundTransparency = 1
	vaseLeafR.Position = UDim2.fromOffset(vx + 3, 223)
	vaseLeafR.Size = UDim2.fromOffset(10, 4)
	vaseLeafR.Parent = deskH
	makePx(vaseLeafR, 0, 0, 6, 3, Color3.fromHex("#0F2417"))
	makePx(vaseLeafR, 4, 1, 4, 2, Color3.fromHex("#0F2417"))
	makePx(vaseLeafR, 0, 1, 5, 2, Color3.fromHex("#237037"))
	makePx(vaseLeafR, 2, 1, 4, 1, Color3.fromHex("#68D158"))

	-- Porcelain vase silhouette
	local vaseHW = { 5, 4, 3, 3, 4, 6, 7, 8, 9, 9, 9, 9, 8, 8, 7, 6, 5, 4, 5, 6, 7, 7 }
	for i, hw in ipairs(vaseHW) do
		local y = 226 + (i - 1)
		local x, w = vx - hw, hw * 2
		makePx(deskH, x - 1, y, w + 2, 1, Color3.fromHex("#120C18"))
		if i == 1 then
			makePx(deskH, x, y, w, 1, Color3.fromHex("#F59E0B"))
			makePx(deskH, x + 1, y, math.max(2, w - 4), 1, Color3.fromHex("#FEF08A"))
		elseif i == 10 or i == 11 then
			makePx(deskH, x, y, w, 1, Color3.fromHex("#D97706"))
			makePx(deskH, x + 1, y, math.ceil(w * 0.45), 1, Color3.fromHex("#FEF08A"))
			makePx(deskH, x + w - 3, y, 3, 1, Color3.fromHex("#92400E"))
		elseif i >= 20 then
			makePx(deskH, x, y, w, 1, Color3.fromHex(if i == 22 then "#92400E" else "#D97706"))
			makePx(deskH, x + 1, y, math.ceil(w * 0.45), 1, Color3.fromHex("#FDE047"))
		else
			makePx(deskH, x, y, w, 1, Color3.fromHex("#E6D8CA"))
			makePx(deskH, x, y, math.max(2, math.ceil(w * 0.36)), 1, Color3.fromHex("#F7EFE6"))
			if i >= 6 and i <= 15 then
				makePx(deskH, x + 1, y, 2, 1, Color3.new(1, 1, 1))
			end
			local shW = math.max(2, math.floor(w * 0.28))
			makePx(deskH, x + w - shW, y, shW, 1, Color3.fromHex("#B5A092"))
		end
	end
	makePx(deskH, vx - 7, 248, 14, 1, Color3.fromHex("#120C18"))

	-- PROP 9: Vintage Brass Globe on 2 Reference Books
	makePx(deskH, 465, 251, 68, 2, Color3.fromHex("#1A0B14"))
	makePx(deskH, 466, 242, 65, 10, Color3.fromHex("#120C18"))
	makePx(deskH, 468, 243, 24, 8, Color3.fromHex("#3B5C9E"))
	makePx(deskH, 468, 243, 24, 2, Color3.fromHex("#7AA2EB"))
	makePx(deskH, 472, 246, 16, 1, Color3.fromHex("#FDE047"))
	makePx(deskH, 492, 243, 37, 8, Color3.fromHex("#2A223B"))
	makePx(deskH, 492, 244, 35, 6, Color3.fromHex("#E8D5B0"))
	makePx(deskH, 492, 246, 35, 1, Color3.fromHex("#B89B6E"))
	makePx(deskH, 474, 235, 55, 8, Color3.fromHex("#120C18"))
	makePx(deskH, 476, 236, 51, 6, Color3.fromHex("#6B3626"))
	makePx(deskH, 476, 236, 51, 2, Color3.fromHex("#B86A42"))
	makePx(deskH, 478, 236, 47, 1, Color3.fromHex("#F2B872"))
	local gx, gy = 502, 208
	makePx(deskH, gx - 11, 231, 22, 5, Color3.fromHex("#140C14"))
	makePx(deskH, gx - 9, 232, 18, 3, Color3.fromHex("#C2741E"))
	makePx(deskH, gx - 6, 232, 10, 2, Color3.fromHex("#FDE047"))
	makePx(deskH, gx - 2, 225, 4, 7, Color3.fromHex("#B45309"))
	makePx(deskH, gx - 1, 225, 2, 7, Color3.fromHex("#FACC15"))
	makeCircle(deskH, gx, gy, 20, Color3.fromHex("#140D18"))
	makeCircle(deskH, gx, gy, 19, Color3.fromHex("#F59E0B"))
	makeCircle(deskH, gx - 1, gy, 18, Color3.fromHex("#140D18"))
	makeCircle(deskH, gx, gy, 17, Color3.fromHex("#A86146"))
	makeCircle(deskH, gx - 1, gy - 1, 15, Color3.fromHex("#D48A55"))
	makeCircle(deskH, gx - 3, gy - 3, 12, Color3.fromHex("#F2BD74"))
	makePx(deskH, gx - 10, gy - 8, 9, 6, Color3.fromHex("#6E3F44"))
	makePx(deskH, gx - 8, gy - 2, 6, 8, Color3.fromHex("#5C343F"))
	makePx(deskH, gx + 2, gy - 10, 10, 7, Color3.fromHex("#693C43"))
	makePx(deskH, gx + 4, gy - 3, 9, 9, Color3.fromHex("#57313D"))
	makePx(deskH, gx + 1, gy + 6, 7, 5, Color3.fromHex("#4F2B38"))
	makePx(deskH, gx - 15, gy, 30, 1, Color3.fromRGB(62, 32, 42), 0.25)
	makePx(deskH, gx, gy - 15, 1, 30, Color3.fromRGB(62, 32, 42), 0.25)
	makePx(deskH, gx - 10, gy - 10, 5, 5, Color3.fromHex("#FFF8D1"))
	makePx(deskH, gx - 11, gy - 7, 2, 5, Color3.fromHex("#FDE68A"))
	makePx(deskH, gx - 8, gy - 11, 4, 2, Color3.new(1, 1, 1))
	makePx(deskH, gx - 1, gy - 21, 3, 3, Color3.fromHex("#FEF08A"))
	makePx(deskH, gx - 1, gy + 18, 3, 3, Color3.fromHex("#F59E0B"))

	-- Foreground corner leaf silhouette (bottom-left)
	local fgLeaves = Instance.new("Frame")
	fgLeaves.BackgroundTransparency = 1
	fgLeaves.Size = UDim2.fromOffset(100, BASE_H)
	fgLeaves.ZIndex = 20
	fgLeaves.Parent = parent
	for _, fl in ipairs({
		{ 16, 354, 18, "#143824", "#2C6E3B" },
		{ 42, 360, 16, "#123020", "#266136" },
		{ 8, 332, 14, "#184229", "#3B8545" },
		{ 28, 340, 13, "#1A4A2D", "#49994D" },
	}) do
		makeCircle(fgLeaves, fl[1], fl[2], fl[3] + 1, Color3.fromHex("#091811"))
		makeCircle(fgLeaves, fl[1], fl[2], fl[3], Color3.fromHex(fl[4]))
		makeCircle(fgLeaves, fl[1] - 3, fl[2] - 3, math.floor(fl[3] * 0.65), Color3.fromHex(fl[5]))
	end

	-- Ceiling shadow vignette
	makePx(parent, 0, 0, BASE_W, 5, Color3.fromRGB(8, 6, 18), 0.14, 22)

	return {
		plantA = plantA,
		plantB = plantB,
		plantC = plantC,
		lanternGlowA = lanternGlowA,
		lanternGlowB = lanternGlowB,
		ledGlowA = ledGlowA,
		ledGlowB = ledGlowB,
		lampCone = lampCone,
		lampMotes = lampMotes,
		laptopLed = laptopLed,
		steamWisps = steamWisps,
		ceoPixels = ceoPixels,
		bouquetHeads = bouquetHeads,
		vaseLeafL = vaseLeafL,
		vaseLeafR = vaseLeafR,
		fgLeaves = fgLeaves,
	}
end

function OfficeBackground.create(parent: Instance)
	local container = Instance.new("Frame")
	container.Name = "OfficeBackground"
	container.BackgroundColor3 = Color3.fromHex("#0b0a14")
	container.BorderSizePixel = 0
	container.Size = UDim2.fromScale(1, 1)
	container.ClipsDescendants = true
	container.ZIndex = 1
	container.Parent = parent

	local stage = Instance.new("Frame")
	stage.Name = "PixelOffice640x360"
	stage.BackgroundColor3 = Color3.fromHex("#120D1E")
	stage.BorderSizePixel = 0
	stage.AnchorPoint = Vector2.new(0.5, 0.5)
	stage.Position = UDim2.fromScale(0.5, 0.5)
	stage.Size = UDim2.fromOffset(BASE_W, BASE_H)
	stage.Parent = container

	local uiScale = Instance.new("UIScale")
	uiScale.Scale = 1
	uiScale.Parent = stage

	local skyRefs = buildSkyLayer(stage)
	buildWindowMullionsAndSill(stage)
	local bookRefs = buildBookshelf(stage)
	local ceilGlows = buildCeilingFixtures(stage)
	local furnRefs = buildFloorLoungeChairAndDesk(stage)

	local self = {
		root = container,
		parallaxEnabled = true,
		reducedMotion = false,
		_elapsed = 0,
		_cx = 0,
		_cy = 0,
	}

	function self.updateCoverScale(vpSize: Vector2)
		uiScale.Scale = math.max(vpSize.X / BASE_W, vpSize.Y / BASE_H)
	end

	local conn = RunService.RenderStepped:Connect(function(dt)
		if not container.Visible then
			return
		end
		if self.reducedMotion then
			self._elapsed = 0
		else
			self._elapsed += dt
		end
		local t = self._elapsed
		local isReduced = self.reducedMotion

		-- Pointer parallax
		local targetX, targetY = 0, 0
		if self.parallaxEnabled and not isReduced then
			local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
			local m = UserInputService:GetMouseLocation()
			targetX = math.clamp((m.X / math.max(1, vp.X) - 0.5) * 2, -1, 1)
			targetY = math.clamp((m.Y / math.max(1, vp.Y) - 0.5) * 2, -1, 1)
		end
		local damp = 1 - (1 - 0.06) ^ math.clamp(dt * 60, 0.1, 4)
		self._cx += (targetX - self._cx) * damp
		self._cy += (targetY - self._cy) * damp
		local skyShiftX = math.round(self._cx * -4)

		skyRefs.sunGroup.Position = UDim2.fromOffset(math.round(skyShiftX * 0.4), 0)
		skyRefs.skyParallax.Position = UDim2.fromOffset(skyShiftX, 0)

		-- Stars twinkle
		for _, st in ipairs(skyRefs.stars) do
			st.f.Visible = isReduced or (math.floor(t * 1.6 + st.idx * 3) % 7 ~= 0)
		end

		-- Clouds drift
		local drift = (t * 2.1) % 480
		for _, cl in ipairs(skyRefs.clouds) do
			local cx = cl.spec.base + ((drift * cl.spec.speed) % cl.spec.mod) + cl.spec.off - WIN_LEFT
			cl.frame.Position = UDim2.fromOffset(math.round(cx), cl.spec.y)
		end

		-- Jetliner flight
		local planeCycle = (t * 7.5) % 260
		skyRefs.planeHolder.Position = UDim2.fromOffset(
			math.round(520 - planeCycle * 0.55 - WIN_LEFT),
			math.round(122 - planeCycle * 0.05 - 16)
		)
		skyRefs.planeStrobe.Visible = isReduced or (math.floor(t * 3.5) % 2 == 0)

		-- Skyscraper beacons & twinkle windows
		for _, bc in ipairs(skyRefs.beacons) do
			local pulse = isReduced or (math.floor(t * 2 + bc.seed) % 4 < 2)
			bc.core.BackgroundColor3 = Color3.fromHex(if pulse then "#FF4D6D" else "#7A1C32")
			bc.haloL.Visible = pulse
			bc.haloR.Visible = pulse
		end
		for _, tw in ipairs(skyRefs.twinkleWindows) do
			tw.f.Visible = isReduced or (math.floor(t * 0.8 + tw.wx * 3 + tw.wy * 5) % 8 ~= 0)
		end

		-- Window dust motes (strictly inside PanoramicWindowClip behind mullions & furniture)
		skyRefs.winMotesClip.Visible = not isReduced
		if not isReduced then
			skyRefs.winMotesClip.Position = UDim2.fromOffset(math.round(skyShiftX * 0.15), 0)
			for _, mInfo in ipairs(skyRefs.winMotes) do
				local idx = mInfo.idx
				local cycle = (t * (0.04 + (idx % 3) * 0.015) + idx * 0.17) % 1
				local mx = math.round(mInfo.x0 + math.sin(t * 0.75 + idx * 1.9) * 8)
				local my = math.round(16 + ((mInfo.y0 - cycle * 38) % (HORIZON_Y - 48)))
				local a = 0.08 + math.sin(cycle * math.pi) * 0.34
				mInfo.f.Position = UDim2.fromOffset(math.clamp(mx, 14, WIN_W - 18), math.clamp(my, 12, HORIZON_Y - 32))
				mInfo.f.BackgroundTransparency = 1 - a
			end
		end

		-- Bookcase spotlight shimmer, sparkles, ivy sway
		local shimmer = math.sin(t * 2) * 0.012
		for _, f in ipairs(bookRefs.spotlightsA) do
			f.BackgroundTransparency = 1 - (0.08 + shimmer)
		end
		for _, f in ipairs(bookRefs.spotlightsB) do
			f.BackgroundTransparency = 1 - (0.11 + shimmer)
		end
		local trophyOn = (not isReduced) and (math.floor(t * 2.2) % 6 == 0)
		bookRefs.trophySp1.Visible = trophyOn
		bookRefs.trophySp2.Visible = trophyOn
		local crysOn = (not isReduced) and (math.floor(t * 1.8 + 2) % 5 == 0)
		bookRefs.crysSp1.Visible = crysOn
		bookRefs.crysSp2.Visible = crysOn
		bookRefs.ivyGroup.Position = UDim2.fromOffset(math.round(math.sin(t * 1.4) * 0.8), 0)

		-- Ceiling lights glow pulse
		local cPulse = math.sin(t * 2.2) * 0.015
		for _, gb in ipairs(ceilGlows) do
			gb.f.BackgroundTransparency = 1 - (gb.baseAlpha + cPulse * 0.5)
		end

		-- Plants sway
		furnRefs.plantA.Position = UDim2.fromOffset(math.round(math.sin(t * 1.4 + 534) * 0.8), 0)
		furnRefs.plantB.Position = UDim2.fromOffset(math.round(math.sin(t * 1.4 + 632) * 0.8), 0)
		furnRefs.plantC.Position = UDim2.fromOffset(math.round(math.sin(t * 1.4 + 2) * 0.8), 0)

		-- Lantern flicker
		local lFlick = math.sin(t * 4.8) * 0.018
		for _, f in ipairs(furnRefs.lanternGlowA) do
			f.BackgroundTransparency = 1 - (0.14 + lFlick)
		end
		for _, f in ipairs(furnRefs.lanternGlowB) do
			f.BackgroundTransparency = 1 - (0.22 + lFlick)
		end

		-- Under-desk LED strip pulse
		local ledP = math.sin(t * 2.4) * 0.03
		furnRefs.ledGlowA.BackgroundTransparency = 1 - (0.22 + ledP)
		furnRefs.ledGlowB.BackgroundTransparency = 1 - (0.34 + ledP)

		-- Lamp light cone flicker & warm dust motes strictly bounded inside upper open cone
		local coneF = math.sin(t * 6) * 0.012
		for _, cf in ipairs(furnRefs.lampCone) do
			cf.BackgroundTransparency = 1 - (0.13 + coneF)
		end
		for _, lm in ipairs(furnRefs.lampMotes) do
			if isReduced then
				lm.f.Visible = false
			else
				local m = lm.idx
				local prog = (t * (0.16 + (m % 3) * 0.04) + m * 0.19) % 1
				local my = math.round(183 + prog * 33)
				local frac = (my - 179) / 65
				local coneL = math.round(184 - frac * 30) + 5
				local coneR = math.min(math.round(224 + frac * 20) - 5, 206)
				local driftU = math.clamp(lm.uFrac + math.sin(t * 1.1 + m * 2.1) * 0.16, 0.08, 0.92)
				local mx = math.round(coneL + (coneR - coneL) * driftU)
				local a = math.sin(prog * math.pi) * 0.55
				lm.f.Visible = a > 0.08
				lm.f.Position = UDim2.fromOffset(mx, my)
				lm.f.BackgroundTransparency = 1 - a
			end
		end

		-- Laptop LED
		furnRefs.laptopLed.BackgroundColor3 = Color3.fromHex(if isReduced or (math.floor(t * 1.5) % 4 ~= 0) then "#7DD3FC" else "#334155")

		-- Coffee mug steam
		for i, sf in ipairs(furnRefs.steamWisps) do
			if isReduced then
				sf.Visible = false
			else
				local s = i - 1
				local prog = (t * 0.52 + s / 14) % 1
				local sy = math.round(230 - prog * 26)
				local wave = math.round(math.sin(prog * math.pi * 3 + t * 2.1) * 2.5)
				local alpha = math.sin(prog * math.pi) * 0.68
				sf.Visible = alpha > 0.12
				sf.Position = UDim2.fromOffset(308 + wave, sy)
				sf.Size = UDim2.fromOffset(if prog > 0.5 then 3 else 2, 2)
				sf.BackgroundTransparency = 1 - alpha
			end
		end

		-- CEO nameplate glint
		local ceoCol = Color3.fromHex(if (not isReduced) and (math.floor(t * 2) % 10 == 0) then "#FFFFFF" else "#FCE7A2")
		for _, cp in ipairs(furnRefs.ceoPixels) do
			cp.BackgroundColor3 = ceoCol
		end

		-- Animated bouquet
		for _, bh in ipairs(furnRefs.bouquetHeads) do
			local sp = bh.spec
			local breezeX = math.sin(t * 2.1 + sp.phase) * 1.15
			local bobY = math.round(math.sin(t * 2.6 + sp.phase * 1.3) * 0.65)
			local targetY = sp.baseTopY + bobY
			local spanY = math.max(1, 226 - targetY)
			local lastX = 454 + sp.startDx
			for _, seg in ipairs(bh.stems) do
				if seg.y >= targetY then
					seg.f.Visible = true
					local frac = (226 - seg.y) / spanY
					local curveFrac = frac * (1.15 - 0.15 * frac)
					local sx = math.round(454 + sp.startDx + (sp.endDx + breezeX - sp.startDx) * curveFrac)
					lastX = sx
					seg.f.Position = UDim2.fromOffset(sx - 1, seg.y)
				else
					seg.f.Visible = false
				end
			end
			bh.head.Position = UDim2.fromOffset(lastX, targetY)
		end
		furnRefs.vaseLeafL.Position = UDim2.fromOffset(454 - 10, 223 + math.round(math.sin(t * 2.1) * 0.55))
		furnRefs.vaseLeafR.Position = UDim2.fromOffset(454 + 3, 223 + math.round(math.sin(t * 2.1 + 1.5) * 0.55))

		-- Foreground corner leaves
		furnRefs.fgLeaves.Position = UDim2.fromOffset(math.round(math.sin(t * 1.1)), 0)
	end)

	function self.destroy()
		conn:Disconnect()
		container:Destroy()
	end

	return self
end

return OfficeBackground
