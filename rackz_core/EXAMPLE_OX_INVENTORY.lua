-- ============================================================
--  RACKZ DEVELOPMENTS - OX_INVENTORY EXAMPLE
--  Watermarked by Rackz Developments
-- ============================================================

-- SERVER SIDE - Give item via Rackz Player Object (preferred)
RegisterCommand('givebread', function(source)
    local xPlayer = exports.rackz_core:GetPlayerFromId(source)
    if xPlayer then
        if xPlayer.addItem('bread', 5) then
            TriggerClientEvent('ox_lib:notify', source, { description = 'Gave 5x bread', type='success'})
        end
    end
end)

-- SERVER - Check has item before crafting
lib.callback.register('rackz:craft:canCraft', function(source)
    local xPlayer = exports.rackz_core:GetPlayerFromId(source)
    return xPlayer.hasItem('iron', 10) and xPlayer.hasItem('wood', 5)
end)

-- SERVER - Shop that requires job (ox_inventory shop still uses Rackz check)
-- In ox_inventory shops.lua you can add job check via canOpen callback

-- CLIENT - Open stash
RegisterCommand('stash', function()
    local pData = exports.rackz_core:GetPlayerData()
    exports.ox_inventory:openInventory('stash', 'rackz_'..pData.citizenid)
end)

-- Metadata example - Give phone with citizenid
local xPlayer = exports.rackz_core:GetPlayerFromId(source)
xPlayer.addItem('phone', 1, { citizenid = xPlayer.citizenid, phoneNumber = xPlayer.phone })
