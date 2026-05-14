local qbx = exports.qbx_core

RegisterServerEvent('zh-drone:server:pickupCrate', function()
    local src = source
    local player = qbx:GetPlayer(src)
    
    if player then
        -- Add Heist Test Kit (Contains everything)
        exports.ox_inventory:AddItem(src, 'heist_test_kit', 1)
        
        -- Add Price Tagged Clothes
        exports.ox_inventory:AddItem(src, 'price_tag_shirt', 1)
        exports.ox_inventory:AddItem(src, 'price_tag_pants', 1)
        exports.ox_inventory:AddItem(src, 'price_tag_shoes', 1)
        
        -- Add Tactical Backpack (The item that unlocks more slots)
        exports.ox_inventory:AddItem(src, 'backpack', 1)
        
        -- Add Forensic Tools
        exports.ox_inventory:AddItem(src, 'usb_adapter', 1)
        exports.ox_inventory:AddItem(src, 'security_usb', 3)
        
        -- Add a weapon for the Waist Slot
        exports.ox_inventory:AddItem(src, 'WEAPON_PISTOL', 1)
        
        TriggerClientEvent('ox_lib:notify', src, { 
            title = 'Heist Supplies', 
            description = 'Tactical gear and operative apparel retrieved.', 
            type = 'success' 
        })
    end
end)
