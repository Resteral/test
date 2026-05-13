local businesses = {
    { id = 'vespucci_beach_shop', turfId = 'vespucci', name = 'Beachfront Souvenirs', baseIncome = 500, coords = vector3(-1188.0, -1508.0, 4.3) },
    { id = 'grove_gas', turfId = 'grove', name = 'Limited LTD Gas', baseIncome = 750, coords = vector3(169.0, -1922.0, 24.8) },
    { id = 'sandy_liquor', turfId = 'sandy', name = 'Yellow Jack Inn', baseIncome = 600, coords = vector3(1985.0, 3054.0, 47.2) }
}

local businessData = {} -- businessId -> { accumulated, level }

-- Database Init
CreateThread(function()
    while not MySQL do Wait(100) end
    MySQL.query([[
        CREATE TABLE IF NOT EXISTS `zh_turf_businesses` (
            `id` VARCHAR(50) NOT NULL,
            `turf_id` VARCHAR(50) NOT NULL,
            `level` INT DEFAULT 1,
            `accumulated_cash` INT DEFAULT 0,
            `last_updated` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
            PRIMARY KEY (`id`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
    ]])

    Wait(1000)
    
    -- Load from DB
    local results = MySQL.query.await('SELECT * FROM zh_turf_businesses')
    if results then
        for _, row in ipairs(results) do
            businessData[row.id] = {
                accumulated = row.accumulated_cash,
                level = row.level
            }
        end
    end

    -- Ensure all pre-defined businesses exist in Data
    for _, b in ipairs(businesses) do
        if not businessData[b.id] then
            businessData[b.id] = { accumulated = 0, level = 1 }
            MySQL.insert('INSERT IGNORE INTO zh_turf_businesses (id, turf_id) VALUES (?, ?)', { b.id, b.turfId })
        end
    end
end)

-- Passive Income Loop
CreateThread(function()
    while true do
        Wait(60000 * 30) -- Every 30 minutes
        
        local turfs = exports['zh-turf-elite']:GetTurfs()
        for _, b in ipairs(businesses) do
            -- Find the turf's controlling group
            local groupName = nil
            for _, t in ipairs(turfs) do
                if t.id == b.turfId then
                    groupName = t.controlledBy
                    break
                end
            end

            if groupName and groupName ~= 'Neutral' then
                local data = businessData[b.id]
                local income = b.baseIncome * data.level
                data.accumulated = data.accumulated + income
                
                MySQL.update('UPDATE zh_turf_businesses SET accumulated_cash = ? WHERE id = ?', { data.accumulated, b.id })
                
                -- Notify the leader (optional)
                -- We'd need to find the leader of the group with this name
            end
        end
    end
end)

-- Collection Event
RegisterNetEvent('zh-turfs:server:collectBusinessCash', function(businessId)
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end

    local cid = player.PlayerData.citizenid
    local groupId, group = exports['zh-turf-elite']:GetPlayerGroup(cid)
    
    if not groupId then
        exports.qbx_core:Notify(src, 'You are not in a group!', 'error')
        return
    end

    local bData = businessData[businessId]
    if not bData or bData.accumulated <= 0 then
        exports.qbx_core:Notify(src, 'There is no cash to collect!', 'error')
        return
    end

    -- Verify the group controls the turf
    local business = nil
    for _, b in ipairs(businesses) do if b.id == businessId then business = b break end end
    
    local turfs = exports['zh-turf-elite']:GetTurfs()
    local isControlled = false
    for _, t in ipairs(turfs) do
        if t.id == business.turfId and t.controlledBy == group.name then
            isControlled = true
            break
        end
    end

    if not isControlled then
        exports.qbx_core:Notify(src, 'Your group does not control this business!', 'error')
        return
    end

    local amount = bData.accumulated
    bData.accumulated = 0
    MySQL.update('UPDATE zh_turf_businesses SET accumulated_cash = 0 WHERE id = ?', { businessId })

    player.Functions.AddMoney('cash', amount, 'Turf business collection')
    exports.qbx_core:Notify(src, 'Collected $' .. amount .. ' from ' .. business.name, 'success')
end)

-- Exports for UI
exports('GetBusinesses', function()
    local data = {}
    for _, b in ipairs(businesses) do
        local stats = businessData[b.id]
        table.insert(data, {
            id = b.id,
            name = b.name,
            turfId = b.turfId,
            accumulated = stats.accumulated,
            level = stats.level,
            coords = b.coords
        })
    end
    return data
end)
