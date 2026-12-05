--!strict

local Remotes = {}

Remotes.FOLDER_NAME = "CorporateRemotes"

Remotes.Events = {
    WorldStateSync = "WorldStateSync",
    PhoneNotification = "PhoneNotification",
}

Remotes.Functions = {
    GetWorldSnapshot = "GetWorldSnapshot",
    RentBusiness = "RentBusiness",
    SetBusinessOpen = "SetBusinessOpen",
    PlaceFurniture = "PlaceFurniture",
    RelocateFurniture = "RelocateFurniture",
    SellFurniture = "SellFurniture",
    SetProductPrice = "SetProductPrice",
    OrderWholesale = "OrderWholesale",
    TransferCapital = "TransferCapital",
    HireStaff = "HireStaff",
    FireStaff = "FireStaff",
    StartMarketing = "StartMarketing",
    EnterLocation = "EnterLocation",
    ExitLocation = "ExitLocation",
    PickUpBoxFromStorage = "PickUpBoxFromStorage",
    StockDisplayFromBox = "StockDisplayFromBox",
    DropBoxToStorage = "DropBoxToStorage",
    SetWorkingRegister = "SetWorkingRegister",
    ManualClean = "ManualClean",
    WorkNpcJob = "WorkNpcJob",
    Sleep = "Sleep",
    MarkMessageRead = "MarkMessageRead",
    GetMarketReport = "GetMarketReport",
}

return Remotes
