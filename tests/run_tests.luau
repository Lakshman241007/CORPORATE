--!strict

local WorldManager = require("../src/Server/Core/WorldManager")
local BusinessEngine = require("../src/Server/Core/BusinessEngine")
local DeliverySystem = require("../src/Server/Core/DeliverySystem")
local StaffSystem = require("../src/Server/Core/StaffSystem")
local PlayerStateEngine = require("../src/Server/Core/PlayerStateEngine")
local MarketStatsEngine = require("../src/Server/Core/MarketStatsEngine")
local GameConfig = require("../src/Shared/GameConfig")

local passed = 0
local failed = 0

local function assertTrue(cond: boolean, msg: string)
    if cond then
        passed += 1
    else
        failed += 1
        error("ASSERTION FAILED: " .. msg)
    end
end

local function assertEq(actual: any, expected: any, msg: string)
    if actual == expected then
        passed += 1
    else
        failed += 1
        error(string.format("ASSERTION FAILED (%s): expected %s, got %s", msg, tostring(expected), tostring(actual)))
    end
end

-- 1. World Creation & Pre-established NPCs
local world = WorldManager.createNewWorld(101)
WorldManager.registerWorld(world)
assertEq(world.player.cash, GameConfig.STARTING_PLAYER_CASH + GameConfig.UNCLE_GIFT_CASH, "Starting + Uncle cash")
assertTrue(#world.phoneInbox >= 2, "Welcome messages delivered")

local npcCount = 0
for _, biz in pairs(world.businesses) do
    if biz.ownerId ~= "player" then
        npcCount += 1
        assertTrue(biz.isOpen, "Pre-established NPC is open")
    end
end
assertEq(npcCount, 5, "5 pre-established NPC competitors seeded")

-- 2. Pause-on-disconnect & Time Scale (60s = 1h)
world.clock.paused = true
local hPaused = WorldManager.stepWorld(world, 120)
assertEq(hPaused, 0, "Paused world does not advance")
world.clock.paused = false
local hActive = WorldManager.stepWorld(world, 60)
assertEq(hActive, 1, "60 real seconds advances 1 in-game hour")

-- 3. Player NPC Job & Sleep
local cashBeforeJob = world.player.cash
local jobOk = PlayerStateEngine.workNpcJob(world, function(h)
    WorldManager.advanceWorldHours(world, h)
end)
assertTrue(jobOk, "Player worked NPC job")
assertEq(world.player.cash, cashBeforeJob + GameConfig.NPC_JOB_WAGE_PER_SHIFT, "NPC job wage credited")
assertEq(world.player.energy, GameConfig.MAX_ENERGY - GameConfig.NPC_JOB_ENERGY_COST, "NPC job drained energy")
PlayerStateEngine.sleep(world, function(h)
    WorldManager.advanceWorldHours(world, h)
end)
assertEq(world.player.energy, GameConfig.MAX_ENERGY, "Sleep restored energy")

-- 4. Rent Café, Grid Placement, Storage & Delivery
local cafe, rentErr = BusinessEngine.rentBusinessForPlayer(world, "Player Bean", "Cafe", "dt_cafe_2", 1400)
assertTrue(cafe ~= nil, "Player rented Cafe: " .. tostring(rentErr))
assert(cafe ~= nil)

local reg = BusinessEngine.placeFurniture(world, cafe.id, "cash_register", 1, 1, 0, false)
local prep = BusinessEngine.placeFurniture(world, cafe.id, "prep_station", 2, 1, 0, false)
local disp = BusinessEngine.placeFurniture(world, cafe.id, "display_shelf", 3, 1, 0, false)
assertTrue(reg ~= nil and prep ~= nil and disp ~= nil, "Placed register, prep, display")

-- Ordering without storage shelf must fail
local noStorageDel = DeliverySystem.orderWholesale(world, cafe.id, "espresso", 20)
assertTrue(noStorageDel == nil, "Cannot order without storage shelf")

local stor = BusinessEngine.placeFurniture(world, cafe.id, "storage_shelf", 4, 1, 0, false)
assertTrue(stor ~= nil, "Placed storage shelf")
assert(stor ~= nil)

local cashBeforeOrder = cafe.cash
local del, delErr = DeliverySystem.orderWholesale(world, cafe.id, "espresso", 20)
assertTrue(del ~= nil, "Ordered espresso: " .. tostring(delErr))
assertEq(cafe.cash, cashBeforeOrder - (20 * 18), "Cash flow deducted immediately on wholesale order")
assertEq(cafe.dailyPnL.cogs, 0, "COGS remains 0 until sold (Cash Flow != Profit)")

-- Selling occupied storage shelf after delivery should be blocked
WorldManager.advanceWorldHours(world, GameConfig.DELIVERY_DELAY_HOURS)
assertEq(BusinessEngine.getProductQuantity(cafe.storageInventory, "espresso"), 20, "Delivery arrived in storage")
local sellOccupiedOk = BusinessEngine.sellFurniture(world, cafe.id, stor.id)
assertTrue(not sellOccupiedOk, "Blocked selling non-empty storage shelf")

-- 5. Box Carrying & Stocking Display
assertTrue(PlayerStateEngine.enterLocation(world, cafe.locationId), "Entered Cafe")
assertTrue(PlayerStateEngine.pickUpBoxFromStorage(world, cafe.id, "espresso", 20), "Picked up box")
local exitWithBox = PlayerStateEngine.exitLocation(world)
assertTrue(not exitWithBox, "Cannot exit shop while carrying box")
local moved = PlayerStateEngine.stockDisplayFromBox(world)
assertEq(moved, 20, "Stocked 20 espresso onto display shelf")
assertTrue(world.player.carriedBox == nil, "Box cleared after stocking")

-- 6. Staff & Multi-Hour Market Simulation
local wrongStaff = StaffSystem.hireStaff(world, cafe.id, "CustomerService")
assertTrue(wrongStaff == nil, "Cafe rejects CustomerService, requires Barista")
assertTrue(BusinessEngine.transferCapital(world, cafe.id, 300, true), "Injected 300 Fl capital for hiring")
local barista, hireErr = StaffSystem.hireStaff(world, cafe.id, "Barista")
assertTrue(barista ~= nil, "Hired Barista: " .. tostring(hireErr))
cafe.isOpen = true

WorldManager.advanceWorldHours(world, 14)
local report = MarketStatsEngine.getCompetitorReport(world, cafe.id)
assertTrue(report ~= nil, "Market report generated")
assert(report ~= nil)
assertTrue(cafe.statsLifetime.visits > 0, "Cafe received customer visits")
assertTrue(cafe.statsLifetime.unitsSold > 0, "Cafe converted visits into sales")
assertTrue(cafe.dailyPnL.cogs > 0, "COGS recorded upon sales")
assertEq(#report.competitors, 1, "Downtown Cafe only competes with Downtown Cafe (Bean & Co.)")

-- 7. Exploit Checks: Negative Price & Firing Staff Proration
local badPrice = BusinessEngine.setProductPrice(cafe, "espresso", -10)
assertTrue(not badPrice, "Negative price rejected")

-- 8. Multi-shop ownership (withdraw profit from Cafe -> rent GiftShop)
PlayerStateEngine.exitLocation(world)
assertTrue(BusinessEngine.transferCapital(world, cafe.id, 400, false), "Withdrew 400 Fl profit from Cafe")
local giftShop, giftErr = BusinessEngine.rentBusinessForPlayer(world, "My Gifts", "GiftShop", "dt_gift_1", 500)
assertTrue(giftShop ~= nil, "Player rented second shop (GiftShop): " .. tostring(giftErr))

print(string.format("[TESTS PASSED] %d assertions passed, %d failed.", passed, failed))
