-- ============================================================
--  RACKZ DEVELOPMENTS - RACKZ CORE CLIENT
--  Watermarked by Rackz Developments
-- ============================================================

Rackz = {}
Rackz.PlayerData = {}
Rackz.IsLoaded = false

-- Init
CreateThread(function()
    TriggerServerEvent('rackz:ensureUser')
    Wait(500)
    TriggerEvent('rackz:showMulticharacter')
end)

RegisterNetEvent('rackz:playerLoaded', function(data)
    Rackz.PlayerData = data
    Rackz.IsLoaded = true
end)

RegisterNetEvent('rackz:setJob', function(job)
    Rackz.PlayerData.job = job
    lib.notify({ description = ("Job updated: %s"):format(job.name), type = 'inform' })
end)

RegisterNetEvent('rackz:setGang', function(gang)
    Rackz.PlayerData.gang = gang
end)

RegisterNetEvent('rackz:notify', function(msg, type)
    lib.notify({ description = msg, type = type or 'inform' })
end)

-- Spawn after character select (crash-proof handling)
RegisterNetEvent('rackz:characterSelected', function(charData, playerData)
    Rackz.PlayerData = playerData
    Rackz.IsLoaded = true

    -- Close NUI
    SetNuiFocus(false, false)
    SendNUIMessage({ action = 'hideMultichar' })
    SendNUIMessage({ action = 'hideIdentity' })
    DoScreenFadeOut(500)
    Wait(800)

    -- Handle skin / spawn
    local skin = charData.skin and json.decode(charData.skin) or nil
    local position = charData.position and json.decode(charData.position) or Config.DefaultSpawn
    -- Fallback if position is vector
    if position.x then
        position = vector4(position.x, position.y, position.z, position.w or 0)
    end

    -- Freeze + invincible during load
    FreezeEntityPosition(cache.ped, true)
    SetEntityInvincible(cache.ped, true)
    SetEntityVisible(cache.ped, false, 0)

    -- Load model safely (identity handles custom model)
    if skin and skin.model then
        local model = joaat(skin.model)
        RequestModel(model)
        while not HasModelLoaded(model) do Wait(10) end
        SetPlayerModel(cache.playerId, model)
        SetPedComponentVariation(cache.ped, 0, 0, 0, 0)
        SetModelAsNoLongerNeeded(model)
    end

    -- Skin application via rackz_identity export if available
    if GetResourceState('rackz_identity') == 'started' then
        -- Apply saved skin if exists
        if skin then
            Wait(300)
            TriggerEvent('rackz_identity:applySkin', skin)
        end
    end

    -- Teleport safely (no crash - use networked coords)
    RequestCollisionAtCoord(position.x, position.y, position.z)
    SetEntityCoords(cache.ped, position.x, position.y, position.z, false, false, false, true)
    SetEntityHeading(cache.ped, position.w or 0)
    -- Wait collision
    while not HasCollisionLoadedAroundEntity(cache.ped) do Wait(10) end

    -- Shutdown loading screen if any
    ShutdownLoadingScreen()
    ShutdownLoadingScreenNui()

    DoScreenFadeIn(1000)
    FreezeEntityPosition(cache.ped, false)
    SetEntityInvincible(cache.ped, false)
    SetEntityVisible(cache.ped, true, 0)
    SetEntityHealth(cache.ped, charData.health or 200)

    -- Enable HUD etc
    TriggerEvent('rackz:spawned', charData)

    lib.notify({ description = ("Welcome %s %s!"):format(charData.firstname, charData.lastname), type = 'success', duration = 5000 })
    print(("[RACKZ] Spawned %s %s at %s"):format(charData.firstname, charData.lastname, position))
end)

-- Get Player Data export (more advanced than ESX.GetPlayerData)
function Rackz.GetPlayerData()
    return Rackz.PlayerData
end

exports('GetPlayerData', Rackz.GetPlayerData)

-- Status loop (hunger/thirst)
CreateThread(function()
    while true do
        Wait(Config.StatusTick or 60000)
        if Rackz.IsLoaded and Config.EnableStatus then
            -- Decrease hunger/thirst slowly - sync to server via metadata
            -- Client just shows, server saves
        end
    end
end)

-- Prevent ESX conflicts
AddEventHandler('esx:playerLoaded', function()
    print("^1[RACKZ] ESX detected! Rackz Framework is standalone - Disable ESX!^0")
end)
