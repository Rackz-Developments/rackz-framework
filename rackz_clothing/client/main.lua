-- ============================================================
--  RACKZ DEVELOPMENTS - CLOTHING CLIENT
--  Illenium-Appearance Bridge | OX Target | Watermarked
--  Crash-proof skin handling (same as identity)
-- ============================================================
local inCustomization = false

-- Apply skin on spawn (rackz_core calls this, but also listen)
RegisterNetEvent('rackz:playerLoaded', function(playerData)
    -- Wait for appearance resource
    Wait(800)
    lib.callback('rackz_clothing:getSkin', false, function(skin)
        if skin then
            ApplyRackzSkin(skin)
        end
    end)
end)

-- Also event from rackz_identity
AddEventHandler('rackz_identity:applySkin', function(skin)
    if skin then ApplyRackzSkin(skin) end
end)

function ApplyRackzSkin(appearance)
    if not appearance then return end
    if GetResourceState('illenium-appearance') ~= 'started' then
        print("^1[RACKZ CLOTHING] illenium-appearance not started, cannot apply skin^0")
        return
    end
    -- illenium expects appearance table
    -- Handle both wrapped {appearance=...} and raw
    local app = appearance.appearance or appearance
    -- Fix model mismatch
    if app.model and app.model ~= joaat(GetEntityModel(cache.ped)) and app.model ~= GetEntityModel(cache.ped) then
        -- Model is hash or string
        local model = type(app.model) == 'string' and joaat(app.model) or app.model
        if IsModelInCdimage(model) then
            RequestModel(model)
            while not HasModelLoaded(model) do Wait(10) end
            SetPlayerModel(cache.playerId, model)
            SetModelAsNoLongerNeeded(model)
        end
    end
    Wait(300)
    exports['illenium-appearance']:setPedAppearance(cache.ped, app)
    print("^2[RACKZ CLOTHING] Applied skin^0")
end

-- Open customization (shop)
RegisterNetEvent('rackz_clothing:openCustomization', function(shopType, isAdmin)
    if inCustomization then return end
    inCustomization = true

    if GetResourceState('illenium-appearance') ~= 'started' then
        lib.notify({ description = 'illenium-appearance not installed!', type='error'})
        inCustomization = false
        return
    end

    -- Check money if shop not free
    -- Config.Clothing.Price check could be done server-side

    local config = {
        ped = true,
        headBlend = true,
        faceFeatures = true,
        headOverlays = true,
        components = true,
        props = true,
        tattoos = true,
    }
    -- Barber only allows head
    if shopType == 'barber' then
        config = { ped = false, headBlend = true, faceFeatures = true, headOverlays = true, components = false, props = false }
    end

    -- Use illenium callback
    exports['illenium-appearance']:startPlayerCustomization(function(appearance)
        if appearance then
            -- Save via server (HeidiSQL)
            TriggerServerEvent('rackz_clothing:saveSkin', appearance)
            lib.notify({ description = 'Appearance saved! Watermark Rackz Developments', type='success'})
        else
            lib.notify({ description = 'Customization cancelled', type='inform'})
        end
        inCustomization = false
    end, config)
end)

-- Outfits menu (ox_lib)
RegisterCommand('outfits', function()
    lib.callback('rackz_clothing:getOutfits', false, function(outfits)
        local opts = {}
        for _, v in pairs(outfits) do
            table.insert(opts, {
                label = v.name,
                description = 'ID: '..v.id,
                args = v.id,
                icon = 'shirt'
            })
        end
        table.insert(opts, { label = 'Save Current Outfit', icon = 'plus', args = 'save' })
        lib.registerMenu({
            id = 'rackz_outfits',
            title = 'Rackz Clothing - Outfits',
            position = 'top-right',
            options = opts,
            onSelect = function(selected, scroll, args)
                if args == 'save' then
                    local input = lib.inputDialog('Save Outfit', {'Outfit Name'})
                    if not input or not input[1] then return end
                    -- Get current appearance
                    local appearance = exports['illenium-appearance']:getPedAppearance(cache.ped)
                    TriggerServerEvent('rackz_clothing:saveOutfit', input[1], appearance)
                else
                    -- Load outfit
                    lib.callback('rackz_clothing:getOutfit', false, function(app)
                        if app then
                            exports['illenium-appearance']:setPedAppearance(cache.ped, app)
                            lib.notify({ description = 'Outfit loaded', type='success'})
                        end
                    end, args)
                end
            end,
            onClose = function() end
        })
        lib.showMenu('rackz_outfits')
    end)
end)

-- Create OX Target zones + Blips for shops
CreateThread(function()
    Wait(2000) -- wait rackz_core load
    for _, shop in pairs(Config.Clothing.Shops) do
        -- Blip
        local blip = AddBlipForCoord(shop.coords.x, shop.coords.y, shop.coords.z)
        SetBlipSprite(blip, shop.blip.sprite)
        SetBlipDisplay(blip, 4)
        SetBlipScale(blip, shop.blip.scale)
        SetBlipColour(blip, shop.blip.color)
        SetBlipAsShortRange(blip, true)
        BeginTextCommandSetBlipName("STRING")
        AddTextComponentString(shop.label.." - Rackz")
        EndTextCommandSetBlipName(blip)

        -- OX Target BoxZone
        exports.ox_target:addBoxZone({
            coords = shop.coords,
            size = shop.size,
            rotation = 0,
            debug = false,
            options = {
                {
                    name = 'rackz_clothing:'..shop.label,
                    icon = shop.type == 'barber' and 'fa-solid fa-scissors' or 'fa-solid fa-shirt',
                    label = shop.type == 'barber' and 'Barber Shop' or 'Clothing Store',
                    distance = 2.5,
                    onSelect = function()
                        TriggerEvent('rackz_clothing:openCustomization', shop.type)
                    end
                },
                {
                    name = 'rackz_outfits:'..shop.label,
                    icon = 'fa-solid fa-box-open',
                    label = 'My Outfits',
                    distance = 2.5,
                    onSelect = function()
                        ExecuteCommand('outfits')
                    end
                }
            }
        })
    end
    print("^2[RACKZ CLOTHING] OX Target shops created - "..#Config.Clothing.Shops.." zones^0")
end)

-- Command to open clothing (for testing)
RegisterCommand('clothing', function()
    TriggerEvent('rackz_clothing:openCustomization', nil, false)
end)
RegisterCommand('barber', function()
    TriggerEvent('rackz_clothing:openCustomization', 'barber', false)
end)

print("^5[RACKZ CLOTHING] Client loaded - Watermarked by Rackz Developments^0")
