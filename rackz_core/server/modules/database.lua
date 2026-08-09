-- ============================================================
--  RACKZ DEVELOPMENTS - DATABASE MODULE
--  Watermarked by Rackz Developments | HeidiSQL Optimized
-- ============================================================
Rackz.DB = {}

-- Safe query wrapper with oxmysql
function Rackz.DB.Execute(query, params, cb)
    if cb then
        MySQL.Async.execute(query, params, cb)
    else
        return MySQL.Sync.execute(query, params)
    end
end

function Rackz.DB.FetchAll(query, params, cb)
    if cb then
        MySQL.Async.fetchAll(query, params, cb)
    else
        return MySQL.Sync.fetchAll(query, params)
    end
end

function Rackz.DB.FetchSingle(query, params, cb)
    if cb then
        MySQL.Async.single(query, params, cb)
    else
        return MySQL.Sync.single(query, params)
    end
end

-- Initialize database tables check
CreateThread(function()
    Wait(1000)
    MySQL.Async.fetchAll("SHOW TABLES LIKE 'rackz_users'", {}, function(result)
        if #result == 0 then
            print("^1[RACKZ CORE] CRITICAL: rackz_framework database NOT FOUND! Import sql/database.sql via HeidiSQL^0")
        else
            print("^2[RACKZ CORE] Database verified - Rackz Developments^0")
        end
    end)
end)
