-- ZH Tactical Backpacks: Client Interface
local spawnedBackpacks = {}

RegisterNetEvent('zh-backpacks:client:startToss', function(itemName, containerId, propModel)
    local ped = PlayerPedId()
    local coords = GetOffsetFromEntityInWorldCoords(ped, 0.0, 0.8, -0.98)
    local heading = GetEntityHeading(ped)

    if lib.progressBar({
        duration = 1500,
        label = 'Tossing ' .. itemName .. '...',
        useWhileDead = false,
        canCancel = true,
        disable = { move = true },
        anim = { dict = 'mp_player_int_upperarrow', clip = 'mp_player_int_arrow_a' }
    }) then
        TriggerServerEvent('zh-backpacks:server:dropBackpack', containerId, coords, heading, propModel)
    end
end)

RegisterCommand('dropbackpack', function()
    local item = exports.ox_inventory:GetSlotWithItem('tactical_backpack')
    if not item then return end
    TriggerEvent('zh-backpacks:client:startToss', 'Tactical Backpack', item.metadata.containerId, `p_michael_backpack_s`)
end)

RegisterNetEvent('zh-backpacks:client:spawnBackpack', function(containerId, coords, heading, propModel)
    local ped = PlayerPedId()
    local forward = GetEntityForwardVector(ped)
    local spawnCoords = GetOffsetFromEntityInWorldCoords(ped, 0.0, 0.5, 0.0)

    local prop = CreateObject(propModel, spawnCoords.x, spawnCoords.y, spawnCoords.z, true, true, false)
    SetEntityHeading(prop, heading)
    
    -- Apply Throw Force
    ActivatePhysics(prop)
    ApplyForceToEntity(prop, 1, forward.x * 5.0, forward.y * 5.0, forward.z + 2.0, 0.0, 0.0, 0.0, 0, false, true, true, false, true)
    
    spawnedBackpacks[containerId] = prop

    -- Wait for physics to settle before freezing
    SetTimeout(2000, function()
        if DoesEntityExist(prop) then
            FreezeEntityPosition(prop, true)
            PlaceObjectOnGroundProperly(prop)
        end
    end)

    exports.ox_target:addLocalEntity(prop, {
        {
            name = 'search_backpack',
            icon = 'fas fa-magnifying-glass',
            label = 'Search Backpack',
            onSelect = function()
                TriggerServerEvent('zh-backpacks:server:openGroundBackpack', containerId)
            end
        },
        {
            name = 'pickup_backpack',
            icon = 'fas fa-hand-holding',
            label = 'Pick Up Backpack',
            onSelect = function()
                PickUpBackpack(containerId)
            end
        }
    })
end)

RegisterNetEvent('zh-backpacks:client:removeBackpack', function(containerId)
    if spawnedBackpacks[containerId] then
        DeleteObject(spawnedBackpacks[containerId])
        spawnedBackpacks[containerId] = nil
    end
end)

function PickUpBackpack(containerId)
    if lib.progressBar({
        duration = 2000,
        label = 'Securing Tactical Gear...',
        useWhileDead = false,
        canCancel = true,
        disable = { move = true },
        anim = { dict = 'pickup_object', clip = 'pickup_low' }
    }) then
        TriggerServerEvent('zh-backpacks:server:pickupBackpack', containerId)
    end
end

-- Visual Sync Loop (Inventory -> Clothing -> Capacity)
CreateThread(function()
    local lastHasBackpack = false
    while true do
        local ped = PlayerPedId()
        local hasBackpack = exports.ox_inventory:Search('count', 'tactical_backpack') > 0
        
        if hasBackpack ~= lastHasBackpack then
            lastHasBackpack = hasBackpack
            if hasBackpack then
                -- Apply Bag Component (Slot 5)
                SetPedComponentVariation(ped, 5, 45, 0, 0)
                -- Update capacity via state bag (for Pocket Inventory UI)
                LocalPlayer.state:set('maxSlots', 15, true) -- Increase to 15 slots
                -- Notify server to update ox_inventory max weight
                TriggerServerEvent('zh-backpacks:server:updateCapacity', true)
            else
                -- Remove Bag Component
                SetPedComponentVariation(ped, 5, 0, 0, 0)
                -- Reset capacity
                LocalPlayer.state:set('maxSlots', 5, true) -- Reset to 5 slots
                -- Notify server to reset max weight
                TriggerServerEvent('zh-backpacks:server:updateCapacity', false)
            end
        end
        Wait(2000)
    end
end)

