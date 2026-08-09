-- ============================================================
--  RACKZ DEVELOPMENTS - MULTICHARACTER SERVER
--  Watermarked by Rackz Developments
-- ============================================================

-- Set routing bucket on join to isolate (CRASH-PROOF)
AddEventHandler('playerJoining', function()
    local src = source
    -- Put in own bucket until character selected
    SetPlayerRoutingBucket(src, src + 100)
end)

RegisterNetEvent('rackz:showMulticharacter', function()
    local src = source
    SetPlayerRoutingBucket(src, src + 100)
    TriggerClientEvent('rackz:showMulticharacter', src)
end)

print("^2[RACKZ MULTICHARACTER] Loaded - Watermarked by Rackz Developments^0")
