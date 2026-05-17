local drugTypes = {
    { id = 'weed_bud', name = 'Weed' },
    { id = 'meth_bag', name = 'Meth' },
    { id = 'coke_bag', name = 'Cocaine' },
    { id = 'concealed_ransom', name = 'Concealed Ransom X' }
}

-- Generate a consistent favorite drug for each ped based on their coordinates/entity ID
local function GetPedFavoriteDrug(entity)
    local coords = GetEntityCoords(entity)
    local seed = math.floor(coords.x + coords.y)
    math.randomseed(seed)
    local idx = math.random(1, #drugTypes)
    return drugTypes[idx]
end

exports.ox_target:addGlobalPed({
    {
        label = "Talk to Local",
        icon = "fas fa-comments",
        onSelect = function(data)
            OpenPedDialog(data.entity)
        end,
        canInteract = function(entity)
            return not IsPedAPlayer(entity) and not IsPedInAnyVehicle(entity) and not IsEntityDead(entity)
        end
    }
})

local isDoingTask = false
local currentTaskBlip = nil
local currentTaskZone = nil

local dropOffLocations = {
    vec3(168.0, -977.0, 29.0),    -- Legion Square area
    vec3(-1022.0, -433.0, 36.0),  -- Vespucci area
    vec3(1099.0, -788.0, 58.0),   -- Mirror Park area
    vec3(131.0, -1314.0, 29.0)    -- Davis area
}

function AssignStreetTask()
    if isDoingTask then
        lib.notify({ title = 'Local', description = '"Didn\'t I already give you something to do? Get it done."', type = 'inform' })
        return
    end

    local dropCoords = dropOffLocations[math.random(1, #dropOffLocations)]
    isDoingTask = true
    
    lib.notify({ title = 'New Job: Dead Drop', description = '"Take this package. Stash it at the marked location. Don\'t get caught."', type = 'success', duration = 8000 })
    TriggerEvent('zh-phone:client:birdyNotification', 'STREET_CONTACT', 'GPS details uploaded. Deliver the package to the marked dead drop location. Do not get caught.')
    
    currentTaskBlip = AddBlipForCoord(dropCoords.x, dropCoords.y, dropCoords.z)
    SetBlipSprite(currentTaskBlip, 514)
    SetBlipColour(currentTaskBlip, 1)
    SetBlipRoute(currentTaskBlip, true)
    
    currentTaskZone = 'drug_dropoff_' .. math.random(1000, 9999)
    exports.ox_target:addBoxZone({
        name = currentTaskZone,
        coords = dropCoords,
        size = vec3(2, 2, 2),
        rotation = 0,
        debug = false,
        options = {
            {
                name = 'stash_package',
                icon = 'fas fa-box',
                label = 'Stash Package',
                onSelect = function()
                    if lib.progressBar({
                        duration = 3000,
                        label = 'Stashing package...',
                        useWhileDead = false,
                        canCancel = true,
                        disable = { move = true, combat = true },
                        anim = { dict = 'anim@heists@narcotics@trash', clip = 'drop_front' }
                    }) then
                        RemoveBlip(currentTaskBlip)
                        exports.ox_target:removeZone(currentTaskZone)
                        isDoingTask = false
                        
                        TriggerEvent('zh-phone:client:birdyNotification', 'STREET_CONTACT', 'Package secured. Payment synchronized to your crypto wallet.')
                        TriggerServerEvent('zh-drugs:server:completeTask')
                    else
                        lib.notify({title = 'Cancelled', description = 'You stopped stashing the package.', type = 'error'})
                    end
                end
            }
        }
    })
end

function OpenPedDialog(entity)
    local pedFav = GetPedFavoriteDrug(entity)
    
    -- Show a premium floating UI dialogue box next to the ped with native, clean styling
    lib.showTextUI('**LOCAL RESIDENT // CLIENT INTERACTION**  \n*"Hey... you got any of that ' .. pedFav.name .. '? I\'m looking to buy."*', {
        position = 'right-center',
        icon = 'user-secret',
        iconColor = '#10b981',
        style = {
            backgroundColor = 'rgba(18, 18, 24, 0.95)',
            borderLeft = '5px solid #10b981',
            borderRadius = '8px',
            color = '#f4f4f5',
            padding = '16px',
            boxShadow = '0 10px 30px rgba(0, 0, 0, 0.6)'
        }
    })

    local options = {}

    -- Option 1: Offer Favorite Drug
    options[#options+1] = {
        title = '🟢 Deal Favorite: ' .. pedFav.name,
        description = 'Supply them with their favorite product for peak reputation.',
        icon = 'fas fa-hand-holding-dollar',
        iconColor = '#10b981',
        onSelect = function()
            lib.hideTextUI()
            AttemptSellDrug(entity, pedFav.id, true)
        end
    }

    -- Option 2: Offer Other Drugs (Generic)
    options[#options+1] = {
        title = '🔵 Sell Concealed Ransom X',
        description = 'Push high-tier wrapped ransom product for maximum profit.',
        icon = 'fas fa-box-open',
        iconColor = '#3b82f6',
        onSelect = function()
            lib.hideTextUI()
            AttemptSellDrug(entity, 'concealed_ransom', false)
        end
    }

    -- Option 3: Questlines / Client
    options[#options+1] = {
        title = '🟡 Inquire about Street Work',
        description = 'Receive a local dead drop or cargo run coordinate.',
        icon = 'fas fa-map-marker-alt',
        iconColor = '#eab308',
        onSelect = function()
            lib.hideTextUI()
            AssignStreetTask()
        end
    }

    -- Option 3.5: Clandestine Syndicate Contract
    options[#options+1] = {
        title = '🟣 Access Clandestine Syndicate Net',
        description = 'Decrypt high-stakes syndicate operations from their terminal profile.',
        icon = 'fas fa-fingerprint',
        iconColor = '#a855f7',
        onSelect = function()
            lib.hideTextUI()
            TriggerEvent('zh-oasis:client:approachNPC', entity)
        end
    }
    
    -- Option 4: Leave
    options[#options+1] = {
        title = '🔴 Terminate Interaction',
        icon = 'fas fa-person-walking-arrow-right',
        iconColor = '#ef4444',
        onSelect = function()
            lib.hideTextUI()
        end
    }

    lib.registerContext({
        id = 'ped_dialog_menu',
        title = '🤝 Street Interaction Protocol',
        options = options,
        onExit = function()
            lib.hideTextUI()
        end
    })

    lib.showContext('ped_dialog_menu')
end

function AttemptSellDrug(entity, drugId, isFavorite)
    local hasDrug = exports.ox_inventory:Search('count', drugId)
    
    if hasDrug > 0 then
        -- Face each other
        TaskTurnPedToFaceEntity(cache.ped, entity, 2000)
        TaskTurnPedToFaceEntity(entity, cache.ped, 2000)
        Wait(1000)
        
        if lib.progressBar({
            duration = 5000,
            label = "Negotiating deal...",
            useWhileDead = false,
            canCancel = true,
            disable = { move = true, combat = true },
            anim = { dict = 'mp_common', clip = 'givetake2_a' }
        }) then
            TriggerServerEvent('zh-drugs:server:sellToNPC', drugId, isFavorite)
            
            -- Make ped walk away after deal
            TaskSmartFleePed(entity, cache.ped, 100.0, -1, false, false)
            SetEntityAsNoLongerNeeded(entity)
        else
            lib.notify({title = 'Cancelled', description = 'You stopped the deal.', type = 'error'})
        end
    else
        lib.notify({title = 'No Product', description = 'You don\'t have any of that to sell.', type = 'error'})
    end
end
