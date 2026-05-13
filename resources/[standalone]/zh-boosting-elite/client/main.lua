-- ZH Boosting Elite: High-Tier Vehicle Extraction
local currentBoost = nil
local boostBlip = nil

-- Tiered Vehicle Configuration
local boostVehicles = {
    ['D'] = { models = {'panto', 'blista', 'asbo'}, label = "Tier D: Urban Compacts", speed = 1.0, handling = 1.0 },
    ['C'] = { models = {'dominator', 'gauntlet', 'sabregt'}, label = "Tier C: Muscle Class", speed = 1.2, handling = 1.0 },
    ['B'] = { models = {'coquette', 'banshee', 'comet2'}, label = "Tier B: Sport Class", speed = 1.4, handling = 1.2 },
    ['A'] = { models = {'zentorno', 'entityxf', 't20'}, label = "Tier A: Super Class", speed = 1.8, handling = 1.5 },
    ['S'] = { models = {'pariah', 'italirsx', 'krieger'}, label = "Tier S: Nexus Elite", speed = 2.2, handling = 2.0 }
}

-- Open Boosting App (via Command for now)
RegisterCommand('boost', function()
    local options = {}
    
    for tier, data in pairs(boostVehicles) do
        table.insert(options, {
            title = data.label,
            description = 'Request a ' .. tier .. ' Class contract.',
            onSelect = function()
                StartBoostContract(tier)
            end
        })
    end

    lib.registerContext({
        id = 'boosting_app',
        title = 'NEXUS // BOOSTING',
        options = options
    })

    lib.showContext('boosting_app')
end)

function StartBoostContract(tier)
    if currentBoost then
        exports.qbx_core:Notify("You already have an active contract.", "error")
        return
    end

    local data = boostVehicles[tier]
    local model = data.models[math.random(#data.models)]
    
    -- Random Spawn Location (e.g. Mirror Park, Rockford Hills, etc)
    local spawnCoords = vec3(-710.0, -153.0, 37.0) -- Placeholder
    
    exports.qbx_core:Notify("Boost Accepted: Locate the " .. model:upper() .. " in Rockford Hills.", "success")
    
    -- Send Phone Update
    TriggerEvent('zh-nexus:client:updateQuest', "NEW BOOST: Tier " .. tier .. " " .. model .. ". Tracker is active. Move fast.")

    -- Spawn Vehicle (Server Side event recommended, but doing client for demo)
    TriggerServerEvent('zh-boosting:server:spawnBoostVehicle', model, spawnCoords, tier)
end

RegisterNetEvent('zh-boosting:client:setBoostData', function(netId, tier)
    currentBoost = {
        vehNet = netId,
        tier = tier,
        trackerDisabled = false
    }
    
    local veh = NetToVeh(netId)
    boostBlip = AddBlipForEntity(veh)
    SetBlipSprite(boostBlip, 225)
    SetBlipColour(boostBlip, 1)
    
    -- Apply Tiered Handling/Speed Buffs
    ApplyVehicleBuffs(veh, tier)
end)

function ApplyVehicleBuffs(veh, tier)
    local data = boostVehicles[tier]
    if not data then return end
    
    -- Adjust Handling and Top Speed for Elite Tiers
    SetVehicleHandlingFloat(veh, "CHandlingData", "fInitialDriveMaxFlatVel", 160.0 * data.speed)
    SetVehicleHandlingFloat(veh, "CHandlingData", "fSteeringLock", 45.0 * data.handling)
    SetVehicleEnginePowerMultiplier(veh, 1.0 * data.speed)
end

-- Disable Tracker Minigame
CreateThread(function()
    while true do
        local ped = PlayerPedId()
        local veh = GetVehiclePedIsIn(ped, false)
        
        if currentBoost and veh ~= 0 and VehToNet(veh) == currentBoost.vehNet then
            if not currentBoost.trackerDisabled then
                exports.qbx_core:Notify("TRACKER ACTIVE: POLICE ARE PINPOINTING YOUR LOCATION", "error")
                Wait(5000)
                
                -- Hacking Minigame
                if lib.skillCheck({'medium', 'hard'}, {'w', 'a', 's', 'd'}) then
                    currentBoost.trackerDisabled = true
                    RemoveBlip(boostBlip)
                    exports.qbx_core:Notify("TRACKER DISABLED: SIGNAL LOST", "success")
                    TriggerEvent('zh-nexus:client:updateQuest', "Tracker offline. Deliver the asset to the Terminal Scrapyard.")
                end
            end
        end
        Wait(5000)
    end
end)
