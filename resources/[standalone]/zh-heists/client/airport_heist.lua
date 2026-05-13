-- ZH Heists: LSIA Terminal Breach (Airport Heist)
local isHeistActive = false

-- Step 1: Breach Hangar Gate
exports.ox_target:addBoxZone({
    coords = vec3(-1255.0, -3395.0, 14.0), -- Hangar 13 Gate
    size = vec3(2, 2, 2),
    rotation = 0,
    options = {
        {
            label = "Breach Hangar Security",
            icon = "fas fa-laptop-code",
            item = "hacking_laptop",
            onSelect = function()
                StartAirportHeist()
            end
        }
    }
})

function StartAirportHeist()
    if isHeistActive then return end
    
    -- Launch Hacker App on Phone
    TriggerEvent('zh-phone:client:startHacking', 'memory', 'hard', function(success)
        if success then
            isHeistActive = true
            exports.qbx_core:Notify("Security Bypassed. Cargo in the Titan is exposed.", "success")
            
            -- Spawn Guards
            TriggerServerEvent('zh-heists:server:spawnAirportGuards')
            
            -- Set Waypoint to Titan
            SetNewWaypoint(-1240.0, -3410.0)
            
            -- Step 2: Extract High-Value Containers
            SetupTitanLoot()
        else
            exports.qbx_core:Notify("Alarm Triggered! Hacking failed.", "error")
            -- Alert Police
        end
    end)
end

function SetupTitanLoot()
    exports.ox_target:addBoxZone({
        coords = vec3(-1240.5, -3415.5, 14.0), -- Inside Titan
        size = vec3(4, 4, 4),
        rotation = 0,
        options = {
            {
                label = "Extract High-Value Cargo",
                icon = "fas fa-briefcase",
                onSelect = function()
                    if lib.progressBar({
                        duration = 15000,
                        label = 'Drilling Cargo Container...',
                        useWhileDead = false,
                        canCancel = true,
                        anim = { dict = 'anim@heists@ornate_bank@hack', clip = 'hack_loop' }
                    }) then
                        -- Trigger Getaway Sequence
                        StartCargoGetaway()
                        isHeistActive = false
                    end
                end
            }
        }
    })
end

function StartCargoGetaway()
    exports.qbx_core:Notify("LOOT SECURED: Get to the runway! The Velum is waiting.", "success")
    
    -- Spawn Getaway Plane (Server side)
    TriggerServerEvent('zh-heists:server:spawnGetawayPlane', vec4(-1130.0, -3250.0, 13.5, 330.0))
    
    -- Set Drop-off Waypoint (Sandy Shores Airfield)
    local dropOff = vec3(1730.0, 3260.0, 41.0)
    SetNewWaypoint(dropOff.x, dropOff.y)
    
    -- Create Drop-off Target
    exports.ox_target:addSphereZone({
        coords = dropOff,
        radius = 10.0,
        options = {
            {
                label = "Deliver Cargo to Contact",
                icon = "fas fa-shuttle-van",
                onSelect = function()
                    local veh = GetVehiclePedIsIn(PlayerPedId(), false)
                    if veh ~= 0 then
                        TriggerServerEvent('zh-heists:server:finishCargoGetaway')
                    else
                        exports.qbx_core:Notify("You need the aircraft to deliver the cargo.", "error")
                    end
                end
            }
        }
    })
end
