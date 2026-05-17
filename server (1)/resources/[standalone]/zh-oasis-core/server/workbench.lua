local qbx = exports.qbx_core

RegisterNetEvent('zh-oasis:server:craftWeapon', function(blueprintId)
    local src = source
    -- This is a simplified check. You would normally check for raw materials.
    exports.ox_inventory:AddItem(src, blueprintId, 1)
    TriggerClientEvent('ox_lib:notify', src, { title = 'Weapon Crafted', type = 'success' })
end)

RegisterNetEvent('zh-oasis:server:toggleAttachment', function(attId)
    local src = source
    local currentWep = exports.ox_inventory:GetCurrentWeapon(src)
    
    if not currentWep then
        TriggerClientEvent('ox_lib:notify', src, { title = 'No Weapon', description = 'You must have a weapon equipped to modify it.', type = 'error' })
        return
    end

    -- Example logic: check if they have the attachment in inventory, then apply it to the weapon metadata.
    -- Since ox_inventory handles attachments directly, manipulating it via script requires editing the item metadata.
    -- For demonstration, we just notify the user to use the native inventory drag-and-drop feature for true ox_inventory integration.
    TriggerClientEvent('ox_lib:notify', src, { title = 'Modification Module', description = 'To attach ' .. string.upper(attId) .. ', open your inventory (TAB) and drag the attachment item onto your equipped weapon.', type = 'inform', duration = 8000 })
end)
