-- ============================================================
--  RACKZ DEVELOPMENTS - CLIENT CALLBACK
--  Watermarked by Rackz Developments
-- ============================================================
local callbacks = {}
local requestId = 0

function Rackz.TriggerServerCallback(name, cb, ...)
    requestId = requestId + 1
    callbacks[requestId] = cb
    TriggerServerEvent('rackz:triggerServerCallback', name, requestId, ...)
end

RegisterNetEvent('rackz:serverCallback', function(reqId, ...)
    if callbacks[reqId] then
        callbacks[reqId](...)
        callbacks[reqId] = nil
    end
end)

-- Client callback handler
local clientCallbacks = {}
function Rackz.RegisterClientCallback(name, cb)
    clientCallbacks[name] = cb
end

RegisterNetEvent('rackz:triggerClientCallback', function(name, ...)
    if clientCallbacks[name] then
        clientCallbacks[name](function(...)
            TriggerServerEvent('rackz:clientCallback', name, ...)
        end, ...)
    end
end)

-- OX_LIB callback alternative (promisify)
function Rackz.AwaitServerCallback(name, ...)
    local p = promise.new()
    Rackz.TriggerServerCallback(name, function(...)
        p:resolve({...})
    end, ...)
    local result = Citizen.Await(p)
    return table.unpack(result)
end
