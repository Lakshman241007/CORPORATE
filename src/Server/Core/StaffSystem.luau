--!strict

local Shared = if game then game:GetService("ReplicatedStorage"):WaitForChild("Shared") else nil
local Types = if Shared then require(Shared:WaitForChild("Types")) else require("../../Shared/Types")
local BusinessCatalog = if Shared then require(Shared:WaitForChild("BusinessCatalog")) else require("../../Shared/BusinessCatalog")
local LedgerUtils = require(script and script.Parent.LedgerUtils or "./LedgerUtils")

type WorldState = Types.WorldState
type StaffRole = Types.StaffRole
type Employee = Types.Employee

local StaffSystem = {}

local FIRST_NAMES = { "Alex", "Priya", "Sam", "Maya", "Leo", "Neha", "Kai", "Rohan", "Zara", "Eli" }

function StaffSystem.hireStaff(world: WorldState, businessId: string, role: StaffRole): (Employee?, string?)
    local biz = world.businesses[businessId]
    if not biz or biz.ownerId ~= "player" then
        return nil, "Business not found or not owned by player"
    end
    local roleDef = BusinessCatalog.StaffRoles[role]
    if not roleDef then
        return nil, "Invalid staff role"
    end

    -- Validate role matches business type (Cleaner allowed everywhere; Barista only Cafe; CustomerService for others)
    local typeDef = BusinessCatalog.BusinessTypes[biz.category]
    if role ~= "Cleaner" and role ~= typeDef.primaryStaffRole then
        return nil, string.format("%s requires %s (or Cleaner), not %s", typeDef.displayName, typeDef.primaryStaffRole, role)
    end
    if biz.daysInArrears > 0 then
        return nil, "Cannot hire staff while business is in debt"
    end

    local ok, err = LedgerUtils.applyBusinessCash(world, biz, "RECRUITMENT_FEE", -roleDef.hiringFee, false, {
        role = role,
    })
    if not ok then
        return nil, err
    end

    biz.dailyPnL.recruitmentFees += roleDef.hiringFee
    LedgerUtils.recomputePnL(biz.dailyPnL)

    local nameIdx = (world.nextIdCounter % #FIRST_NAMES) + 1
    local emp: Employee = {
        id = LedgerUtils.nextId(world, "emp"),
        name = FIRST_NAMES[nameIdx],
        role = role,
        dailyWage = roleDef.dailyWage,
        efficiency = roleDef.baseEfficiency,
        hoursWorkedToday = 0,
        hiredDay = world.clock.day,
    }
    biz.staff[emp.id] = emp
    return emp, nil
end

function StaffSystem.fireStaff(world: WorldState, businessId: string, employeeId: string): (boolean, string?)
    local biz = world.businesses[businessId]
    if not biz or biz.ownerId ~= "player" then
        return false, "Business not found or not owned by player"
    end
    local emp = biz.staff[employeeId]
    if not emp then
        return false, "Employee not found"
    end

    -- Settle prorated wage for hours already worked today so firing before midnight doesn't dodge wages
    local ratio = math.clamp(emp.hoursWorkedToday / 12, 0.25, 1.0)
    local severance = math.floor(emp.dailyWage * ratio + 0.5)
    if severance > 0 then
        LedgerUtils.applyBusinessCash(world, biz, "STAFF_WAGE", -severance, true, {
            employeeId = employeeId,
            settledOnFire = true,
        })
        biz.dailyPnL.wages += severance
        LedgerUtils.recomputePnL(biz.dailyPnL)
    end

    biz.staff[employeeId] = nil
    return true, nil
end

return StaffSystem
