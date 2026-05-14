-- ZH Hacker OS: USB Server Bridge

-- Write programs to USB metadata
RegisterNetEvent('zh-hacker:server:writeUSB', function(usbItem, programs)
    local src = source
    exports.ox_inventory:SetMetadata(src, usbItem, { programs = programs })
end)

-- Consume a program from the USB after use
RegisterNetEvent('zh-hacker:server:consumeProgram', function(usbItem, progId)
    local src = source
    local item = exports.ox_inventory:GetItem(src, usbItem, nil, true)
    if not item then return end

    local programs = item.metadata and item.metadata.programs or {}
    for i, p in ipairs(programs) do
        if p == progId then
            table.remove(programs, i)
            break
        end
    end
    exports.ox_inventory:SetMetadata(src, usbItem, { programs = programs })
end)

-- GPS Tracker: plant on vehicle
RegisterNetEvent('zh-hacker:server:plantGPSTracker', function(netId)
    local src = source
    local vehicle = NetworkGetEntityFromNetworkId(netId)
    local vehName = GetDisplayNameFromVehicleModel(GetEntityModel(vehicle))
    TriggerClientEvent('zh-hacker:client:createTrackerBlip', src, netId, vehName)
    TriggerServerEvent('zh-hacker:server:addXP', 75)
    TriggerServerEvent('zh-oasis:server:addXP', 75, 'Vehicle Tracked')
end)

-- ATM Override
RegisterNetEvent('zh-hacker:server:atmOverride', function()
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end
    local amount = math.random(500, 2500)
    player.Functions.AddMoney('cash', amount, "ATM Override Hack")
    exports.qbx_core:Notify(src, string.format("ATM drained: $%d extracted.", amount), "success")
    TriggerServerEvent('zh-hacker:server:addXP', 100)
    TriggerServerEvent('zh-oasis:server:addXP', 100, 'ATM Override')
end)

-- Door Bypass (placeholder — would integrate with specific MLO doors)
RegisterNetEvent('zh-hacker:server:doorBypass', function()
    local src = source
    exports.qbx_core:Notify(src, "Door bypass signal transmitted. Entry window: 30 seconds.", "success")
    TriggerServerEvent('zh-hacker:server:addXP', 150)
    TriggerServerEvent('zh-oasis:server:addXP', 150, 'Door Bypassed')
end)

-- Camera Loop
RegisterNetEvent('zh-hacker:server:camLoop', function()
    local src = source
    exports.qbx_core:Notify(src, "Security feed looped for 60 seconds. Cameras blind.", "success")
    TriggerServerEvent('zh-hacker:server:addXP', 120)
    TriggerServerEvent('zh-oasis:server:addXP', 120, 'Cameras Looped')
end)

-- Radio Ghost
RegisterNetEvent('zh-hacker:server:radioGhost', function()
    local src = source
    exports.qbx_core:Notify(src, "Radio signal ghosted for 5 minutes. Your transmissions are untraceable.", "success")
    TriggerServerEvent('zh-hacker:server:addXP', 100)
    TriggerServerEvent('zh-oasis:server:addXP', 100, 'Radio Ghosted')
end)

-- Vault Crack
RegisterNetEvent('zh-hacker:server:vaultCrack', function()
    local src = source
    exports.qbx_core:Notify(src, "Vault terminal cracked. One security stage bypassed.", "success")
    TriggerServerEvent('zh-hacker:server:addXP', 500)
    TriggerServerEvent('zh-oasis:server:addXP', 500, 'Vault Cracked')
end)

-- MDT Wipe
RegisterNetEvent('zh-hacker:server:mdtWipe', function()
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end
    -- Lower wanted in metadata if tracked
    local wanted = player.PlayerData.metadata['wanted_level'] or 0
    if wanted > 0 then
        player.Functions.SetMetaData('wanted_level', math.max(0, wanted - 1))
        exports.qbx_core:Notify(src, "MDT record wiped. 1 warrant cleared.", "success")
    else
        exports.qbx_core:Notify(src, "No active warrants found in MDT.", "inform")
    end
    TriggerServerEvent('zh-hacker:server:addXP', 300)
    TriggerServerEvent('zh-oasis:server:addXP', 300, 'MDT Wiped')
end)

-- GPS Jammer Logic
RegisterNetEvent('zh-hacker:server:gpsJam', function(netId)
    local src = source
    local vehicle = NetworkGetEntityFromNetworkId(netId)
    if not vehicle then return end

    -- Remove all blips for this entity (on all clients)
    TriggerClientEvent('zh-hacker:client:removeTrackerBlips', -1, netId)
    
    exports.qbx_core:Notify(src, "GPS Jammer active. Scrambling tracking signals...", "success")
    TriggerServerEvent('zh-hacker:server:addXP', 200)
    TriggerServerEvent('zh-oasis:server:addXP', 200, 'Signal Jammed')
end)

-- Heist Exploits
RegisterNetEvent('zh-hacker:server:heistExploit', function(type)
    local src = source
    local labels = { fleeca = "Fleeca Branch", pacific = "Pacific Core", vault = "Global Vault" }
    local xp = { fleeca = 1000, pacific = 2500, vault = 5000 }

    exports.qbx_core:Notify(src, string.format("Exploit injected: %s protocol compromised.", labels[type]), "success")
    TriggerServerEvent('zh-hacker:server:addXP', math.floor(xp[type] / 2))
    TriggerServerEvent('zh-oasis:server:addXP', xp[type], 'Heist System Compromised')
    
    -- In a full heist script, we would trigger the 'start' of a hack here
    -- TriggerEvent('zh-heists:server:unlockDoor', type)
end)

-- Ghost Mode Logic
RegisterNetEvent('zh-hacker:server:ghostMode', function(active)
    local src = source
    Player(src).state.isGhosted = active
    
    if active then
        exports.qbx_core:Notify(src, "Ghost Signal active. You are now invisible to radar.", "success")
        TriggerServerEvent('zh-hacker:server:addXP', 150)
        TriggerServerEvent('zh-oasis:server:addXP', 150, 'Ghost Mode Activated')
        
        -- Auto-disable after 5 minutes
        SetTimeout(300000, function()
            Player(src).state.isGhosted = false
            exports.qbx_core:Notify(src, "Ghost Signal depleted. Your position is now visible.", "inform")
        end)
    end
end)

-- Syndicate Police Scanner
RegisterNetEvent('zh-menus:server:usePoliceScanner', function()
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player or player.PlayerData.gang.name == 'none' then return end

    exports.qbx_core:Notify(src, "Police frequency intercepted. Syncing blips to your GPS...", "success")
    
    -- Get all police players
    local policeData = {}
    local players = exports.qbx_core:GetPlayers()
    for _, targetSrc in ipairs(players) do
        local target = exports.qbx_core:GetPlayer(targetSrc)
        if target and target.PlayerData.job.type == 'leo' then
            table.insert(policeData, {
                src = targetSrc,
                coords = GetEntityCoords(GetPlayerPed(targetSrc))
            })
        end
    end

    TriggerClientEvent('zh-menus:client:syncPoliceBlips', src, policeData)
    TriggerServerEvent('zh-hacker:server:addXP', 250)
    TriggerServerEvent('zh-oasis:server:addXP', 250, 'Police Network Breached')
end)

