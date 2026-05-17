local drugTypes = {
    { id = 'weed_bud', name = 'Weed' },
    { id = 'meth_bag', name = 'Meth' },
    { id = 'coke_bag', name = 'Cocaine' },
    { id = 'ransom_drug', name = 'Ransom X' }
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
    
    -- Show a floating UI text next to the ped
    lib.showTextUI('**Local Resident**  \n"Man, I could really go for some **' .. pedFav.name .. '** right now..."', {
        position = 'right-center',
        icon = 'user-secret',
        style = {
            borderRadius = 5,
            backgroundColor = '#1e1e24',
            color = '#f8f9fa'
        }
    })

    local options = {}

    -- Option 1: Offer Favorite Drug
    options[#options+1] = {
        title = 'Offer ' .. pedFav.name .. ' (Favorite)',
        description = 'Supply them with exactly what they want.',
        icon = 'fas fa-hand-holding-dollar',
        onSelect = function()
            lib.hideTextUI()
            AttemptSellDrug(entity, pedFav.id, true)
        end
    }

    -- Option 2: Offer Other Drugs (Generic)
    options[#options+1] = {
        title = 'Push Different Product',
        description = 'Try to sell them a Ransom X pack instead.',
        icon = 'fas fa-pills',
        onSelect = function()
            lib.hideTextUI()
            AttemptSellDrug(entity, 'ransom_drug', false)
        end
    }

    -- Option 3: Questlines / Client
    options[#options+1] = {
        title = 'Ask for Information / Jobs',
        description = 'See if they have any local street tasks.',
        icon = 'fas fa-clipboard-question',
        onSelect = function()
            lib.hideTextUI()
            AssignStreetTask()
        end
    }
    
    -- Option 4: Leave
    options[#options+1] = {
        title = 'Leave',
        icon = 'fas fa-person-walking-arrow-right',
        onSelect = function()
            lib.hideTextUI()
        end
    }

    lib.registerContext({
        id = 'ped_dialog_menu',
        title = 'Conversation',
        options = options,
        onExit = function()
            lib.hideTextUI()
        end
    })

    lib.showContext('ped_dialog_menu')
end

function AttemptSellDrug(entity, drugId, isFavorite)
    local hasDrug = exports.ox_inventory:Search('count', drugId)
    
    if drugId == 'ransom_drug' then
        local hasBloodMoney = exports.ox_inventory:Search('count', 'blood_money')
        if hasBloodMoney < 1 then
            lib.notify({title = 'Missing Concealment', description = 'You need Blood Money to wrap the Ransom X for this high-profile sale.', type = 'error'})
            return
        end
    end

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
