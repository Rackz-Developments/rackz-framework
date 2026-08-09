-- ============================================================
--  RACKZ DEVELOPMENTS - RACKZ CORE SERVER
--  Watermarked by Rackz Developments
--  Advanced Framework - ESX Replacement
-- ============================================================

local function GetLicense(source)
    for _, v in pairs(GetPlayerIdentifiers(source)) do
        if string.sub(v, 1, string.len("license:")) == "license:" then
            return v
        end
    end
    return nil
end

-- Player connecting - ensure rackz_users exists (HeidiSQL)
AddEventHandler('playerConnecting', function(name, setKickReason, deferrals)
    local src = source
    local license = GetLicense(src)
    if not license then
        deferrals.done("License not found. Restart FiveM.")
        return
    end
end)

-- Ensure user exists
RegisterNetEvent('rackz:ensureUser', function()
    local src = source
    local license = GetLicense(src)
    local identifiers = GetPlayerIdentifiers(src)
    local discord, steam, fivem = nil, nil, nil
    for _, id in pairs(identifiers) do
        if id:find("discord:") then discord = id end
        if id:find("steam:") then steam = id end
        if id:find("fivem:") then fivem = id end
    end
    local name = GetPlayerName(src)

    MySQL.Async.single("SELECT license FROM rackz_users WHERE license = ?", { license }, function(row)
        if not row then
            MySQL.Async.execute("INSERT INTO rackz_users (license, discord, steam, fivem, name) VALUES (?, ?, ?, ?, ?)", {
                license, discord, steam, fivem, name
            })
            print(("[RACKZ] New user created: %s (%s)"):format(name, license))
        else
            MySQL.Async.execute("UPDATE rackz_users SET discord = ?, steam = ?, name = ?, last_seen = NOW() WHERE license = ?", {
                discord, steam, name, license
            })
        end
    end)
end)

-- ===================== MULTICHARACTER CALLBACKS =====================

Rackz.RegisterServerCallback('rackz:getCharacters', function(source, cb)
    local license = GetLicense(source)
    if not license then cb({}) return end

    MySQL.Async.fetchAll("SELECT * FROM rackz_characters WHERE license = ? ORDER BY slot ASC", { license }, function(chars)
        local formatted = {}
        for _, v in pairs(chars) do
            table.insert(formatted, {
                id = v.id,
                citizenid = v.citizenid,
                slot = v.slot,
                firstname = v.firstname,
                lastname = v.lastname,
                dateofbirth = v.dateofbirth,
                sex = v.sex,
                height = v.height,
                job = v.job,
                job_grade = v.job_grade,
                gang = v.gang,
                bank = v.bank,
                phone = v.phone,
                skin = v.skin and json.decode(v.skin) or nil,
                metadata = v.metadata and json.decode(v.metadata) or {}
            })
        end
        cb(formatted)
    end)
end)

Rackz.RegisterServerCallback('rackz:createCharacter', function(source, cb, data)
    local license = GetLicense(source)
    if not license then cb(false, "License not found") return end

    -- Validate
    if not data.firstname or not data.lastname or not data.dateofbirth or not data.sex then
        cb(false, "Missing fields")
        return
    end
    if data.slot < 1 or data.slot > Config.MaxCharacters then cb(false, "Invalid slot") return end

    -- Check if slot taken
    MySQL.Async.single("SELECT id FROM rackz_characters WHERE license = ? AND slot = ?", { license, data.slot }, function(row)
        if row then cb(false, "Slot already occupied") return end

        local citizenid = "RACKZ" .. math.random(100000, 999999) .. string.upper(string.sub(data.firstname,1,1) .. string.sub(data.lastname,1,1))
        local phone = "07" .. math.random(100000000, 999999999)

        -- Generate default skin placeholder
        local defaultSkin = json.encode({
            model = data.sex == "m" and "mp_m_freemode_01" or "mp_f_freemode_01",
            face = 0
        })

        MySQL.Async.execute(
            "INSERT INTO rackz_characters (license, citizenid, slot, firstname, lastname, dateofbirth, sex, height, phone, job, job_grade, money, bank, skin, metadata, position) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)",
            {
                license, citizenid, data.slot, data.firstname, data.lastname, data.dateofbirth, data.sex, data.height or 180, phone,
                "unemployed", 0,
                json.encode({ cash = Config.StartingCash }),
                Config.StartingBank,
                defaultSkin,
                json.encode({ hunger = 100, thirst = 100, stress = 0 }),
                json.encode(Config.DefaultSpawn)
            },
            function(affected)
                if affected > 0 then
                    print(("[RACKZ] Character created: %s %s (%s) by %s"):format(data.firstname, data.lastname, citizenid, license))
                    cb(true, citizenid)
                else
                    cb(false, "Database error")
                end
            end
        )
    end)
end)

