local houses = {
    { id = 'mirror_park_1', door = vector3(711.6, -825.8, 24.7), interior = vector3(265.9, -1007.4, -101.0) },
    { id = 'vinewood_1', door = vector3(15.7, 532.8, 175.7), interior = vector3(346.5, -1013.2, -99.2) },
    { id = 'sandy_1', door = vector3(1966.8, 3816.5, 33.4), interior = vector3(-1150.3, -1520.6, 10.6) }
}

local currentHouse = nil

CreateThread(function()
    for _, house in ipairs(houses) do
        exports.ox_target:addBoxZone({
            coords = house.door,
            size = vec3(1.0, 1.0, 2.0),
            rotation = 0,
            options = {
                {
                    name = 'rob_house_' .. house.id,
                    icon = 'fas fa-door-open',
                    label = 'Break Into House',
                    items = 'lockpick',
                    onSelect = function()
                        AttemptHouseRobbery(house)
                    end
                }
            }
        })
    end
end)

function AttemptHouseRobbery(house)
    -- Minigame: Lockpick
    local success = lib.skillCheck({'easy', 'medium'}, {'1', '2', '3', '4'})
    
    if success then
        currentHouse = house
        DoScreenFadeOut(500)
        Wait(600)
        
        SetEntityCoords(PlayerPedId(), house.interior.x, house.interior.y, house.interior.z)
        lib.notify({ title = 'House Robbery', description = 'You are inside. Search for valuables quickly!', type = 'inform' })
        
        -- Spawn Search Targets inside
        SpawnHouseLoot(house.interior)
        
        DoScreenFadeIn(500)
        
        -- Add Exit target
        exports.ox_target:addBoxZone({
            coords = house.interior,
            size = vec3(2.0, 2.0, 2.0),
            rotation = 0,
            options = {
                {
                    name = 'exit_house',
                    icon = 'fas fa-door-closed',
                    label = 'Leave House',
                    onSelect = function()
                        ExitHouse()
                    end
                }
            }
        })
    else
        lib.notify({ title = 'Failed', description = 'The lock is too tough!', type = 'error' })
    end
end

function SpawnHouseLoot(center)
    local lootPoints = {
        { offset = vec3(2.0, 2.0, 0), label = 'Search Cabinet', icon = 'fas fa-archive' },
        { offset = vec3(-2.0, 1.5, 0), label = 'Search TV Stand', icon = 'fas fa-tv' },
        { offset = vec3(0, -3.0, 0), label = 'Search Bedside Table', icon = 'fas fa-bed' }
    }
    
    for i, pt in ipairs(lootPoints) do
        local pos = center + pt.offset
        exports.ox_target:addBoxZone({
            coords = pos,
            size = vec3(0.5, 0.5, 0.5),
            rotation = 0,
            options = {
                {
                    name = 'search_loot_' .. i,
                    icon = pt.icon,
                    label = pt.label,
                    onSelect = function()
                        SearchLoot(pos)
                    end
                }
            }
        })
    end
end

function SearchLoot(pos)
    if lib.progressBar({
        duration = 5000,
        label = 'Searching...',
        useWhileDead = false,
        canCancel = true,
        disable = { move = true, car = true },
        anim = { dict = 'anim@amb@business@weed@weed_inspecting_lo_med_hi@', clip = 'weed_stand_check_low_bin_01' }
    }) then
        TriggerServerEvent('zh-turfs:server:houseLoot')
        -- Remove target after search
        -- In a real script we would manage target IDs
    end
end

function ExitHouse()
    if not currentHouse then return end
    DoScreenFadeOut(500)
    Wait(600)
    SetEntityCoords(PlayerPedId(), currentHouse.door.x, currentHouse.door.y, currentHouse.door.z)
    currentHouse = nil
    DoScreenFadeIn(500)
end
