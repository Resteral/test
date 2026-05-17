local qbx = exports.qbx_core
local thermalActive = false

-- THREMAL OPTICS LOGIC
exports('use_thermal_goggles', function(data, slot)
    thermalActive = not thermalActive
    SetSeethrough(thermalActive)
    if thermalActive then
        lib.notify({ title = 'Thermal Linked', description = 'Biometric signatures highlighted.', type = 'success' })
        -- HUD overlay could be added here
    else
        lib.notify({ title = 'Thermal Disconnected', description = 'Standard vision restored.', type = 'inform' })
    end
end)

-- BIO-STIM LOGIC
exports('use_bio_stim', function(data, slot)
    if lib.progressBar({
        duration = 3000,
        label = 'Administering Stim...',
        useWhileDead = false,
        canCancel = true,
        anim = { dict = 'mp_suicide', clip = 'pill' }
    }) then
        local ped = PlayerPedId()
        SetEntityHealth(ped, GetEntityHealth(ped) + 50)
        RestorePlayerStamina(PlayerId(), 1.0)
        TriggerServerEvent('zh-oasis:server:awardBioXP')
        lib.notify({ title = 'Adrenaline Peak', description = 'Biological systems operating at 120%.', type = 'success' })
        
        -- Temporary Speed Boost (Visual)
        AnimpostfxPlay("MinigameTransitionIn", 0, true)
        Wait(10000)
        AnimpostfxStop("MinigameTransitionIn")
    end
end)

-- SIGNAL JAMMER LOGIC
exports('use_signal_jammer', function(data, slot)
    if lib.progressBar({
        duration = 5000,
        label = 'Deploying Scrambler...',
        useWhileDead = false,
        canCancel = true,
        anim = { dict = 'anim@amb@business@meth@meth_monitoring_cooking@monitoring@', clip = 'look_around_01_monitor' }
    }) then
        TriggerServerEvent('zh-oasis:server:activateJammer')
        lib.notify({ title = 'Signal Deadzone', description = 'Local communications disrupted for 60 seconds.', type = 'warning' })
    end
end)

-- ENVIRONMENTAL INTERACTION: Lootable Terminals
local TerminalLocations = {
    { coords = vec3(2732.1, 1515.6, 31.2), label = 'HUMANE_LABS_NODE' },
    { coords = vec3(706.3, -961.5, 30.4), label = 'FIB_SERVER_LINK' },
    { coords = vec3(-1581.3, -561.4, 116.3), label = 'WEAZEL_BROADCAST_HUB' }
}

CreateThread(function()
    for _, node in ipairs(TerminalLocations) do
        exports.ox_target:addBoxZone({
            coords = node.coords,
            size = vec3(1, 1, 2),
            rotation = 0,
            options = {
                {
                    name = 'hack_terminal',
                    icon = 'fas fa-laptop-code',
                    label = 'Extract Data Manifest',
                    onSelect = function()
                        AttemptDataExtraction(node.label)
                    end,
                    items = 'fob_hacker'
                }
            }
        })
    end
end)

function AttemptDataExtraction(nodeLabel)
    if lib.skillCheck({'easy', 'medium', 'hard'}, {'w', 'a', 's', 'd'}) then
        if lib.progressBar({
            duration = 10000,
            label = 'Downloading Encrypted Data...',
            useWhileDead = false,
            canCancel = true
        }) then
            TriggerServerEvent('zh-oasis:server:giveLoot', 'encrypted_data_drive', 1)
            lib.notify({ title = 'Data Breach Successful', description = 'Acquired ' .. nodeLabel .. ' telemetry.', type = 'success' })
        end
    else
        lib.notify({ title = 'Encryption Hardened', description = 'Security measures blocked extraction.', type = 'error' })
        -- Chance for police alert
        if math.random(100) > 50 then
            TriggerServerEvent('zh-police:server:silentAlarm', GetEntityCoords(PlayerPedId()))
        end
    end
end

-- PHARMACEUTICAL LOGIC
exports('use_aspirin', function(data, slot)
    if lib.progressBar({
        duration = 2000,
        label = 'Taking Aspirin...',
        anim = { dict = 'mp_suicide', clip = 'pill' }
    }) then
        local ped = PlayerPedId()
        SetEntityHealth(ped, GetEntityHealth(ped) + 10)
        lib.notify({ title = 'Pain Relieved', description = 'Mild stabilization complete.', type = 'success' })
    end
end)

exports('use_painkillers', function(data, slot)
    if lib.progressBar({
        duration = 3000,
        label = 'Taking Painkillers...',
        anim = { dict = 'mp_suicide', clip = 'pill' }
    }) then
        local ped = PlayerPedId()
        SetEntityHealth(ped, GetEntityHealth(ped) + 25)
        lib.notify({ title = 'Analgesics Active', description = 'Nervous system stabilized.', type = 'success' })
    end
end)

