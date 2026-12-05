--!strict

local Shared = if game then game:GetService("ReplicatedStorage"):WaitForChild("Shared") else nil
local Types = if Shared then require(Shared:WaitForChild("Types")) else require("../../Shared/Types")
local GameConfig = if Shared then require(Shared:WaitForChild("GameConfig")) else require("../../Shared/GameConfig")
local BusinessCatalog = if Shared then require(Shared:WaitForChild("BusinessCatalog")) else require("../../Shared/BusinessCatalog")
local LedgerUtils = require(script and script.Parent.LedgerUtils or "./LedgerUtils")

type WorldState = Types.WorldState
type BusinessState = Types.BusinessState
type BusinessCategory = Types.BusinessCategory
type InventoryBatch = Types.InventoryBatch
type GridItem = Types.GridItem

local BusinessEngine = {}

function BusinessEngine.createBusiness(
    world: WorldState,
    ownerId: string,
    name: string,
    category: BusinessCategory,
    locationId: string,
    startingCash: number,
    reputation: number?,
    archetype: Types.NpcArchetype?
): (BusinessState?, string?)
    local location = world.locations[locationId]
    if not location then
        return nil, "Location does not exist"
    end
    if location.occupantBusinessId ~= nil then
        return nil, "Location is already occupied"
    end
    if not BusinessCatalog.BusinessTypes[category] then
        return nil, "Invalid business category"
    end

    local bizId = LedgerUtils.nextId(world, "biz")
    local prices: { [string]: number } = {}
    for _, product in ipairs(BusinessCatalog.getProductsForCategory(category)) do
        prices[product.id] = product.referencePrice
    end

    local business: BusinessState = {
        id = bizId,
        name = name,
        ownerId = ownerId,
        category = category,
        neighbourhoodId = location.neighbourhoodId,
        locationId = locationId,
        isOpen = false,
        cash = startingCash,
        daysInArrears = 0,
        reputation = reputation or GameConfig.INITIAL_PLAYER_REPUTATION,
        cleanliness = 100,
        archetype = archetype,
        gridWidth = location.gridWidth,
        gridHeight = location.gridHeight,
        gridItems = {},
        storageInventory = {},
        displayInventory = {},
        prices = prices,
        staff = {},
        activeCampaigns = {},
        dailyPnL = LedgerUtils.newDailyPnL(world.clock.day),
        statsToday = LedgerUtils.newMarketStats(),
        statsLifetime = LedgerUtils.newMarketStats(),
        trafficLevel = "none",
        playerWorkingInside = false,
        playerCleaningCooldown = 0,
    }

    location.occupantBusinessId = bizId
    world.businesses[bizId] = business
    return business, nil
end

function BusinessEngine.rentBusinessForPlayer(
    world: WorldState,
    name: string,
    category: BusinessCategory,
    locationId: string,
    initialCapital: number
): (BusinessState?, string?)
    if not LedgerUtils.isValidPositiveNumber(initialCapital) then
        return nil, "Initial capital must be positive"
    end
    local location = world.locations[locationId]
    if not location then
        return nil, "Location not found"
    end
    if location.occupantBusinessId ~= nil then
        return nil, "Location already occupied"
    end

    -- Player pays first day's rent + initial capital from personal wallet
    local totalRequired = initialCapital + location.dailyRent
    if world.player.cash < totalRequired then
        return nil, "Insufficient personal Floreins for rent and initial capital"
    end

    local ok, err = LedgerUtils.applyPlayerCash(world, "CAPITAL_INJECTION", -totalRequired, false, {
        locationId = locationId,
        category = category,
    })
    if not ok then
        return nil, err
    end

    local biz, createErr = BusinessEngine.createBusiness(world, "player", name, category, locationId, initialCapital)
    if not biz then
        -- Refund if creation failed
        LedgerUtils.applyPlayerCash(world, "CAPITAL_INJECTION", totalRequired, true, { refund = true })
        return nil, createErr
    end

    LedgerUtils.recordTransaction(world, biz.id, "CAPITAL_INJECTION", initialCapital, biz.cash, { from = "player" })
    return biz, nil
