RegisterNetEvent('zh-jewelry:server:finishCraft', function(type, requirements)
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end

    -- Remove materials
    for item, amount in pairs(requirements) do
        exports.ox_inventory:RemoveItem(src, item, amount)
    end

    -- Add jewelry
    exports.ox_inventory:AddItem(src, type, 1)
    exports.qbx_core:Notify(src, "Custom " .. type .. " has been crafted.", "success")
    TriggerServerEvent('zh-oasis:server:addXP', 500, 'Masterwork Crafting')
end)
