local qbx = exports.qbx_core

-- In-memory storage for demonstration (should be moved to DB)
local WarehouseData = {} 
-- Format: { [whId] = { owner = cid, type = 'individual'/'group', group = groupName } }

RegisterNetEvent('zh-oasis:server:buyWarehouse', function(whId, price, ownType)
    local src = source
    local player = qbx:GetPlayer(src)
    if not player then return end

    if WarehouseData[whId] then
        TriggerClientEvent('ox_lib:notify', src, { title = 'Unavailable', description = 'This warehouse is already owned.', type = 'error' })
        return
    end

    -- Check money (Assume they have bank or cash)
    local cash = exports.ox_inventory:Search(src, 'count', 'money')
    if cash >= price then
        exports.ox_inventory:RemoveItem(src, 'money', price)
        
        local groupName = nil
        -- Assuming group logic is integrated into player metadata or QBCore gang
        if ownType == 'group' then
            groupName = player.PlayerData.gang.name
        end

        WarehouseData[whId] = {
            owner = player.PlayerData.citizenid,
            type = ownType,
            group = groupName
        }

        TriggerClientEvent('ox_lib:notify', src, { title = 'Property Acquired', description = 'You purchased the warehouse for $'..price, type = 'success' })
    else
        TriggerClientEvent('ox_lib:notify', src, { title = 'Insufficient Funds', description = 'You need $'..price..' cash.', type = 'error' })
    end
end)

RegisterNetEvent('zh-oasis:server:enterWarehouse', function(whId)
    local src = source
    local player = qbx:GetPlayer(src)
    if not player then return end

    local wh = WarehouseData[whId]
    if not wh then
        TriggerClientEvent('ox_lib:notify', src, { title = 'Locked', description = 'This warehouse is locked or unowned.', type = 'error' })
        return
    end

    local canEnter = false
    if wh.type == 'individual' and wh.owner == player.PlayerData.citizenid then
        canEnter = true
    elseif wh.type == 'group' and player.PlayerData.gang.name == wh.group then
        canEnter = true
    end

    if canEnter then
        -- Set routing bucket to isolate players
        -- We generate a bucket ID from the warehouse string (e.g. hash it)
        local bucketId = joaat(whId)
        SetPlayerRoutingBucket(src, bucketId)
        TriggerClientEvent('zh-oasis:client:teleportToWarehouse', src, whId, false)
    else
        TriggerClientEvent('ox_lib:notify', src, { title = 'Access Denied', description = 'Your biometric/key signature was rejected.', type = 'error' })
    end
end)

RegisterNetEvent('zh-oasis:server:breachWarehouse', function(whId)
    local src = source
    local wh = WarehouseData[whId]
    
    if not wh then
        TriggerClientEvent('ox_lib:notify', src, { title = 'Empty Shell', description = 'This warehouse is unowned.', type = 'error' })
        return
    end

    -- Trigger CCTV if not sabotaged
    if not wh.cctv_sabotaged or os.time() > wh.cctv_sabotaged then
        TriggerEvent('zh-oasis:server:alertCCTV', whId, "Intrusion Attempt Detected.")
    end

    -- Find the right USB
    local items = exports.ox_inventory:GetInventoryItems(src)
    local usedUsbSlot = nil
    local usbPayload = nil
    
    for slot, item in pairs(items) do
        if item.name:match('usb_tier') and item.metadata and item.metadata.is_programmed and item.metadata.payloads then
            usedUsbSlot = slot
            usbPayloads = item.metadata.payloads
            usbItemName = item.name
            break
        end
    end

    if not usedUsbSlot then
        TriggerClientEvent('ox_lib:notify', src, { title = 'No Exploit Found', description = 'You need a Programmed USB.', type = 'error' })
        return
    end
    
    -- Check if ANY of the payloads match the warehouse vulnerability
    local vuln = wh.vulnerability or 'alpha'
    local success = false
    
    for _, payload in ipairs(usbPayloads) do
        if payload == vuln then success = true; break end
    end
    
    if success then
        -- Exploit successful
        exports.ox_inventory:RemoveItem(src, usbItemName, 1, nil, usedUsbSlot)
        local bucketId = joaat(whId)
        SetPlayerRoutingBucket(src, bucketId)
        TriggerClientEvent('ox_lib:notify', src, { title = 'Exploit Successful', description = 'Lock bypassed. Entering instance.', type = 'success'})
        TriggerClientEvent('zh-oasis:client:teleportToWarehouse', src, whId, false)
    else
        -- Exploit blocked
        exports.ox_inventory:RemoveItem(src, usbItemName, 1, nil, usedUsbSlot)
        TriggerClientEvent('ox_lib:notify', src, { title = 'Exploit Deflected', description = 'The firewall blocked your specific payload. USB burnt.', type = 'error'})
        TriggerEvent('zh-oasis:server:alertCCTV', whId, "Firewall blocked a malicious intrusion attempt.")
    end
end)

