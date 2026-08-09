-- ============================================================
--  RACKZ DEVELOPMENTS - CLOTHING CONFIG
--  Watermarked by Rackz Developments
-- ============================================================
Config = Config or {}

Config.Clothing = {
    -- Use illenium-appearance | set to false to use qb-clothing fallback
    UseIllenium = true,

    -- Price to change clothes (0 = free)
    Price = 0,

    -- Shops - will create ox_target BoxZones automatically
    Shops = {
        {
            label = "Binco Clothing",
            coords = vec3(72.3, -1399.1, 29.4),
            size = vec3(6.0, 6.0, 3.0),
            blip = { sprite = 73, color = 47, scale = 0.7 },
        },
        {
            label = "Suburban",
            coords = vec3(169.3, -1004.7, 29.4),
            size = vec3(5.0, 5.0, 3.0),
            blip = { sprite = 73, color = 47, scale = 0.7 },
        },
        {
            label = "Ponsonbys",
            coords = vec3(-710.8, -152.5, 37.4),
            size = vec3(5.0, 5.0, 3.0),
            blip = { sprite = 73, color = 47, scale = 0.7 },
        },
        {
            label = "Barber Shop",
            coords = vec3(-278.0, 6228.0, 31.7),
            size = vec3(4.0, 4.0, 3.0),
            type = "barber", -- only face/hair
            blip = { sprite = 71, color = 0, scale = 0.7 },
        },
    },

    -- Command to open admin skin menu
    AdminCommand = "skinadmin",
}

print("^5[RACKZ CLOTHING] Config loaded - Rackz Developments^0")
