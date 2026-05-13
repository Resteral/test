-- ZH Garbage Job: Server Logic
local Rewards = {
    { item = 'metal_scrap', chance = 60, min = 1, max = 3 },
    { item = 'electronic_scrap', chance = 40, min = 1, max = 2 },
    { item = 'plastic_scrap', chance = 50, min = 2, max = 4 },
    { item = 'rubber', chance = 30, min = 1, max = 2 },
    { item = 'aluminum', chance = 20, min = 1, max = 1 },
    { item = 'steel', chance = 15, min = 1, max = 1 },
}

lib.callback.register('zh-garbage:server:spawnTruck', function(source)
    local coords = vec3(-322.25, -1545.9, 31.02)
    local vehicle = CreateVehicle(`trash`, coords.x, coords.y, coords.z, 270.0, true, true)
    
    local timeout = 0
    while not DoesEntityExist(vehicle) and timeout < 100 do
        Wait(10)
        timeout = timeout + 1
    end

    if DoesEntityExist(vehicle) then
        return NetworkGetNetworkIdFromEntity(vehicle)
    end
    return nil
end)

RegisterNetEvent('zh-garbage:server:rewardBag', function()
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end

    -- Randomly give 1-2 types of scrap per bag
    for i = 1, 2 do
        local reward = Rewards[math.random(#Rewards)]
        if math.random(100) <= reward.chance then
            local amount = math.random(reward.min, reward.max)
            exports.ox_inventory:AddItem(src, reward.item, amount)
            exports.qbx_core:Notify(src, "Found: " .. amount .. "x " .. exports.ox_inventory:Items()[reward.item].label, "success")
        end
    end

    -- Small XP gain for Oasis Hub
    exports['zh-oasis-hub']:AddXP(src, 25, "Garbage Scavenging")
end)

RegisterNetEvent('zh-garbage:server:collectPayout', function(bags)
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end

    local basePay = 150 -- Per bag
    local totalPay = bags * basePay
    
    player.Functions.AddMoney('bank', totalPay, "Garbage Shift Payout")
    exports.qbx_core:Notify(src, "Shift complete. Paid $" .. totalPay .. " for " .. bags .. " bags.", "success")
    
    -- Bonus XP for finishing a shift
    exports['zh-oasis-hub']:AddXP(src, 100, "Shift Completion")
end)
