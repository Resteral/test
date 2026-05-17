local qbx = exports.qbx_core

local GraveLoot = {
    { name = 'gold_watch', chance = 10, count = 1 },
    { name = 'syndicate_chain', chance = 5, count = 1 },
    { name = 'electronic_parts', chance = 20, count = 2 },
    { name = 'blood_money', chance = 15, count = 100 },
    
    -- New Graverobbing Loot
    { name = 'bone_fragment', chance = 40, count = 1 },
    { name = 'grave_dirt', chance = 50, count = 1 },
    { name = 'ancient_ring', chance = 15, count = 1, isRare = true },
    { name = 'burial_jewelry', chance = 10, count = 1, isRare = true },
    { name = 'cursed_amulet', chance = 5, count = 1, isRare = true }
}

RegisterServerEvent('zh-oasis:server:finishGraveDig', function()
    local src = source
    local player = qbx:GetPlayer(src)
    if not player then return end

    -- Perk Check: Gravedigger's Focus
    local hasGraveFocus = player.PlayerData.metadata['zh_unlocked_skills'] and player.PlayerData.metadata['zh_unlocked_skills']['grave_focus']
    local doubleYield = false
    if hasGraveFocus and math.random(100) <= 50 then
        doubleYield = true
        TriggerClientEvent('ox_lib:notify', src, { title = 'GRAVEDIGGER_FOCUS', description = 'Arcane resonance: Double exhumation yield!', type = 'success' })
    end

    -- Gloves Perk Check: Graverobber Gloves (+30% rare luck) or Ghost Gloves (+20% rare luck)
    local luckBonus = 0.0
    if exports.ox_inventory:GetItemCount(src, 'graverobbing_gloves') > 0 then
        luckBonus = 0.30
        TriggerClientEvent('ox_lib:notify', src, { title = 'Glove Buff', description = '+30% Rare Loot Luck from Graverobber Gloves!', type = 'success' })
    elseif exports.ox_inventory:GetItemCount(src, 'ghost_gloves') > 0 then
        luckBonus = 0.20
        TriggerClientEvent('ox_lib:notify', src, { title = 'Glove Buff', description = '+20% Rare Loot Luck from Ghost Gloves!', type = 'success' })
    end

    -- Gain Black Market Reputation
    local bmRep = player.PlayerData.metadata['zh_rep_blackmarket'] or 0
    player.Functions.SetMetaData('zh_rep_blackmarket', math.min(bmRep + 5, 1000))

    -- Base Cash Payout
    local cash = math.random(100, 500)
    if doubleYield then cash = cash * 2 end
    player.Functions.AddMoney('cash', cash, "grave-digging")

    -- Random Loot Manifest
    for _, item in ipairs(GraveLoot) do
        local finalChance = item.chance
        if item.isRare and luckBonus > 0 then
            finalChance = math.floor(finalChance * (1.0 + luckBonus))
        end

        if math.random(100) <= finalChance then
            local count = item.count
            if doubleYield then count = count * 2 end
            exports.ox_inventory:AddItem(src, item.name, count)
        end
    end

    TriggerClientEvent('ox_lib:notify', src, {
        title = 'Exhumation Complete',
        description = 'Recovered artifacts and $' .. cash .. ' from the site.',
        type = 'success'
    })
end)
