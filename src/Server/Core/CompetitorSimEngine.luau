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
type NpcArchetype = Types.NpcArchetype

local CompetitorSimEngine = {}

local PRE_ESTABLISHED_NPCS: {
    { name: string, category: BusinessCategory, locationId: string, archetype: NpcArchetype, startingCash: number, reputation: number }
} = {
    { name = "Bean & Co.", category = "Cafe", locationId = "dt_cafe_1", archetype = "Balanced", startingCash = 2400, reputation = 64 },
    { name = "Burger Dash", category = "FastFood", locationId = "dt_fastfood_1", archetype = "Budget", startingCash = 2600, reputation = 58 },
    { name = "Flora Boutique", category = "FlowerShop", locationId = "sub_flower_1", archetype = "Premium", startingCash = 2200, reputation = 72 },
    { name = "Curio Corner", category = "GiftShop", locationId = "sub_gift_1", archetype = "Balanced", startingCash = 2000, reputation = 60 },
    { name = "Urban Thread", category = "ClothingStore", locationId = "dt_clothing_1", archetype = "Premium", startingCash = 3200, reputation = 68 },
}

local function setupEstablishedNpcBusiness(
    world: WorldState,
    spec: { name: string, category: BusinessCategory, locationId: string, archetype: NpcArchetype, startingCash: number, reputation: number }
)
    local npcId = LedgerUtils.nextId(world, "npc")
    local biz = BusinessEngine.createBusiness(
        world,
        npcId,
        spec.name,
        spec.category,
        spec.locationId,
        spec.startingCash,
        spec.reputation,
        spec.archetype
    )
    if not biz then
        return
    end

    local typeDef = BusinessCatalog.BusinessTypes[biz.category]
    -- Place pre-established equipment (freeForSetup = true since already established)
    BusinessEngine.placeFurniture(world, biz.id, "cash_register", 1, 1, 0, true)
    BusinessEngine.placeFurniture(world, biz.id, "display_shelf", 2, 1, 0, true)
    BusinessEngine.placeFurniture(world, biz.id, "storage_shelf", 3, 1, 0, true)
    if typeDef.requiresPrep then
        BusinessEngine.placeFurniture(world, biz.id, "prep_station", 1, 2, 0, true)
    end
    if spec.archetype == "Premium" then
        BusinessEngine.placeFurniture(world, biz.id, "pixel_plant", 4, 1, 0, true)
    end

    -- Pre-hire primary staff + cleaner
    local roleDef = BusinessCatalog.StaffRoles[typeDef.primaryStaffRole]
    local empId = LedgerUtils.nextId(world, "emp")
    biz.staff[empId] = {
        id = empId,
        name = spec.name .. " Staff",
        role = typeDef.primaryStaffRole,
        dailyWage = roleDef.dailyWage,
        efficiency = if spec.archetype == "Premium" then 1.15 else 1.0,
        hoursWorkedToday = 0,
        hiredDay = 1,
    }
    if spec.archetype ~= "Budget" then
        local clDef = BusinessCatalog.StaffRoles.Cleaner
        local clId = LedgerUtils.nextId(world, "emp")
        biz.staff[clId] = {
            id = clId,
            name = spec.name .. " Cleaner",
            role = "Cleaner",
            dailyWage = clDef.dailyWage,
            efficiency = 1.0,
            hoursWorkedToday = 0,
            hiredDay = 1,
        }
    end

    -- Pre-stock display shelves & set archetype prices
    local priceFactor = if spec.archetype == "Budget" then 0.88 elseif spec.archetype == "Premium" then 1.18 else 1.0
    for _, prod in ipairs(BusinessCatalog.getProductsForCategory(biz.category)) do
        biz.prices[prod.id] = math.max(math.floor(prod.wholesaleCost * 1.1), math.floor(prod.referencePrice * priceFactor + 0.5))
        BusinessEngine.addInventoryBatch(biz.displayInventory, prod.id, prod.minOrderQty, prod.wholesaleCost, 100)
    end

    biz.isOpen = true
end

function CompetitorSimEngine.seedInitialCompetitors(world: WorldState)
    for _, spec in ipairs(PRE_ESTABLISHED_NPCS) do
        local loc = world.locations[spec.locationId]
        if loc and loc.occupantBusinessId == nil then
            setupEstablishedNpcBusiness(world, spec)
        end
    end
end

function CompetitorSimEngine.stepDayEnd(world: WorldState)
    for _, biz in pairs(world.businesses) do
        if biz.ownerId == "player" then
            continue
        end

        -- 1. Insolvency check
        if biz.daysInArrears >= GameConfig.NPC_INSOLVENCY_DAYS_LIMIT then
            biz.isOpen = false
            continue
        end
        biz.isOpen = true

        -- 2. Batch restock (paying real wholesale cost)
        if biz.daysInArrears == 0 then
            local products = BusinessCatalog.getProductsForCategory(biz.category)
            local displaySpace = BusinessEngine.getDisplayCapacity(biz) - BusinessEngine.getTotalInventoryUnits(biz.displayInventory)
            for _, prod in ipairs(products) do
                local currentQty = BusinessEngine.getProductQuantity(biz.displayInventory, prod.id)
                local targetQty = prod.minOrderQty
                if currentQty < math.floor(targetQty * 0.5) and displaySpace >= prod.minOrderQty then
                    local cost = prod.minOrderQty * prod.wholesaleCost
                    if biz.cash >= cost + 250 then
                        local ok = LedgerUtils.applyBusinessCash(world, biz, "WHOLESALE_ORDER", -cost, false, {
                            productId = prod.id,
                            qty = prod.minOrderQty,
                            npcBatch = true,
                        })
                        if ok then
                            BusinessEngine.addInventoryBatch(biz.displayInventory, prod.id, prod.minOrderQty, prod.wholesaleCost, 100)
                            displaySpace -= prod.minOrderQty
                        end
                    end
                end
            end
        end

        -- 3. Bounded price adaptation (never below wholesaleCost * 1.05)
        for _, prod in ipairs(BusinessCatalog.getProductsForCategory(biz.category)) do
            local curPrice = biz.prices[prod.id] or prod.referencePrice
            local minFloor = math.ceil(prod.wholesaleCost * 1.05)
            local maxCap = math.floor(prod.referencePrice * 1.6)
            if biz.statsToday.lostSalesOverpriced > 2 then
                biz.prices[prod.id] = math.max(minFloor, math.floor(curPrice * 0.96 + 0.5))
            elseif biz.statsToday.unitsSold > 8 and curPrice < prod.referencePrice * 1.15 then
                biz.prices[prod.id] = math.min(maxCap, math.floor(curPrice * 1.03 + 0.5))
            end
        end

        -- 4. Optional marketing if profitable and share is low
        if biz.daysInArrears == 0 and biz.cash > 2200 and #biz.activeCampaigns == 0 and biz.statsToday.marketShare < 0.35 then
            BusinessEngine.startMarketingCampaign(world, biz.id, "flyers")
        end
    end
end

return CompetitorSimEngine
