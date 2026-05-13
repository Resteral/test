local isSearching = false

-- Function to search a drop
local function searchDrop(entity)
    if isSearching then return end
    
    local coords = GetEntityCoords(entity)
    -- Find the nearest drop data from ox_inventory
    local drops = exports.ox_inventory:getNearbyDrops()
    local nearestDrop = nil
    local minDist = 2.0

    for _, drop in pairs(drops) do
        local dist = #(coords - drop.coords)
        if dist < minDist then
            nearestDrop = drop
            minDist = dist
        end
    end

    if not nearestDrop then
        lib.notify({ type = 'error', description = 'Nothing found here...' })
        return
    end

    isSearching = true
    
    -- Animation and Progress Bar
    lib.progressBar({
        duration = 3000,
        label = 'Searching through ' .. (nearestDrop.label or 'bag') .. '...',
        useWhileDead = false,
        canCancel = true,
        disable = {
            car = true,
            move = true
        },
        anim = {
            dict = 'anim@amb@business@weed@weed_inspecting_lo_med_hi@',
            clip = 'weed_stand_checkitem_lookat_hi_npc'
        },
    })

    isSearching = false

    -- Open the inventory
    exports.ox_inventory:openInventory('secondary', { id = nearestDrop.id })
end

-- Add target options for common drop props
-- These models are often used for drops in ox_inventory
local dropModels = {
    `prop_med_bag_01b`,
    `prop_paper_bag_01`,
    `prop_cs_package_01`,
    `prop_ld_health_pack`
}

exports.ox_target:addModel(dropModels, {
    {
        name = 'zh_inventory_search',
        icon = 'fa-solid fa-magnifying-glass',
        label = 'Search Bag/Box',
        onSelect = function(data)
            searchDrop(data.entity)
        end,
        distance = 2.0
    },
    {
        name = 'zh_inventory_pickup',
        icon = 'fa-solid fa-hand',
        label = 'Pick Up Everything',
        onSelect = function(data)
            searchDrop(data.entity)
        end,
        distance = 2.0
    }
})

-- ============================================================================
-- GYM / WORKOUT SYSTEM
-- ============================================================================

local gymEquipment = {
    `prop_muscle_bench_01`,
    `prop_muscle_bench_02`,
    `prop_weight_bench_01`,
    `prop_weight_rack_01`
}

local function startWorkout(entity)
    if isSearching then return end
    
    isSearching = true -- reuse the lock variable
    
    local success = lib.progressBar({
        duration = 10000, -- 10 seconds per set
        label = 'Working out...',
        useWhileDead = false,
        canCancel = true,
        disable = {
            move = true,
            combat = true,
        },
        anim = {
            dict = 'amb@world_human_muscle_free_weights@male@barbell@base',
            clip = 'base'
        },
    })

    if success then
        TriggerServerEvent('zh-inventory-rules:server:workout')
    else
        lib.notify({ type = 'inform', description = 'Workout interrupted.' })
    end

    isSearching = false
end

exports.ox_target:addModel(gymEquipment, {
    {
        name = 'zh_gym_workout',
        icon = 'fa-solid fa-dumbbell',
        label = 'Workout (Increase Strength)',
        onSelect = function(data)
            startWorkout(data.entity)
        end,
        distance = 1.5
    }
})

-- Optional: Block the default 'E' or 'K' interaction if possible
-- ox_inventory handles this internally, so it might still show "Press E"
-- We can try to suppress the help text if we can find the right notification ID
