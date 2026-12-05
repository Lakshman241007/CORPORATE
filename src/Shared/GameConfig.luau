--!strict

local GameConfig = {}

GameConfig.SAVE_VERSION = 1

-- Time: 1 in-game day = 24 real minutes => 1 in-game hour = 60 real seconds.
GameConfig.SECONDS_PER_GAME_HOUR = 60
GameConfig.HOURS_PER_DAY = 24

-- Currency: Floreins
GameConfig.CURRENCY_NAME = "Floreins"
GameConfig.CURRENCY_SYMBOL = "Fl"

function GameConfig.formatCurrency(amount: number): string
    local rounded = math.floor(amount + 0.5)
    return string.format("%d %s", rounded, GameConfig.CURRENCY_SYMBOL)
end

-- Starting player economy
GameConfig.STARTING_PLAYER_CASH = 800
GameConfig.UNCLE_GIFT_CASH = 1200
GameConfig.MAX_ENERGY = 100
GameConfig.SLEEP_ENERGY_RESTORE = 100
GameConfig.SLEEP_ADVANCE_HOURS = 8

-- Player working NPC jobs
GameConfig.NPC_JOB_SHIFT_HOURS = 4
GameConfig.NPC_JOB_WAGE_PER_SHIFT = 220
GameConfig.NPC_JOB_ENERGY_COST = 35

-- Player manual actions inside own shop
GameConfig.MANUAL_CLEAN_ENERGY_COST = 8
GameConfig.MANUAL_CLEAN_RESTORE = 25
GameConfig.MANUAL_REGISTER_ENERGY_PER_HOUR = 6

-- Cleanliness & Reputation
GameConfig.CLEANLINESS_DECAY_PER_VISIT = 0.65
GameConfig.CLEANLINESS_REPUTATION_THRESHOLD = 55
GameConfig.CLEANER_RESTORE_PER_HOUR = 14
GameConfig.REPUTATION_MIN = 0
GameConfig.REPUTATION_MAX = 100
GameConfig.INITIAL_PLAYER_REPUTATION = 50

-- Furniture sell refund & deliveries
GameConfig.FURNITURE_SELL_REFUND_RATE = 0.75
GameConfig.DELIVERY_DELAY_HOURS = 2
GameConfig.MAX_LEDGER_ENTRIES = 300

-- Demand model constants
GameConfig.DEMAND_SENSITIVITY_BETA = 3.0
GameConfig.OUTSIDE_OPTION_UTILITY = 0.35

GameConfig.CUSTOMER_SEGMENTS = {
    Budget = {
        share = 0.35,
        priceWeight = 0.55,
        repWeight = 0.15,
        accessWeight = 0.15,
        traitWeight = 0.15,
        maxWtpMultiplier = 1.35,
    },
    Quality = {
        share = 0.35,
        priceWeight = 0.15,
        repWeight = 0.50,
        accessWeight = 0.15,
        traitWeight = 0.20,
        maxWtpMultiplier = 2.10,
    },
    Convenience = {
        share = 0.30,
        priceWeight = 0.25,
        repWeight = 0.20,
        accessWeight = 0.40,
        traitWeight = 0.15,
        maxWtpMultiplier = 1.75,
    },
}

-- Autosave interval (seconds)
GameConfig.AUTOSAVE_INTERVAL_SECONDS = 90

-- NPC insolvency threshold (consecutive days in negative cash before closure/replacement)
GameConfig.NPC_INSOLVENCY_DAYS_LIMIT = 5

return GameConfig
