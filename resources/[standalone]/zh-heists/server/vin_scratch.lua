-- ZH-Heists: VIN Scratching Server Logic
RegisterNetEvent('zh-heist:server:scratchVIN', function(netId)
    local src = source
    local entity = NetworkGetEntityFromNetworkId(netId)
    if not entity then return end

    if exports.ox_inventory:RemoveItem(src, 'vinnumber_kit', 1) then
        Entity(entity).state.vinScratched = true
        TriggerClientEvent('qbx_core:client:Notify', src, "VIN Successfully Scratched. This vehicle is now 'clean' from tracking.", "success")
    else
        TriggerClientEvent('qbx_core:client:Notify', src, "Equipment failure or missing kit.", "error")
    end
end)
