--!strict

local Shared = if game then game:GetService("ReplicatedStorage"):WaitForChild("Shared") else nil
local Types = if Shared then require(Shared:WaitForChild("Types")) else require("../../Shared/Types")
local GameConfig = if Shared then require(Shared:WaitForChild("GameConfig")) else require("../../Shared/GameConfig")
local LedgerUtils = require(script and script.Parent.LedgerUtils or "./LedgerUtils")
local BusinessEngine = require(script and script.Parent.BusinessEngine or "./BusinessEngine")

type WorldState = Types.WorldState

local PlayerStateEngine = {}

function PlayerStateEngine.enterLocation(world: WorldState, locationId: string): (boolean, string?)
    if world.player.carriedBox ~= nil then
        return false, "Drop or stock your carried box before leaving the current shop"
    end
    local loc = world.locations[locationId]
    if not loc then
        return false, "Location does not exist"
    end
    world.player.currentLocationId = locationId
    return true, nil
end

function PlayerStateEngine.exitLocation(world: WorldState): (boolean, string?)
    if world.player.carriedBox ~= nil then
        return false, "Drop or stock your carried box before exiting the shop"
    end
    if world.player.currentLocationId then
        local loc = world.locations[world.player.currentLocationId]
        if loc and loc.occupantBusinessId then
            local biz = world.businesses[loc.occupantBusinessId]
            if biz then
                biz.playerWorkingInside = false
            end
        end
    end
    world.player.currentLocationId = nil
    return true, nil
end

function PlayerStateEngine.pickUpBoxFromStorage(world: WorldState, businessId: string, productId: string, qty: number): (boolean, string?)
    if world.player.carriedBox ~= nil then
        return false, "Already carrying a box"
    end
    local biz = world.businesses[businessId]
    if not biz or biz.ownerId ~= "player" then
        return false, "Business not found or not owned by player"
    end
    if world.player.currentLocationId ~= biz.locationId then
        return false, "Must be inside the shop to pick up boxes"
    end
    if qty <= 0 or math.floor(qty) ~= qty then
        return false, "Quantity must be a positive integer"
    end
    local avail = BusinessEngine.getProductQuantity(biz.storageInventory, productId)
    if avail <= 0 then
        return false, "Product not in storage"
    end

    local toTake = math.min(qty, avail)
    local batches = biz.storageInventory[productId]
    local remaining = toTake
    local weightedCost = 0
    local weightedFresh = 0
    while remaining > 0 and batches and #batches > 0 do
        local b = batches[1]
        local take = math.min(remaining, b.quantity)
        b.quantity -= take
        remaining -= take
        weightedCost += take * b.unitCost
        weightedFresh += take * b.freshness
        if b.quantity <= 0 then
            table.remove(batches, 1)
        end
    end

    world.player.carriedBox = {
        businessId = businessId,
        productId = productId,
        quantity = toTake,
        unitCost = weightedCost / toTake,
        freshness = weightedFresh / toTake,
    }
    return true, nil
end

function PlayerStateEngine.stockDisplayFromBox(world: WorldState): (number, string?)
    local box = world.player.carriedBox
    if not box then
        return 0, "Not carrying a box"
    end
    local biz = world.businesses[box.businessId]
    if not biz or world.player.currentLocationId ~= biz.locationId then
        return 0, "Must be inside the matching shop"
    end

    local displaySpace = BusinessEngine.getDisplayCapacity(biz) - BusinessEngine.getTotalInventoryUnits(biz.displayInventory)
    if displaySpace <= 0 then
        return 0, "Display shelves are full"
    end

    local toPlace = math.min(box.quantity, displaySpace)
    BusinessEngine.addInventoryBatch(biz.displayInventory, box.productId, toPlace, box.unitCost, box.freshness)
    box.quantity -= toPlace
    if box.quantity <= 0 then
        world.player.carriedBox = nil
    end
    return toPlace, nil
end

function PlayerStateEngine.dropBoxToStorage(world: WorldState): (boolean, string?)
    local box = world.player.carriedBox
    if not box then
        return false, "Not carrying a box"
    end
    local biz = world.businesses[box.businessId]
    if not biz then
        world.player.carriedBox = nil
        return true, nil
    end
    BusinessEngine.addInventoryBatch(biz.storageInventory, box.productId, box.quantity, box.unitCost, box.freshness)
    world.player.carriedBox = nil
    return true, nil
end

function PlayerStateEngine.setWorkingRegister(world: WorldState, businessId: string, working: boolean): (boolean, string?)
    local biz = world.businesses[businessId]
    if not biz or biz.ownerId ~= "player" then
        return false, "Business not found or not owned by player"
    end
    if working and world.player.currentLocationId ~= biz.locationId then
        return false, "Must be inside the shop to work the register"
    end
    if working and world.player.energy < GameConfig.MANUAL_REGISTER_ENERGY_PER_HOUR then
        return false, "Not enough energy—rest or sleep first"
    end
    biz.playerWorkingInside = working
    return true, nil
end

function PlayerStateEngine.manualClean(world: WorldState, businessId: string): (boolean, string?)
    local biz = world.businesses[businessId]
    if not biz or biz.ownerId ~= "player" then
        return false, "Business not found or not owned by player"
    end
    if world.player.currentLocationId ~= biz.locationId then
        return false, "Must be inside the shop to clean"
    end
    if world.player.energy < GameConfig.MANUAL_CLEAN_ENERGY_COST then
        return false, "Not enough energy to clean"
    end
    world.player.energy = math.max(0, world.player.energy - GameConfig.MANUAL_CLEAN_ENERGY_COST)
    biz.cleanliness = math.min(100, biz.cleanliness + GameConfig.MANUAL_CLEAN_RESTORE)
    return true, nil
end

function PlayerStateEngine.stepHour(world: WorldState)
    for _, biz in pairs(world.businesses) do
        if biz.ownerId == "player" and biz.playerWorkingInside then
            if world.player.energy >= GameConfig.MANUAL_REGISTER_ENERGY_PER_HOUR then
                world.player.energy -= GameConfig.MANUAL_REGISTER_ENERGY_PER_HOUR
            else
                biz.playerWorkingInside = false
            end
        end
    end
end

function PlayerStateEngine.workNpcJob(world: WorldState, advanceHoursFn: (number) -> ()): (boolean, string?)
    if world.player.energy < GameConfig.NPC_JOB_ENERGY_COST then
        return false, "Not enough energy to work a shift"
    end
    if world.player.carriedBox ~= nil then
        return false, "Put down your carried box first"
    end
    world.player.energy -= GameConfig.NPC_JOB_ENERGY_COST
    world.player.totalJobsWorked += 1
    advanceHoursFn(GameConfig.NPC_JOB_SHIFT_HOURS)
    LedgerUtils.applyPlayerCash(world, "NPC_JOB_WAGE", GameConfig.NPC_JOB_WAGE_PER_SHIFT, true, {
        shiftHours = GameConfig.NPC_JOB_SHIFT_HOURS,
    })
    return true, nil
end

function PlayerStateEngine.sleep(world: WorldState, advanceHoursFn: (number) -> ()): boolean
    advanceHoursFn(GameConfig.SLEEP_ADVANCE_HOURS)
    world.player.energy = GameConfig.MAX_ENERGY
    return true
end

return PlayerStateEngine
