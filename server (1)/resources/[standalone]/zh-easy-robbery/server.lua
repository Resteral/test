local registerCooldowns = {}

RegisterNetEvent('zh-robbery:server:lootRegister', function(coords)
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end

    -- Very basic cooldown per location (approximate by rounding coords)
    local posId = string.format("%.1f_%.1f", coords.x, coords.y)
    if registerCooldowns[posId] and (os.time() - registerCooldowns[posId]) < 600 then
        exports.qbx_core:Notify(src, "This register has already been emptied.", "error")
        return
    end

    registerCooldowns[posId] = os.time()

    -- Payout
    local amount = math.random(250, 850)
    player.Functions.AddMoney('cash', amount, "Business Robbery")
    
    exports.qbx_core:Notify(src, "Extracted $" .. amount .. " from the register.", "success")
    TriggerServerEvent('zh-oasis:server:addXP', 100, 'Petty Robbery')

    -- Simple Dispatch Alert
    TriggerEvent('ps-dispatch:server:storeRobbery', coords)
end)

RegisterNetEvent('zh-robbery:server:failedRegister', function(coords)
    TriggerEvent('ps-dispatch:server:storeRobbery', coords)
end)

RegisterNetEvent('zh-robbery:server:lootSafe', function(coords)
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end

    -- Payout
    local amount = math.random(5000, 10000)
    player.Functions.AddMoney('cash', amount, "Business Safe Robbery")
    
    exports.qbx_core:Notify(src, "Extracted $" .. amount .. " from the manager safe.", "success")
    TriggerServerEvent('zh-oasis:server:addXP', 1500, 'Backroom Vault Breached')

    -- Dispatch Alert
    TriggerEvent('ps-dispatch:server:storeRobbery', coords)
    
    -- Sync to Web Dashboard
    local playerName = GetPlayerName(src) or "Unknown Operative"
    TriggerEvent('zh-web-bridge:syncHeist', "Store Vault", playerName, "active")
end)