exports('use_firstaid_kit', function(data, slot)
    if lib.progressBar({
        duration = 8000,
        label = 'Applying First Aid...',
        useWhileDead = false,
        canCancel = true,
        anim = { dict = 'anim@amb@business@meth@meth_monitoring_cooking@monitoring@', clip = 'look_around_01_monitor' }
    }) then
        local ped = PlayerPedId()
        SetEntityHealth(ped, 200)
        lib.notify({ title = 'Medical Recovery', description = 'Full biological integrity restored.', type = 'success' })
    end
end)

exports('use_stim_pill', function(data, slot)
    local ped = PlayerPedId()
    local currentHealth = GetEntityHealth(ped)
    local newHealth = math.min(200, currentHealth + 70) -- +70 HP (Instant 70%)
    
    SetEntityHealth(ped, newHealth)
    
    -- Visual & Audio Feedback
    AnimpostfxPlay("MinigameTransitionIn", 0, false)
    PlaySoundFrontend(-1, "On_Call_Player_Join", "DLC_HEISTS_GENERAL_FRONTEND_SOUNDS", 1)
    
    lib.notify({ 
        title = 'ADRENALINE_STIM', 
        description = 'Instant biological patch applied. Health manifest increased.', 
        type = 'success' 
    })
end)

exports('useArmorKit', function(data)
    local ped = PlayerPedId()
    local currentArmor = GetPedArmour(ped)
    
    if currentArmor >= 100 then
        lib.notify({ title = 'Armor Integrity Nominal', description = 'Ballistic plates do not require maintenance.', type = 'inform' })
        return
    end

    if lib.progressBar({
        duration = 8000,
        label = 'Repairing ballistic plates...',
        useWhileDead = false,
        canCancel = true,
        anim = { dict = 'anim@amb@business@meth@meth_smash_weight_check@', clip = 'smash_01' }
    }) then
        SetPedArmour(ped, math.min(100, currentArmor + 50))
        lib.notify({ title = 'Plates Patched', description = 'Armor manifest increased by 50%.', type = 'success' })
    end
end)

-- 5. Pneumatic Grapple Gun Logic
exports('useGrappleGun', function(data)
    local ped = PlayerPedId()
    local startCoords = GetEntityCoords(ped)
    
    -- Raycast to find target
    local dest = GetOffsetFromEntityInWorldCoords(ped, 0.0, 30.0, 5.0)
    local rayHandle = StartShapeTestRay(startCoords.x, startCoords.y, startCoords.z, dest.x, dest.y, dest.z, 1, ped, 0)
    local _, hit, endCoords, surfaceNormal, entityHit = GetShapeTestResult(rayHandle)
    
    if hit then
        local dist = #(startCoords - endCoords)
        if dist < 3.0 then return end -- Too close
        
        lib.notify({ title = 'Cable Anchored', description = 'Neural winch engaging...', type = 'success' })
        
        -- Pull Player
        local duration = math.floor(dist * 50)
        CreateThread(function()
            local p = 0.0
            while p < 1.0 do
                p = p + (1.0 / (duration / 10))
                local target = Lerp(startCoords, endCoords, p)
                SetEntityCoords(ped, target.x, target.y, target.z, false, false, false, true)
                Wait(10)
            end
            lib.notify({ title = 'Traversal Complete', description = 'Winch retracted.', type = 'inform' })
        end)
    else
        lib.notify({ title = 'Anchor Failed', description = 'No viable substrate detected.', type = 'error' })
    end
end)

-- 6. Trauma Kit Logic
exports('useTraumaKit', function(data)
    local ped = PlayerPedId()
    
    -- Visual: Blur transition
    AnimpostfxPlay('FocusIn', 0, true)
    PlaySoundFrontend(-1, "Heartbeat_Loop", "DLC_HALLOWEEN_FV_SOUNDS", true)

    if lib.progressBar({
        duration = 15000,
        label = 'Administering advanced trauma manifest...',
        useWhileDead = false,
        canCancel = true,
        disable = { move = true, combat = true },
        anim = { dict = 'anim@amb@business@meth@meth_smash_weight_check@', clip = 'smash_01' }
    }) then
        SetEntityHealth(ped, GetEntityMaxHealth(ped))
        SetPedArmour(ped, 100)
        exports['zh-oasis-core']:ClearStress()
        lib.notify({ title = 'Biometrics Restored', description = 'Vitals at 100%. Neural link stabilized.', type = 'success' })
    end
    AnimpostfxStop('FocusIn')
    StopSound(-1)
end)

