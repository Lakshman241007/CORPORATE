--!strict

local Shared = if game then game:GetService("ReplicatedStorage"):WaitForChild("Shared") else nil
local Types = if Shared then require(Shared:WaitForChild("Types")) else require("../../Shared/Types")
local GameConfig = if Shared then require(Shared:WaitForChild("GameConfig")) else require("../../Shared/GameConfig")
local BusinessCatalog = if Shared then require(Shared:WaitForChild("BusinessCatalog")) else require("../../Shared/BusinessCatalog")
local LedgerUtils = require(script and script.Parent.LedgerUtils or "./LedgerUtils")
local BusinessEngine = require(script and script.Parent.BusinessEngine or "./BusinessEngine")
local PhoneSystem = require(script and script.Parent.PhoneSystem or "./PhoneSystem")

type WorldState = Types.WorldState
type PendingDelivery = Types.PendingDelivery

local DeliverySystem = {}

function DeliverySystem.orderWholesale(world: WorldState, businessId: string, productId: string, qty: number): (PendingDelivery?, string?)
    local biz = world.businesses[businessId]
    if not biz or biz.ownerId ~= "player" then
        return nil, "Business not found or not owned by player"
    end
    local prod = BusinessCatalog.Products[productId]
    if not prod or prod.category ~= biz.category then
        return nil, "Invalid product for this business category"
    end
    if not LedgerUtils.isValidPositiveNumber(qty) or math.floor(qty) ~= qty then
        return nil, "Quantity must be a positive integer"
    end
    if qty < prod.minOrderQty then
        return nil, string.format("Minimum order quantity is %d", prod.minOrderQty)
    end
    if biz.daysInArrears > 0 then
        return nil, "Cannot order inventory while business is in debt"
    end

    -- Ensure business has a Storage Shelf with capacity
    local storageCap = BusinessEngine.getStorageCapacity(biz)
    if storageCap <= 0 then
        return nil, "Place a Storage Shelf in your shop before ordering inventory"
    end
    local currentStorage = BusinessEngine.getTotalInventoryUnits(biz.storageInventory)
    local inTransit = 0
    for _, d in ipairs(world.pendingDeliveries) do
        if d.businessId == businessId then
            inTransit += d.quantity
        end
    end
    if currentStorage + inTransit + qty > storageCap then
        return nil, "Not enough Storage Shelf capacity for this order"
    end

    local totalCost = qty * prod.wholesaleCost
    local ok, err = LedgerUtils.applyBusinessCash(world, biz, "WHOLESALE_ORDER", -totalCost, false, {
        productId = productId,
        qty = qty,
    })
    if not ok then
        return nil, err
    end

    local delivery: PendingDelivery = {
        id = LedgerUtils.nextId(world, "del"),
        businessId = businessId,
        productId = productId,
        quantity = qty,
        unitCost = prod.wholesaleCost,
        totalCost = totalCost,
        hoursRemaining = GameConfig.DELIVERY_DELAY_HOURS,
    }
    table.insert(world.pendingDeliveries, delivery)
    return delivery, nil
end

function DeliverySystem.stepHour(world: WorldState)
    for i = #world.pendingDeliveries, 1, -1 do
        local del = world.pendingDeliveries[i]
        del.hoursRemaining -= 1
        if del.hoursRemaining <= 0 then
            local biz = world.businesses[del.businessId]
            if biz then
                local freeSpace = BusinessEngine.getStorageCapacity(biz) - BusinessEngine.getTotalInventoryUnits(biz.storageInventory)
                if freeSpace >= del.quantity then
                    BusinessEngine.addInventoryBatch(biz.storageInventory, del.productId, del.quantity, del.unitCost, 100)
                    table.remove(world.pendingDeliveries, i)
                    local prod = BusinessCatalog.Products[del.productId]
                    local prodName = if prod then prod.name else del.productId
                    PhoneSystem.pushMessage(
                        world,
                        "SwiftFreight Logistics",
                        "Order Delivered",
                        string.format("Your order of %dx %s has arrived at %s's storage shelves.", del.quantity, prodName, biz.name),
                        "delivery"
                    )
                else
                    -- Keep in pending queue at 0h until player frees storage space
                    del.hoursRemaining = 0
                end
            else
                table.remove(world.pendingDeliveries, i)
            end
        end
    end
end

return DeliverySystem