end

function BusinessEngine.transferCapital(world: WorldState, businessId: string, amount: number, toBusiness: boolean): (boolean, string?)
    local biz = world.businesses[businessId]
    if not biz or biz.ownerId ~= "player" then
        return false, "Business not found or not owned by player"
    end
    if not LedgerUtils.isValidPositiveNumber(amount) then
        return false, "Amount must be positive"
    end

    if toBusiness then
        if world.player.cash < amount then
            return false, "Insufficient personal Floreins"
        end
        LedgerUtils.applyPlayerCash(world, "CAPITAL_INJECTION", -amount, false, { businessId = businessId })
        LedgerUtils.applyBusinessCash(world, biz, "CAPITAL_INJECTION", amount, true, { from = "player" })
    else
        if biz.cash < amount then
            return false, "Insufficient business Floreins"
        end
        LedgerUtils.applyBusinessCash(world, biz, "OWNER_DRAW", -amount, false, { to = "player" })
        LedgerUtils.applyPlayerCash(world, "OWNER_DRAW", amount, true, { businessId = businessId })
    end
    return true, nil
end

-- Grid helpers
function BusinessEngine.isTileFree(biz: BusinessState, x: number, y: number, ignoreItemId: string?): boolean
    if x < 1 or y < 1 or x > biz.gridWidth or y > biz.gridHeight then
        return false
    end
    for id, item in pairs(biz.gridItems) do
        if id ~= ignoreItemId and item.x == x and item.y == y then
            return false
        end
    end
    return true
end

function BusinessEngine.placeFurniture(
    world: WorldState,
    businessId: string,
    furnitureId: string,
    x: number,
    y: number,
    rotation: number?,
    freeForSetup: boolean?
): (GridItem?, string?)
    local biz = world.businesses[businessId]
    if not biz then
        return nil, "Business not found"
    end
    local def = BusinessCatalog.Furniture[furnitureId]
    if not def then
        return nil, "Unknown furniture"
    end
    if def.allowedCategories then
        local allowed = false
        for _, cat in ipairs(def.allowedCategories) do
            if cat == biz.category then
                allowed = true
                break
            end
        end
        if not allowed then
            return nil, "Furniture not allowed for this business category"
        end
    end
    if not BusinessEngine.isTileFree(biz, x, y, nil) then
        return nil, "Grid tile is out of bounds or occupied"
    end

    if not freeForSetup then
        local ok, err = LedgerUtils.applyBusinessCash(world, biz, "FURNITURE_BUY", -def.cost, false, {
            furnitureId = furnitureId,
        })
        if not ok then
            return nil, err
        end
    end

    local item: GridItem = {
        id = LedgerUtils.nextId(world, "item"),
        furnitureId = furnitureId,
        x = x,
        y = y,
        rotation = (rotation or 0) % 360,
    }
    biz.gridItems[item.id] = item
    return item, nil
end

function BusinessEngine.relocateFurniture(biz: BusinessState, itemId: string, newX: number, newY: number, newRotation: number?): (boolean, string?)
    local item = biz.gridItems[itemId]
    if not item then
        return false, "Item not found"
    end
    if not BusinessEngine.isTileFree(biz, newX, newY, itemId) then
        return false, "Target tile is out of bounds or occupied"
    end
    item.x = newX
    item.y = newY
    if newRotation then
        item.rotation = newRotation % 360
    end
    return true, nil
end

function BusinessEngine.countFurnitureKind(biz: BusinessState, kind: string): number
    local count = 0
    for _, item in pairs(biz.gridItems) do
        local def = BusinessCatalog.Furniture[item.furnitureId]
        if def and def.kind == kind then
            count += 1
        end
    end
    return count
end

