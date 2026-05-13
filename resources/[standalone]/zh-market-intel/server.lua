RegisterNetEvent('zh-market:server:appraise', function()
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end

    if exports.ox_inventory:RemoveItem(src, 'unidentified_item', 1) then
        local chance = math.random(1, 100)
        local newItem = 'luxury_art' -- Standard fallback
        
        if chance > 95 then
            newItem = 'diamond_chain'
        elseif chance > 75 then
            newItem = 'gold_chain'
        elseif chance > 50 then
            newItem = 'jewelry_safe'
        end

        exports.ox_inventory:AddItem(src, newItem, 1)
        exports.qbx_core:Notify(src, "Item identified as: " .. newItem, "success")
        TriggerServerEvent('zh-oasis:server:addXP', 250, 'Market Discovery')
    end
end)

-- Consumable Price Decay Framework (Logic Placeholder)
-- In a real DB system, we'd query standard prices and apply a -5% decay daily.
CreateThread(function()
    while true do
        Wait(86400000) -- Once per day
        print('^3[Oasis Market] Applying economic depreciation to consumables...^7')
        -- Logic: MySQL.update('UPDATE standard_prices SET price = price * 0.95 WHERE type = "consumable"')
    end
end)
