local hiredWorkers = {}

RegisterNetEvent('zh-warehouses:server:hireWorker', function(type)
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end

    local cost = 0
    if type == 'maintainer' then cost = 10000
    elseif type == 'security' then cost = 15000
    elseif type == 'elite_security' then cost = 45000 end

    if player.Functions.RemoveMoney('bank', cost, "Hired Warehouse Personnel") then
        hiredWorkers[src] = hiredWorkers[src] or {}
        table.insert(hiredWorkers[src], {type = type, active = true})
        
        exports.qbx_core:Notify(src, "Personnel deployed. Silent Alarms are now active.", "success")
        
        TriggerClientEvent('zh-warehouses:client:spawnPersonnel', src, type)
    end
end)

RegisterNetEvent('zh-warehouses:server:triggerAlarm', function(warehouseId, type)
    local src = source
    local owner = GetWarehouseOwner(warehouseId)
    
    if owner then
        local msg = "SILENT ALARM: Unauthorized access attempt at " .. warehouseId
        if type == 'breach_start' then msg = "SECURITY ALERT: Breach initiated at " .. warehouseId
        elseif type == 'fail' then msg = "SECURITY UPDATE: Intruder failed security layer at " .. warehouseId
        elseif type == 'success' then msg = "CRITICAL: Facility compromised at " .. warehouseId end
        
        -- Mobile Notification
        exports.qbx_core:Notify(owner, msg, "error")
        TriggerClientEvent('zh-phone:client:CustomNotification', owner, {
            title = "SECURITY HUB",
            content = msg,
            icon = "shield-halved",
            color = "#ff0000"
        })

        -- Discord Webhook
        SendToDiscord("Warehouse Security", msg, 16711680)
        
        TriggerEvent('zh-syndicate:server:notifyGroup', "Syndicate_Alpha", msg)
    end
end)

function SendToDiscord(name, message, color)
    local connect = {
        {
            ["color"] = color,
            ["title"] = "**" .. name .. "**",
            ["description"] = message,
            ["footer"] = {
                ["text"] = "Ransom Security Monitor • " .. os.date("%x %X"),
            },
        }
    }
    PerformHttpRequest("https://discord.com/api/webhooks/1504064080816771072/ZTcp4g5HFXwNQX9iNQtrEyJqYYfKaJMyx-2k6hHnoogJTBjE5pIWg1Kg2-73NYN8LrgjE", function(err, text, headers) end, 'POST', json.encode({username = "Ransom Security", embeds = connect}), { ['Content-Type'] = 'application/json' })
end

-- Automated Drug Maintenance Task
CreateThread(function()
    while true do
        Wait(600000) -- Every 10 mins
        for src, workers in pairs(hiredWorkers) do
            for _, worker in ipairs(workers) do
                if worker.type == 'maintainer' then
                    -- Logic: Prevent drug decay in warehouse stashes
                    print('^2[Oasis Logistics] Maintenance worker active for CID: ' .. tostring(src))
                end
            end
        end
    end
end)
