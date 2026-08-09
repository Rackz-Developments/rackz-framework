-- ============================================================
--  RACKZ DEVELOPMENTS - BANKING SERVER
--  Watermarked by Rackz Developments | HeidiSQL rackz_characters + rackz_banking_transactions
-- ============================================================

local function GetPlayer(source)
    return exports.rackz_core:GetPlayerFromId(source)
end

-- Get banking data callback
lib.callback.register('rackz_banking:getData', function(source)
    local xPlayer = GetPlayer(source)
    if not xPlayer then return nil end
    local transactions = MySQL.Sync.fetchAll([[
        SELECT * FROM rackz_banking_transactions 
        WHERE sender_citizenid = ? OR receiver_citizenid = ? 
        ORDER BY date DESC LIMIT 20
    ]], { xPlayer.citizenid, xPlayer.citizenid })

    return {
        bank = xPlayer.getAccount('bank'),
        cash = xPlayer.getAccount('money'),
        black_money = xPlayer.getAccount('black_money'),
        name = xPlayer.fullname,
        transactions = transactions or {}
    }
end)

-- Deposit
RegisterNetEvent('rackz_banking:deposit', function(amount)
    local src = source
    local xPlayer = GetPlayer(src)
    if not xPlayer then return end
    amount = math.floor(tonumber(amount) or 0)
    if amount <= 0 then TriggerClientEvent('ox_lib:notify', src, { description='Invalid amount', type='error'}) return end
    if not xPlayer.canAfford('money', amount) then
        TriggerClientEvent('ox_lib:notify', src, { description='Not enough cash', type='error'}) return
    end
    xPlayer.removeMoney('money', amount, "bank deposit")
    xPlayer.addMoney('bank', amount, "bank deposit")
    MySQL.Async.execute("INSERT INTO rackz_banking_transactions (sender_citizenid, receiver_citizenid, sender_name, receiver_name, type, amount, message) VALUES (?, ?, ?, ?, 'deposit', ?, ?)", {
        xPlayer.citizenid, xPlayer.citizenid, xPlayer.fullname, xPlayer.fullname, amount, 'Cash deposit'
    })
    TriggerClientEvent('rackz_banking:update', src, xPlayer.getAccount('bank'), xPlayer.getAccount('money'))
    TriggerClientEvent('ox_lib:notify', src, { description=('Deposited $%s'):format(amount), type='success'})
end)

-- Withdraw
RegisterNetEvent('rackz_banking:withdraw', function(amount)
    local src = source
    local xPlayer = GetPlayer(src)
    if not xPlayer then return end
    amount = math.floor(tonumber(amount) or 0)
    if amount <= 0 then TriggerClientEvent('ox_lib:notify', src, { description='Invalid amount', type='error'}) return end
    if not xPlayer.canAfford('bank', amount) then
        TriggerClientEvent('ox_lib:notify', src, { description='Not enough in bank', type='error'}) return
    end
    xPlayer.removeMoney('bank', amount, "bank withdraw")
    xPlayer.addMoney('money', amount, "bank withdraw")
    MySQL.Async.execute("INSERT INTO rackz_banking_transactions (sender_citizenid, receiver_citizenid, sender_name, receiver_name, type, amount, message) VALUES (?, ?, ?, ?, 'withdraw', ?, ?)", {
        xPlayer.citizenid, xPlayer.citizenid, xPlayer.fullname, xPlayer.fullname, amount, 'Cash withdraw'
    })
    TriggerClientEvent('rackz_banking:update', src, xPlayer.getAccount('bank'), xPlayer.getAccount('money'))
    TriggerClientEvent('ox_lib:notify', src, { description=('Withdrew $%s'):format(amount), type='success'})
end)

