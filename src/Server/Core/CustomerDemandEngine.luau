--!strict

local Shared = if game then game:GetService("ReplicatedStorage"):WaitForChild("Shared") else nil
local Types = if Shared then require(Shared:WaitForChild("Types")) else require("../../Shared/Types")
local GameConfig = if Shared then require(Shared:WaitForChild("GameConfig")) else require("../../Shared/GameConfig")
local BusinessCatalog = if Shared then require(Shared:WaitForChild("BusinessCatalog")) else require("../../Shared/BusinessCatalog")
local LedgerUtils = require(script and script.Parent.LedgerUtils or "./LedgerUtils")
local BusinessEngine = require(script and script.Parent.BusinessEngine or "./BusinessEngine")

type WorldState = Types.WorldState
type BusinessState = Types.BusinessState
type BusinessCategory = Types.BusinessCategory
type TrafficLevel = Types.TrafficLevel

local CustomerDemandEngine = {}

local function getTrafficLevel(visitsThisHour: number): TrafficLevel
    if visitsThisHour <= 0 then
        return "none"
    elseif visitsThisHour <= 5 then
        return "low"
    elseif visitsThisHour <= 14 then
        return "medium"
    else
        return "high"
    end
end

local function getAveragePriceAndRef(biz: BusinessState): (number, number)
    local products = BusinessCatalog.getProductsForCategory(biz.category)
    if #products == 0 then
        return 100, 100
    end
    local sumPrice = 0
    local sumRef = 0
    local count = 0
    for _, prod in ipairs(products) do
        local qty = BusinessEngine.getProductQuantity(biz.displayInventory, prod.id)
        if qty > 0 then
            sumPrice += (biz.prices[prod.id] or prod.referencePrice)
            sumRef += prod.referencePrice
            count += 1
        end
    end
    if count == 0 then
        -- Fallback to all catalog prices if out of stock
        for _, prod in ipairs(products) do
            sumPrice += (biz.prices[prod.id] or prod.referencePrice)
            sumRef += prod.referencePrice
            count += 1
        end
    end
    return sumPrice / count, sumRef / count
end

