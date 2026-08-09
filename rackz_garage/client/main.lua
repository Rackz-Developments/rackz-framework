-- ============================================================
--  RACKZ DEVELOPMENTS - GARAGE CLIENT
--  OX Target + OX Lib Menu | Watermarked by Rackz Developments
-- ============================================================
local spawnedVehicles = {}

local function GetGarageCoords(name, cb)
    lib.callback('rackz_garage:getGarages', false, function(garages)
        for _, g in pairs(garages or {}) do
            if g.name == name then cb(g) return end
        end
        cb(nil)
    end)
end

-- Spawn vehicle client
RegisterNetEvent('rackz_garage:spawnClient', function(vehicleData)
    local model = vehicleData.model
    local hash = joaat(model)
    if not IsModelInCdimage(hash) then hash = tonumber(vehicleData.hash) or hash end
    RequestModel(hash)
    local timeout = 5000
    local start = GetGameTimer()
    while not HasModelLoaded(hash) do Wait(10) if GetGameTimer() - start > timeout then lib.notify({ description='Model load timeout', type='error'}) return end end

    -- Find spawn coords for garage
    GetGarageCoords(vehicleData.garage, function(garage)
        local spawn = nil
        if garage and garage.spawn_coords then
            local decoded = json.decode(garage.spawn_coords)
            if decoded and decoded[1] then
                -- find free spot
                for _, s in pairs(decoded) do
                    if not IsAnyVehicleNearPoint(s.x, s.y, s.z, 2.5) then spawn = s break end
                end
                spawn = spawn or decoded[1]
            end
        end
        spawn = spawn or { x = 229.7, y = -800.1, z = 30.7, w = 340.0 }

        local veh = CreateVehicle(hash, spawn.x, spawn.y, spawn.z, spawn.w, true, false)
        SetVehicleNumberPlateText(veh, vehicleData.plate)
        SetVehicleOnGroundProperly(veh)
        SetEntityAsMissionEntity(veh, true, true)
        -- Apply props if stored
        local props = vehicleData.props and json.decode(vehicleData.props) or vehicleData.propsDecoded
        if props then
            -- Use ox_lib or ESX style props
            if lib.setVehicleProperties then
                lib.setVehicleProperties(veh, props)
            else
                -- fallback: set plate already
            end
            -- Alternative: if props is full vehicle properties, use SetVehicleProperties export
        end
        -- Fuel / damage
        if vehicleData.fuel then Entity(veh).state.fuel = vehicleData.fuel end
        if vehicleData.engine then SetVehicleEngineHealth(veh, vehicleData.engine) end
        if vehicleData.body then SetVehicleBodyHealth(veh, vehicleData.body) end
        -- Give keys via ox_inventory? or whatever keys system
        TriggerEvent('vehiclekeys:client:SetOwner', GetVehicleNumberPlateText(veh))
        TaskWarpPedIntoVehicle(cache.ped, veh, -1)
        SetModelAsNoLongerNeeded(hash)
        lib.notify({ description=('Spawned %s [%s]'):format(model, vehicleData.plate), type='success'})
        spawnedVehicles[vehicleData.plate] = veh
    end)
end)

-- Garage menu
local function OpenGarage(garageName, garageLabel)
    lib.callback('rackz_garage:getVehicles', false, function(vehicles)
        if not vehicles or #vehicles==0 then
            lib.notify({ description='No vehicles in '..garageLabel, type='inform'})
            return
        end
        local options = {}
        for _, v in pairs(vehicles) do
            local stateLabel = v.state == 2 and '🔒 IMPOUNDED ($750)' or (v.state==0 and '🟢 OUT' or '🅿️ IN GARAGE')
            table.insert(options, {
                label = ('%s [%s] %s'):format(v.model:upper(), v.plate, stateLabel),
                description = ('Garage: %s • Fuel %s%%'):format(v.garage, v.fuel),
                args = v,
                icon = 'car'
            })
        end
        lib.registerMenu({
            id = 'rackz_garage_menu',
            title = garageLabel.." - Rackz Garage",
            position = 'top-right',
            options = options,
            onSelect = function(selected, scroll, args)
                local veh = args
                if veh.state == 0 then
                    lib.notify({ description='Vehicle already out', type='error'}) return
                end
                TriggerServerEvent('rackz_garage:spawnVehicle', veh.id, garageName)
            end
        }, function() end)
        lib.showMenu('rackz_garage_menu')
    end, garageName)
end

