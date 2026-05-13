RegisterNetEvent('zh-hacking:server:processCard', function(slot)
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end

    -- Remove the card
    if exports.ox_inventory:RemoveItem(src, 'id_card', 1, nil, slot) then
        local amount = math.random(500, 2500)
        player.Functions.AddMoney('cash', amount, "Financial Card Hack")
        
        exports.qbx_core:Notify(src, "Decryption successful. Withdrew $" .. amount .. " from card account.", "success")
        TriggerServerEvent('zh-oasis:server:addXP', 350, 'Cyber Warfare')
    end
end)
