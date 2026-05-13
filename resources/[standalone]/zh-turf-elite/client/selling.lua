local isSelling = false
local drugsToSell = { 'pure_meth', 'weed_baggy', 'meth_baggy', 'weed_raw' }

RegisterCommand('cornersell', function()
    isSelling = not isSelling
    if isSelling then
        lib.notify({ title = 'Corner Selling', description = 'Approach people to offer your products.', type = 'inform' })
        StartCornerSelling()
    else
        lib.notify({ title = 'Corner Selling', description = 'You stopped selling.', type = 'warning' })
    end
end)

function StartCornerSelling()
    while isSelling do
        Wait(500)
        local playerPed = PlayerPedId()
        local coords = GetEntityCoords(playerPed)
        
        -- We'll use ox_target to target NPCs
        -- But for "passive" selling we can also loop
    end
end

-- Using ox_target on all peds when selling is active
exports.ox_target:addGlobalPed({
    {
        name = 'offer_drugs',
        icon = 'fas fa-hand-holding-dollar',
        label = 'Offer Product',
        canInteract = function(entity, distance, data)
            return isSelling and not IsPedAPlayer(entity) and IsPedHuman(entity) and not IsPedDeadOrDying(entity)
        end,
        onSelect = function(data)
            OfferToPed(data.entity)
        end
    }
})

function OfferToPed(ped)
    -- Check if player has drugs
    local drugFound = nil
    for _, drug in ipairs(drugsToSell) do
        if exports.ox_inventory:Search('count', drug) > 0 then
            drugFound = drug
            break
        end
    end

    if not drugFound then
        lib.notify({ title = 'No Product', description = 'You have nothing to sell!', type = 'error' })
        isSelling = false
        return
    end

    TaskStandStill(ped, 5000)
    if lib.progressBar({
        duration = 3000,
        label = 'Negotiating...',
        useWhileDead = false,
        canCancel = true,
        disable = { move = true }
    }) then
        local roll = math.random(1, 100)
        
        -- Perk: Street Smarts (100 pts)
        local successThreshold = 70
        local groupId = exports['zh-turfs']:GetPlayerGroup(QBCore.Functions.GetPlayerData().citizenid)
        -- We'd need to fetch group data here or pass it from server
        -- For simplicity, let's assume we fetch it via callback if needed, 
        -- but I'll add a server-side check for the roll to be more secure.
        
        TriggerServerEvent('zh-turfs:server:negotiateSale', drugFound)
    end
end