function BusinessEngine.getTotalInventoryUnits(invMap: { [string]: { InventoryBatch } }): number
    local total = 0
    for _, batches in pairs(invMap) do
        for _, batch in ipairs(batches) do
            total += batch.quantity
        end
    end
    return total
end

function BusinessEngine.getStorageCapacity(biz: BusinessState): number
    local cap = 0
    for _, item in pairs(biz.gridItems) do
        local def = BusinessCatalog.Furniture[item.furnitureId]
        if def and def.kind == "StorageShelf" then
            cap += def.capacityBonus
        end
    end
    return cap
end

function BusinessEngine.getDisplayCapacity(biz: BusinessState): number
    local cap = 0
    for _, item in pairs(biz.gridItems) do
        local def = BusinessCatalog.Furniture[item.furnitureId]
        if def and def.kind == "DisplayShelf" then
            cap += def.capacityBonus
        end
    end
    return cap
end

function BusinessEngine.sellFurniture(world: WorldState, businessId: string, itemId: string): (boolean, string?)
    local biz = world.businesses[businessId]
    if not biz then
        return false, "Business not found"
    end
    local item = biz.gridItems[itemId]
    if not item then
        return false, "Item not found"
    end
    local def = BusinessCatalog.Furniture[item.furnitureId]
    if not def then
        return false, "Unknown furniture"
    end

    -- Prevent selling the last shelf if it would leave inventory exceeding remaining capacity
    if def.kind == "StorageShelf" then
        local remainingCap = BusinessEngine.getStorageCapacity(biz) - def.capacityBonus
        if BusinessEngine.getTotalInventoryUnits(biz.storageInventory) > remainingCap then
            return false, "Empty storage inventory before selling this storage shelf"
        end
    elseif def.kind == "DisplayShelf" then
        local remainingCap = BusinessEngine.getDisplayCapacity(biz) - def.capacityBonus
        if BusinessEngine.getTotalInventoryUnits(biz.displayInventory) > remainingCap then
            return false, "Empty display inventory before selling this display shelf"
        end
    end

    biz.gridItems[itemId] = nil
    local refund = math.floor(def.cost * GameConfig.FURNITURE_SELL_REFUND_RATE + 0.5)
    LedgerUtils.applyBusinessCash(world, biz, "FURNITURE_SELL", refund, true, { furnitureId = item.furnitureId })
    return true, nil
end

-- Inventory helpers
function BusinessEngine.addInventoryBatch(invMap: { [string]: { InventoryBatch } }, productId: string, qty: number, unitCost: number, freshness: number?)
    if qty <= 0 then
        return
    end
    if not invMap[productId] then
        invMap[productId] = {}
    end
    table.insert(invMap[productId], {
        productId = productId,
        quantity = qty,
        unitCost = unitCost,
        freshness = freshness or 100,
    })
end

function BusinessEngine.getProductQuantity(invMap: { [string]: { InventoryBatch } }, productId: string): number
    local batches = invMap[productId]
    if not batches then
        return 0
    end
    local sum = 0
    for _, b in ipairs(batches) do
        sum += b.quantity
    end
    return sum
end

function BusinessEngine.consumeDisplayStock(biz: BusinessState, productId: string, qty: number): (boolean, number, number)
    local batches = biz.displayInventory[productId]
    if not batches then
        return false, 0, 100
    end
    local available = BusinessEngine.getProductQuantity(biz.displayInventory, productId)
    if available < qty then
        return false, 0, 100
    end

    local remaining = qty
    local totalCost = 0
    local weightedFreshness = 0
    while remaining > 0 and #batches > 0 do
        local b = batches[1]
        local take = math.min(remaining, b.quantity)
        b.quantity -= take
        remaining -= take
        totalCost += take * b.unitCost
        weightedFreshness += take * b.freshness
        if b.quantity <= 0 then
            table.remove(batches, 1)
        end
    end

    return true, totalCost, weightedFreshness / qty
end

