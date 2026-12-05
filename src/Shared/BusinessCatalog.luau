--!strict

local Types = if script then require(script.Parent.Types) else require("./Types")

type BusinessCategory = Types.BusinessCategory
type StaffRole = Types.StaffRole

export type ProductDef = {
    id: string,
    name: string,
    category: BusinessCategory,
    wholesaleCost: number,
    referencePrice: number,
    minOrderQty: number,
    perishableHours: number?, -- nil if non-perishable
    trendTag: string?, -- used by ClothingStore
}

export type FurnitureDef = {
    id: string,
    name: string,
    cost: number,
    kind: "Register" | "PrepStation" | "DisplayShelf" | "StorageShelf" | "Decor",
    capacityBonus: number, -- customers/hr for Register/Prep, units for Shelf, rep bonus for Decor
    allowedCategories: { BusinessCategory }?, -- nil = all
}

export type CampaignDef = {
    id: string,
    name: string,
    cost: number,
    durationHours: number,
    multiplier: number,
}

export type BusinessTypeDef = {
    category: BusinessCategory,
    displayName: string,
    requiresPrep: boolean,
    primaryStaffRole: StaffRole,
    perishabilityEnabled: boolean,
    varietyBonusEnabled: boolean,
    trendCycleEnabled: boolean,
    baseRegisterCapPerHour: number,
    basePrepCapPerHour: number,
    hourlyCurve: { number }, -- 24 entries (0..23)
}

local BusinessCatalog = {}

BusinessCatalog.BusinessTypes = {
    GiftShop = {
        category = "GiftShop",
        displayName = "Gift Shop",
        requiresPrep = false,
        primaryStaffRole = "CustomerService",
        perishabilityEnabled = false,
        varietyBonusEnabled = true,
        trendCycleEnabled = false,
        baseRegisterCapPerHour = 14,
        basePrepCapPerHour = 0,
        hourlyCurve = {
            0.05, 0.05, 0.05, 0.05, 0.05, 0.10,
            0.20, 0.40, 0.65, 0.85, 1.00, 1.05,
            1.10, 1.15, 1.20, 1.25, 1.30, 1.25,
            1.10, 0.90, 0.60, 0.30, 0.15, 0.08,
        },
    },
    Cafe = {
        category = "Cafe",
        displayName = "Café",
        requiresPrep = true,
        primaryStaffRole = "Barista",
        perishabilityEnabled = false,
        varietyBonusEnabled = false,
        trendCycleEnabled = false,
        baseRegisterCapPerHour = 16,
        basePrepCapPerHour = 14,
        hourlyCurve = {
            0.05, 0.05, 0.05, 0.05, 0.10, 0.25,
            0.70, 1.25, 1.50, 1.35, 1.10, 0.95,
            1.00, 1.05, 1.15, 1.10, 0.90, 0.75,
            0.60, 0.45, 0.30, 0.15, 0.08, 0.05,
        },
    },
    FlowerShop = {
        category = "FlowerShop",
        displayName = "Flower Shop",
        requiresPrep = false,
        primaryStaffRole = "CustomerService",
        perishabilityEnabled = true,
        varietyBonusEnabled = false,
        trendCycleEnabled = false,
        baseRegisterCapPerHour = 12,
        basePrepCapPerHour = 0,
        hourlyCurve = {
            0.05, 0.05, 0.05, 0.05, 0.05, 0.15,
            0.35, 0.60, 0.90, 1.10, 1.20, 1.25,
            1.20, 1.15, 1.15, 1.20, 1.25, 1.15,
            0.90, 0.65, 0.35, 0.15, 0.08, 0.05,
        },
    },
    FastFood = {
        category = "FastFood",
        displayName = "Fast-Food Restaurant",
        requiresPrep = true,
        primaryStaffRole = "CustomerService",
        perishabilityEnabled = false,
        varietyBonusEnabled = false,
        trendCycleEnabled = false,
        baseRegisterCapPerHour = 22,
        basePrepCapPerHour = 20,
        hourlyCurve = {
            0.10, 0.08, 0.05, 0.05, 0.08, 0.15,
            0.35, 0.65, 0.85, 0.90, 1.05, 1.45,
            1.60, 1.35, 1.05, 0.95, 1.10, 1.35,
            1.55, 1.45, 1.15, 0.80, 0.45, 0.20,
        },
    },
    ClothingStore = {
        category = "ClothingStore",
        displayName = "Clothing Store",
        requiresPrep = false,
        primaryStaffRole = "CustomerService",
        perishabilityEnabled = false,
        varietyBonusEnabled = false,
        trendCycleEnabled = true,
        baseRegisterCapPerHour = 14,
        basePrepCapPerHour = 0,
        hourlyCurve = {
            0.05, 0.05, 0.05, 0.05, 0.05, 0.08,
            0.15, 0.30, 0.55, 0.80, 1.05, 1.15,
            1.20, 1.25, 1.30, 1.35, 1.35, 1.25,
            1.10, 0.85, 0.55, 0.25, 0.10, 0.05,
        },
    },
} :: { [BusinessCategory]: BusinessTypeDef }

