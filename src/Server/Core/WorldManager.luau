--!strict

local Shared = if game then game:GetService("ReplicatedStorage"):WaitForChild("Shared") else nil
local Types = if Shared then require(Shared:WaitForChild("Types")) else require("../../Shared/Types")
local GameConfig = if Shared then require(Shared:WaitForChild("GameConfig")) else require("../../Shared/GameConfig")
local BusinessCatalog = if Shared then require(Shared:WaitForChild("BusinessCatalog")) else require("../../Shared/BusinessCatalog")

local LedgerUtils = require(script and script.Parent.LedgerUtils or "./LedgerUtils")
local SimClock = require(script and script.Parent.SimClock or "./SimClock")
local BusinessEngine = require(script and script.Parent.BusinessEngine or "./BusinessEngine")
local CustomerDemandEngine = require(script and script.Parent.CustomerDemandEngine or "./CustomerDemandEngine")
local MarketStatsEngine = require(script and script.Parent.MarketStatsEngine or "./MarketStatsEngine")
local CompetitorSimEngine = require(script and script.Parent.CompetitorSimEngine or "./CompetitorSimEngine")
local DeliverySystem = require(script and script.Parent.DeliverySystem or "./DeliverySystem")
local PhoneSystem = require(script and script.Parent.PhoneSystem or "./PhoneSystem")
local PlayerStateEngine = require(script and script.Parent.PlayerStateEngine or "./PlayerStateEngine")

type WorldState = Types.WorldState

local WorldManager = {}

local worlds: { [number]: WorldState } = {}

local function createInitialLocations(): { [string]: Types.LocationSlot }
    local map: { [string]: Types.LocationSlot } = {}
    for _, loc in ipairs(BusinessCatalog.Locations) do
        map[loc.id] = {
            id = loc.id,
            name = loc.name,
            neighbourhoodId = loc.neighbourhoodId,
            dailyRent = loc.dailyRent,
            accessibility = loc.accessibility,
            gridWidth = loc.gridWidth,
            gridHeight = loc.gridHeight,
            occupantBusinessId = nil,
        }
    end
    return map
end

function WorldManager.createNewWorld(userId: number): WorldState
    local world: WorldState = {
        version = GameConfig.SAVE_VERSION,
        userId = userId,
        clock = SimClock.newState(),
        player = {
            userId = userId,
            cash = GameConfig.STARTING_PLAYER_CASH,
            energy = GameConfig.MAX_ENERGY,
            maxEnergy = GameConfig.MAX_ENERGY,
            currentLocationId = nil,
            carriedBox = nil,
            uncleGiftClaimed = false,
            totalJobsWorked = 0,
        },
        locations = createInitialLocations(),
        businesses = {},
        pendingDeliveries = {},
        phoneInbox = {},
        ledger = {},
        marketTrendSeed = userId % 97,
        nextIdCounter = 0,
    }

    LedgerUtils.recordTransaction(world, "player", "INITIAL_GRANT", GameConfig.STARTING_PLAYER_CASH, world.player.cash, {})
    PhoneSystem.sendWelcomeMessages(world)
    CompetitorSimEngine.seedInitialCompetitors(world)
    return world
end

function WorldManager.registerWorld(world: WorldState)
    world.clock.paused = false
    worlds[world.userId] = world
end

function WorldManager.getWorld(userId: number): WorldState?
    return worlds[userId]
end

function WorldManager.getAllWorlds(): { [number]: WorldState }
    return worlds
end

function WorldManager.unloadWorld(userId: number): WorldState?
    local world = worlds[userId]
    if world then
        world.clock.paused = true
        worlds[userId] = nil
    end
    return world
end

function WorldManager.onHourTick(world: WorldState)
    DeliverySystem.stepHour(world)
    PlayerStateEngine.stepHour(world)
    for _, biz in pairs(world.businesses) do
        BusinessEngine.stepHourlyMaintenance(world, biz)
    end
    CustomerDemandEngine.stepHour(world)
    MarketStatsEngine.recomputeAll(world)
end

function WorldManager.onDayEnd(world: WorldState)
    for _, biz in pairs(world.businesses) do
        BusinessEngine.stepDayEnd(world, biz)
    end
    CompetitorSimEngine.stepDayEnd(world)
    MarketStatsEngine.recomputeAll(world)
end

function WorldManager.stepWorld(world: WorldState, dt: number): (number, number)
    return SimClock.step(world, dt, WorldManager.onHourTick, WorldManager.onDayEnd)
end

function WorldManager.advanceWorldHours(world: WorldState, hours: number)
    SimClock.advanceHours(world, hours, WorldManager.onHourTick, WorldManager.onDayEnd)
end

return WorldManager
