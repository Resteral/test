local houses = {}

lib.callback.register('zh-housing:server:getUIData', function(source)
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return {} end

    local groupId, group = exports['zh-turf-elite']:GetPlayerGroup(player.PlayerData.citizenid)
    local data = {
        group = group,
        stats = { turfCount = 0, profit = 0 },
        hideout = nil,
        businesses = {}
    }

    if groupId then
        local turfs = exports['zh-turf-elite']:GetTurfs()
        for _, t in pairs(turfs) do
            if t.controlledBy == group.name then data.stats.turfCount = data.stats.turfCount + 1 end
        end
    end

    -- Find Hideout Location
    for _, house in pairs(houses) do
        if (house.groupId and house.groupId == groupId) or (not house.groupId and house.owner == player.PlayerData.citizenid) then
            data.hideout = { id = house.id, label = house.label, coords = house.coords }
            break
        end
    end

    -- Pull Active Ops (Bitcoin/Laundry)
    local ops = exports['zh-empire-ops']:GetPlayerOps(src)
    for _, op in pairs(ops) do
        table.insert(data.businesses, {
            name = op.type:gsub('_', ' '):upper(),
            status = (op.heat and op.heat > 90) and 'OVERHEATING' or 'ACTIVE',
            reward = op.stash,
            security = (op.heat or 0) .. '% HEAT'
        })
    end

    return data
end)

-- Claiming a house (Personal or Group)
RegisterNetEvent('zh-housing:server:claim', function(isGroup)
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end

    local coords = GetEntityCoords(GetPlayerPed(src))
    
    -- Strict Validation: One house per location
    for _, house in pairs(houses) do
        if #(coords - house.coords) < 10.0 then
            exports.qbx_core:Notify(src, 'This area is already claimed by another resident.', 'error')
            return
        end
    end

    local houseId = #houses + 1
    local groupId, group = exports['zh-turf-elite']:GetPlayerGroup(player.PlayerData.citizenid)
    
    if isGroup and not groupId then
        exports.qbx_core:Notify(src, 'You must be in a criminal group to claim a group hideout!', 'error')
        return
    end

    houses[houseId] = {
        id = houseId,
        coords = coords,
        owner = player.PlayerData.citizenid,
        groupId = isGroup and groupId or nil,
        locked = true,
        label = isGroup and (group.name .. " Hideout") or (player.PlayerData.charinfo.lastname .. " Residence")
    }

    -- Create Stash for the house
    exports.ox_inventory:RegisterStash("house_" .. houseId, houses[houseId].label, 50, 100000)

    exports.qbx_core:Notify(src, 'You have officially claimed this location as a ' .. (isGroup and 'Group Hideout' or 'Personal Residence') .. '!', 'success')
    TriggerClientEvent('zh-housing:client:updateHouses', -1, houses)
end)

lib.callback.register('zh-housing:server:enter', function(source, houseId)
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    local house = houses[houseId]
    
    if not house then return false end
    
    -- Permission Check
    local hasAccess = false
    local groupId = exports['zh-turf-elite']:GetPlayerGroup(player.PlayerData.citizenid)

    if house.groupId then
        if groupId == house.groupId then hasAccess = true end
    else
        if player.PlayerData.citizenid == house.owner then hasAccess = true end
    end

    if not house.locked or hasAccess then
        return true
    end
    
    return false
end)

RegisterNetEvent('zh-housing:server:toggleLock', function(houseId)
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    local house = houses[houseId]
    local groupId = exports['zh-turf-elite']:GetPlayerGroup(player.PlayerData.citizenid)
    
    if house and (house.owner == player.PlayerData.citizenid or (house.groupId and groupId == house.groupId)) then
        house.locked = not house.locked
        exports.qbx_core:Notify(src, 'House ' .. (house.locked and 'LOCKED' or 'UNLOCKED'), 'inform')
        TriggerClientEvent('zh-housing:client:updateHouses', -1, houses)
    end
end)

exports('GetPlayerHideout', function(source)
    local player = exports.qbx_core:GetPlayer(source)
    if not player then return nil end
    local groupId = exports['zh-turf-elite']:GetPlayerGroup(player.PlayerData.citizenid)
    for _, house in pairs(houses) do
        if (house.groupId and house.groupId == groupId) or (not house.groupId and house.owner == player.PlayerData.citizenid) then
            return { id = house.id, label = house.label, coords = house.coords }
        end
    end
    return nil
end)

