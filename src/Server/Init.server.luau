--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local GameConfig = require(Shared:WaitForChild("GameConfig"))
local Remotes = require(Shared:WaitForChild("Remotes"))

local Core = script.Parent:WaitForChild("Core")
local WorldManager = require(Core:WaitForChild("WorldManager"))
local PersistenceService = require(Core:WaitForChild("PersistenceService"))
local LeaderboardService = require(Core:WaitForChild("LeaderboardService"))
local BusinessEngine = require(Core:WaitForChild("BusinessEngine"))
local DeliverySystem = require(Core:WaitForChild("DeliverySystem"))
local StaffSystem = require(Core:WaitForChild("StaffSystem"))
local PlayerStateEngine = require(Core:WaitForChild("PlayerStateEngine"))
local PhoneSystem = require(Core:WaitForChild("PhoneSystem"))
local MarketStatsEngine = require(Core:WaitForChild("MarketStatsEngine"))

-- Create RemoteEvents & RemoteFunctions
local remotesFolder = Instance.new("Folder")
remotesFolder.Name = Remotes.FOLDER_NAME
remotesFolder.Parent = ReplicatedStorage

local worldSyncEvent = Instance.new("RemoteEvent")
worldSyncEvent.Name = Remotes.Events.WorldStateSync
worldSyncEvent.Parent = remotesFolder

local phoneNotifyEvent = Instance.new("RemoteEvent")
phoneNotifyEvent.Name = Remotes.Events.PhoneNotification
phoneNotifyEvent.Parent = remotesFolder

local function syncToPlayer(player: Player)
    local world = WorldManager.getWorld(player.UserId)
    if world then
        LeaderboardService.updatePlayer(player, world)
        worldSyncEvent:FireClient(player, world)
    end
end

local function registerFunction(name: string, handler: (Player, ...any) -> ...any)
    local rf = Instance.new("RemoteFunction")
    rf.Name = name
    rf.Parent = remotesFolder
    rf.OnServerInvoke = function(player: Player, ...: any)
        local world = WorldManager.getWorld(player.UserId)
        if not world then
            return false, "World not loaded"
        end
        return handler(player, world, ...)
    end
end

-- Player Lifecycle (Isolated Worlds + Pause on Disconnect)
Players.PlayerAdded:Connect(function(player: Player)
    LeaderboardService.setupPlayer(player)
    local saved = PersistenceService.loadWorld(player.UserId)
    local world = saved or WorldManager.createNewWorld(player.UserId)
    WorldManager.registerWorld(world)
    syncToPlayer(player)
end)

Players.PlayerRemoving:Connect(function(player: Player)
    local world = WorldManager.unloadWorld(player.UserId)
    if world then
        PersistenceService.saveWorld(world)
    end
end)

game:BindToClose(function()
    for _, world in pairs(WorldManager.getAllWorlds()) do
        world.clock.paused = true
        PersistenceService.saveWorld(world)
    end
end)

-- Simulation Loop + Periodic Autosave
local autosaveTimer = 0
RunService.Heartbeat:Connect(function(dt: number)
    autosaveTimer += dt
    local shouldAutosave = autosaveTimer >= GameConfig.AUTOSAVE_INTERVAL_SECONDS
    if shouldAutosave then
        autosaveTimer = 0
    end

    for _, player in ipairs(Players:GetPlayers()) do
        local world = WorldManager.getWorld(player.UserId)
        if world then
            local hours = WorldManager.stepWorld(world, dt)
            if hours > 0 then
                syncToPlayer(player)
            end
            if shouldAutosave then
                PersistenceService.saveWorld(world)
            end
        end
    end
end)

-- Validated Server-Authoritative Remote Handlers
registerFunction(Remotes.Functions.GetWorldSnapshot, function(_player, world)
    return true, world
end)

registerFunction(Remotes.Functions.RentBusiness, function(player, world, name, category, locationId, initialCapital)
    if type(name) ~= "string" or type(category) ~= "string" or type(locationId) ~= "string" or type(initialCapital) ~= "number" then
        return false, "Invalid arguments"
    end
    local biz, err = BusinessEngine.rentBusinessForPlayer(world, name, category :: any, locationId, initialCapital)
    if biz then
        syncToPlayer(player)
    end
    return biz ~= nil, biz or err
end)

registerFunction(Remotes.Functions.SetBusinessOpen, function(player, world, businessId, isOpen)
    local biz = world.businesses[businessId]
    if not biz or biz.ownerId ~= "player" or type(isOpen) ~= "boolean" then
        return false, "Invalid business or arguments"
    end
    biz.isOpen = isOpen
    syncToPlayer(player)
    return true, nil
end)

registerFunction(Remotes.Functions.PlaceFurniture, function(player, world, businessId, furnitureId, x, y, rotation)
    local biz = world.businesses[businessId]
    if not biz or biz.ownerId ~= "player" then
        return false, "Business not found"
    end
    if type(furnitureId) ~= "string" or type(x) ~= "number" or type(y) ~= "number" then
        return false, "Invalid arguments"
    end
    local item, err = BusinessEngine.placeFurniture(world, businessId, furnitureId, x, y, rotation, false)
    if item then
        syncToPlayer(player)
    end
    return item ~= nil, item or err
end)

