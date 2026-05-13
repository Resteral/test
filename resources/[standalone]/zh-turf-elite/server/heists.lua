local heistState = {
    pdm = { active = false, lastHeist = 0, cooldown = 60 * 60 * 1000 },
    casino = { active = false, lastHeist = 0, cooldown = 120 * 60 * 1000 }, -- 2 hour cooldown
    train = { active = false, lastHeist = 0, cooldown = 90 * 60 * 1000 }    -- 1.5 hour cooldown
}

RegisterNetEvent('zh-turfs:server:heistUpdate', function(heistId, status)
    local src = source
    if status == 'hacked' then
        -- Alert Police (optional integration with qbx_dispatch)
        -- TriggerEvent('qbx_dispatch:server:pdm_heist', src)
        print('[ZH-Turfs] PDM Heist started by ' .. src)
    end
end)

RegisterNetEvent('zh-turfs:server:completeHeist', function(heistId)
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end

    if heistId == 'pdm' then
        -- Rewards: High-end parts + cash
        local money = math.random(15000, 30000)
        player.Functions.AddMoney('cash', money, 'PDM Heist reward')
        
        -- Give a random business upgrade item or drug supply
        local rewards = {'weed_seed', 'lab_equipment', 'body_armor'}
        local item = rewards[math.random(1, #rewards)]
        
        exports.ox_inventory:AddItem(src, item, math.random(2, 5))
        exports.ox_inventory:RemoveItem(src, 'thermite', 1)
        exports.qbx_core:Notify(src, 'Heist complete! You found $' .. money .. ' and some supplies.', 'success')
        
        local groupId = exports['zh-turfs']:GetPlayerGroup(player.PlayerData.citizenid)
        if groupId then exports['zh-turfs']:AddGroupPoints(groupId, 10) end
        
        heistState.pdm.lastHeist = GetGameTimer()
    elseif heistId == 'casino_diamond' then
        local money = math.random(250000, 500000)
        player.Functions.AddMoney('bank', money, 'Diamond Casino Heist reward')
        
        exports.ox_inventory:RemoveItem(src, 'drill_standard', 1)
        exports.ox_inventory:RemoveItem(src, 'laser_cutter', 1)
        exports.ox_inventory:RemoveItem(src, 'drill_diamond', 1)
        
        exports.qbx_core:Notify(src, 'Vault emptied! $' .. money .. ' wired to your offshore account.', 'success')
        
        local groupId = exports['zh-turfs']:GetPlayerGroup(player.PlayerData.citizenid)
        if groupId then exports['zh-turfs']:AddGroupPoints(groupId, 50) end
        
        heistState.casino.lastHeist = GetGameTimer()
    elseif heistId == 'train' then
        local money = math.random(40000, 80000)
        player.Functions.AddMoney('cash', money, 'Train Heist reward')
        
        -- Special supply drop
        exports.ox_inventory:AddItem(src, 'lab_equipment', 10)
        exports.ox_inventory:AddItem(src, 'pseudoephedrine', 5)
        
        exports.ox_inventory:RemoveItem(src, 'signal_jammer', 1)
        exports.qbx_core:Notify(src, 'Train car looted! You found a stash of chemicals and cash.', 'success')
        
        local groupId = exports['zh-turfs']:GetPlayerGroup(player.PlayerData.citizenid)
        if groupId then exports['zh-turfs']:AddGroupPoints(groupId, 25) end
        
        heistState.train.lastHeist = GetGameTimer()
    end
end)

-- Check Cooldown Callback
lib.callback.register('zh-turfs:server:checkHeistCooldown', function(source, heistId)
    local state = heistState[heistId]
    if not state then return false end
    
    local timePassed = GetGameTimer() - state.lastHeist
    if timePassed < state.cooldown then
        return false, math.ceil((state.cooldown - timePassed) / 1000 / 60)
    end
    
    return true
end)
