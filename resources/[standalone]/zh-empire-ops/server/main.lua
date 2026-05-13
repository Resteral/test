local activeOps = {}

RegisterNetEvent('zh-empire:server:saveOp', function(type, coords, rot)
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end

    -- Verify House Location
    local houseId = exports['zh-housing-lite']:GetHouseAtCoords(coords)
    if not houseId then
        exports.qbx_core:Notify(src, 'You must place this equipment inside a registered House or Hideout.', 'error')
        return
    end

    local opId = #activeOps + 1
    activeOps[opId] = {
        id = opId,
        owner = player.PlayerData.citizenid,
        houseId = houseId,
        type = type,
        coords = coords,
        rot = rot,
        stash = 0,
        heat = 0,
        lastUpdate = os.time(),
        isRobbable = true
    }
    
    TriggerClientEvent('zh-empire:client:spawnOp', -1, activeOps[opId])
    exports.qbx_core:Notify(src, 'Equipment installed and connected to the grid.', 'success')
end)

-- Economy Tick
CreateThread(function()
    while true do
        for id, op in pairs(activeOps) do
            if op.type == 'washing_machine' then
                op.stash = op.stash + math.random(500, 2000)
            elseif op.type == 'bitcoin_rack' then
                -- Heat Management
                op.heat = (op.heat or 0) + 5
                
                if op.heat > 90 then
                    op.isRobbable = true -- Overheated racks are easier to detect
                    exports.qbx_core:Notify(op.owner, 'CRITICAL: Bitcoin Rack is overheating!', 'error')
                end

                if op.heat < 100 then
                    -- Generate Bitcoin (as dirty money/item)
                    op.stash = op.stash + math.random(100, 500)
                else
                    exports.qbx_core:Notify(op.owner, 'Bitcoin Rack has SHUT DOWN due to heat.', 'error')
                end
            end
        end
        Wait(600000) -- Every 10 Minutes
    end
end)

-- Bitcoin Maintenance
RegisterNetEvent('zh-empire:server:applyCoolant', function(opId)
    local src = source
    local op = activeOps[opId]
    if not op or op.type ~= 'bitcoin_rack' then return end

    if exports.ox_inventory:RemoveItem(src, 'thermal_paste', 1) then
        op.heat = 0
        exports.qbx_core:Notify(src, 'Thermal paste applied. Cooling system stabilized.', 'success')
    end
end)

lib.callback.register('zh-empire:server:robOp', function(source, opId)
    local src = source
    local op = activeOps[opId]
    if not op or not op.isRobbable then return false end
    
    local amount = op.stash
    op.stash = 0
    
    if op.type == 'washing_machine' then
        exports.ox_inventory:AddItem(src, 'black_money', amount)
        exports.qbx_core:Notify(src, 'You looted the laundromat and found $' .. amount .. ' in dirty bills.', 'success')
    elseif op.type == 'bitcoin_rack' then
        exports.ox_inventory:AddItem(src, 'bitcoin', math.ceil(amount / 100)) -- Convert to BTC units
        exports.qbx_core:Notify(src, 'You breached the server and extracted digital assets.', 'success')
    end
    
    -- Alert owner (Delayed for realism)
    SetTimeout(5000, function()
        local owner = exports.qbx_core:GetPlayerByCitizenId(op.owner)
        if owner then
            TriggerClientEvent('ox_lib:notify', owner.PlayerData.source, {
                title = 'EMPIRE SECURITY BREACH',
                description = 'Your ' .. op.type:gsub('_', ' ') .. ' has been looted!',
                type = 'error',
                duration = 10000
            })
        end
    end)
    
    return amount
end)