function BusinessEngine.transferStorageToDisplay(biz: BusinessState, productId: string, qty: number): (number, string?)
    if qty <= 0 then
        return 0, "Quantity must be positive"
    end
    local storageAvail = BusinessEngine.getProductQuantity(biz.storageInventory, productId)
    if storageAvail <= 0 then
        return 0, "Product not in storage"
    end
    local displaySpace = BusinessEngine.getDisplayCapacity(biz) - BusinessEngine.getTotalInventoryUnits(biz.displayInventory)
    if displaySpace <= 0 then
        return 0, "Display shelves are full"
    end

    local toMove = math.min(qty, storageAvail, displaySpace)
    local batches = biz.storageInventory[productId]
    local remaining = toMove
    while remaining > 0 and batches and #batches > 0 do
        local b = batches[1]
        local take = math.min(remaining, b.quantity)
        b.quantity -= take
        remaining -= take
        BusinessEngine.addInventoryBatch(biz.displayInventory, productId, take, b.unitCost, b.freshness)
        if b.quantity <= 0 then
            table.remove(batches, 1)
        end
    end
    return toMove, nil
end

function BusinessEngine.setProductPrice(biz: BusinessState, productId: string, newPrice: number): (boolean, string?)
    local product = BusinessCatalog.Products[productId]
    if not product or product.category ~= biz.category then
        return false, "Invalid product for this business category"
    end
    if not LedgerUtils.isValidPositiveNumber(newPrice) then
        return false, "Price must be a positive number"
    end
    biz.prices[productId] = math.floor(newPrice + 0.5)
    return true, nil
end

function BusinessEngine.getHourlyCapacity(biz: BusinessState): number
    local typeDef = BusinessCatalog.BusinessTypes[biz.category]
    local regPlaced = BusinessEngine.countFurnitureKind(biz, "Register")
    if regPlaced == 0 then
        return 0
    end

    local staffWorkers = 0
    local avgEff = 0
    for _, emp in pairs(biz.staff) do
        if emp.role == typeDef.primaryStaffRole then
            staffWorkers += 1
            avgEff += emp.efficiency
        end
    end

    local activeRegs = math.min(regPlaced, staffWorkers + (if biz.playerWorkingInside then 1 else 0))
    if activeRegs <= 0 then
        return 0
    end

    local eff = if staffWorkers > 0 then (avgEff / staffWorkers) else 1.0
    local checkoutCap = math.floor(activeRegs * typeDef.baseRegisterCapPerHour * eff)

    if typeDef.requiresPrep then
        local prepPlaced = BusinessEngine.countFurnitureKind(biz, "PrepStation")
        if prepPlaced == 0 then
            return 0
        end
        local activePrep = math.min(prepPlaced, staffWorkers + (if biz.playerWorkingInside then 1 else 0))
        local prepCap = math.floor(activePrep * typeDef.basePrepCapPerHour * eff)
        return math.min(checkoutCap, prepCap)
    end

    return checkoutCap
end

function BusinessEngine.getMarketingMultiplier(biz: BusinessState): number
    local mult = 1.0
    for _, camp in ipairs(biz.activeCampaigns) do
        mult = math.max(mult, camp.multiplier)
    end
    return mult
end

function BusinessEngine.startMarketingCampaign(world: WorldState, businessId: string, campaignId: string): (boolean, string?)
    local biz = world.businesses[businessId]
    if not biz then
        return false, "Business not found"
    end
    local def = BusinessCatalog.MarketingCampaigns[campaignId]
    if not def then
        return false, "Unknown marketing campaign"
    end
    if biz.daysInArrears > 0 then
        return false, "Cannot start marketing while business is in debt"
    end

    local ok, err = LedgerUtils.applyBusinessCash(world, biz, "MARKETING_CAMPAIGN", -def.cost, false, {
        campaignId = campaignId,
    })
    if not ok then
        return false, err
    end

    biz.dailyPnL.marketingCost += def.cost
    LedgerUtils.recomputePnL(biz.dailyPnL)

    table.insert(biz.activeCampaigns, {
        id = LedgerUtils.nextId(world, "camp"),
        campaignId = def.id,
        name = def.name,
        multiplier = def.multiplier,
        hoursRemaining = def.durationHours,
        dailyCost = def.cost,
    })
    return true, nil