-- Store current vehicle
local function StoreVehicle(garageName)
    local veh = cache.vehicle or GetVehiclePedIsIn(cache.ped, false)
    if not veh or veh==0 then veh = GetClosestVehicle(GetEntityCoords(cache.ped), 5.0, 0, 70) end
    if not veh or not DoesEntityExist(veh) then lib.notify({ description='No vehicle nearby', type='error'}) return end
    local plate = GetVehicleNumberPlateText(veh):gsub("%s+", "")
    local props = lib.getVehicleProperties and lib.getVehicleProperties(veh) or { model = GetEntityModel(veh), plate = plate }
    local fuel = Entity(veh).state.fuel or GetVehicleFuelLevel(veh)
    local engine = GetVehicleEngineHealth(veh)
    local body = GetVehicleBodyHealth(veh)
    -- Ownership check via server, but we try
    TriggerServerEvent('rackz_garage:storeVehicle', plate, props, fuel, engine, body, garageName)
    -- Delete entity after store (wait server confirm)
    Wait(300)
    if DoesEntityExist(veh) then DeleteEntity(veh) end
end

-- Create garages from DB + OX Target
CreateThread(function()
    Wait(2000)
    lib.callback('rackz_garage:getGarages', false, function(garages)
        if not garages or #garages==0 then
            -- fallback hardcoded if DB empty
            garages = {
                { name='pillbox', label='Pillbox Garage', coords='{"x":215.9,"y":-810.1,"z":30.7}', type='public', blip=357 },
                { name='legion', label='Legion Garage', coords='{"x":215.0,"y":-791.0,"z":30.8}', type='public', blip=357 },
                { name='impound', label='Impound Lot', coords='{"x":409.3,"y":-1623.5,"z":29.3}', type='impound', blip=357 },
            }
        end
        for _, g in pairs(garages) do
            local coords = type(g.coords)=='string' and json.decode(g.coords) or g.coords
            local vec = vec3(coords.x, coords.y, coords.z)
            -- Blip
            local blip = AddBlipForCoord(vec.x, vec.y, vec.z)
            SetBlipSprite(blip, g.blip or 357)
            SetBlipDisplay(blip, 4)
            SetBlipScale(blip, 0.7)
            SetBlipColour(blip, g.type=='impound' and 1 or 3)
            SetBlipAsShortRange(blip, true)
            BeginTextCommandSetBlipName("STRING")
            AddTextComponentString(g.label.." - Rackz")
            EndTextCommandSetBlipName(blip)

            -- OX Target zones (two options: open + store)
            local isImpound = g.type=='impound' or g.name=='impound'
            exports.ox_target:addBoxZone({
                coords = vec,
                size = vec3(4.0, 4.0, 2.5),
                rotation = 0,
                debug = false,
                options = {
                    {
                        name = 'rackz_garage:open:'..g.name,
                        icon = 'fa-solid fa-warehouse',
                        label = isImpound and 'Impound ($750)' or 'Open Garage',
                        distance = 2.5,
                        onSelect = function() OpenGarage(g.name, g.label) end
                    },
                    {
                        name = 'rackz_garage:store:'..g.name,
                        icon = 'fa-solid fa-square-parking',
                        label = 'Store Vehicle',
                        distance = 2.5,
                        onSelect = function() StoreVehicle(g.name) end,
                        canInteract = function() return IsPedInAnyVehicle(cache.ped, false) or #(GetEntityCoords(cache.ped)-vec) < 6.0 end
                    }
                }
            })
        end
        print("^2[RACKZ GARAGE] "..#garages.." garages loaded - Rackz Developments^0")
    end)
end)

-- Key: press to store if in vehicle near garage (optional radial)
RegisterCommand('garage', function()
    -- open nearest garage menu
    local coords = GetEntityCoords(cache.ped)
    lib.callback('rackz_garage:getGarages', false, function(garages)
        local nearest, dist = nil, 1000
        for _, g in pairs(garages or {}) do
            local c = type(g.coords)=='string' and json.decode(g.coords) or g.coords
            local d = #(coords - vec3(c.x,c.y,c.z))
            if d < dist then dist=d nearest=g end
        end
        if nearest and dist < 50.0 then OpenGarage(nearest.name, nearest.label) else lib.notify({description='No garage nearby', type='error'}) end
    end)
end)

-- Auto set fuel export for ox_inventory? no need

print("^5[RACKZ GARAGE] Client loaded - Watermarked by Rackz Developments^0")
