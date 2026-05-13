-- ZH Scavenger: Server Reward Logic
local rewards = {
    dumpster = {
        { item = 'scrap_metal', chance = 40, amount = {1, 3} },
        { item = 'plastic_scrap', chance = 30, amount = {1, 2} },
        { item = 'rubber', chance = 20, amount = {1, 2} },
        { item = 'electronic_parts', chance = 5, amount = {1, 1} }
    },
    metal_detector = {
        { item = 'scrap_metal', chance = 50, amount = {2, 5} },
        { item = 'electronic_parts', chance = 20, amount = {1, 2} },
        { item = 'old_coin', chance = 10, amount = {1, 1} }
    }
}

RegisterNetEvent('zh-scavenger:server:scavengeReward', function(type)
    local src = source
    local typeRewards = rewards[type]
    if not typeRewards then return end
    
    local foundSomething = false
    for _, r in ipairs(typeRewards) do
        if math.random(1, 100) <= r.chance then
            local count = math.random(r.amount[1], r.amount[2])
            exports.ox_inventory:AddItem(src, r.item, count)
            foundSomething = true
        end
    end
    
    if not foundSomething then
        exports.qbx_core:Notify(src, "Nothing of value found here.", "inform")
    end
end)
