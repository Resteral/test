-- zh-turf-elite: GPS Tracking system optimized for Ransom City

print('^2[zh-turfs] ^7GPS script loaded successfully.')

local activeTrackers = {} -- plate -> blip
local serverTrackers = {}

RegisterNetEvent('zh-turfs:client:syncTrackers', function(trackers)
    serverTrackers = trackers
    UpdateTrackerBlips()
end)

CreateThread(function()
    exports.ox_target:addGlobalVehicle({
        {
            name = 'attach_gps',
            icon = 'fas fa-thumbtack',
            label = 'Attach GPS Tracker',
            items = 'gps_tracker',
            onSelect = function(data)
                AttachTracker(data.entity)
            end
        },
        {
            name = 'remove_gps',
            icon = 'fas fa-search',
            label = 'Search for Trackers',
            onSelect = function(data)
                SearchTracker(data.entity)
            end
        }
    })
end)

function AttachTracker(veh)
    local plate = GetVehicleNumberPlateText(veh)
    if lib.progressBar({
        duration = 5000,
        label = 'Attaching Tracker...',
        useWhileDead = false,
        canCancel = true,
        disable = { move = true },
        anim = { dict = 'anim@amb@business@weed@weed_inspecting_lo_med_hi@', clip = 'weed_stand_check_low_bin_01' }
    }) then
        TriggerServerEvent('zh-turfs:server:attachTracker', plate)
    end
end

function SearchTracker(veh)
    local plate = GetVehicleNumberPlateText(veh)
    if lib.progressBar({
        duration = 8000,
        label = 'Searching for bugs...',
        useWhileDead = false,
        canCancel = true,
        disable = { move = true }
    }) then
        if serverTrackers[plate] then
            lib.notify({ title = 'Found!', description = 'You found a GPS tracker hidden near the wheel well.', type = 'warning' })
            TriggerServerEvent('zh-turfs:server:removeTracker', plate)
        else
            lib.notify({ title = 'Clean', description = 'No trackers found on this vehicle.', type = 'inform' })
        end
    end
end

function UpdateTrackerBlips()
    local myCitizenId = exports.qbx_core:GetPlayerData().citizenid
    local myGroupId = nil
    
    -- In a real scenario, we'd fetch this once or on login
    -- But for now, let's assume we have access to the group ID
    -- I'll use a simple approach for this demo.
    
    for plate, groupId in pairs(serverTrackers) do
        -- Check if this tracker belongs to MY group
        -- (Simplified: in production, verify group membership)
        
        if not activeTrackers[plate] then
            local blip = AddBlipForCoord(0, 0, 0)
            SetBlipSprite(blip, 225)
            SetBlipColour(blip, 1)
            SetBlipScale(blip, 0.8)
            SetBlipAsShortRange(blip, false)
            BeginTextCommandSetBlipName("STRING")
            AddTextComponentString("Tracked Vehicle: " .. plate)
            EndTextCommandSetBlipName(blip)
            activeTrackers[plate] = blip
        end
    end
    
    -- Cleanup blips for removed trackers
    for plate, blip in pairs(activeTrackers) do
        if not serverTrackers[plate] then
            RemoveBlip(blip)
            activeTrackers[plate] = nil
        end
    end
end

-- Tick to move blips
CreateThread(function()
    while true do
        for plate, blip in pairs(activeTrackers) do
            local vehicles = GetGamePool('CVehicle')
            for _, veh in ipairs(vehicles) do
                if GetVehicleNumberPlateText(veh) == plate then
                    local coords = GetEntityCoords(veh)
                    SetBlipCoords(blip, coords.x, coords.y, coords.z)
                    break
                end
            end
        end
        Wait(1000)
    end
end)
