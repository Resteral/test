local qbx = exports.qbx_core

-- Export from items.lua
exports('useHackingLaptop', function(event, item, inventory, slot, data)
    if event == 'usingItem' then
        TriggerClientEvent('zh-oasis:client:useLaptop', inventory.id)
        return false -- don't consume the laptop
    end
end)

local payloads = {
    { id = 'alpha', label = 'Alpha Protocol', chance = 40 },
    { id = 'beta', label = 'Beta Exploit', chance = 40 },
    { id = 'omega', label = 'Omega Worm', chance = 20 }
}

RegisterNetEvent('zh-oasis:server:compileExploit', function(success, usbItem, payloadCount)
    local src = source
    local hasBlank = exports.ox_inventory:Search(src, 'count', usbItem)
    
    if hasBlank > 0 then
        -- Small chance to burn the USB on failure
        if not success then
            if math.random(1, 100) <= 20 then
                exports.ox_inventory:RemoveItem(src, usbItem, 1)
                TriggerClientEvent('ox_lib:notify', src, { title = 'Hardware Fried', description = 'The ' .. usbItem .. ' was corrupted and destroyed.', type = 'error' })
            end
            return
        end
        
        exports.ox_inventory:RemoveItem(src, usbItem, 1)
        
        -- Generate multiple payloads based on Tier
        local generatedPayloads = {}
        for i = 1, payloadCount do
            local roll = math.random(1, 100)
            local selected = nil
            local cumulative = 0
            for _, p in ipairs(payloads) do
                cumulative = cumulative + p.chance
                if roll <= cumulative then
                    selected = p.id
                    break
                end
            end
            
            -- Prevent exact duplicates if possible (simple deduplication for flavor)
            local exists = false
            for _, gp in ipairs(generatedPayloads) do
                if gp == selected then exists = true end
            end
            if not exists then table.insert(generatedPayloads, selected) end
        end
        
        local labelDesc = 'USB ' .. (usbItem == 'usb_tier3' and '(Master Tier)' or '(Tier ' .. payloadCount .. ')')
        
        local metadata = {
            is_programmed = true,
            payloads = generatedPayloads,
            label = 'Programmed ' .. labelDesc,
            description = 'Contains ' .. #generatedPayloads .. ' compiled exploit payloads.'
        }
        
        exports.ox_inventory:AddItem(src, usbItem, 1, metadata)
        TriggerClientEvent('ox_lib:notify', src, { title = 'Download Complete', description = 'Successfully flashed ' .. #generatedPayloads .. ' payloads to ' .. usbItem, type = 'success' })
    end
end)
