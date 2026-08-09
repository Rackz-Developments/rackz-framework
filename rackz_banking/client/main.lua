-- ============================================================
--  RACKZ DEVELOPMENTS - BANKING CLIENT
--  NUI + OX Target | Watermarked by Rackz Developments
-- ============================================================
local isOpen = false

local Banks = {
    { coords = vec3(149.9, -1040.5, 29.3), label = "Pacific Standard Bank", blip = { sprite=108, color=2 } },
    { coords = vec3(314.2, -278.8, 54.1), label = "Vault Bank", blip = { sprite=108, color=2 } },
    { coords = vec3(-1212.9, -330.8, 37.7), label = "Fleeca Bank", blip = { sprite=108, color=2 } },
}
local ATMs = {
    vec3(147.0, -1035.7, 29.3), vec3(-1212.1, -331.7, 37.7), vec3(-2072.4, -316.0, 13.3),
    vec3(1175.0, 2706.9, 38.0), vec3(540.0, 2671.0, 42.1)
}

local function OpenBanking()
    if isOpen then return end
    lib.callback('rackz_banking:getData', false, function(data)
        if not data then lib.notify({ description='Bank data error', type='error'}) return end
        isOpen = true
        SetNuiFocus(true, true)
        SendNUIMessage({
            action = 'openBanking',
            bank = data.bank,
            cash = data.cash,
            black_money = data.black_money,
            name = data.name,
            transactions = data.transactions
        })
    end)
end

local function CloseBanking()
    isOpen = false
    SetNuiFocus(false, false)
    SendNUIMessage({ action = 'closeBanking' })
end

RegisterNetEvent('rackz_banking:update', function(bank, cash)
    SendNUIMessage({ action = 'updateBalances', bank = bank, cash = cash })
end)

RegisterNUICallback('close', function(_, cb)
    CloseBanking()
    cb('ok')
end)

RegisterNUICallback('deposit', function(data, cb)
    local amount = tonumber(data.amount)
    if amount then TriggerServerEvent('rackz_banking:deposit', amount) end
    cb('ok')
    -- refresh after 400ms
    Wait(500)
    lib.callback('rackz_banking:getData', false, function(d) if d then SendNUIMessage({ action='updateBalances', bank=d.bank, cash=d.cash, transactions=d.transactions }) end end)
end)

RegisterNUICallback('withdraw', function(data, cb)
    local amount = tonumber(data.amount)
    if amount then TriggerServerEvent('rackz_banking:withdraw', amount) end
    cb('ok')
    Wait(500)
    lib.callback('rackz_banking:getData', false, function(d) if d then SendNUIMessage({ action='updateBalances', bank=d.bank, cash=d.cash, transactions=d.transactions }) end end)
end)

RegisterNUICallback('transfer', function(data, cb)
    local target = data.target
    local amount = tonumber(data.amount)
    local note = data.note
    if target and amount then TriggerServerEvent('rackz_banking:transfer', target, amount, note) end
    cb('ok')
    Wait(700)
    lib.callback('rackz_banking:getData', false, function(d) if d then SendNUIMessage({ action='updateBalances', bank=d.bank, cash=d.cash, transactions=d.transactions }) end end)
end)

RegisterNUICallback('searchPlayer', function(data, cb)
    lib.callback('rackz_banking:searchPlayer', false, function(results)
        cb(results)
    end, data.query)
end)

-- OX Target + Blips
CreateThread(function()
    Wait(1500)
    for _, bank in pairs(Banks) do
        local blip = AddBlipForCoord(bank.coords.x, bank.coords.y, bank.coords.z)
        SetBlipSprite(blip, bank.blip.sprite)
        SetBlipDisplay(blip, 4)
        SetBlipScale(blip, 0.8)
        SetBlipColour(blip, bank.blip.color)
        SetBlipAsShortRange(blip, true)
        BeginTextCommandSetBlipName("STRING")
        AddTextComponentString(bank.label.." - Rackz")
        EndTextCommandSetBlipName(blip)

        exports.ox_target:addBoxZone({
            coords = bank.coords,
            size = vec3(2.5, 2.5, 2.5),
            rotation = 0,
            debug = false,
            options = {
                { name='rackz:bank:'..bank.label, icon='fa-solid fa-building-columns', label='Open Bank', distance=2.0, onSelect=OpenBanking },
                { name='rackz:atm:'..bank.label, icon='fa-solid fa-credit-card', label='ATM', distance=2.0, onSelect=OpenBanking }
            }
        })
    end
    for i, coords in pairs(ATMs) do
        exports.ox_target:addBoxZone({
            coords = coords,
            size = vec3(1.2, 1.2, 2.0),
            rotation = 0,
            debug = false,
            options = {
                { name='rackz:atm:'..i, icon='fa-solid fa-credit-card', label='ATM', distance=1.5, onSelect=OpenBanking }
            }
        })
        -- Optional ATM prop blip? skip
    end
    print("^2[RACKZ BANKING] "..#Banks.." banks + "..#ATMs.." ATMs created - Rackz Developments^0")
end)

-- Command
RegisterCommand('bank', function() OpenBanking() end)

-- ESC close
RegisterNUICallback('escape', function(_, cb) CloseBanking() cb('ok') end)

print("^5[RACKZ BANKING] Client loaded - Watermarked by Rackz Developments^0")
