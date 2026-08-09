-- ============================================================
--  RACKZ DEVELOPMENTS - IDENTITY CLIENT (CRASH-PROOF)
--  Watermarked by Rackz Developments
--  No ESX dependency | Safe skin handling
-- ============================================================
local cam = nil
local isInIdentity = false
local currentSlot = nil

-- Camera setup (prevents crash by detaching properly)
local function CreateIdentityCam()
    local coords = vector3(402.9, -996.8, -100.0) -- same as multichar apartment
    cam = CreateCam("DEFAULT_SCRIPTED_CAMERA", true)
    SetCamCoord(cam, coords.x + 1.5, coords.y + 1.5, coords.z + 0.2)
    SetCamRot(cam, 0.0, 0.0, 340.0, 2)
    SetCamFov(cam, 50.0)
    RenderScriptCams(true, false, 0, true, true)
    -- Hide player temporarily
    SetEntityVisible(cache.ped, false, 0)
end

local function DestroyIdentityCam()
    if cam then
        RenderScriptCams(false, false, 0, true, true)
        DestroyCam(cam, false)
        cam = nil
    end
    SetEntityVisible(cache.ped, true, 0)
    ClearPedTasks(cache.ped)
end

-- Safe model loader with timeout (CRASH-PROOF)
local function LoadModelSafe(modelName, timeout)
    timeout = timeout or 5000
    local hash = joaat(modelName)
    RequestModel(hash)
    local start = GetGameTimer()
    while not HasModelLoaded(hash) do
        Wait(10)
        if GetGameTimer() - start > timeout then
            print(("[RACKZ IDENTITY] Model load timeout: %s"):format(modelName))
            return false
        end
    end
    return true, hash
end

RegisterNetEvent('rackz_identity:open', function(slot)
    if isInIdentity then return end
    isInIdentity = true
    currentSlot = slot

    -- Routing bucket isolation
    SetPlayerRoutingBucket(cache.playerId, cache.playerId) -- keep isolated

    -- Teleport to safe interior (prevents falling / crash)
    local spawn = vector4(402.9, -996.8, -100.0, 180.0)
    RequestCollisionAtCoord(spawn.x, spawn.y, spawn.z)
    SetEntityCoords(cache.ped, spawn.x, spawn.y, spawn.z)
    SetEntityHeading(cache.ped, spawn.w)
    FreezeEntityPosition(cache.ped, true)
    SetEntityInvincible(cache.ped, true)

    Wait(500)
    CreateIdentityCam()

    SetNuiFocus(true, true)
    SendNUIMessage({ action = 'showIdentity', slot = slot })

    -- Preview model (default m)
    CreateThread(function()
        if LoadModelSafe("mp_m_freemode_01") then
            SetPlayerModel(cache.playerId, joaat("mp_m_freemode_01"))
            SetPedComponentVariation(cache.ped, 0, 0, 0, 0)
            SetEntityVisible(cache.ped, true, 0)
            -- Set heading towards cam
            SetEntityHeading(cache.ped, 340.0)
        end
    end)
end)

-- Update preview when sex changes (NUI calls this)
RegisterNUICallback('updatePreview', function(data, cb)
    local sex = data.sex
    local model = sex == "m" and "mp_m_freemode_01" or "mp_f_freemode_01"
    local ok, hash = LoadModelSafe(model)
    if ok then
        SetPlayerModel(cache.playerId, hash)
        SetPedComponentVariation(cache.ped, 0, 0, 0, 0)
        SetEntityVisible(cache.ped, true, 0)
        SetEntityHeading(cache.ped, 340.0)
    end
    cb('ok')
end)

RegisterNUICallback('createCharacter', function(data, cb)
    -- Extra client validation
    if not data.firstname or data.firstname:len() < 2 then
        SendNUIMessage({ action = 'error', msg = 'Firstname too short' })
        cb('ok') return
    end

    -- Validate via server then use core create
    lib.callback('rackz_identity:validate', false, function(valid, err)
        if not valid then
            SendNUIMessage({ action = 'error', msg = err })
            cb('ok')
            return
        end

        -- Use Rackz Core callback (HeidiSQL)
        Rackz.TriggerServerCallback('rackz:createCharacter', function(success, result)
            if success then
                SendNUIMessage({ action = 'hideIdentity' })
                SetNuiFocus(false, false)
                DestroyIdentityCam()
                FreezeEntityPosition(cache.ped, false)
                SetEntityInvincible(cache.ped, false)
                isInIdentity = false
                lib.notify({ description = 'Character created! Selecting...', type = 'success' })
                -- Auto select
                Wait(500)
                Rackz.TriggerServerCallback('rackz:selectCharacter', function(ok, err2)
                    if not ok then lib.notify({ description = err2, type = 'error' }) end
                end, result)
            else
                SendNUIMessage({ action = 'error', msg = result })
            end
            cb('ok')
        end, {
            firstname = data.firstname,
            lastname = data.lastname,
            dateofbirth = data.dateofbirth,
            sex = data.sex,
            height = tonumber(data.height),
            slot = currentSlot
        })
    end, data)
end)

RegisterNUICallback('closeIdentity', function(_, cb)
    SendNUIMessage({ action = 'hideIdentity' })
    SetNuiFocus(false, false)
    DestroyIdentityCam()
    FreezeEntityPosition(cache.ped, false)
    SetEntityInvincible(cache.ped, false)
    isInIdentity = false
    TriggerEvent('rackz:showMulticharacter')
    cb('ok')
end)

-- Skin apply export (called by rackz_core after spawn)
AddEventHandler('rackz_identity:applySkin', function(skin)
    if not skin then return end
    -- If using illenium-appearance or qb-clothing, hook here
    -- Example: exports['illenium-appearance']:setPedAppearance(cache.ped, skin)
    if GetResourceState('illenium-appearance') == 'started' and skin.appearance then
        exports['illenium-appearance']:setPedAppearance(cache.ped, skin.appearance)
    end
    -- Fallback: if skin has components
    if skin.components then
        for _, c in pairs(skin.components) do
            SetPedComponentVariation(cache.ped, c[1], c[2], c[3], 0)
        end
    end
end)

-- Prevent crash: cleanup on resource stop
AddEventHandler('onResourceStop', function(res)
    if res == GetCurrentResourceName() and isInIdentity then
        DestroyIdentityCam()
        SetNuiFocus(false, false)
    end
end)
