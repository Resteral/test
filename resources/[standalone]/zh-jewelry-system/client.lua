RegisterNetEvent('zh-jewelry:client:craftChain', function()
    local jewelryMenu = {
        id = 'jewelry_crafting',
        title = 'Vangelico Custom Studio',
        options = {
            {
                title = 'Oasis Gold Chain',
                description = 'Requires: 5x Gold Ore',
                icon = 'fas fa-gem',
                onSelect = function()
                    CraftJewelry('gold_chain', {gold_ore = 5})
                end
            },
            {
                title = 'Syndicate Diamond Chain',
                description = 'Requires: 10x Gold Ore, 2x Diamond Ore',
                icon = 'fas fa-gem',
                onSelect = function()
                    CraftJewelry('diamond_chain', {gold_ore = 10, diamond_ore = 2})
                end
            }
        }
    }

    lib.registerContext(jewelryMenu)
    lib.showContext('jewelry_crafting')
end)

function CraftJewelry(type, requirements)
    local hasItems = true
    for item, amount in pairs(requirements) do
        if exports.ox_inventory:Search('count', item) < amount then
            hasItems = false
            lib.notify({title = 'Missing Materials', description = 'You need more ' .. item, type = 'error'})
            break
        end
    end

    if hasItems then
        if lib.progressBar({
            duration = 10000,
            label = "Crafting custom jewelry...",
            useWhileDead = false,
            canCancel = true,
            anim = { dict = 'anim@amb@business@weed@weed_inspecting_lo_med_hi@', clip = 'weed_stand_checkitem_lookat_hi_npc' }
        }) then
            TriggerServerEvent('zh-jewelry:server:finishCraft', type, requirements)
        end
    end
end
