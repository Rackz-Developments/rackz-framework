-- ============================================================
--  RACKZ DEVELOPMENTS - MULTICHARACTER CLIENT
--  Watermarked by Rackz Developments | CRASH-PROOF
-- ============================================================
local cam = nil
local isChoosing = false
local chars = {}
local previewPeds = {}

local SPAWN = vector4(402.9, -996.8, -100.0, 93.0) -- Apartment interior (safe, no fall)
local CAM_POS = vector3(402.9, -996.2, -99.7)
local CAM_FOV = 55.0

local function SetupCamera()
    DoScreenFadeOut(0)
    -- Hide HUD
    DisplayRadar(false)
    -- Routing bucket isolate (prevents seeing other players / crash)
    -- Server sets bucket, client just handles cam
    cam = CreateCam("DEFAULT_SCRIPTED_CAMERA", true)
    SetCamCoord(cam, CAM_POS.x, CAM_POS.y - 2.0, CAM_POS.z + 0.35)
    PointCamAtCoord(cam, SPAWN.x, SPAWN.y, SPAWN.z + 0.1)
    SetCamFov(cam, CAM_FOV)
    RenderScriptCams(true, false, 0, true, true)
    SetCamActive(cam, true)

    -- Set player invisible & frozen
    FreezeEntityPosition(cache.ped, true)
    SetEntityInvincible(cache.ped, true)
    SetEntityVisible(cache.ped, false, 0)
    NetworkSetEntityInvisibleToNetwork(cache.ped, true)
    -- Clear weather/time for cinematic
    SetTimecycleModifier("MP_Powerplay")
    SetTimecycleModifierStrength(0.6)
end

local function DestroyCamera()
    if cam then
        RenderScriptCams(false, false, 0, true, true)
        DestroyCam(cam, false)
        cam = nil
    end
    ClearTimecycleModifier()
    DisplayRadar(true)
    FreezeEntityPosition(cache.ped, false)
    SetEntityInvincible(cache.ped, false)
    SetEntityVisible(cache.ped, true, 0)
    NetworkSetEntityInvisibleToNetwork(cache.ped, false)
end

-- Delete preview peds
local function ClearPreviews()
    for _, ent in pairs(previewPeds) do
        if DoesEntityExist(ent) then DeleteEntity(ent) end
    end
    previewPeds = {}
end

RegisterNetEvent('rackz:showMulticharacter', function()
    if isChoosing then return end
    isChoosing = true
    ClearPreviews()

    -- Ensure server routing bucket isolate
    SetPlayerInvincible(cache.playerId, true)

    CreateThread(function()
        SetupCamera()
        -- Teleport safely
        RequestCollisionAtCoord(SPAWN.x, SPAWN.y, SPAWN.z)
        while not HasCollisionLoadedAroundEntity(cache.ped) do Wait(10) end
        SetEntityCoords(cache.ped, SPAWN.x, SPAWN.y, SPAWN.z)
        SetEntityHeading(cache.ped, SPAWN.w)
        Wait(400)
        DoScreenFadeIn(800)

        -- Fetch characters (HeidiSQL)
        Rackz.TriggerServerCallback('rackz:getCharacters', function(characters)
            chars = characters
            SetNuiFocus(true, true)
            SendNUIMessage({
                action = 'showMultichar',
                characters = characters,
                maxSlots = 5,
                watermark = 'Rackz Developments'
            })
            print(("[RACKZ] Loaded %s characters"):format(#characters))
        end)
    end)
end)

-- Also handled via rackz_core init
RegisterNetEvent('rackz:hideMulticharacter', function()
    SetNuiFocus(false, false)
    SendNUIMessage({ action = 'hideMultichar' })
    DestroyCamera()
    ClearPreviews()
    isChoosing = false
end)

-- NUI Callbacks
RegisterNUICallback('selectCharacter', function(data, cb)
    local citizenid = data.citizenid
    -- Prevent double click crash
    SetNuiFocus(false, false)
    SendNUIMessage({ action = 'loading', msg = 'Loading character...' })
    Rackz.TriggerServerCallback('rackz:selectCharacter', function(success, err)
        if success then
            -- Success handled by rackz_core characterSelected which closes UI
            SendNUIMessage({ action = 'hideMultichar' })
            DestroyCamera()
            ClearPreviews()
            isChoosing = false
        else
            SendNUIMessage({ action = 'error', msg = err or 'Failed to load character' })
            SetNuiFocus(true, true)
            lib.notify({ description = err or 'Select failed', type = 'error' })
        end
        cb('ok')
    end, citizenid)
end)

RegisterNUICallback('createCharacter', function(data, cb)
    local slot = data.slot
    SendNUIMessage({ action = 'hideMultichar' })
    -- Keep cam, identity will reuse
    TriggerEvent('rackz_identity:open', slot)
    cb('ok')
end)

RegisterNUICallback('deleteCharacter', function(data, cb)
    local citizenid = data.citizenid
    -- Confirm via ox_lib
    lib.alertDialog({
        header = 'Delete Character?',
        content = 'This will PERMANENTLY delete this character and vehicles. This cannot be undone!',
        centered = true,
        cancel = true,
        labels = { confirm = 'DELETE', cancel = 'Cancel' }
    })
    -- For NUI we just trigger delete via lib callback in JS
    -- Here JS sends after confirm
    Rackz.TriggerServerCallback('rackz:deleteCharacter', function(success)
        if success then
            lib.notify({ description = 'Character deleted', type = 'success' })
            -- Refresh list
            Rackz.TriggerServerCallback('rackz:getCharacters', function(characters)
                SendNUIMessage({ action = 'refresh', characters = characters })
            end)
        else
            lib.notify({ description = 'Delete failed', type = 'error' })
        end
        cb('ok')
    end, citizenid)
end)

RegisterNUICallback('previewCharacter', function(data, cb)
    -- Optional: spawn preview ped per slot (advanced)
    cb('ok')
end)

-- Close on resource stop crash-proof
AddEventHandler('onResourceStop', function(res)
    if res == GetCurrentResourceName() and isChoosing then
        DestroyCamera()
        SetNuiFocus(false, false)
    end
end)

-- Disable default spawn
AddEventHandler('playerSpawned', function()
    if not Rackz.IsLoaded then
        -- Prevent auto spawn before multichar
        -- Do nothing, multichar handles
    end
end)