lib.callback.register('zh-oasis:server:isWarehouseOwner', function(source, whId)
    local src = source
    local ply = qbx:GetPlayer(src)
    if not ply then return false end
    
    local wh = WarehouseData[whId]
    if not wh then return false end
    
    if wh.type == 'individual' and wh.owner == ply.PlayerData.citizenid then return true end
    if wh.type == 'group' and wh.group == ply.PlayerData.gang.name then return true end
    
    return false
end)

RegisterNetEvent('zh-oasis:server:setWarehouseSecurity', function(whId, vuln)
    local src = source
    local wh = WarehouseData[whId]
    if not wh then return end
    
    wh.vulnerability = vuln
    TriggerClientEvent('ox_lib:notify', src, { title = 'Firewall Updated', description = 'Your lock is now strictly vulnerable to the ' .. string.upper(vuln) .. ' exploit.', type = 'success' })
end)

RegisterNetEvent('zh-oasis:server:sabotageCCTV', function(whId)
    local src = source
    local wh = WarehouseData[whId]
    if not wh then return end
    
    local hasUsb = exports.ox_inventory:Search(src, 'count', 'usb_tier2')
    if hasUsb == 0 then hasUsb = exports.ox_inventory:Search(src, 'count', 'usb_tier3') end
    
    if hasUsb > 0 then
        -- Sabotage active for 10 minutes (600 seconds)
        wh.cctv_sabotaged = os.time() + 600
        -- Here we could optionally burn a USB:
        -- exports.ox_inventory:RemoveItem(src, 'usb_tier2', 1)
    end
end)

RegisterNetEvent('zh-oasis:server:alertCCTV', function(whId, reason)
    local wh = WarehouseData[whId]
    if not wh then return end

    -- Check if sabotaged
    if wh.cctv_sabotaged and os.time() < wh.cctv_sabotaged then
        return -- Camera is dead, no alert sent
    end

    -- Send alert to owner (or group)
    local players = qbx:GetPlayers()
    for _, plyId in ipairs(players) do
        local ply = qbx:GetPlayer(plyId)
        if ply then
            local isOwner = (wh.type == 'individual' and ply.PlayerData.citizenid == wh.owner)
            local isGroup = (wh.type == 'group' and ply.PlayerData.gang.name == wh.group)
            
            if isOwner or isGroup then
                TriggerClientEvent('ox_lib:notify', plyId, {
                    title = 'CCTV ALERT: Warehouse ' .. whId,
                    description = reason,
                    type = 'error',
                    duration = 10000,
                    icon = 'fas fa-video'
                })
            end
        end
    end
end)

RegisterNetEvent('zh-oasis:server:exitWarehouse', function(whId)
    local src = source
    SetPlayerRoutingBucket(src, 0)
    TriggerClientEvent('zh-oasis:client:teleportToWarehouse', src, whId, true)
end)
