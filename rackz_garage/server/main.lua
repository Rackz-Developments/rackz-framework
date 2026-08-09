-- ============================================================
--  RACKZ DEVELOPMENTS - GARAGE SERVER
--  Watermarked by Rackz Developments | HeidiSQL rackz_vehicles + rackz_garages
-- ============================================================

local function GetPlayer(source) return exports.rackz_core:GetPlayerFromId(source) end

local function GeneratePlate()
    local chars = "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"
    local plate = ""
    for i=1,3 do plate = plate..string.sub(chars, math.random(1,#chars), math.random(1,#chars)) end
    plate = plate .. math.random(100,999)
    -- ensure unique via DB check loop (safe)
    return plate:upper():sub(1,8)
end

-- Callbacks
lib.callback.register('rackz_garage:getVehicles', function(source, garageName)
    local xPlayer = GetPlayer(source)
    if not xPlayer then return {} end
    local rows
    if garageName == 'impound' then
        rows = MySQL.Sync.fetchAll("SELECT * FROM rackz_vehicles WHERE citizenid = ? AND state = 2", { xPlayer.citizenid })
    else
        -- show vehicles assigned to this garage OR all if public
        rows = MySQL.Sync.fetchAll("SELECT * FROM rackz_vehicles WHERE citizenid = ? AND (garage = ? OR garage = 'pillbox') ORDER BY id DESC", { xPlayer.citizenid, garageName })
        -- also include all where state=1 regardless garage? keep simple
        if #rows==0 then
            rows = MySQL.Sync.fetchAll("SELECT * FROM rackz_vehicles WHERE citizenid = ? AND state = 1", { xPlayer.citizenid })
        end
    end
    -- decode props
    for _, v in pairs(rows or {}) do
        if v.props and v.props ~= "" then
            local ok, dec = pcall(json.decode, v.props)
            if ok then v.propsDecoded = dec end
        end
    end
    return rows or {}
end)

lib.callback.register('rackz_garage:getGarages', function(source)
    local rows = MySQL.Sync.fetchAll("SELECT * FROM rackz_garages", {})
    return rows or {}
end)

-- Spawn vehicle (deduct impound fee if needed)
RegisterNetEvent('rackz_garage:spawnVehicle', function(vehicleId, garageName)
    local src = source
    local xPlayer = GetPlayer(src)
    if not xPlayer then return end
    local row = MySQL.Sync.single("SELECT * FROM rackz_vehicles WHERE id = ? AND citizenid = ?", { vehicleId, xPlayer.citizenid })
    if not row then TriggerClientEvent('ox_lib:notify', src, { description='Vehicle not found', type='error'}) return end

    local isImpounded = row.state == 2
    local fee = 750
    if isImpounded then
        if not xPlayer.canAfford('bank', fee) and not xPlayer.canAfford('money', fee) then
            TriggerClientEvent('ox_lib:notify', src, { description=('Impound fee $%s - not enough money'):format(fee), type='error'}) return
        end
        -- charge bank first
        if xPlayer.canAfford('bank', fee) then xPlayer.removeMoney('bank', fee, "impound fee") else xPlayer.removeMoney('money', fee, "impound fee") end
        MySQL.Async.execute("INSERT INTO rackz_banking_transactions (sender_citizenid, sender_name, type, amount, message) VALUES (?, ?, 'impound', ?, ?)", {
            xPlayer.citizenid, xPlayer.fullname, fee, 'Impound release '..row.plate
        })
    end

    MySQL.Async.execute("UPDATE rackz_vehicles SET state = 0, garage = ? WHERE id = ?", { garageName, vehicleId })
    TriggerClientEvent('rackz_garage:spawnClient', src, row)
end)

-- Store vehicle
RegisterNetEvent('rackz_garage:storeVehicle', function(plate, props, fuel, engine, body, garageName)
    local src = source
    local xPlayer = GetPlayer(src)
    if not xPlayer then return end
    plate = plate:gsub("%s+", ""):upper()
    local row = MySQL.Sync.single("SELECT id FROM rackz_vehicles WHERE plate = ? AND citizenid = ?", { plate, xPlayer.citizenid })
    if not row then
        -- If vehicle not in DB, insert it (for admin / purchased)
        -- props.model check
        MySQL.Async.execute("UPDATE rackz_vehicles SET props = ?, fuel = ?, engine = ?, body = ?, state = 1, garage = ? WHERE plate = ?", {
            json.encode(props), fuel or 100, engine or 1000, body or 1000, garageName, plate
        })
        TriggerClientEvent('ox_lib:notify', src, { description='Vehicle stored', type='success'})
        return
    end
    MySQL.Async.execute("UPDATE rackz_vehicles SET props = ?, fuel = ?, engine = ?, body = ?, state = 1, garage = ? WHERE plate = ?", {
        json.encode(props), fuel or 100, engine or 1000, body or 1000, garageName, plate
    })
    TriggerClientEvent('ox_lib:notify', src, { description='Vehicle parked in '..garageName, type='success'})
end)

-- Impound vehicle (admin / police)
RegisterNetEvent('rackz_garage:impoundVehicle', function(plate)
    local src = source
    MySQL.Async.execute("UPDATE rackz_vehicles SET state = 2, garage = 'impound' WHERE plate = ?", { plate })
    TriggerClientEvent('ox_lib:notify', src, { description='Vehicle impounded: '..plate, type='inform'})
end)

-- Give vehicle (admin / purchase)
lib.addCommand('givecar', {
    help = 'Give vehicle to player (Rackz)',
    params = {
        { name='target', type='player', help='Player ID' },
        { name='model', type='string', help='Spawn name e.g. adder' },
    },
    restricted = 'group.admin'
}, function(source, args)
    local xTarget = GetPlayer(args.target)
    if not xTarget then TriggerClientEvent('ox_lib:notify', source, { description='Target not online', type='error'}) return end
    local model = args.model:lower()
    local hash = joaat(model)
    if not IsModelInCdimage(hash) then TriggerClientEvent('ox_lib:notify', source, { description='Invalid model', type='error'}) return end
    local plate = GeneratePlate()
    -- Ensure unique
    for i=1,5 do
        local exists = MySQL.Sync.single("SELECT plate FROM rackz_vehicles WHERE plate = ?", { plate })
        if not exists then break end
        plate = GeneratePlate()
    end
    local props = json.encode({ model = hash, plate = plate })
    MySQL.Async.execute("INSERT INTO rackz_vehicles (citizenid, license, hash, model, plate, garage, props, state) VALUES (?, ?, ?, ?, ?, ?, ?, 1)", {
        xTarget.citizenid, xTarget.license, tostring(hash), model, plate, 'pillbox', props
    }, function()
        TriggerClientEvent('ox_lib:notify', source, { description=('Gave %s (%s) to %s'):format(model, plate, xTarget.fullname), type='success'})
        TriggerClientEvent('ox_lib:notify', args.target, { description=('Received %s [%s] in Pillbox Garage'):format(model, plate), type='success'})
    end)
end)

lib.addCommand('impound', {
    help = 'Impound nearest vehicle plate',
    params = { { name='plate', type='string', help='Plate'} },
    restricted = 'group.admin'
}, function(source, args)
    MySQL.Async.execute("UPDATE rackz_vehicles SET state = 2, garage='impound' WHERE plate = ?", { args.plate })
    TriggerClientEvent('ox_lib:notify', source, { description='Impounded '..args.plate, type='success'})
end)

-- Auto impound on player disconnect if vehicle out? Optional

print("^2[RACKZ GARAGE] Server loaded - Watermarked by Rackz Developments^0")
