local lootTable = {
    { item = 'stolen_tv', chance = 10 },
    { item = 'stolen_laptop', chance = 20 },
    { item = 'jewelry_box', chance = 30 },
    { item = 'weed_seed', chance = 15 },
    { item = 'empty_baggy', chance = 25 }
}

RegisterNetEvent('zh-turfs:server:houseLoot', function()
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end

    local roll = math.random(1, 100)
    local cum = 0
    local found = false
    
    for _, l in ipairs(lootTable) do
        cum = cum + l.chance
        if roll <= cum then
            exports.ox_inventory:AddItem(src, l.item, 1)
            exports.qbx_core:Notify(src, 'You found a ' .. l.item:gsub('_', ' ') .. '!', 'success')
            found = true
            break
        end
    end
    
    if not found then
        player.Functions.AddMoney('cash', math.random(100, 500), 'House robbery petty cash')
        exports.qbx_core:Notify(src, 'You found some spare cash.', 'inform')
    end
end)