-- Transfer (to another citizenid or online player)
RegisterNetEvent('rackz_banking:transfer', function(targetCitizenId, amount, note)
    local src = source
    local xPlayer = GetPlayer(src)
    if not xPlayer then return end
    amount = math.floor(tonumber(amount) or 0)
    if amount <= 0 then TriggerClientEvent('ox_lib:notify', src, { description='Invalid amount', type='error'}) return end
    if not targetCitizenId or targetCitizenId == "" then TriggerClientEvent('ox_lib:notify', src, { description='Enter recipient citizenid or ID', type='error'}) return end
    if not xPlayer.canAfford('bank', amount) then TriggerClientEvent('ox_lib:notify', src, { description='Not enough in bank', type='error'}) return end

    -- Allow transfer by server ID as well
    local targetPlayer = nil
    if tonumber(targetCitizenId) then
        targetPlayer = GetPlayer(tonumber(targetCitizenId))
        if targetPlayer then targetCitizenId = targetPlayer.citizenid end
    end

    -- Verify receiver exists in DB
    MySQL.Async.single("SELECT citizenid, firstname, lastname, bank FROM rackz_characters WHERE citizenid = ?", { targetCitizenId }, function(row)
        if not row then
            TriggerClientEvent('ox_lib:notify', src, { description='Recipient not found (check CitizenID)', type='error'})
            return
        end
        if row.citizenid == xPlayer.citizenid then TriggerClientEvent('ox_lib:notify', src, { description='Cannot transfer to yourself', type='error'}) return end

        -- Deduct sender
        xPlayer.removeMoney('bank', amount, "transfer to "..row.citizenid)
        -- Add receiver (online or offline)
        if targetPlayer then
            targetPlayer.addMoney('bank', amount, "transfer from "..xPlayer.citizenid)
            TriggerClientEvent('ox_lib:notify', targetPlayer.source, { description=('Received $%s from %s'):format(amount, xPlayer.fullname), type='success'})
            MySQL.Async.execute("INSERT INTO rackz_banking_transactions (sender_citizenid, receiver_citizenid, sender_name, receiver_name, type, amount, message) VALUES (?, ?, ?, ?, 'transfer', ?, ?)", {
                xPlayer.citizenid, row.citizenid, xPlayer.fullname, row.firstname.." "..row.lastname, amount, note or 'Transfer'
            })
            TriggerClientEvent('rackz_banking:update', src, xPlayer.getAccount('bank'), xPlayer.getAccount('money'))
            TriggerClientEvent('ox_lib:notify', src, { description=('Transferred $%s to %s'):format(amount, row.firstname.." "..row.lastname), type='success'})
        else
            -- Offline -> direct DB
            MySQL.Async.execute("UPDATE rackz_characters SET bank = bank + ? WHERE citizenid = ?", { amount, row.citizenid })
            MySQL.Async.execute("INSERT INTO rackz_banking_transactions (sender_citizenid, receiver_citizenid, sender_name, receiver_name, type, amount, message) VALUES (?, ?, ?, ?, 'transfer', ?, ?)", {
                xPlayer.citizenid, row.citizenid, xPlayer.fullname, row.firstname.." "..row.lastname, amount, note or 'Transfer (offline)'
            })
            TriggerClientEvent('rackz_banking:update', src, xPlayer.getAccount('bank'), xPlayer.getAccount('money'))
            TriggerClientEvent('ox_lib:notify', src, { description=('Transferred $%s to %s (offline)'):format(amount, row.firstname.." "..row.lastname), type='success'})
        end
    end)
end)

-- Search characters for transfer (autocomplete)
lib.callback.register('rackz_banking:searchPlayer', function(source, query)
    if not query or #query < 2 then return {} end
    local rows = MySQL.Sync.fetchAll("SELECT citizenid, firstname, lastname, phone FROM rackz_characters WHERE firstname LIKE ? OR lastname LIKE ? OR citizenid LIKE ? LIMIT 8", {
        "%"..query.."%", "%"..query.."%", "%"..query.."%"
    })
    return rows or {}
end)

-- Paycheck example (call from jobs)
RegisterNetEvent('rackz_banking:paycheck', function()
    local xPlayer = GetPlayer(source)
    if not xPlayer then return end
    -- Get job salary from DB
    local row = MySQL.Sync.single("SELECT salary FROM rackz_job_grades WHERE job_name = ? AND grade = ?", { xPlayer.job.name, xPlayer.job.grade })
    local salary = row and row.salary or 50
    xPlayer.addMoney('bank', salary, "paycheck")
    MySQL.Async.execute("INSERT INTO rackz_banking_transactions (receiver_citizenid, receiver_name, type, amount, message) VALUES (?, ?, 'paycheck', ?, ?)", {
        xPlayer.citizenid, xPlayer.fullname, salary, ('Paycheck %s'):format(xPlayer.job.name)
    })
    TriggerClientEvent('ox_lib:notify', source, { description=('Paycheck $%s received'):format(salary), type='success'})
end)

print("^2[RACKZ BANKING] Server loaded - Watermarked by Rackz Developments^0")
