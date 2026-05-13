local componentMap = {
    ['clothing_mask'] = 1,
    ['clothing_top'] = 11,
    ['clothing_pants'] = 4,
    ['clothing_shoes'] = 6,
    ['clothing_hat'] = 'prop_0', -- Props are handled differently
    ['clothing_glasses'] = 'prop_1'
}

RegisterNetEvent('zh-clothing:client:useBackpack', function(isEquipped)
    if isEquipped then
        -- Expand to Backpack capacity
        lib.notify({ title = 'Backpack Equipped', description = 'Capacity expanded: 40 Slots | 30kg', type = 'success' })
    else
        -- Shrink to Pocket capacity
        lib.notify({ title = 'Backpack Removed', description = 'Capacity reset: 15 Slots | 10kg', type = 'inform' })
    end
end)

RegisterNetEvent('zh-clothing:client:useClothing', function(metadata, itemName)
    local playerPed = PlayerPedId()
    local componentId = componentMap[itemName]
    
    if not componentId then return end

    if type(componentId) == 'number' then
        -- Handle Components
        SetPedComponentVariation(playerPed, componentId, metadata.drawable, metadata.texture, 0)
        lib.notify({ title = 'Clothing Applied', description = 'You put on the ' .. metadata.label, type = 'success' })
    else
        -- Handle Props
        local propId = tonumber(componentId:gsub('prop_', ''))
        SetPedPropIndex(playerPed, propId, metadata.drawable, metadata.texture, true)
        lib.notify({ title = 'Accessory Applied', description = 'You put on the ' .. metadata.label, type = 'success' })
    end
end)

-- Command to turn current clothes into items (Admin/Testing)
RegisterCommand('packageclothes', function()
    local playerPed = PlayerPedId()
    local clothes = {
        { item = 'clothing_top', id = 11, label = 'Designer Jacket' },
        { item = 'clothing_pants', id = 4, label = 'Slim Fit Jeans' },
        { item = 'clothing_shoes', id = 6, label = 'Luxury Sneakers' }
    }

    for _, c in ipairs(clothes) do
        local drawable = GetPedDrawableVariation(playerPed, c.id)
        local texture = GetPedTextureVariation(playerPed, c.id)
        
        TriggerServerEvent('zh-clothing:server:createItem', c.item, drawable, texture, c.label)
    end
    
    lib.notify({ title = 'Clothes Packaged', description = 'Your outfit has been converted to items.', type = 'inform' })
end)
