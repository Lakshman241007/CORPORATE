--!strict

local Shared = if game then game:GetService("ReplicatedStorage"):WaitForChild("Shared") else nil
local Types = if Shared then require(Shared:WaitForChild("Types")) else require("../../Shared/Types")
local GameConfig = if Shared then require(Shared:WaitForChild("GameConfig")) else require("../../Shared/GameConfig")

type WorldState = Types.WorldState
type BusinessState = Types.BusinessState
type TransactionType = Types.TransactionType
type LedgerEntry = Types.LedgerEntry
type DailyPnL = Types.DailyPnL
type BusinessMarketStats = Types.BusinessMarketStats

local LedgerUtils = {}

function LedgerUtils.nextId(world: WorldState, prefix: string): string
    world.nextIdCounter += 1
    return string.format("%s_%d", prefix, world.nextIdCounter)
end

function LedgerUtils.newDailyPnL(day: number): DailyPnL
    return {
        day = day,
        revenue = 0,
        cogs = 0,
        spoilage = 0,
        rent = 0,
        wages = 0,
        recruitmentFees = 0,
        marketingCost = 0,
        grossProfit = 0,
        netOperatingProfit = 0,
    }
end

function LedgerUtils.recomputePnL(pnl: DailyPnL)
    pnl.grossProfit = pnl.revenue - pnl.cogs - pnl.spoilage
    pnl.netOperatingProfit = pnl.grossProfit - (pnl.rent + pnl.wages + pnl.recruitmentFees + pnl.marketingCost)
end

function LedgerUtils.newMarketStats(): BusinessMarketStats
    return {
        visits = 0,
        unitsSold = 0,
        revenue = 0,
        lostSalesStockout = 0,
        lostSalesOverpriced = 0,
        lostSalesQueue = 0,
        lostSalesUnstaffed = 0,
        asp = 0,
        conversionRate = 0,
        marketShare = 0,
    }
end

function LedgerUtils.isValidPositiveNumber(n: number): boolean
    return type(n) == "number" and n > 0 and n == n and n ~= math.huge
end

function LedgerUtils.recordTransaction(
    world: WorldState,
    actorId: string,
    txType: TransactionType,
    amount: number,
    balanceAfter: number,
    metadata: { [string]: any }?
)
    local entry: LedgerEntry = {
        id = LedgerUtils.nextId(world, "tx"),
        day = world.clock.day,
        hour = world.clock.hour,
        actorId = actorId,
        txType = txType,
        amount = amount,
        balanceAfter = balanceAfter,
        metadata = metadata,
    }
    table.insert(world.ledger, entry)
    while #world.ledger > GameConfig.MAX_LEDGER_ENTRIES do
        table.remove(world.ledger, 1)
    end
end

function LedgerUtils.applyBusinessCash(
    world: WorldState,
    business: BusinessState,
    txType: TransactionType,
    delta: number,
    allowNegative: boolean,
    metadata: { [string]: any }?
): (boolean, string?)
    if delta ~= delta or delta == math.huge or delta == -math.huge then
        return false, "Invalid transaction amount"
    end
    if not allowNegative and business.cash + delta < 0 then
        return false, "Insufficient business Floreins"
    end
    business.cash += delta
    LedgerUtils.recordTransaction(world, business.id, txType, delta, business.cash, metadata)
    return true, nil
end

function LedgerUtils.applyPlayerCash(
    world: WorldState,
    txType: TransactionType,
    delta: number,
    allowNegative: boolean,
    metadata: { [string]: any }?
): (boolean, string?)
    if delta ~= delta or delta == math.huge or delta == -math.huge then
        return false, "Invalid transaction amount"
    end
    if not allowNegative and world.player.cash + delta < 0 then
        return false, "Insufficient personal Floreins"
    end
    world.player.cash += delta
    LedgerUtils.recordTransaction(world, "player", txType, delta, world.player.cash, metadata)
    return true, nil
end

return LedgerUtils
