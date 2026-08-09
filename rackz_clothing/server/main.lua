-- ============================================================
--  RACKZ DEVELOPMENTS - CLOTHING SERVER
--  Watermarked by Rackz Developments | HeidiSQL rackz_characters.skin + rackz_outfits
-- ============================================================

-- Save skin (called after illenium save)
RegisterNetEvent('rackz_clothing:saveSkin', function(appearance)
    local src = source
    local xPlayer = exports.rackz_core:GetPlayerFromId(src)
    if not xPlayer then return end
    if not appearance then return end

    local jsonSkin = json.encode(appearance)
    MySQL.Async.execute("UPDATE rackz_characters SET skin = ? WHERE citizenid = ?", { jsonSkin, xPlayer.citizenid })
    -- Update in-memory
    if xPlayer.skin ~= nil then
        -- player object stores skin json string, but we keep metadata
    end
    print(("[RACKZ CLOTHING] Saved skin for %s (%s)"):format(xPlayer.fullname, xPlayer.citizenid))
end)

-- Load skin callback for client spawn
lib.callback.register('rackz_clothing:getSkin', function(source)
    local xPlayer = exports.rackz_core:GetPlayerFromId(source)
    if not xPlayer then return nil end
    local row = MySQL.Sync.single("SELECT skin FROM rackz_characters WHERE citizenid = ?", { xPlayer.citizenid })
    if row and row.skin then
        return json.decode(row.skin)
    end
    return nil
end)

-- Outfits
lib.callback.register('rackz_clothing:getOutfits', function(source)
    local xPlayer = exports.rackz_core:GetPlayerFromId(source)
    if not xPlayer then return {} end
    local rows = MySQL.Sync.fetchAll("SELECT id, name, appearance FROM rackz_outfits WHERE citizenid = ?", { xPlayer.citizenid })
    return rows or {}
end)

RegisterNetEvent('rackz_clothing:saveOutfit', function(name, appearance)
    local src = source
    local xPlayer = exports.rackz_core:GetPlayerFromId(src)
    if not xPlayer or not name or not appearance then return end
    if #name < 2 then TriggerClientEvent('ox_lib:notify', src, { description = 'Outfit name too short', type='error'}) return end
    MySQL.Async.execute("INSERT INTO rackz_outfits (citizenid, name, appearance) VALUES (?, ?, ?)", {
        xPlayer.citizenid, name, json.encode(appearance)
    }, function()
        TriggerClientEvent('ox_lib:notify', src, { description = ('Outfit "%s" saved!'):format(name), type='success'})
    end)
end)

RegisterNetEvent('rackz_clothing:deleteOutfit', function(id)
    local src = source
    local xPlayer = exports.rackz_core:GetPlayerFromId(src)
    if not xPlayer then return end
    MySQL.Async.execute("DELETE FROM rackz_outfits WHERE id = ? AND citizenid = ?", { id, xPlayer.citizenid })
    TriggerClientEvent('ox_lib:notify', src, { description = 'Outfit deleted', type='inform'})
end)

lib.callback.register('rackz_clothing:getOutfit', function(source, id)
    local xPlayer = exports.rackz_core:GetPlayerFromId(source)
    if not xPlayer then return nil end
    local row = MySQL.Sync.single("SELECT appearance FROM rackz_outfits WHERE id = ? AND citizenid = ?", { id, xPlayer.citizenid })
    if row then return json.decode(row.appearance) end
    return nil
end)

-- Admin set skin command
lib.addCommand(Config.Clothing.AdminCommand, {
    help = 'Open skin menu for target (Rackz)',
    params = { { name='target', type='player', help='Player ID'} },
    restricted = 'group.admin'
}, function(source, args)
    TriggerClientEvent('rackz_clothing:openCustomization', args.target, nil, true)
end)

print("^2[RACKZ CLOTHING] Server loaded - Watermarked by Rackz Developments^0")
