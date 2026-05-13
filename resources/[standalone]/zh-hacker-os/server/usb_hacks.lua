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
    TriggerServerEvent('zh-oasis:server:addXP', 100, 'ATM Override')
end)

-- Door Bypass (placeholder — would integrate with specific MLO doors)
RegisterNetEvent('zh-hacker:server:doorBypass', function()
    local src = source
    exports.qbx_core:Notify(src, "Door bypass signal transmitted. Entry window: 30 seconds.", "success")
    TriggerServerEvent('zh-oasis:server:addXP', 150, 'Door Bypassed')
end)

-- Camera Loop
RegisterNetEvent('zh-hacker:server:camLoop', function()
    local src = source
    exports.qbx_core:Notify(src, "Security feed looped for 60 seconds. Cameras blind.", "success")
    TriggerServerEvent('zh-oasis:server:addXP', 120, 'Cameras Looped')
end)

-- Radio Ghost
RegisterNetEvent('zh-hacker:server:radioGhost', function()
    local src = source
    exports.qbx_core:Notify(src, "Radio signal ghosted for 5 minutes. Your transmissions are untraceable.", "success")
    TriggerServerEvent('zh-oasis:server:addXP', 100, 'Radio Ghosted')
end)

-- Vault Crack
RegisterNetEvent('zh-hacker:server:vaultCrack', function()
    local src = source
    exports.qbx_core:Notify(src, "Vault terminal cracked. One security stage bypassed.", "success")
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
    TriggerServerEvent('zh-oasis:server:addXP', 300, 'MDT Wiped')
end)
