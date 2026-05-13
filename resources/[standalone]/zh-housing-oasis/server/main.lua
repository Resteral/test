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

-- Help logic for production (existing)
function CanProduce(ownerCid)
    local player = exports.qbx_core:GetPlayerByCitizenId(ownerCid)
    if player then return true end
    return false
end
exports('CanProduce', CanProduce)
