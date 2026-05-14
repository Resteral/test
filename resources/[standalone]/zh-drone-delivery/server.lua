-- Tactical Drone Delivery: Server Logic
RegisterNetEvent('zh-drone:server:requestDrop', function(itemData)
    local src = source
    exports.qbx_core:Notify(src, "Tactical Drone dispatched to your location. Watch the sky.", "inform")
    TriggerClientEvent('zh-drone:client:spawnDelivery', src, itemData)
end)

RegisterNetEvent('zh-drone:server:claimPackage', function(itemData)
    local src = source
    exports.ox_inventory:AddItem(src, itemData.id, itemData.amount or 1)
    exports.qbx_core:Notify(src, "Package secured: " .. itemData.label, "success")
end)
