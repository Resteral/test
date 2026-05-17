local qbx = exports.qbx_core

-- Oasis Price Tagger Logic
exports('usePriceTag', function(data)
    local src = data.source
    local slot = data.slot
    
    -- Request Price Input
    local input = lib.inputDialog('Set Item Valuation', {
        { type = 'number', label = 'Valuation (USD/RC)', icon = 'dollar-sign', required = true, min = 150000 }
    })

    if input then
        local price = input[1]
        local inventory = exports.ox_inventory:GetInventory(src)
        local itemSlot = nil
        
        -- Let player select the item to tag (Simple selection for now)
        -- In a full implementation, we'd use a more robust slot selection
        -- For now, we'll tag the first non-tag item in their pockets
        for _, it in pairs(inventory.items) do
            if it.name ~= 'price_tag' then
                itemSlot = it.slot
                break
            end
        end

        if itemSlot then
            local it = inventory.items[itemSlot]
            exports.ox_inventory:SetMetadata(src, itemSlot, {
                price = price,
                description = 'MARKET_VALUATION: $' .. price
            })
            
            lib.notify(src, { title = 'Valuation Manifested', description = 'Price tag of $' .. price .. ' applied to ' .. it.label, type = 'success' })
        else
            lib.notify(src, { title = 'Tagger Error', description = 'No valid hardware found to tag.', type = 'error' })
        end
    end
end)

-- Trade Verification (Logic for secure high-value trades)
RegisterNetEvent('zh-oasis:server:verifyTradePrice', function(targetId, slot)
    local src = source
    local inventory = exports.ox_inventory:GetInventory(src)
    local item = inventory.items[slot]
    
    if item and item.metadata.price then
        -- This logic would integrate with a custom trade window to ensure
        -- the buyer pays the metadata price before the transfer completes.
    end
end)