end

function BusinessEngine.stepHourlyMaintenance(world: WorldState, biz: BusinessState)
    -- Tick active marketing campaigns
    for i = #biz.activeCampaigns, 1, -1 do
        biz.activeCampaigns[i].hoursRemaining -= 1
        if biz.activeCampaigns[i].hoursRemaining <= 0 then
            table.remove(biz.activeCampaigns, i)
        end
    end

    -- Track staff hours worked & apply Cleaner restoration
    local cleaners = 0
    for _, emp in pairs(biz.staff) do
        if biz.isOpen then
            emp.hoursWorkedToday += 1
        end
        if emp.role == "Cleaner" then
            cleaners += 1
        end
    end
    if cleaners > 0 and biz.cleanliness < 100 then
        biz.cleanliness = math.min(100, biz.cleanliness + cleaners * GameConfig.CLEANER_RESTORE_PER_HOUR)
    end

    -- Perishable freshness decay (FlowerShop)
    local typeDef = BusinessCatalog.BusinessTypes[biz.category]
    if typeDef.perishabilityEnabled then
        local function decayMap(invMap: { [string]: { InventoryBatch } })
            for productId, batches in pairs(invMap) do
                local prod = BusinessCatalog.Products[productId]
                local decayPerHour = if prod and prod.perishableHours then (100 / prod.perishableHours) else 2.5
                for i = #batches, 1, -1 do
                    batches[i].freshness -= decayPerHour
                    if batches[i].freshness <= 0 then
                        local expired = table.remove(batches, i)
                        if expired then
                            local writeOff = expired.quantity * expired.unitCost
                            biz.dailyPnL.spoilage += writeOff
                            LedgerUtils.recomputePnL(biz.dailyPnL)
                            LedgerUtils.recordTransaction(world, biz.id, "SPOILAGE_WRITE_OFF", 0, biz.cash, {
                                productId = productId,
                                qty = expired.quantity,
                                lossValue = writeOff,
                            })
                        end
                    end
                end
            end
        end
        decayMap(biz.storageInventory)
        decayMap(biz.displayInventory)
    end
end

function BusinessEngine.stepDayEnd(world: WorldState, biz: BusinessState)
    local location = world.locations[biz.locationId]
    if location then
        LedgerUtils.applyBusinessCash(world, biz, "RENT_PAYMENT", -location.dailyRent, true, {
            locationId = location.id,
        })
        biz.dailyPnL.rent += location.dailyRent
    end

    -- Prorated staff wages
    local totalWages = 0
    for _, emp in pairs(biz.staff) do
        local ratio = math.clamp(emp.hoursWorkedToday / 12, 0.25, 1.0)
        local wage = math.floor(emp.dailyWage * ratio + 0.5)
        totalWages += wage
        emp.hoursWorkedToday = 0
    end
    if totalWages > 0 then
        LedgerUtils.applyBusinessCash(world, biz, "STAFF_WAGE", -totalWages, true, {})
        biz.dailyPnL.wages += totalWages
    end

    -- Decor reputation nudge
    local decorCount = BusinessEngine.countFurnitureKind(biz, "Decor")
    if decorCount > 0 then
        biz.reputation = math.clamp(biz.reputation + math.min(1.5, decorCount * 0.4), GameConfig.REPUTATION_MIN, GameConfig.REPUTATION_MAX)
    end

    LedgerUtils.recomputePnL(biz.dailyPnL)

    if biz.cash < 0 then
        biz.daysInArrears += 1
    else
        biz.daysInArrears = 0
    end

    -- Reset daily PnL and daily stats for next day
    biz.dailyPnL = LedgerUtils.newDailyPnL(world.clock.day + 1)
    biz.statsToday = LedgerUtils.newMarketStats()
end

return BusinessEngine