local function getTraitScore(world: WorldState, biz: BusinessState): number
    local products = BusinessCatalog.getProductsForCategory(biz.category)
    if #products == 0 then
        return 0
    end
    local stockedKinds = 0
    local totalUnits = 0
    for _, prod in ipairs(products) do
        local qty = BusinessEngine.getProductQuantity(biz.displayInventory, prod.id)
        if qty > 0 then
            stockedKinds += 1
            totalUnits += qty
        end
    end
    if totalUnits == 0 then
        return 0
    end

    local coverage = stockedKinds / #products
    local typeDef = BusinessCatalog.BusinessTypes[biz.category]
    if typeDef.varietyBonusEnabled then
        -- Gift Shop rewards stocking more distinct SKUs
        return math.clamp(coverage * 1.1, 0, 1)
    elseif typeDef.trendCycleEnabled then
        -- Clothing Store trend bonus shifts every 3 days
        local trendTags = { "Streetwear", "Casual", "Formal" }
        local activeTag = trendTags[((math.floor((world.clock.day - 1) / 3) + world.marketTrendSeed) % #trendTags) + 1]
        local hasTrend = false
        for _, prod in ipairs(products) do
            if prod.trendTag == activeTag and BusinessEngine.getProductQuantity(biz.displayInventory, prod.id) > 0 then
                hasTrend = true
                break
            end
        end
        return math.clamp(coverage * 0.7 + (if hasTrend then 0.3 else 0), 0, 1)
    end
    return coverage
end

local function getAverageFreshness(biz: BusinessState): number
    local totalQty = 0
    local weightedFresh = 0
    for _, batches in pairs(biz.displayInventory) do
        for _, b in ipairs(batches) do
            totalQty += b.quantity
            weightedFresh += b.quantity * b.freshness
        end
    end
    if totalQty == 0 then
        return 100
    end
    return weightedFresh / totalQty
end

local function pickProductToBuy(biz: BusinessState): string?
    local products = BusinessCatalog.getProductsForCategory(biz.category)
    local bestId: string? = nil
    local bestQty = 0
    for _, prod in ipairs(products) do
        local qty = BusinessEngine.getProductQuantity(biz.displayInventory, prod.id)
        if qty > bestQty then
            bestQty = qty
            bestId = prod.id
        end
    end
    return bestId
end

function CustomerDemandEngine.stepHour(world: WorldState)
    -- Group open businesses by (category, neighbourhoodId)
    local markets: { [string]: { category: BusinessCategory, neighbourhoodId: string, businesses: { BusinessState } } } = {}

    for _, biz in pairs(world.businesses) do
        if biz.isOpen then
            local key = biz.category .. "::" .. biz.neighbourhoodId
            if not markets[key] then
                markets[key] = {
                    category = biz.category,
                    neighbourhoodId = biz.neighbourhoodId,
                    businesses = {},
                }
            end
            table.insert(markets[key].businesses, biz)
        else
            biz.trafficLevel = "none"
        end
    end

    local hourIdx = (world.clock.hour % 24) + 1
    local beta = GameConfig.DEMAND_SENSITIVITY_BETA
    local outsideAttraction = math.exp(beta * GameConfig.OUTSIDE_OPTION_UTILITY)

    for _, market in pairs(markets) do
        local nDef = BusinessCatalog.Neighbourhoods[market.neighbourhoodId]
        local typeDef = BusinessCatalog.BusinessTypes[market.category]
        if nDef and typeDef then
            local basePool = nDef.baseHourlyPoolByCategory[market.category] or 10
            local curveMult = typeDef.hourlyCurve[hourIdx] or 0.5
            local totalPool = basePool * curveMult

            -- Find minimum average price in this local market
            local minMarketPrice = math.huge
            local avgPrices: { [string]: number } = {}
            local refPrices: { [string]: number } = {}
            for _, biz in ipairs(market.businesses) do
                local avgP, avgR = getAveragePriceAndRef(biz)
                avgPrices[biz.id] = avgP
                refPrices[biz.id] = avgR
                if avgP < minMarketPrice then
                    minMarketPrice = avgP
                end
            end

            -- Allocate visits per segment
            local visitsByBiz: { [string]: { [string]: number } } = {}
            for _, biz in ipairs(market.businesses) do
                visitsByBiz[biz.id] = { Budget = 0, Quality = 0, Convenience = 0 }
            end

            for segName, seg in pairs(GameConfig.CUSTOMER_SEGMENTS) do
                local segDemand = totalPool * seg.share
                local attractions: { [string]: number } = {}
                local sumAttraction = outsideAttraction

                for _, biz in ipairs(market.businesses) do
                    local loc = world.locations[biz.locationId]
                    local access = if loc then loc.accessibility else 0.5
                    local avgP = avgPrices[biz.id]
                    local avgR = refPrices[biz.id]

                    local fPrice = math.clamp(1 - ((avgP - minMarketPrice) / math.max(1, avgR)), 0, 1)
                    local repNorm = biz.reputation / 100
                    local cleanNorm = biz.cleanliness / 100
                    local fRep = 0.7 * repNorm + 0.3 * cleanNorm
                    if typeDef.perishabilityEnabled then
                        fRep *= (getAverageFreshness(biz) / 100)
                    end
                    local fTraits = getTraitScore(world, biz)

                    local utility = seg.priceWeight * fPrice
                        + seg.repWeight * fRep
                        + seg.accessWeight * access
                        + seg.traitWeight * fTraits

                    local attr = math.exp(beta * utility) * BusinessEngine.getMarketingMultiplier(biz)
                    attractions[biz.id] = attr
                    sumAttraction += attr
                end

                for _, biz in ipairs(market.businesses) do
                    local share = attractions[biz.id] / sumAttraction
                    visitsByBiz[biz.id][segName] = math.floor(segDemand * share + 0.5)
                end
            end

            -- Resolve in-store conversion for each business
            for _, biz in ipairs(market.businesses) do
                local totalVisits = 0
                local segVisits = visitsByBiz[biz.id]
                for _, v in pairs(segVisits) do
                    totalVisits += v
                end

                biz.trafficLevel = getTrafficLevel(totalVisits)
                biz.statsToday.visits += totalVisits
                biz.statsLifetime.visits += totalVisits

                -- Cleanliness decay from customer foot traffic
                if totalVisits > 0 then
                    biz.cleanliness = math.max(0, biz.cleanliness - totalVisits * GameConfig.CLEANLINESS_DECAY_PER_VISIT)
                end

                local remainingCap = BusinessEngine.getHourlyCapacity(biz)
                local salesCount = 0
                local lostCount = 0

                for segName, count in pairs(segVisits) do
                    local seg = GameConfig.CUSTOMER_SEGMENTS[segName]
                    for _ = 1, count do
                        if remainingCap <= 0 then
                            local activeStaff = 0
                            for _, emp in pairs(biz.staff) do
                                if emp.role == typeDef.primaryStaffRole then
                                    activeStaff += 1
                                end
                            end
                            if activeStaff == 0 and not biz.playerWorkingInside then
                                biz.statsToday.lostSalesUnstaffed += 1
                                biz.statsLifetime.lostSalesUnstaffed += 1
                            else
                                biz.statsToday.lostSalesQueue += 1
                                biz.statsLifetime.lostSalesQueue += 1
                            end
                            lostCount += 1
                            continue
                        end

                        local productId = pickProductToBuy(biz)
                        if not productId then
                            biz.statsToday.lostSalesStockout += 1
                            biz.statsLifetime.lostSalesStockout += 1
                            lostCount += 1
                            continue
                        end

                        local prodDef = BusinessCatalog.Products[productId]
                        local price = biz.prices[productId] or prodDef.referencePrice
                        local maxWtp = prodDef.referencePrice * seg.maxWtpMultiplier
                        if price > maxWtp then
                            biz.statsToday.lostSalesOverpriced += 1
                            biz.statsLifetime.lostSalesOverpriced += 1
                            lostCount += 1
                            continue
                        end

                        local consumed, cogs, _fresh = BusinessEngine.consumeDisplayStock(biz, productId, 1)
                        if not consumed then
                            biz.statsToday.lostSalesStockout += 1
                            biz.statsLifetime.lostSalesStockout += 1
                            lostCount += 1
                            continue
                        end

                        remainingCap -= 1
                        salesCount += 1

                        LedgerUtils.applyBusinessCash(world, biz, "CUSTOMER_SALE", price, true, {
                            productId = productId,
                            qty = 1,
                        })
                        biz.dailyPnL.revenue += price
                        biz.dailyPnL.cogs += cogs
                        LedgerUtils.recomputePnL(biz.dailyPnL)

                        biz.statsToday.unitsSold += 1
                        biz.statsToday.revenue += price
                        biz.statsLifetime.unitsSold += 1
                        biz.statsLifetime.revenue += price
                    end
                end

                -- Reputation feedback
                local repDelta = 0
                if salesCount > 0 and biz.cleanliness >= GameConfig.CLEANLINESS_REPUTATION_THRESHOLD then
                    repDelta += math.min(0.6, salesCount * 0.05)
                end
                if biz.cleanliness < GameConfig.CLEANLINESS_REPUTATION_THRESHOLD then
                    repDelta -= 0.4
                end
                if lostCount > 0 then
                    repDelta -= math.min(1.0, lostCount * 0.08)
                end
                if repDelta ~= 0 then
                    biz.reputation = math.clamp(biz.reputation + repDelta, GameConfig.REPUTATION_MIN, GameConfig.REPUTATION_MAX)
                end
            end
        end
    end
end

return CustomerDemandEngine
