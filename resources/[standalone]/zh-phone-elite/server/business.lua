local qbx = exports.qbx_core

-- Initialize Tables
MySQL.ready(function()
    MySQL.query([[
        CREATE TABLE IF NOT EXISTS zh_businesses (
            id INT AUTO_INCREMENT PRIMARY KEY,
            name VARCHAR(50) NOT NULL,
            owner VARCHAR(50) DEFAULT NULL,
            price INT NOT NULL,
            income INT DEFAULT 1000,
            type VARCHAR(20) DEFAULT 'retail',
            coords VARCHAR(255) NOT NULL
        )
    ]])
end)

-- Seed Businesses if none exist
local seedBusinesses = {
    { name = "Nexus Digital", price = 150000, income = 1500, type = "tech", coords = '{"x": 100.0, "y": 100.0, "z": 20.0}' },
    { name = "Oasis Nightclub", price = 500000, income = 5000, type = "entertainment", coords = '{"x": 200.0, "y": -200.0, "z": 20.0}' },
    { name = "Syndicate Logistics", price = 250000, income = 2500, type = "logistics", coords = '{"x": -100.0, "y": 500.0, "z": 20.0}' }
}

MySQL.ready(function()
    local count = MySQL.scalar.await('SELECT COUNT(*) FROM zh_businesses')
    if count == 0 then
        for _, b in ipairs(seedBusinesses) do
            MySQL.insert('INSERT INTO zh_businesses (name, price, income, type, coords) VALUES (?, ?, ?, ?, ?)', 
            {b.name, b.price, b.income, b.type, b.coords})
        end
    end
end)

-- Callbacks
lib.callback.register('zh-business:server:getAvailable', function(source)
    return MySQL.query.await('SELECT * FROM zh_businesses WHERE owner IS NULL')
end)

lib.callback.register('zh-business:server:getMyBusinesses', function(source)
    local player = qbx:GetPlayer(source)
    return MySQL.query.await('SELECT * FROM zh_businesses WHERE owner = ?', {player.PlayerData.citizenid})
end)

-- Purchase Logic
RegisterNetEvent('zh-business:server:purchase', function(businessId)
    local src = source
    local player = qbx:GetPlayer(src)
    local biz = MySQL.single.await('SELECT * FROM zh_businesses WHERE id = ?', {businessId})

    if not biz or biz.owner then return qbx:Notify(src, 'Business is no longer available.', 'error') end

    if player.Functions.RemoveMoney('bank', biz.price, 'Business Purchase: ' .. biz.name) then
        MySQL.update.await('UPDATE zh_businesses SET owner = ? WHERE id = ?', {player.PlayerData.citizenid, businessId})
        qbx:Notify(src, 'Congratulations! You now own ' .. biz.name, 'success')
    else
        qbx:Notify(src, 'Insufficient funds in bank.', 'error')
    end
end)

-- Passive Income Loop
CreateThread(function()
    while true do
        Wait(3600000) -- Every hour
        local businesses = MySQL.query.await('SELECT * FROM zh_businesses WHERE owner IS NOT NULL')
        for _, b in ipairs(businesses) do
            local owner = qbx:GetPlayerByCitizenId(b.owner)
            if owner then
                owner.Functions.AddMoney('bank', b.income, 'Business Passive Income: ' .. b.name)
                TriggerClientEvent('ox_lib:notify', owner.PlayerData.source, { title = 'Business Income', description = 'You received $' .. b.income .. ' from ' .. b.name, type = 'success' })
            else
                -- If offline, we could use a different method to add money or just skip
            end
        end
    end
end)
