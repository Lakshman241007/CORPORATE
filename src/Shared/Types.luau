--!strict

export type BusinessCategory = "GiftShop" | "Cafe" | "FlowerShop" | "FastFood" | "ClothingStore"
export type StaffRole = "Barista" | "CustomerService" | "Cleaner"
export type TrafficLevel = "none" | "low" | "medium" | "high"
export type CustomerSegmentId = "Budget" | "Quality" | "Convenience"
export type NpcArchetype = "Budget" | "Balanced" | "Premium"

export type TransactionType =
    | "INITIAL_GRANT"
    | "UNCLE_GIFT"
    | "NPC_JOB_WAGE"
    | "CAPITAL_INJECTION"
    | "OWNER_DRAW"
    | "CUSTOMER_SALE"
    | "WHOLESALE_ORDER"
    | "SPOILAGE_WRITE_OFF"
    | "RENT_PAYMENT"
    | "FURNITURE_BUY"
    | "FURNITURE_SELL"
    | "RECRUITMENT_FEE"
    | "STAFF_WAGE"
    | "MARKETING_CAMPAIGN"

export type LedgerEntry = {
    id: string,
    day: number,
    hour: number,
    actorId: string,
    txType: TransactionType,
    amount: number,
    balanceAfter: number,
    metadata: { [string]: any }?,
}

export type DailyPnL = {
    day: number,
    revenue: number,
    cogs: number,
    spoilage: number,
    rent: number,
    wages: number,
    recruitmentFees: number,
    marketingCost: number,
    grossProfit: number,
    netOperatingProfit: number,
}

export type InventoryBatch = {
    productId: string,
    quantity: number,
    unitCost: number,
    freshness: number, -- 0..100 (used by FlowerShop perishables)
}

export type GridItem = {
    id: string,
    furnitureId: string,
    x: number,
    y: number,
    rotation: number, -- 0, 90, 180, 270
    storedStock: { [string]: number }?, -- Used by StorageShelf / DisplayShelf
}

export type Employee = {
    id: string,
    name: string,
    role: StaffRole,
    dailyWage: number,
    efficiency: number, -- 0.8..1.3
    hoursWorkedToday: number,
    hiredDay: number,
}

export type ActiveCampaign = {
    id: string,
    campaignId: string,
    name: string,
    multiplier: number,
    hoursRemaining: number,
    dailyCost: number,
}

export type PendingDelivery = {
    id: string,
    businessId: string,
    productId: string,
    quantity: number,
    unitCost: number,
    totalCost: number,
    hoursRemaining: number,
}

export type BusinessMarketStats = {
    visits: number,
    unitsSold: number,
    revenue: number,
    lostSalesStockout: number,
    lostSalesOverpriced: number,
    lostSalesQueue: number,
    lostSalesUnstaffed: number,
    asp: number,
    conversionRate: number,
    marketShare: number,
}

export type BusinessState = {
    id: string,
    name: string,
    ownerId: string, -- "player" or "npc_<id>"
    category: BusinessCategory,
    neighbourhoodId: string,
    locationId: string,
    isOpen: boolean,
    cash: number,
    daysInArrears: number,
    reputation: number, -- 0..100
    cleanliness: number, -- 0..100
    archetype: NpcArchetype?,
    gridWidth: number,
    gridHeight: number,
    gridItems: { [string]: GridItem },
    storageInventory: { [string]: { InventoryBatch } },
    displayInventory: { [string]: { InventoryBatch } },
    prices: { [string]: number },
    staff: { [string]: Employee },
    activeCampaigns: { ActiveCampaign },
    dailyPnL: DailyPnL,
    statsToday: BusinessMarketStats,
    statsLifetime: BusinessMarketStats,
    trafficLevel: TrafficLevel,
    playerWorkingInside: boolean,
    playerCleaningCooldown: number,
}

export type LocationSlot = {
    id: string,
    name: string,
    neighbourhoodId: string,
    dailyRent: number,
    accessibility: number, -- 0..1
    gridWidth: number,
    gridHeight: number,
    occupantBusinessId: string?,
}

export type CarriedBox = {
    businessId: string,
    productId: string,
    quantity: number,
    unitCost: number,
    freshness: number,
}

export type PhoneMessage = {
    id: string,
    sender: string,
    subject: string,
    body: string,
    day: number,
    hour: number,
    read: boolean,
    tag: "quest" | "uncle" | "delivery" | "alert" | "system",
}

export type PlayerState = {
    userId: number,
    cash: number,
    energy: number, -- 0..100
    maxEnergy: number,
    currentLocationId: string?, -- nil when in city streets
    carriedBox: CarriedBox?,
    uncleGiftClaimed: boolean,
    totalJobsWorked: number,
}

export type SimClockState = {
    day: number,
    hour: number, -- 0..23
    hourProgressSeconds: number, -- 0..60
    totalHoursElapsed: number,
    paused: boolean,
}

export type WorldState = {
    version: number,
    userId: number,
    clock: SimClockState,
    player: PlayerState,
    locations: { [string]: LocationSlot },
    businesses: { [string]: BusinessState },
    pendingDeliveries: { PendingDelivery },
    phoneInbox: { PhoneMessage },
    ledger: { LedgerEntry },
    marketTrendSeed: number,
    nextIdCounter: number,
}

return nil
