-- ============================================================
--  RACKZ DEVELOPMENTS - CALLBACK SYSTEM (Advanced RPC)
--  Watermarked by Rackz Developments
--  More advanced than ESX - Promise based + ox_lib
-- ============================================================
Rackz.Callbacks = {}
Rackz.ServerCallbacks = {}

function Rackz.RegisterServerCallback(name, cb)
    Rackz.ServerCallbacks[name] = cb
end

function Rackz.TriggerServerCallback(name, source, cb, ...)
    if Rackz.ServerCallbacks[name] then
        Rackz.ServerCallbacks[name](source, cb, ...)
    else
        print(("[RACKZ CORE] Callback not found: %s"):format(name))
    end
end

RegisterNetEvent('rackz:triggerServerCallback', function(name, requestId, ...)
    local src = source
    if Rackz.ServerCallbacks[name] then
        Rackz.ServerCallbacks[name](src, function(...)
            TriggerClientEvent('rackz:serverCallback', src, requestId, ...)
        end, ...)
    end
end)

-- Server -> Client callback
local ClientCallbacks = {}
function Rackz.TriggerClientCallback(playerId, name, cb, ...)
    ClientCallbacks[name] = cb
    TriggerClientEvent('rackz:triggerClientCallback', playerId, name, ...)
end

RegisterNetEvent('rackz:clientCallback', function(name, ...)
    if ClientCallbacks[name] then
        ClientCallbacks[name](...)
        ClientCallbacks[name] = nil
    end
end)
