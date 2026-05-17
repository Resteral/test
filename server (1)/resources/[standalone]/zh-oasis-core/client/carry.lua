local carryingProp = nil
local carryingItem = nil

-- List of heavy items and their prop models
local heavyProps = {
    ['bitcoin_miner'] = `v_res_tre_serverrack`,
    ['heavy_crate'] = `prop_box_wood02a_pu`,
    ['industrial_tire'] = `prop_wheel_tyre`,
    ['money_laundry_machine'] = `prop_washer_01`,
    ['drug_table'] = `bkr_prop_weed_table_01a`,
    ['crafting_bench'] = `crafting_bench`
}

-- Items managed by new-shit persistent prop system (saved to DB)
local persistentItems = {
    ['crafting_bench'] = true,
    ['bitcoin_miner']  = true,
    ['drug_table']     = true,
}

function StartCarryingHeavyProp(itemName, modelHash)
    if carryingProp then return end

    RequestModel(modelHash)
    while not HasModelLoaded(modelHash) do Wait(10) end

    local ped = PlayerPedId()
    local coords = GetEntityCoords(ped)
    
    carryingProp = CreateObject(modelHash, coords.x, coords.y, coords.z, true, true, true)
    carryingItem = itemName
    
    RequestAnimDict("anim@heists@box_carry@")
    while not HasAnimDictLoaded("anim@heists@box_carry@") do Wait(10) end
    
    TaskPlayAnim(ped, "anim@heists@box_carry@", "idle", 8.0, -8.0, -1, 49, 0, false, false, false)
    
    -- Generic attachment offsets for heavy items
    AttachEntityToEntity(carryingProp, ped, GetPedBoneIndex(ped, 60309), 0.0, 0.5, 0.2, 0.0, 0.0, 0.0, true, true, false, true, 1, true)
    
    CreateThread(function()
        while carryingProp do
            Wait(0)
            DisableControlAction(0, 21, true) -- sprint
            DisableControlAction(0, 22, true) -- jump
            DisableControlAction(0, 24, true) -- attack
            DisableControlAction(0, 25, true) -- aim
            
            lib.showTextUI('[E] Place Down | [X] Put Away / Drop')
            
            if not IsEntityPlayingAnim(ped, "anim@heists@box_carry@", "idle", 3) then
                TaskPlayAnim(ped, "anim@heists@box_carry@", "idle", 8.0, -8.0, -1, 49, 0, false, false, false)
            end

            if IsControlJustPressed(0, 38) then -- E to place
                PlaceHeavyProp()
            elseif IsControlJustPressed(0, 73) then -- X to pocket/drop
                PutAwayHeavyProp(itemName)
            end
        end
    end)
end

function PlaceHeavyProp()
    local ped  = PlayerPedId()
    ClearPedTasks(ped)
    lib.hideTextUI()

    if carryingProp then
        local itemName = carryingItem

        if persistentItems[itemName] then
            -- Hand off to new-shit for DB persistence + network sync
            -- new-shit will spawn the networked version; delete this local prop
            local c       = GetEntityCoords(carryingProp)
            local heading = GetEntityHeading(carryingProp)
            DeleteEntity(carryingProp)
            carryingProp = nil
            carryingItem = nil
            -- Server removes item from inventory and saves to DB
            TriggerServerEvent('new-shit:server:placeProp',
                itemName,
                { x = c.x, y = c.y, z = c.z },
                heading,
                'world')
        else
            -- Non-persistent: just place locally as before
            DetachEntity(carryingProp, true, true)
            PlaceObjectOnGroundProperly(carryingProp)
            FreezeEntityPosition(carryingProp, true)
            carryingProp = nil
            carryingItem = nil
        end
    end
end

function PutAwayHeavyProp(itemName)
    local ped = PlayerPedId()
    ClearPedTasks(ped)
    lib.hideTextUI()
    
    if carryingProp then
        DeleteEntity(carryingProp)
        carryingProp = nil
        carryingItem = nil
        
        -- Try to put it back into the inventory
        TriggerServerEvent('zh-oasis:server:returnHeavyItem', itemName)
    end
end

-- Export for items.lua to use when the item is "used" from the pocket
exports('useHeavyItem', function(data, slot)
    local itemName = data.name
    local model = heavyProps[itemName]
    
    if model then
        -- Tell server to remove the item from the pocket
        TriggerServerEvent('zh-oasis:server:removeHeavyItem', itemName, slot.slot)
        
        -- Start carrying the physical prop
        StartCarryingHeavyProp(itemName, model)
    end
end)

-- Setup ox_target for these heavy props globally
CreateThread(function()
    for itemName, modelHash in pairs(heavyProps) do
        exports.ox_target:addModel(modelHash, {
            {
                name = 'pickup_heavy_' .. itemName,
                icon = 'fas fa-hand-holding',
                label = 'Pick Up ' .. itemName,
                onSelect = function(data)
                    -- Delete the world prop
                    local entity = data.entity
                    if DoesEntityExist(entity) then
                        local coords = GetEntityCoords(entity)
                        TriggerServerEvent('zh-oasis:server:deletePlacedProp', NetworkGetNetworkIdFromEntity(entity))
                        -- Fallback delete locally if server event is slow
                        DeleteEntity(entity)
                        -- Start carrying it
                        StartCarryingHeavyProp(itemName, modelHash)
                    end
                end
            }
        })
    end
end)

-- Prevent walking if heavy item is in the pocket inventory
local hasHeavyItemInPocket = false

CreateThread(function()
    while true do
        Wait(1000)
        local hasHeavy = false
        
        -- Get all items from player inventory safely
        local success, items = pcall(function() return exports.ox_inventory:Search('slots') end)
        if success and items then
            for _, item in pairs(items) do
                if item and item.name and heavyProps[item.name] then
                    hasHeavy = true
                    break
                end
            end
        end
        
        hasHeavyItemInPocket = hasHeavy
    end
end)

CreateThread(function()
    local textShowing = false
    while true do
        Wait(0)
        if hasHeavyItemInPocket and not carryingProp then
            DisableControlAction(0, 30, true) -- Move LR
            DisableControlAction(0, 31, true) -- Move UD
            DisableControlAction(0, 21, true) -- Sprint
            DisableControlAction(0, 22, true) -- Jump
            
            if not textShowing then
                lib.showTextUI('Item is too heavy! Open inventory and USE it to carry, or drop it.')
                textShowing = true
            end
        else
            if textShowing and not carryingProp then
                lib.hideTextUI()
                textShowing = false
            end
            Wait(500)
        end
    end
end)