BusinessCatalog.Products = {
    -- Gift Shop
    plush_toy = { id = "plush_toy", name = "Plush Toy", category = "GiftShop", wholesaleCost = 45, referencePrice = 110, minOrderQty = 10 },
    scented_candle = { id = "scented_candle", name = "Scented Candle", category = "GiftShop", wholesaleCost = 35, referencePrice = 85, minOrderQty = 10 },
    greeting_card = { id = "greeting_card", name = "Greeting Card", category = "GiftShop", wholesaleCost = 10, referencePrice = 30, minOrderQty = 20 },
    -- Cafe
    espresso = { id = "espresso", name = "Espresso", category = "Cafe", wholesaleCost = 18, referencePrice = 60, minOrderQty = 20 },
    iced_latte = { id = "iced_latte", name = "Iced Latte", category = "Cafe", wholesaleCost = 28, referencePrice = 90, minOrderQty = 20 },
    croissant = { id = "croissant", name = "Croissant", category = "Cafe", wholesaleCost = 22, referencePrice = 70, minOrderQty = 15 },
    -- Flower Shop (perishable)
    rose_bouquet = { id = "rose_bouquet", name = "Rose Bouquet", category = "FlowerShop", wholesaleCost = 60, referencePrice = 150, minOrderQty = 8, perishableHours = 36 },
    tulip_bundle = { id = "tulip_bundle", name = "Tulip Bundle", category = "FlowerShop", wholesaleCost = 40, referencePrice = 105, minOrderQty = 10, perishableHours = 48 },
    potted_fern = { id = "potted_fern", name = "Potted Fern", category = "FlowerShop", wholesaleCost = 55, referencePrice = 135, minOrderQty = 6, perishableHours = 96 },
    -- Fast Food
    classic_burger = { id = "classic_burger", name = "Classic Burger", category = "FastFood", wholesaleCost = 32, referencePrice = 95, minOrderQty = 20 },
    crispy_fries = { id = "crispy_fries", name = "Crispy Fries", category = "FastFood", wholesaleCost = 14, referencePrice = 50, minOrderQty = 25 },
    soda_cup = { id = "soda_cup", name = "Soda Cup", category = "FastFood", wholesaleCost = 8, referencePrice = 35, minOrderQty = 30 },
    -- Clothing Store
    street_hoodie = { id = "street_hoodie", name = "Street Hoodie", category = "ClothingStore", wholesaleCost = 120, referencePrice = 280, minOrderQty = 6, trendTag = "Streetwear" },
    classic_tee = { id = "classic_tee", name = "Classic Tee", category = "ClothingStore", wholesaleCost = 45, referencePrice = 120, minOrderQty = 10, trendTag = "Casual" },
    tailored_jacket = { id = "tailored_jacket", name = "Tailored Jacket", category = "ClothingStore", wholesaleCost = 190, referencePrice = 420, minOrderQty = 4, trendTag = "Formal" },
} :: { [string]: ProductDef }

