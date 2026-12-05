--!strict

local Shared = if game then game:GetService("ReplicatedStorage"):WaitForChild("Shared") else nil
local Types = if Shared then require(Shared:WaitForChild("Types")) else require("../../Shared/Types")

type WorldState = Types.WorldState

local LeaderboardService = {}

function LeaderboardService.computeNetWorth(world: WorldState): number
    local total = world.player.cash
    for _, biz in pairs(world.businesses) do
        if biz.ownerId == "player" then
            total += biz.cash
            -- Add wholesale value of stocked inventory
            for _, batches in pairs(biz.storageInventory) do
                for _, b in ipairs(batches) do
                    total += b.quantity * b.unitCost
                end
            end
            for _, batches in pairs(biz.displayInventory) do
                for _, b in ipairs(batches) do
                    total += b.quantity * b.unitCost
                end
            end
        end
    end
    return math.floor(total + 0.5)
end

function LeaderboardService.setupPlayer(player: Player)
    local leaderstats = Instance.new("Folder")
    leaderstats.Name = "leaderstats"
    leaderstats.Parent = player

    local floreins = Instance.new("IntValue")
    floreins.Name = "Floreins"
    floreins.Value = 0
    floreins.Parent = leaderstats

    local netWorth = Instance.new("IntValue")
    netWorth.Name = "NetWorth"
    netWorth.Value = 0
    netWorth.Parent = leaderstats
end

function LeaderboardService.updatePlayer(player: Player, world: WorldState)
    local leaderstats = player:FindFirstChild("leaderstats")
    if not leaderstats then
        return
    end
    local floreins = leaderstats:FindFirstChild("Floreins")
    if floreins and floreins:IsA("IntValue") then
        floreins.Value = math.floor(world.player.cash + 0.5)
    end
    local netWorth = leaderstats:FindFirstChild("NetWorth")
    if netWorth and netWorth:IsA("IntValue") then
        netWorth.Value = LeaderboardService.computeNetWorth(world)
    end
end

return LeaderboardService
