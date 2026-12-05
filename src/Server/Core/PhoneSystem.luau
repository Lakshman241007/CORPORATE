--!strict

local Shared = if game then game:GetService("ReplicatedStorage"):WaitForChild("Shared") else nil
local Types = if Shared then require(Shared:WaitForChild("Types")) else require("../../Shared/Types")
local GameConfig = if Shared then require(Shared:WaitForChild("GameConfig")) else require("../../Shared/GameConfig")
local LedgerUtils = require(script and script.Parent.LedgerUtils or "./LedgerUtils")

type WorldState = Types.WorldState
type PhoneMessage = Types.PhoneMessage

local PhoneSystem = {}

function PhoneSystem.pushMessage(
    world: WorldState,
    sender: string,
    subject: string,
    body: string,
    tag: "quest" | "uncle" | "delivery" | "alert" | "system"
): PhoneMessage
    local msg: PhoneMessage = {
        id = LedgerUtils.nextId(world, "msg"),
        sender = sender,
        subject = subject,
        body = body,
        day = world.clock.day,
        hour = world.clock.hour,
        read = false,
        tag = tag,
    }
    table.insert(world.phoneInbox, 1, msg)
    if #world.phoneInbox > 100 then
        table.remove(world.phoneInbox)
    end
    return msg
end

function PhoneSystem.sendWelcomeMessages(world: WorldState)
    if not world.player.uncleGiftClaimed then
        world.player.uncleGiftClaimed = true
        LedgerUtils.applyPlayerCash(world, "UNCLE_GIFT", GameConfig.UNCLE_GIFT_CASH, true, { from = "Uncle" })
        PhoneSystem.pushMessage(
            world,
            "Uncle Vikram",
            "Welcome to the city!",
            string.format(
                "Hey kid! I wired you %s to help you get on your feet. Work a few shifts at local shops, then rent your first storefront!",
                GameConfig.formatCurrency(GameConfig.UNCLE_GIFT_CASH)
            ),
            "uncle"
        )
        PhoneSystem.pushMessage(
            world,
            "City Business Bureau",
            "Getting Started",
            "1. Work a job to build cash. 2. Rent a shop & place a Cash Register, Display Shelf, and Storage Shelf. 3. Order stock on your Phone!",
            "quest"
        )
    end
end

function PhoneSystem.markRead(world: WorldState, messageId: string): boolean
    for _, msg in ipairs(world.phoneInbox) do
        if msg.id == messageId then
            msg.read = true
            return true
        end
    end
    return false
end

return PhoneSystem
