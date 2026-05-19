local qbx = exports.qbx_core

-- Server side Drug Pricing Manifest
local DrugPricing = {
    ['weed_baggy'] = { base = 100, repGain = 1 },
    ['coke_small'] = { base = 250, repGain = 2 },
    ['meth_pouch'] = { base = 400, repGain = 3 },
    ['ransom_drug'] = { base = 600, repGain = 5 }
}

RegisterServerEvent('zh-oasis:server:processDrugSale', function(drugName, isFav)
    local src = source
    local player = qbx:GetPlayer(src)
    if not player then return end

    local drugData = DrugPricing[drugName]
    if not drugData then return end

    -- Verify Inventory
    local count = exports.ox_inventory:Search(src, 'count', drugName)
    if count <= 0 then return end

    -- Ransom Drug Wrapper Requirement (Blood Money)
    if drugName == 'ransom_drug' then
        local hasWrapper = exports.ox_inventory:Search(src, 'count', 'blood_money')
        if hasWrapper <= 0 then
            return TriggerClientEvent('ox_lib:notify', src, {
                title = 'Transaction Refused',
                description = 'The customer refuses to touch Ransom Pure without a Blood Money wrapper.',
                type = 'error'
            })
        end
    end

    -- Price Calculation
    local finalPrice = drugData.base
    if isFav then
        finalPrice = math.floor(finalPrice * 1.5) -- 50% Bonus for Favorite
    end

    -- Reputation Scaling (Extra 10-20% for high rep)
    local rep = player.PlayerData.metadata['zh_drug_rep'] or 0
    if rep > 500 then
        finalPrice = math.floor(finalPrice * 1.2)
    elseif rep > 200 then
        finalPrice = math.floor(finalPrice * 1.1)
    end

    -- Shadow Smuggling Perk Check (Claims-conquest control synergy)
    local hasSmugglePerk = player.PlayerData.metadata['zh_unlocked_skills'] and player.PlayerData.metadata['zh_unlocked_skills']['shadow_smuggling']
    if hasSmugglePerk then
        local ped = GetPlayerPed(src)
        local pCoords = GetEntityCoords(ped)
        local playerGroup = player.PlayerData.metadata['zh_group_name'] or "UNALIGNED"
        local bonus = exports['zh-oasis-core']:GetClaimedSectorBonus(pCoords, playerGroup)
        if bonus > 1.0 then
            finalPrice = math.floor(finalPrice * bonus)
            TriggerClientEvent('ox_lib:notify', src, { title = 'SHADOW_SMUGGLING', description = 'Turf control synergy: +20% price bonus!', type = 'success' })
        end
    end

    -- Threat Level Sales Payout Multiplier (Notoriety pricing up to 2.0x!)
    local threatMultiplier = exports['zh-oasis-core']:GetThreatSalesMultiplier(src)
    if threatMultiplier > 1.0 then
        finalPrice = math.floor(finalPrice * threatMultiplier)
        TriggerClientEvent('ox_lib:notify', src, {
            title = 'NOTORIETY PRICE PREMIUM',
            description = 'Your threat level granted a +' .. math.floor((threatMultiplier - 1.0) * 100) .. '% sales price bonus!',
            type = 'warning'
        })
    end

    -- Process Transaction
    if exports.ox_inventory:RemoveItem(src, drugName, 1) then
        if drugName == 'ransom_drug' then
            exports.ox_inventory:RemoveItem(src, 'blood_money', 1)
        end
        player.Functions.AddMoney('cash', finalPrice, "drug-sale")
        
        -- Increase player threat level on successful street narcotic deal
        local threatGain = 6.0
        if drugName == 'ransom_drug' then
            threatGain = 15.0
        end
        exports['zh-oasis-core']:IncreasePlayerThreat(src, threatGain)
        
        -- Update Reputation
        local newRep = math.min(rep + drugData.repGain, 1000)
        player.Functions.SetMetaData('zh_drug_rep', newRep)
        player.Functions.SetMetaData('zh_rep_drugdealer', newRep)

        -- Update Sales Stats
        local currentSalesRevenue = player.PlayerData.metadata['zh_drug_sales_revenue'] or 0
        player.Functions.SetMetaData('zh_drug_sales_revenue', currentSalesRevenue + finalPrice)

        local cid = player.PlayerData.citizenid
        pcall(function()
            MySQL.query.await("INSERT INTO zh_drug_market_standing (citizenid, rep_score, total_sales, total_revenue_earned) VALUES (?, ?, 1, ?) ON DUPLICATE KEY UPDATE total_sales = total_sales + 1, total_revenue_earned = total_revenue_earned + ?, rep_score = ?", { cid, newRep, finalPrice, finalPrice, newRep })
        end)
        
        TriggerClientEvent('ox_lib:notify', src, {
            title = 'Deal Struck',
            description = 'Sold ' .. drugName .. ' for $' .. finalPrice .. '. Reputation increased.',
            type = 'success'
        })
        
        -- Optional: Police Alert chance
        local alertChance = 85 -- Base 15% alert chance
        local hasInformant = player.PlayerData.metadata['zh_unlocked_skills'] and player.PlayerData.metadata['zh_unlocked_skills']['street_informant']
        if hasInformant then
            alertChance = 95 -- Reduced to 5% alert chance!
        end

        if math.random(100) > alertChance then
            TriggerClientEvent('zh-police:client:drugReport', -1, GetEntityCoords(GetPlayerPed(src)))
        end
    end
end)