Rackz.RegisterServerCallback('rackz:deleteCharacter', function(source, cb, citizenid)
    local license = GetLicense(source)
    MySQL.Async.single("SELECT license FROM rackz_characters WHERE citizenid = ?", { citizenid }, function(row)
        if not row or row.license ~= license then cb(false) return end
        MySQL.Async.execute("DELETE FROM rackz_characters WHERE citizenid = ?", { citizenid }, function()
            -- Also delete vehicles/houses etc if needed
            MySQL.Async.execute("DELETE FROM rackz_vehicles WHERE citizenid = ?", { citizenid })
            cb(true)
        end)
    end)
end)

Rackz.RegisterServerCallback('rackz:selectCharacter', function(source, cb, citizenid)
    local license = GetLicense(source)
    MySQL.Async.single("SELECT * FROM rackz_characters WHERE citizenid = ? AND license = ?", { citizenid, license }, function(char)
        if not char then cb(false, "Character not found") return end

        -- Put player in routing bucket 0 (leave multicharacter bug)
        if Config.EnableRoutingBucket then
            SetPlayerRoutingBucket(source, 0)
        end

        -- Create Rackz Player Object
        local Player = Rackz.CreatePlayer(source, citizenid, char)
        -- Update last_seen
        MySQL.Async.execute("UPDATE rackz_users SET last_seen = NOW() WHERE license = ?", { license })

        -- Trigger client spawn
        TriggerClientEvent('rackz:characterSelected', source, char, Player)
        TriggerEvent('rackz:playerLoaded', source, Player)

        print(("[RACKZ] %s selected character %s %s"):format(GetPlayerName(source), char.firstname, char.lastname))
        cb(true)
    end)
end)

-- Save position periodically + on disconnect (more advanced than ESX)
CreateThread(function()
    while true do
        Wait(60000)
        for src, player in pairs(Rackz.Players) do
            if type(src) == "number" and player.save then
                -- Update position from ped
                local ped = GetPlayerPed(src)
                if ped and ped ~= 0 then
                    local coords = GetEntityCoords(ped)
                    local heading = GetEntityHeading(ped)
                    player.position = vector4(coords.x, coords.y, coords.z, heading)
                end
                player.save()
            end
        end
    end
end)

AddEventHandler('playerDropped', function(reason)
    local src = source
    local player = Rackz.GetPlayerBySource(src)
    if player then
        player.save()
        Rackz.Players[src] = nil
        Rackz.Players[player.citizenid] = nil
        print(("[RACKZ] Player saved & dropped: %s"):format(player.fullname))
    end
end)

-- Commands
RegisterCommand('logout', function(source)
    local player = Rackz.GetPlayerBySource(source)
    if player then
        player.save()
        Rackz.Players[source] = nil
        Rackz.Players[player.citizenid] = nil
        TriggerClientEvent('rackz:showMulticharacter', source)
        if Config.EnableRoutingBucket then
            SetPlayerRoutingBucket(source, source) -- isolate
        end
    end
end)

-- Money exports for other resources
RegisterNetEvent('rackz:addMoney', function(account, amount)
    local src = source
    local player = Rackz.GetPlayerBySource(src)
    if player then player.addMoney(account, amount, "event") end
end)

-- Ox Inventory hooks - ensure cash item sync
AddEventHandler('ox_inventory:loadInventory', function(source)
    -- ox handles this
end)

-- Admin command to set job (Watermarked)
lib.addCommand('setjob', {
    help = 'Set player job (Rackz Developments)',
    params = {
        { name = 'target', type = 'player', help = 'Target player ID' },
        { name = 'job', type = 'string', help = 'Job name' },
        { name = 'grade', type = 'number', help = 'Grade' },
    },
    restricted = 'group.admin'
}, function(source, args)
    local xPlayer = Rackz.GetPlayerBySource(args.target)
    if xPlayer then
        xPlayer.setJob(args.job, args.grade)
        TriggerClientEvent('ox_lib:notify', source, { description = ("Set %s job to %s %s"):format(xPlayer.fullname, args.job, args.grade), type = 'success' })
    else
        TriggerClientEvent('ox_lib:notify', source, { description = 'Player not found or not loaded', type = 'error' })
    end
end)

lib.addCommand('givecash', {
    help = 'Give cash (Rackz)',
    params = {
        { name = 'amount', type: 'number', help: 'Amount' }
    }
}, function(source, args)
    local xPlayer = Rackz.GetPlayerBySource(source)
    if xPlayer then xPlayer.addMoney('money', args.amount, 'command') end
end)

-- Version check
CreateThread(function()
    print("^5[RACKZ CORE] Server started - Watermarked by Rackz Developments^0")
end)
