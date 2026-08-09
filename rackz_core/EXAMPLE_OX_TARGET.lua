-- ============================================================
--  RACKZ DEVELOPMENTS - OX_TARGET EXAMPLE SNIPPETS
--  Watermarked by Rackz Developments
--  Drop these into any resource (replaces ESX markers)
-- ============================================================

-- 1. ATM / Bank (uses Rackz accounts)
exports.ox_target:addBoxZone({
    coords = vec3(146.9, -1045.1, 29.3),
    size = vec3(1, 1, 2),
    rotation = 0,
    debug = false,
    options = {
        {
            name = 'rackz:atm',
            icon = 'fa-solid fa-piggy-bank',
            label = 'Open Bank (Rackz)',
            distance = 2.0,
            onSelect = function()
                -- open your banking NUI
                TriggerEvent('rackz_banking:open')
            end
        }
    }
})

-- 2. Job Duty Toggle (police)
exports.ox_target:addSphereZone({
    coords = vec3(440.8, -978.9, 30.6),
    radius = 1.2,
    debug = false,
    options = {
        {
            name = 'rackz:duty',
            icon = 'fa-solid fa-shield-halved',
            label = 'Toggle Duty',
            groups = { police = 0 }, -- ox_target job check OR use canInteract
            onSelect = function()
                local data = exports.rackz_core:GetPlayerData()
                lib.notify({ description = 'Duty: '..data.job.name..' grade '..data.job.grade, type='inform'})
            end,
            canInteract = function(entity, distance, coords, name)
                local data = exports.rackz_core:GetPlayerData()
                return data.job.name == 'police'
            end
        }
    }
})

-- 3. Personal Stash (ox_inventory)
exports.ox_target:addBoxZone({
    coords = vec3(195.17, -933.77, 29.7),
    size = vec3(1.5, 1.5, 2),
    options = {
        {
            name = 'rackz:stash',
            icon = 'fa-solid fa-box-open',
            label = 'Open Stash',
            onSelect = function()
                local pData = exports.rackz_core:GetPlayerData()
                exports.ox_inventory:openInventory('stash', 'rackz_'..pData.citizenid)
            end
        }
    }
})

-- 4. Vehicle interaction (ox_target on entity)
exports.ox_target:addGlobalVehicle({
    {
        name = 'rackz:lockpick',
        icon = 'fa-solid fa-key',
        label = 'Lockpick Vehicle',
        canInteract = function(entity, distance, coords, name, bone)
            return distance < 2.0
        end,
        onSelect = function(data)
            local veh = data.entity
            -- your lockpick logic
        end
    }
})