BusinessCatalog.Furniture = {
    cash_register = { id = "cash_register", name = "Cash Register", cost = 250, kind = "Register", capacityBonus = 1 },
    prep_station = { id = "prep_station", name = "Prep Station", cost = 400, kind = "PrepStation", capacityBonus = 1, allowedCategories = { "Cafe", "FastFood" } },
    display_shelf = { id = "display_shelf", name = "Display Shelf", cost = 150, kind = "DisplayShelf", capacityBonus = 40 },
    storage_shelf = { id = "storage_shelf", name = "Storage Shelf", cost = 120, kind = "StorageShelf", capacityBonus = 100 },
    pixel_plant = { id = "pixel_plant", name = "Potted Plant Decor", cost = 90, kind = "Decor", capacityBonus = 3 },
} :: { [string]: FurnitureDef }

BusinessCatalog.StaffRoles = {
    Barista = { role = "Barista", hiringFee = 250, dailyWage = 140, baseEfficiency = 1.0 },
    CustomerService = { role = "CustomerService", hiringFee = 200, dailyWage = 120, baseEfficiency = 1.0 },
    Cleaner = { role = "Cleaner", hiringFee = 150, dailyWage = 90, baseEfficiency = 1.0 },
}

BusinessCatalog.MarketingCampaigns = {
    flyers = { id = "flyers", name = "Street Flyers", cost = 180, durationHours = 24, multiplier = 1.20 },
    local_radio = { id = "local_radio", name = "Local Radio Ad", cost = 450, durationHours = 48, multiplier = 1.40 },
    digital_blitz = { id = "digital_blitz", name = "City Digital Blitz", cost = 850, durationHours = 72, multiplier = 1.65 },
} :: { [string]: CampaignDef }

BusinessCatalog.Neighbourhoods = {
    downtown = { id = "downtown", name = "Downtown", baseHourlyPoolByCategory = { GiftShop = 18, Cafe = 28, FlowerShop = 14, FastFood = 34, ClothingStore = 20 } },
    suburbs = { id = "suburbs", name = "Oakwood Suburbs", baseHourlyPoolByCategory = { GiftShop = 12, Cafe = 18, FlowerShop = 16, FastFood = 22, ClothingStore = 12 } },
}

BusinessCatalog.Locations = {
    { id = "dt_cafe_1", name = "101 Bean Ave", neighbourhoodId = "downtown", dailyRent = 180, accessibility = 0.85, gridWidth = 8, gridHeight = 8 },
    { id = "dt_cafe_2", name = "104 Market St", neighbourhoodId = "downtown", dailyRent = 200, accessibility = 0.90, gridWidth = 8, gridHeight = 8 },
    { id = "dt_fastfood_1", name = "202 Rush Blvd", neighbourhoodId = "downtown", dailyRent = 220, accessibility = 0.92, gridWidth = 10, gridHeight = 8 },
    { id = "dt_fastfood_2", name = "205 Station Rd", neighbourhoodId = "downtown", dailyRent = 210, accessibility = 0.88, gridWidth = 8, gridHeight = 8 },
    { id = "dt_gift_1", name = "301 Arcade Ln", neighbourhoodId = "downtown", dailyRent = 150, accessibility = 0.78, gridWidth = 8, gridHeight = 6 },
    { id = "dt_flower_1", name = "401 Plaza Walk", neighbourhoodId = "downtown", dailyRent = 140, accessibility = 0.80, gridWidth = 6, gridHeight = 6 },
    { id = "dt_clothing_1", name = "501 Fashion Row", neighbourhoodId = "downtown", dailyRent = 230, accessibility = 0.86, gridWidth = 10, gridHeight = 8 },
    { id = "sub_cafe_1", name = "12 Maple Corner", neighbourhoodId = "suburbs", dailyRent = 120, accessibility = 0.72, gridWidth = 8, gridHeight = 6 },
    { id = "sub_flower_1", name = "18 Garden Way", neighbourhoodId = "suburbs", dailyRent = 110, accessibility = 0.75, gridWidth = 8, gridHeight = 6 },
    { id = "sub_gift_1", name = "24 Elm Square", neighbourhoodId = "suburbs", dailyRent = 115, accessibility = 0.70, gridWidth = 8, gridHeight = 6 },
}

function BusinessCatalog.getProductsForCategory(category: BusinessCategory): { ProductDef }
    local list = {}
    for _, product in pairs(BusinessCatalog.Products) do
        if product.category == category then
            table.insert(list, product)
        end
    end
    table.sort(list, function(a, b)
        return a.id < b.id
    end)
    return list
end

return BusinessCatalog
