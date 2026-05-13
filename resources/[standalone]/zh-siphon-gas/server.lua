RegisterNetEvent('zh-siphon:server:fillCan', function(amount)
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end

    -- Remove Empty Can
    if exports.ox_inventory:RemoveItem(src, 'empty_can', 1) then
        -- Add Filled Can
        exports.ox_inventory:AddItem(src, 'weapon_petrolcan', 1, {fuel = amount})
        exports.qbx_core:Notify(src, "Jerry can filled with " .. math.floor(amount) .. "L of siphoned gas.", "success")
        TriggerServerEvent('zh-oasis:server:addXP', 150, 'Resource Salvage')
    end
end)
