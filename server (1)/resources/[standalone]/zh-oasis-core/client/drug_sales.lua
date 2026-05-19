local qbx = exports.qbx_core
local isSelling = false
local currentRep = 0
local incomingCustomer = nil

-- Drug Inventory Manifest
local DrugItems = {
    { name = 'weed_baggy', label = 'Baggy of Weed', basePrice = 100 },
    { name = 'coke_small', label = 'Small Coke Baggie', basePrice = 250 },
    { name = 'meth_pouch', label = 'Meth Pouch', basePrice = 400 },
    { name = 'ransom_wrapped', label = 'Blood-Wrapped Ransom', basePrice = 1200 }
}

RegisterCommand('sell_narcotics', function()
    if isSelling then
        isSelling = false
        lib.notify({ title = 'Selling Terminated', description = 'You are no longer looking for customers.', type = 'inform' })
    else
        isSelling = true
        lib.notify({ title = 'Corner Armed', description = 'Searching for potential clients in the sector.', type = 'success' })
        StartSellingLoop()
    end
end)

function StartSellingLoop()
    CreateThread(function()
        while isSelling do
            local sleep = 10000 -- Base 10 seconds wait
            
            -- Reputation Speed Boost
            local rep = qbx:GetPlayerData().metadata['zh_drug_rep'] or 0
            local speedMultiplier = 1.0
            if rep > 500 then speedMultiplier = 0.5 elseif rep > 200 then speedMultiplier = 0.8 end
            
            -- Perk Check: Street Informant
            local hasInformant = exports['zh-oasis-core']:HasSkill('street_informant')
            if hasInformant then
                speedMultiplier = speedMultiplier * 0.70 -- 30% faster approach wait!
            end

            Wait(math.floor(sleep * speedMultiplier))
            
            if isSelling then
                FindCustomer()
            end
        end
    end)
end

function FindCustomer()
    if incomingCustomer then return end
    
    local ped = PlayerPedId()
    local coords = GetEntityCoords(ped)
    local peds = lib.getNearbyPeds(coords, 50.0)
    
    local rep = qbx:GetPlayerData().metadata['zh_drug_rep'] or 0
    
    for _, pedData in ipairs(peds) do
        local targetPed = pedData.ped
        if not IsPedAPlayer(targetPed) and not IsPedInAnyVehicle(targetPed) and not IsPedDeadOrDying(targetPed) then
            incomingCustomer = targetPed
            
            -- Special Client Logic (High Rep = Better chance)
            local specialChance = 0.05 + (rep / 5000) -- Base 5% + up to 20% max
            local isSpecial = math.random() < specialChance and rep > 200
            currentCustomerIsSpecial = isSpecial
            
            TaskChatToPed(incomingCustomer, ped, 16, 0.0, 0.0, 0.0, 0.0, 0.0)
            
            if isSpecial then
                lib.notify({ title = 'High-Value Client', description = 'A specialized buyer is approaching. They deal in Blood Money.', type = 'warning', icon = 'user-tie' })
            else
                lib.notify({ title = 'Customer Approaching', description = 'An interested party is moving to your vector.', type = 'inform' })
            end
            
            -- Wait for them to get close
            CreateThread(function()
                while incomingCustomer == targetPed do
                    local dist = #(GetEntityCoords(ped) - GetEntityCoords(targetPed))
                    if dist < 3.0 then
                        exports.ox_target:addLocalEntity(targetPed, {
                            {
                                name = 'talk_drug_sale',
                                icon = 'fas fa-comments-dollar',
                                label = 'Discuss Transaction',
                                onSelect = function()
                                    NegotiateSale(targetPed)
                                end
                            }
                        })
                        break
                    end
                    if dist > 60.0 then 
                        incomingCustomer = nil
                        break 
                    end
                    Wait(1000)
                end
            end)
            break
        end
    end
end

function NegotiateSale(ped)
    local favDrug = nil
    if currentCustomerIsSpecial then
        favDrug = { name = 'blood_money', label = 'Blood Money (Laundering)' }
    else
        favDrug = DrugItems[math.random(#DrugItems)]
    end
    
    local rep = qbx:GetPlayerData().metadata['zh_drug_rep'] or 0
    
    -- Filter inventory for drugs (or blood money if special)
    local inventory = {}
    if currentCustomerIsSpecial then
        local count = exports.ox_inventory:Search('count', 'blood_money')
        if count > 0 then
            table.insert(inventory, { name = 'blood_money', label = 'Launder Blood Money', count = count })
        end
    else
        for _, drug in ipairs(DrugItems) do
            local count = exports.ox_inventory:Search('count', drug.name)
            if count > 0 then
                table.insert(inventory, { name = drug.name, label = drug.label, count = count })
            end
        end
    end

    if #inventory == 0 then
        local msg = currentCustomerIsSpecial and 'You have no Blood Money to launder.' or 'You have no narcotics to offer.'
        lib.notify({ title = 'No Assets', description = msg, type = 'error' })
        ClearCustomer(ped)
        return
    end

    local metadata = qbx:GetPlayerData().metadata
    local threat = metadata and metadata['zh_threat_level'] or 0.0
    local multiplier = 1.0 + (threat / 100.0)

    SetNuiFocus(true, true)
    SendNUIMessage({
        action = 'openDrugSale',
        payload = {
            favDrugLabel = favDrug.label,
            favDrugName = favDrug.name,
            rep = rep,
            inventory = inventory,
            multiplier = multiplier,
            hasBloodMoney = (exports.ox_inventory:Search('count', 'blood_money') > 0)
        }
    })
    
    -- Store current ped for callback
    currentSalePed = ped
    currentFavDrug = favDrug.name
end

RegisterNUICallback('confirmDrugSale', function(data, cb)
    SetNuiFocus(false, false)
    if currentSalePed then
        local isFav = (data.drugName == currentFavDrug)
        FinalizeSale(currentSalePed, data.drugName, isFav)
    end
    cb('ok')
end)

RegisterNUICallback('closeUI', function(data, cb)
    if data.ui == 'drugSale' or data.ui == 'all' then
        SetNuiFocus(false, false)
        if currentSalePed then ClearCustomer(currentSalePed) end
    end
    cb('ok')
end)

function FinalizeSale(ped, drugName, isFav)
    if lib.progressBar({
        duration = 4000,
        label = 'Finalizing transaction...',
        useWhileDead = false,
        canCancel = true,
        anim = { dict = 'mp_common', clip = 'givetake2_a' }
    }) then
        TriggerServerEvent('zh-oasis:server:processDrugSale', drugName, isFav)
        ClearCustomer(ped)
    else
        ClearCustomer(ped)
    end
end

function ClearCustomer(ped)
    incomingCustomer = nil
    TaskWanderStandard(ped, 10.0, 10)
    exports.ox_target:removeLocalEntity(ped, 'talk_drug_sale')
end
