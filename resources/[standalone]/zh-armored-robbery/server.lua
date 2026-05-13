-- Global Robbery Event
RegisterCommand('starttruck', function(source, args)
    if source == 0 or exports.qbx_core:GetPlayer(source).PlayerData.group == 'admin' then
        local coords = vec4(157.0, -1035.0, 29.0, 160.0) -- Legion Square
        TriggerClientEvent('zh-robbery:client:spawnTruck', -1, coords)
        TriggerClientEvent('ox_lib:notify', -1, {title = 'OASIS INTEL', description = 'An armored logistics truck has been spotted near Legion Square.', type = 'warning'})
    end
end)

RegisterNetEvent('zh-robbery:server:lootTruck', function(coords)
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end

    local amount = math.random(50000, 100000)
    exports.ox_inventory:AddItem(src, 'blood_money', amount)
    exports.qbx_core:Notify(src, "Secured $" .. amount .. " in marked bills.", "success")
    TriggerServerEvent('zh-oasis:server:addXP', 5000, 'Strategic Heist Success')

    -- Dispatch Alert
    TriggerEvent('ps-dispatch:server:armoredTruckRobbery', coords)
end)

-- Drug Laundering Logic
RegisterNetEvent('zh-robbery:server:launderMoney', function(amount)
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end

    local count = exports.ox_inventory:Search(src, 'count', 'blood_money')
    if count >= amount then
        exports.ox_inventory:RemoveItem(src, 'blood_money', amount)
        
        -- Syndicate Rank influences the cut (Standard: 20%)
        local cleanAmount = math.floor(amount * 0.8)
        player.Functions.AddMoney('cash', cleanAmount, "Syndicate Money Laundering")
        
        exports.qbx_core:Notify(src, "Laundered $" .. amount .. " into $" .. cleanAmount .. " clean cash.", "success")
        TriggerServerEvent('zh-oasis:server:addXP', 250, 'Financial Logistics')
    end
end)
