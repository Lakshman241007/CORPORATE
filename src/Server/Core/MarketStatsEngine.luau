--!strict

local Shared = if game then game:GetService("ReplicatedStorage"):WaitForChild("Shared") else nil
local Types = if Shared then require(Shared:WaitForChild("Types")) else require("../../Shared/Types")
local BusinessCatalog = if Shared then require(Shared:WaitForChild("BusinessCatalog")) else require("../../Shared/BusinessCatalog")

type WorldState = Types.WorldState
type BusinessState = Types.BusinessState
type BusinessMarketStats = Types.BusinessMarketStats

local MarketStatsEngine = {}

local function finalizeStatBlock(stat: BusinessMarketStats, totalMarketRevenue: number)
    if stat.unitsSold > 0 then
        stat.asp = stat.revenue / stat.unitsSold
    else
        stat.asp = 0
    end
    if stat.visits > 0 then
        stat.conversionRate = stat.unitsSold / stat.visits
    else
        stat.conversionRate = 0
    end
    if totalMarketRevenue > 0 then
        stat.marketShare = stat.revenue / totalMarketRevenue
    else
        stat.marketShare = 0
    end
end

function MarketStatsEngine.recomputeAll(world: WorldState)
    local marketRevToday: { [string]: number } = {}
    local marketRevLife: { [string]: number } = {}

    for _, biz in pairs(world.businesses) do
        local key = biz.category .. "::" .. biz.neighbourhoodId
        marketRevToday[key] = (marketRevToday[key] or 0) + biz.statsToday.revenue
        marketRevLife[key] = (marketRevLife[key] or 0) + biz.statsLifetime.revenue
    end

    for _, biz in pairs(world.businesses) do
        local key = biz.category .. "::" .. biz.neighbourhoodId
        finalizeStatBlock(biz.statsToday, marketRevToday[key] or 0)
        finalizeStatBlock(biz.statsLifetime, marketRevLife[key] or 0)
    end
end

export type PriceComparisonRow = {
    productId: string,
    productName: string,
    yourPrice: number,
    competitorAvgPrice: number?,
    competitorMinPrice: number?,
    competitorMaxPrice: number?,
}

function MarketStatsEngine.getCompetitorReport(world: WorldState, businessId: string)
    MarketStatsEngine.recomputeAll(world)
    local target = world.businesses[businessId]
    if not target then
        return nil
    end

    local competitors = {}
    for _, biz in pairs(world.businesses) do
        if biz.id ~= target.id and biz.category == target.category and biz.neighbourhoodId == target.neighbourhoodId then
            table.insert(competitors, {
                id = biz.id,
                name = biz.name,
                reputation = biz.reputation,
                marketShareToday = biz.statsToday.marketShare,
                revenueToday = biz.statsToday.revenue,
                unitsSoldToday = biz.statsToday.unitsSold,
                prices = biz.prices,
            })
        end
    end

    local priceComparisons: { PriceComparisonRow } = {}
    for _, prod in ipairs(BusinessCatalog.getProductsForCategory(target.category)) do
        local sum = 0
        local count = 0
        local minP = math.huge
        local maxP = 0
        for _, comp in ipairs(competitors) do
            local p = comp.prices[prod.id]
            if p then
                sum += p
                count += 1
                if p < minP then
                    minP = p
                end
                if p > maxP then
                    maxP = p
                end
            end
        end
        table.insert(priceComparisons, {
            productId = prod.id,
            productName = prod.name,
            yourPrice = target.prices[prod.id] or prod.referencePrice,
            competitorAvgPrice = if count > 0 then (sum / count) else nil,
            competitorMinPrice = if count > 0 then minP else nil,
            competitorMaxPrice = if count > 0 then maxP else nil,
        })
    end

    return {
        businessId = target.id,
        statsToday = target.statsToday,
        statsLifetime = target.statsLifetime,
        dailyPnL = target.dailyPnL,
        competitors = competitors,
        priceComparisons = priceComparisons,
    }
end

return MarketStatsEngine
