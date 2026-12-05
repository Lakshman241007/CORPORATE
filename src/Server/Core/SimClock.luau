--!strict

local Shared = if game then game:GetService("ReplicatedStorage"):WaitForChild("Shared") else nil
local Types = if Shared then require(Shared:WaitForChild("Types")) else require("../../Shared/Types")
local GameConfig = if Shared then require(Shared:WaitForChild("GameConfig")) else require("../../Shared/GameConfig")

type WorldState = Types.WorldState

local SimClock = {}

function SimClock.newState()
    return {
        day = 1,
        hour = 8, -- Start at 08:00 AM
        hourProgressSeconds = 0,
        totalHoursElapsed = 0,
        paused = false,
    }
end

-- Advances the clock by real-world dt seconds.
-- Returns (hoursAdvanced, daysEnded)
function SimClock.step(world: WorldState, dt: number, onHourTick: (WorldState) -> (), onDayEnd: (WorldState) -> ()): (number, number)
    if world.clock.paused or dt <= 0 then
        return 0, 0
    end

    world.clock.hourProgressSeconds += dt
    local hoursAdvanced = 0
    local daysEnded = 0

    while world.clock.hourProgressSeconds >= GameConfig.SECONDS_PER_GAME_HOUR do
        world.clock.hourProgressSeconds -= GameConfig.SECONDS_PER_GAME_HOUR
        SimClock.advanceOneHour(world, onHourTick, onDayEnd)
        hoursAdvanced += 1
        if world.clock.hour == 0 then
            daysEnded += 1
        end
    end

    return hoursAdvanced, daysEnded
end

function SimClock.advanceOneHour(world: WorldState, onHourTick: (WorldState) -> (), onDayEnd: (WorldState) -> ())
    onHourTick(world)

    world.clock.hour += 1
    world.clock.totalHoursElapsed += 1

    if world.clock.hour >= GameConfig.HOURS_PER_DAY then
        world.clock.hour = 0
        onDayEnd(world)
        world.clock.day += 1
    end
end

function SimClock.advanceHours(world: WorldState, hours: number, onHourTick: (WorldState) -> (), onDayEnd: (WorldState) -> ())
    for _ = 1, hours do
        SimClock.advanceOneHour(world, onHourTick, onDayEnd)
    end
end

return SimClock