registerFunction(Remotes.Functions.RelocateFurniture, function(player, world, businessId, itemId, newX, newY, newRotation)
    local biz = world.businesses[businessId]
    if not biz or biz.ownerId ~= "player" then
        return false, "Business not found"
    end
    local ok, err = BusinessEngine.relocateFurniture(biz, itemId, newX, newY, newRotation)
    if ok then
        syncToPlayer(player)
    end
    return ok, err
end)

registerFunction(Remotes.Functions.SellFurniture, function(player, world, businessId, itemId)
    local biz = world.businesses[businessId]
    if not biz or biz.ownerId ~= "player" then
        return false, "Business not found"
    end
    local ok, err = BusinessEngine.sellFurniture(world, businessId, itemId)
    if ok then
        syncToPlayer(player)
    end
    return ok, err
end)

registerFunction(Remotes.Functions.SetProductPrice, function(player, world, businessId, productId, newPrice)
    local biz = world.businesses[businessId]
    if not biz or biz.ownerId ~= "player" or type(productId) ~= "string" or type(newPrice) ~= "number" then
        return false, "Invalid arguments"
    end
    local ok, err = BusinessEngine.setProductPrice(biz, productId, newPrice)
    if ok then
        syncToPlayer(player)
    end
    return ok, err
end)

registerFunction(Remotes.Functions.OrderWholesale, function(player, world, businessId, productId, qty)
    local del, err = DeliverySystem.orderWholesale(world, businessId, productId, qty)
    if del then
        syncToPlayer(player)
    end
    return del ~= nil, del or err
end)

registerFunction(Remotes.Functions.TransferCapital, function(player, world, businessId, amount, toBusiness)
    local ok, err = BusinessEngine.transferCapital(world, businessId, amount, toBusiness)
    if ok then
        syncToPlayer(player)
    end
    return ok, err
end)

registerFunction(Remotes.Functions.HireStaff, function(player, world, businessId, role)
    local emp, err = StaffSystem.hireStaff(world, businessId, role)
    if emp then
        syncToPlayer(player)
    end
    return emp ~= nil, emp or err
end)

registerFunction(Remotes.Functions.FireStaff, function(player, world, businessId, employeeId)
    local ok, err = StaffSystem.fireStaff(world, businessId, employeeId)
    if ok then
        syncToPlayer(player)
    end
    return ok, err
end)

registerFunction(Remotes.Functions.StartMarketing, function(player, world, businessId, campaignId)
    local biz = world.businesses[businessId]
    if not biz or biz.ownerId ~= "player" then
        return false, "Business not found"
    end
    local ok, err = BusinessEngine.startMarketingCampaign(world, businessId, campaignId)
    if ok then
        syncToPlayer(player)
    end
    return ok, err
end)

registerFunction(Remotes.Functions.EnterLocation, function(player, world, locationId)
    local ok, err = PlayerStateEngine.enterLocation(world, locationId)
    if ok then
        syncToPlayer(player)
    end
    return ok, err
end)

registerFunction(Remotes.Functions.ExitLocation, function(player, world)
    local ok, err = PlayerStateEngine.exitLocation(world)
    if ok then
        syncToPlayer(player)
    end
    return ok, err
end)

registerFunction(Remotes.Functions.PickUpBoxFromStorage, function(player, world, businessId, productId, qty)
    local ok, err = PlayerStateEngine.pickUpBoxFromStorage(world, businessId, productId, qty)
    if ok then
        syncToPlayer(player)
    end
    return ok, err
end)

registerFunction(Remotes.Functions.StockDisplayFromBox, function(player, world)
    local moved, err = PlayerStateEngine.stockDisplayFromBox(world)
    if moved > 0 then
        syncToPlayer(player)
    end
    return moved > 0, moved, err
end)

registerFunction(Remotes.Functions.DropBoxToStorage, function(player, world)
    local ok, err = PlayerStateEngine.dropBoxToStorage(world)
    if ok then
        syncToPlayer(player)
    end
    return ok, err
end)

registerFunction(Remotes.Functions.SetWorkingRegister, function(player, world, businessId, working)
    local ok, err = PlayerStateEngine.setWorkingRegister(world, businessId, working)
    if ok then
        syncToPlayer(player)
    end
    return ok, err
end)

registerFunction(Remotes.Functions.ManualClean, function(player, world, businessId)
    local ok, err = PlayerStateEngine.manualClean(world, businessId)
    if ok then
        syncToPlayer(player)
    end
    return ok, err
end)

registerFunction(Remotes.Functions.WorkNpcJob, function(player, world)
    local ok, err = PlayerStateEngine.workNpcJob(world, function(h)
        WorldManager.advanceWorldHours(world, h)
    end)
    if ok then
        syncToPlayer(player)
    end
    return ok, err
end)

registerFunction(Remotes.Functions.Sleep, function(player, world)
    local ok = PlayerStateEngine.sleep(world, function(h)
        WorldManager.advanceWorldHours(world, h)
    end)
    if ok then
        syncToPlayer(player)
    end
    return ok
end)

registerFunction(Remotes.Functions.MarkMessageRead, function(player, world, messageId)
    local ok = PhoneSystem.markRead(world, messageId)
    if ok then
        syncToPlayer(player)
    end
    return ok
end)

registerFunction(Remotes.Functions.GetMarketReport, function(_player, world, businessId)
    local biz = world.businesses[businessId]
    if not biz or biz.ownerId ~= "player" then
        return false, "Business not found"
    end
    return true, MarketStatsEngine.getCompetitorReport(world, businessId)
end)
