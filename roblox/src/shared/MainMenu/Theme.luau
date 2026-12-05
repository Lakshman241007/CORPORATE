--!strict
-- Shared palette, typography, and static content definitions matching the React & Godot implementations.

local Theme = {}

Theme.STAGE_W = 1280
Theme.STAGE_H = 720
Theme.BASE_W = 640
Theme.BASE_H = 360

Theme.Fonts = {
	Medium = Font.fromName("Montserrat", Enum.FontWeight.Medium),
	SemiBold = Font.fromName("Montserrat", Enum.FontWeight.SemiBold),
	Bold = Font.fromName("Montserrat", Enum.FontWeight.Bold),
	ExtraBold = Font.fromName("Montserrat", Enum.FontWeight.ExtraBold),
	Black = Font.fromName("Montserrat", Enum.FontWeight.Heavy),
	BlackItalic = Font.fromName("Montserrat", Enum.FontWeight.Heavy, Enum.FontStyle.Italic),
}

Theme.Colors = {
	BgDark = Color3.fromHex("#0b0a14"),
	InkDark = Color3.fromHex("#080710"),
	InkDefault = Color3.fromHex("#0B0A14"),
	GoldLight = Color3.fromHex("#FEF08A"),
	GoldBright = Color3.fromHex("#FDE047"),
	GoldMid = Color3.fromHex("#FACC15"),
	GoldAmber = Color3.fromHex("#F59E0B"),
	GoldDark = Color3.fromHex("#9B5B1E"),
	TextPrimary = Color3.fromHex("#F1F5FF"),
	TextMuted = Color3.fromHex("#C6CBE3"),
	TextDim = Color3.fromHex("#9EA7C9"),
}

Theme.LEFT_MENU_ITEMS = {
	{ id = "play", label = "Play", sprite = "play", primary = true },
	{ id = "company", label = "My Company", sprite = "company", primary = false },
	{ id = "leaderboards", label = "Leaderboards", sprite = "trophy", primary = false },
	{ id = "updates", label = "Updates", sprite = "megaphone", primary = false },
	{ id = "settings", label = "Settings", sprite = "settings", primary = false },
	{ id = "credits", label = "Credits", sprite = "credits", primary = false },
}

Theme.DOCK_ITEMS = {
	{ id = "build", label = "Build", sprite = "company" },
	{ id = "hire", label = "Hire", sprite = "hire" },
	{ id = "develop", label = "Develop", sprite = "develop" },
	{ id = "grow", label = "Grow", sprite = "grow" },
	{ id = "compete", label = "Compete", sprite = "trophy" },
}

Theme.MODAL_META = {
	play = { title = "Start Executive Career", sprite = "play" },
	company = { title = "My Company", sprite = "company" },
	leaderboards = { title = "Global CEO Leaderboards", sprite = "trophy" },
	updates = { title = "Patch Notes — v1.0 Early Access", sprite = "megaphone" },
	settings = { title = "Game Settings", sprite = "settings" },
	credits = { title = "Credits", sprite = "credits" },
	["early-access"] = { title = "Early Access Roadmap", sprite = "crown" },
	build = { title = "Build Your Headquarters", sprite = "company" },
	hire = { title = "Hire Executive Talent", sprite = "hire" },
	develop = { title = "Develop Flagship Products", sprite = "develop" },
	grow = { title = "Grow Market Valuation", sprite = "grow" },
	compete = { title = "Compete Against Rival CEOs", sprite = "trophy" },
}

Theme.PILLAR_COPY = {
	build = "Design and expand your corporate tower floor by floor—from open studio desks to executive penthouse suites.",
	hire = "Recruit world-class engineers, product leads, finance directors, and operations executives with distinct traits.",
	develop = "Ship market-defining products through R&D sprints, quality passes, and timed global launches.",
	grow = "Scale recurring revenue, secure Series funding, expand into international hubs, and ring the IPO bell.",
	compete = "Outmaneuver rival CEOs in dynamic market cycles, talent bidding wars, and global valuation rankings.",
}

Theme.LEADERBOARD_ROWS = {
	{ rank = "1", ceo = "V. Sterling (NPC)", company = "Apex Dynamics", valuation = "$4.82B", staff = "640", highlight = false },
	{ rank = "2", ceo = "M. Sato (NPC)", company = "Kuroda Systems", valuation = "$3.95B", staff = "512", highlight = false },
	{ rank = "3", ceo = "E. Vance (NPC)", company = "Meridian Corp", valuation = "$2.71B", staff = "418", highlight = false },
	{ rank = "4", ceo = "L. Chen (NPC)", company = "Northstar Labs", valuation = "$1.89B", staff = "295", highlight = false },
	{ rank = "5", ceo = "You (CEO)", company = "Founders HQ", valuation = "$420M", staff = "64", highlight = true },
}

return Theme
