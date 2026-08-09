-- ============================================================
--  RACKZ DEVELOPMENTS - PLAYER CLASS
--  Watermarked by Rackz Developments
--  Advanced Player Object - More than ESX
--  Supports: ox_inventory metadata, ox_target interactions
-- ============================================================

Rackz.Players = {}

local function CreatePlayerObject(source, citizenid, data)
    local self = {}

    self.source = source
    self.citizenid = citizenid
    self.license = data.license
    self.slot = data.slot
    self.cid = data.id -- DB id

    self.firstname = data.firstname
    self.lastname = data.lastname
    self.fullname = data.firstname .. " " .. data.lastname
    self.dateofbirth = data.dateofbirth
    self.sex = data.sex
    self.height = data.height
    self.phone = data.phone

    self.job = { name = data.job, grade = data.job_grade, label = data.job, grade_label = tostring(data.job_grade) }
    self.gang = { name = data.gang, grade = data.gang_grade }

    self.accounts = {
        bank = data.bank,
        money = json.decode(data.money) and json.decode(data.money).cash or Config.StartingCash,
        black_money = data.black_money,
        crypto = data.crypto
    }
    -- Handle money json properly
    if data.money then
        local m = json.decode(data.money)
        if m then self.accounts.money = m.cash or 500 end
    end

    self.position = data.position and json.decode(data.position) or Config.DefaultSpawn
    self.metadata = data.metadata and json.decode(data.metadata) or {
        hunger = data.hunger or 100,
        thirst = data.thirst or 100,
        stress = data.stress or 0,
        is_dead = data.is_dead == 1,
        health = data.health,
        armor = data.armor
    }
    self.skin = data.skin and json.decode(data.skin) or nil

    -- ========== FUNCTIONS ==========
    function self.getName()
        return self.fullname
    end

    function self.getIdentifier()
        return self.license
    end

    function self.getCitizenId()
        return self.citizenid
    end

    function self.getMoney()
        return self.accounts.money
    end

    function self.getAccount(account)
        return self.accounts[account] or 0
    end

    function self.addMoney(account, amount, reason)
        amount = math.floor(amount)
        if not self.accounts[account] then return false end
        self.accounts[account] = self.accounts[account] + amount
        if account == 'bank' then
            TriggerClientEvent('rackz:notify', self.source, ("+$%s to bank"):format(amount), 'success')
        elseif account == 'money' then
            -- Sync with ox_inventory? cash is separate item
            TriggerClientEvent('rackz:notify', self.source, ("+$%s cash"):format(amount), 'success')
        end
        self.save()
        -- Log reason for anticheat
        if Config.Debug then print(("[RACKZ] %s added %s %s | Reason: %s"):format(self.fullname, amount, account, reason or "unknown")) end
        return true
    end

    function self.removeMoney(account, amount, reason)
        amount = math.floor(amount)
        if not self.accounts[account] then return false end
        if self.accounts[account] < amount then return false end
        self.accounts[account] = self.accounts[account] - amount
        self.save()
        if Config.Debug then print(("[RACKZ] %s removed %s %s | Reason: %s"):format(self.fullname, amount, account, reason or "unknown")) end
        return true
    end

    function self.setMoney(account, amount)
        self.accounts[account] = math.floor(amount)
        self.save()
        return true
    end

    function self.canAfford(account, amount)
        return (self.accounts[account] or 0) >= amount
    end

    -- Job functions - MORE ADVANCED THAN ESX (supports boss, grades, DB sync)
    function self.setJob(jobName, grade)
        grade = tonumber(grade) or 0
        self.job.name = jobName
        self.job.grade = grade
        MySQL.Async.execute("UPDATE rackz_characters SET job = ?, job_grade = ? WHERE citizenid = ?", { jobName, grade, self.citizenid })
        TriggerClientEvent('rackz:setJob', self.source, self.job)
        TriggerEvent('rackz:jobUpdated', self.source, self.job)
        print(("[RACKZ] %s set job to %s grade %s"):format(self.fullname, jobName, grade))
    end

    function self.setGang(gangName, grade)
        self.gang.name = gangName
        self.gang.grade = grade
        MySQL.Async.execute("UPDATE rackz_characters SET gang = ?, gang_grade = ? WHERE citizenid = ?", { gangName, grade, self.citizenid })
        TriggerClientEvent('rackz:setGang', self.source, self.gang)
    end

    function self.setMeta(key, value)
        self.metadata[key] = value
        self.save()
        TriggerClientEvent('rackz:playerLoaded', self.source, self)
    end

    function self.getMeta(key)
        return self.metadata[key]
    end

    -- Inventory bridge - 100% ox_inventory native
    function self.getInventory()
        if GetResourceState('ox_inventory') ~= 'started' then return nil end
        return exports.ox_inventory:GetInventory(self.source, false)
    end

    function self.addItem(item, count, metadata)
        if GetResourceState('ox_inventory') ~= 'started' then return false end
        return exports.ox_inventory:AddItem(self.source, item, count, metadata)
    end

    function self.removeItem(item, count, metadata)
        if GetResourceState('ox_inventory') ~= 'started' then return false end
        return exports.ox_inventory:RemoveItem(self.source, item, count, metadata)
    end

    function self.hasItem(item, count)
        if GetResourceState('ox_inventory') ~= 'started' then return false end
        local c = exports.ox_inventory:Search(self.source, 'count', item)
        return c >= (count or 1)
    end

    -- Save to DB (HeidiSQL safe)
    function self.save()
        local pos = GetEntityCoords(GetPlayerPed(self.source)) -- fallback if position not set
        -- We save metadata json
        MySQL.Async.execute(
            "UPDATE rackz_characters SET bank = ?, black_money = ?, crypto = ?, money = ?, hunger = ?, thirst = ?, stress = ?, health = ?, armor = ?, metadata = ?, position = ? WHERE citizenid = ?",
            {
                self.accounts.bank,
                self.accounts.black_money,
                self.accounts.crypto,
                json.encode({ cash = self.accounts.money }),
                self.metadata.hunger or 100,
                self.metadata.thirst or 100,
                self.metadata.stress or 0,
                self.metadata.health or 200,
                self.metadata.armor or 0,
                json.encode(self.metadata),
                json.encode(self.position),
                self.citizenid
            }
        )
    end

    function self.logout()
        self.save()
        -- Clear ox_inventory stash? ox does automatically
    end

    -- Trigger events
    TriggerClientEvent('rackz:playerLoaded', self.source, {
        citizenid = self.citizenid,
        firstname = self.firstname,
        lastname = self.lastname,
        job = self.job,
        gang = self.gang,
        accounts = self.accounts,
        metadata = self.metadata
    })

    -- Sync with ox_inventory identity
    if GetResourceState('ox_inventory') == 'started' then
        -- Set ox_inventory character info for shops etc
        exports.ox_inventory:setPlayerInventory({
            source = self.source,
            identifier = self.citizenid,
            name = self.fullname,
            sex = self.sex,
            dateofbirth = self.dateofbirth
        })
    end

    return self
end

function Rackz.CreatePlayer(source, citizenid, data)
    local player = CreatePlayerObject(source, citizenid, data)
    Rackz.Players[source] = player
    Rackz.Players[citizenid] = player -- dual key
    return player
end

function Rackz.GetPlayerBySource(source)
    return Rackz.Players[source]
end

function Rackz.GetPlayerByCitizenId(citizenid)
    return Rackz.Players[citizenid]
end

function Rackz.GetPlayerFromId(source)
    return Rackz.Players[source]
end

-- Export for other resources (more advanced than ESX)
exports('GetPlayerFromId', function(source) return Rackz.GetPlayerBySource(source) end)
exports('GetPlayerByCitizenId', function(citizenid) return Rackz.GetPlayerByCitizenId(citizenid) end)
exports('GetPlayers', function() return Rackz.Players end)

-- Save all on resource stop
AddEventHandler('onResourceStop', function(res)
    if res == GetCurrentResourceName() then
        for _, v in pairs(Rackz.Players) do
            if v.save then pcall(v.save) end
        end
    end
end)
