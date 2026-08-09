-- ============================================================
--  RACKZ DEVELOPMENTS - CONFIG
--  Watermarked by Rackz Developments
-- ============================================================
Rackz = {}
Rackz.FrameworkName = "Rackz Advanced Framework"
Rackz.Watermark = "Rackz Developments"
Rackz.Version = "1.0.0"

Config = {}

Config.Debug = false
Config.Locale = 'en'

-- Framework Settings
Config.MaxCharacters = 5 -- Max characters per player (HeidiSQL rackz_characters slot 1-5)
Config.StartingBank = 7500
Config.StartingCash = 500
Config.StartingBlackMoney = 0
Config.EnableOxInventory = true -- REQUIRED
Config.EnableOxTarget = true -- REQUIRED
Config.EnableIdentity = true -- Use rackz_identity
Config.EnableMultichar = true -- Use rackz_multicharacter

-- Spawn Settings
Config.DefaultSpawn = vector4(195.17, -933.77, 29.7, 144.5) -- Legion Square
Config.FirstSpawnCoords = vector4(195.17, -933.77, 29.7, 144.5)
Config.EnableRoutingBucket = true -- Isolates multicharacter (prevents crash/bug)

-- Money Accounts
Config.Accounts = { 'bank', 'money', 'black_money', 'crypto' }

-- Enable HUD needs (hunger/thirst/stress)
Config.EnableStatus = true
Config.StatusTick = 60000 -- 1 min

-- Jobs loaded from DB (rackz_jobs) but defaults here for fallback
Config.Jobs = {}

-- Watermark check - do not remove
CreateThread(function()
    print("^5================================================^0")
    print("^5 Rackz Developments - Rackz Core v1.0.0 Loaded ^0")
    print("^5 Watermark: Rackz Developments | Licensed ^0")
    print("^5 OX Inventory: ^2ENABLED^0 | OX Target: ^2ENABLED^0")
    print("^5 Database: rackz_framework (HeidiSQL Ready) ^0")
    print("^5================================================^0")
end)
