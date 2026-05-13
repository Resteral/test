-- Aerial Smuggling
RegisterNetEvent('zh-smuggling:client:startRun', function()
    local interior = GetInteriorFromEntity(cache.ped)
    if interior ~= 0 then return end -- Must be outside

    lib.notify({title = 'Smuggling Mission', description = 'Flight manifest received. Locate the Velum at McKenzie Field.', type = 'inform'})
    -- Mission logic: Spawn plane, set waypoint, etc.
end)

-- Bounty Hunter Tracking
exports.ox_target:addGlobalPlayer({
    {
        label = "Tag Target (Bounty)",
        icon = "fas fa-crosshairs",
        item = "tactical_tracker",
        onSelect = function(data)
            TagTarget(data.entity)
        end
    }
})

function TagTarget(entity)
    if lib.progressBar({
        duration = 5000,
        label = "Applying magnetic tracker...",
        useWhileDead = false,
        canCancel = true,
        anim = { dict = 'anim@amb@clubhouse@tutorial@bkr_tut_ig3@', clip = 'machinery_loop_worker' }
    }) then
        local targetPos = GetEntityCoords(entity)
        SetNewWaypoint(targetPos.x, targetPos.y)
        lib.notify({title = 'Target Tagged', description = 'Global tracking active. Target location pinned to GPS.', type = 'success'})
    end
end

-- Protective Gear Buffs (Passive)
CreateThread(function()
    while true do
        Wait(5000)
        local hasHelmet = false
        local hasPlate = false
        
        if GetResourceState('ox_inventory') == 'started' then
            hasHelmet = exports.ox_inventory:Search('count', 'tactical_helmet') > 0
            hasPlate = exports.ox_inventory:Search('count', 'kevlar_plate') > 0
        end
        
        if hasHelmet then
            SetPedArmour(cache.ped, 100) -- Simple buff for demo
            -- In a real system, use SetPedConfigFlag to reduce headshot dmg
        end
    end
end)
