RegisterNetEvent('zh-inventory-pocket:server:useItem', function(slot)
    local src = source
    exports.ox_inventory:UseItem(src, slot)
end)

RegisterNetEvent('zh-inventory-pocket:server:dropItem', function(slot)
    local src = source
    -- Logic to drop item from specific slot
    -- ox_inventory handles this usually via NUI, but we can call internal
    RegisterNetEvent('zh-inventory:server:lootCache', function()
    local src = source
    local loot = {
        { name = 'weapon_frame', chance = 30, amount = 1 },
        { name = 'weapon_barrel', chance = 50, amount = 1 },
        { name = 'weapon_trigger', chance = 60, amount = 1 },
        { name = 'metal_scrap', chance = 80, amount = math.random(10, 20) },
        { name = 'steel', chance = 40, amount = math.random(5, 10) }
    }

    local itemsAdded = 0
    for _, item in ipairs(loot) do
        if math.random(100) <= item.chance then
            exports.ox_inventory:AddItem(src, item.name, item.amount)
            itemsAdded = itemsAdded + 1
        end
    end

    if itemsAdded > 0 then
        exports.qbx_core:Notify(src, "You found some high-tier components in the wreckage.", "success")
        TriggerServerEvent('zh-oasis:server:addXP', 150, 'Supply Cache Scavenged')
    else
        exports.qbx_core:Notify(src, "The cache seems to have been picked clean already.", "inform")
    end
end)
