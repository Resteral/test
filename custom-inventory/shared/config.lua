INV = INV or {}

INV.Config = {
    -- Inventory size
    MaxSlots = 30,
    MaxWeight = 120.0,          -- kg

    -- Hotbar (first 5 slots)
    HotbarSlots = 5,

    -- Open key
    OpenKey = 'TAB',            -- key name for NUI
    OpenControl = 37,           -- GTA control ID for TAB

    -- Ground drops
    DropDespawnTime = 300,      -- seconds before a ground drop disappears
    DropPickupDistance = 2.0,   -- how close you need to be

    -- Stacking
    DefaultMaxStack = 100,

    -- UI
    UIScale = 1.0,

    -- Save interval (seconds) - how often server auto-saves
    SaveInterval = 60,

    -- Database (set to true if you have mysql-async / oxmysql)
    UseDatabase = false,

    -- If UseDatabase is false, saves to JSON files in resource folder
    SavePath = 'saves/',
}