-- 7. EMP Disruptor Logic
exports('useEMPGrenade', function(data)
    local ped = PlayerPedId()
    local coords = GetEntityCoords(ped)
    
    lib.notify({ title = 'EMP_CHARGING', description = 'Generating localized pulse...', type = 'warning' })
    
    Wait(2000)
    
    local vehicles = lib.getNearbyVehicles(coords, 25.0)
    for _, v in ipairs(vehicles) do
        SetVehicleEngineOn(v.vehicle, false, true, true)
        SetVehicleUndriveable(v.vehicle, true)
        
        CreateThread(function()
            Wait(30000) -- 30 Seconds disable
            SetVehicleUndriveable(v.vehicle, false)
        end)
    end
    
    lib.notify({ title = 'PULSE_DEPLOEYED', description = 'Electronic systems in 25m radius disrupted.', type = 'error' })
end)

-- 8. Encrypted Laptop Logic
exports('useLaptop', function(data)
    local ped = PlayerPedId()
    TaskStartScenarioInPlace(ped, 'WORLD_HUMAN_STAND_MOBILE', 0, true)
    
    lib.notify({ title = 'TERMINAL_LINK', description = 'Connecting to city surveillance grid...', type = 'inform' })
    
    -- Open Drone or Hacking Menu
    Wait(2000)
    lib.showContext('oasis_laptop_menu')
end)

lib.registerContext({
    id = 'oasis_laptop_menu',
    title = 'OASIS TACTICAL TERMINAL',
    options = {
        {
            title = 'Surveillance Drone Hub',
            description = 'Monitor active drone telemetry.',
            icon = 'fas fa-satellite-dish',
            onSelect = function()
                TriggerEvent('zh-drones:client:openMenu')
            end
        },
        {
            title = 'Network Intrusion Toolset',
            description = 'Remote decryption of city hardware.',
            icon = 'fas fa-user-secret',
            onSelect = function()
                lib.notify({ title = 'Under Development', description = 'Remote intrusion module requires Neural Link 2.0', type = 'error' })
            end
        }
    }
})

function Lerp(a, b, t)
    return a + (b - a) * t
end

-- NIGHT VISION LOGIC
local nvActive = false
exports('useNightVision', function(data, slot)
    nvActive = not nvActive
    SetNightvision(nvActive)
    if nvActive then
        lib.notify({ title = 'Night Vision Active', description = 'Low-light amplification engaged.', type = 'success' })
    else
        lib.notify({ title = 'Night Vision Inactive', description = 'Standard vision restored.', type = 'inform' })
    end
end)

-- GPS TRACKER LOGIC
exports('useGPSTracker', function(data, slot)
    local ped = PlayerPedId()
    local vehicle = lib.getClosestVehicle(GetEntityCoords(ped), 3.0, false)
    if vehicle then
        if lib.progressBar({
            duration = 5000,
            label = 'Attaching Tracker...',
            useWhileDead = false,
            canCancel = true,
            anim = { dict = 'anim@amb@business@weed@weed_inspecting_lo_med_hi@', clip = 'weed_stand_check_low_01_inspector' }
        }) then
            local plate = GetVehicleNumberPlateText(vehicle)
            TriggerServerEvent('zh-oasis:server:attachTracker', plate)
            lib.notify({ title = 'Tracker Attached', description = 'Signal linked to satellite array.', type = 'success' })
        end
    else
        lib.notify({ title = 'No Target', description = 'No vehicle in range.', type = 'error' })
    end
end)

-- DIGITAL SCALE LOGIC
exports('useDigitalScale', function(data, slot)
    lib.registerContext({
        id = 'digital_scale_menu',
        title = 'Digital Scale (Drug Prep)',
        options = {
            {
                title = 'Bag Weed (1oz)',
                description = 'Requires: 1x Weed Brick, 10x Baggies',
                icon = 'fas fa-cannabis',
                onSelect = function()
                    TriggerServerEvent('zh-oasis:server:packageDrugs', 'weed')
                end
            },
            {
                title = 'Bag Cocaine',
                description = 'Requires: 1x Coke Brick, 10x Baggies',
                icon = 'fas fa-snowflake',
                onSelect = function()
                    TriggerServerEvent('zh-oasis:server:packageDrugs', 'coke')
                end
            }
        }
    })
    lib.showContext('digital_scale_menu')
end)

-- LOCKPICK / HACKING FALLBACKS
exports('useElectronicLockpick', function(data, slot)
    lib.notify({ title = 'Electronic Bypass', description = 'Used to bypass standard digital security.', type = 'inform' })
end)

exports('useAdvancedLockpick', function(data, slot)
    lib.notify({ title = 'Mechanical Bypass', description = 'Used to bypass heavy mechanical tumblers.', type = 'inform' })
end)

