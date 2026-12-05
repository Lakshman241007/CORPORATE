--!strict

local Shared = if game then game:GetService("ReplicatedStorage"):WaitForChild("Shared") else nil
local Types = if Shared then require(Shared:WaitForChild("Types")) else require("../../Shared/Types")
local GameConfig = if Shared then require(Shared:WaitForChild("GameConfig")) else require("../../Shared/GameConfig")

type WorldState = Types.WorldState

local PersistenceService = {}

local DATASTORE_NAME = "CORPORATE_EA_WORLDS_V1"
local store: any = nil

if game then
    local ok, ds = pcall(function()
        return game:GetService("DataStoreService"):GetDataStore(DATASTORE_NAME)
    end)
    if ok then
        store = ds
    end
end

local function getKey(userId: number): string
    return "world_" .. tostring(userId)
end

function PersistenceService.loadWorld(userId: number): WorldState?
    if not store then
        return nil
    end
    local ok, data = pcall(function()
        return store:GetAsync(getKey(userId))
    end)
    if not ok then
        warn(string.format("[PersistenceService] Failed to load world for %d: %s", userId, tostring(data)))
        return nil
    end
    if type(data) == "table" and data.version == GameConfig.SAVE_VERSION then
        return data :: WorldState
    end
    return nil
end

function PersistenceService.saveWorld(world: WorldState): boolean
    if not store then
        return false
    end
    local key = getKey(world.userId)
    local ok, err = pcall(function()
        store:SetAsync(key, world)
    end)
    if not ok then
        warn(string.format("[PersistenceService] Failed to save world for %d: %s", world.userId, tostring(err)))
        return false
    end
    return true
end

return PersistenceService
