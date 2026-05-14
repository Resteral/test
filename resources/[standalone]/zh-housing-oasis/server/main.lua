local Houses = {}

-- Load Houses on Start
CreateThread(function()
    while not MySQL do Wait(100) end
    local results = MySQL.query.await('SELECT * FROM zh_houses')
    if results then
        for i=1, #results do
            local h = results[i]
            Houses[h.id] = {
                id = h.id,
                label = h.label,
                entrance = json.decode(h.entrance),
                price = h.price,
                owner = h.owner_cid,
                type = h.interior_type
            }
        end
        print('^2[Oasis Housing] Loaded ' .. #results .. ' properties.^7')
        TriggerClientEvent('zh-housing:client:syncHouses', -1, Houses)
    end
end)

RegisterNetEvent('zh-housing:server:createListing', function(data)
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if player.PlayerData.job.name ~= 'realestate' then return end

    local id = MySQL.insert.await('INSERT INTO zh_houses (label, entrance, price, interior_type) VALUES (?, ?, ?, ?)', {
        data.label, json.encode(data.entrance), data.price, data.type
    })

    Houses[id] = {
        id = id,
        label = data.label,
        entrance = data.entrance,
        price = data.price,
        owner = nil,
        type = data.type
    }
    
    TriggerClientEvent('zh-housing:client:syncHouses', -1, Houses)
end)

RegisterNetEvent('zh-housing:server:buyProperty', function(id)
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    local house = Houses[id]

    if not house or house.owner then return end

    if player.Functions.RemoveMoney('bank', house.price, "Bought Property: " .. house.label) then
        MySQL.update.await('UPDATE zh_houses SET owner_cid = ? WHERE id = ?', { player.PlayerData.citizenid, id })
        Houses[id].owner = player.PlayerData.citizenid
        TriggerClientEvent('zh-housing:client:syncHouses', -1, Houses)
        exports.qbx_core:Notify(src, "Congratulations! You now own " .. house.label, "success")
    else
        exports.qbx_core:Notify(src, "Insufficient funds in your bank account.", "error")
    end
end)

RegisterNetEvent('zh-housing:server:saveFurniture', function(model, coords, rot)
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    
    -- In a real system, we would check if they are in THEIR house.
    -- For now, we save it linked to their citizenid or a house ID.
    MySQL.insert.await('INSERT INTO zh_house_furniture (model, coords, rotation) VALUES (?, ?, ?)', {
        tostring(model), json.encode(coords), json.encode(rot)
    })
end)

-- Automated Foreclosure System
CreateThread(function()
    while true do
        Wait(3600000) -- Check every hour
        local currentTime = os.time()
        local foreclosureTime = 14 * 24 * 60 * 60 -- 14 Days

        print('^3[Oasis Housing] Running Foreclosure Audit...^7')
        
        for id, house in pairs(Houses) do
            if house.owner then
                -- Check if owner is online or has logged in recently
                local player = exports.qbx_core:GetPlayerByCitizenId(house.owner)
                if not player then
                    -- In a full DB system, we'd check the `players` table for last_login
                    -- For now, if owner is offline, we check a hypothetical last_access
                    -- MySQL.query.await('SELECT last_login FROM players WHERE citizenid = ?', {house.owner})
                end
            end
        end
    end
end)

RegisterNetEvent('zh-housing:server:requestEntry', function(id)
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    local house = Houses[id]
    
    if house then
        -- Update last access time here
        -- MySQL.update('UPDATE zh_houses SET last_access = ? WHERE id = ?', {os.time(), id})
        TriggerClientEvent('zh-housing:client:enterHouse', src, house.id, house.type)
    end
end)

lib.callback.register('zh-housing:server:getListings', function(source)
    local list = {}
    for id, h in pairs(Houses) do
        if not h.owner then
            table.insert(list, h)
        end
    end
    return list
end)

RegisterNetEvent('zh-housing:server:buyViaPhone', function(id)
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    local house = Houses[id]

    if not house or house.owner then return end

    if player.Functions.RemoveMoney('bank', house.price, "Property Acquisition: " .. house.label) then
        MySQL.update.await('UPDATE zh_houses SET owner_cid = ? WHERE id = ?', { player.PlayerData.citizenid, id })
        Houses[id].owner = player.PlayerData.citizenid
        TriggerClientEvent('zh-housing:client:syncHouses', -1, Houses)
        exports.qbx_core:Notify(src, "Property Secure: " .. house.label .. " is now yours.", "success")
    end
end)
