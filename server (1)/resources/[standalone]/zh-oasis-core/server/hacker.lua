-- Warehouse Looting: Blank USB Manifest
RegisterNetEvent('zh-oasis:server:lootWarehouseUSB', function()
    local src = source
    local chance = math.random(1, 100)
    local item = 'usb_tier1_blank'
    
    if chance > 95 then item = 'usb_tier4_blank' -- Gold
    elseif chance > 85 then item = 'usb_tier3_blank' -- Red
    elseif chance > 60 then item = 'usb_tier2_blank' -- Blue
    end

    if exports.ox_inventory:CanCarryItem(src, item, 1) then
        exports.ox_inventory:AddItem(src, item, 1)
        TriggerClientEvent('ox_lib:notify', src, { title = 'Hardware Recovered', description = 'Manifested ' .. item .. ' from industrial crate.', type = 'success' })
    end
end)

-- Digital Den: Download Hacking Software
RegisterNetEvent('zh-oasis:server:downloadHacks', function()
    local src = source
    -- Requires Laptop in inventory
    local hasLaptop = exports.ox_inventory:Search(src, 'count', 'hacking_laptop')
    if hasLaptop <= 0 then return end

    -- Give Software Item (to be flashed onto USB later)
    exports.ox_inventory:AddItem(src, 'hacking_software_payload', 1)
    TriggerClientEvent('ox_lib:notify', src, { title = 'Data Acquisition', description = 'Cryptographic software payload manifest on laptop.', type = 'success' })
end)

-- Neural Data Exfiltration Protocol
RegisterNetEvent('zh-oasis:server:exfiltrateData', function(targetId)
    local src = source
    local hacker = exports.qbx_core:GetPlayer(src)
    local victim = exports.qbx_core:GetPlayer(targetId)
    
    if not hacker or not victim then return end

    -- Check for hardware and software requirements
    local hasAdapter = exports.ox_inventory:Search(src, 'count', 'usb_adapter')
    local hasSoftware = exports.ox_inventory:Search(src, 'count', 'hacking_usb')
    
    if hasAdapter <= 0 or hasSoftware <= 0 then 
        return TriggerClientEvent('ox_lib:notify', src, { title = 'Hardware Error', description = 'A Programmed Hacking USB is required for this operation.', type = 'error' })
    end

    -- Consume one use of the hacking software
    exports.ox_inventory:RemoveItem(src, 'hacking_usb', 1)

    -- Calculate Loot (Steal 10% of RC)
    local victimRC = victim.PlayerData.metadata['zh_crypto_balance'] or 0
    local lootAmount = math.floor(victimRC * 0.1)

    if lootAmount > 0 then
        victim.Functions.SetMetaData('zh_crypto_balance', victimRC - lootAmount)
        hacker.Functions.SetMetaData('zh_crypto_balance', (hacker.PlayerData.metadata['zh_crypto_balance'] or 0) + lootAmount)
        
        -- Document the breach
        TriggerClientEvent('ox_lib:notify', src, { 
            title = 'BREACH_SUCCESSFUL', 
            description = 'Exfiltrated ' .. lootAmount .. ' RC from target manifest.', 
            type = 'success' 
        })
        
        TriggerClientEvent('ox_lib:notify', targetId, { 
            title = 'SECURITY_ALERT', 
            description = 'Unauthorized data exfiltration detected on handheld device.', 
            type = 'error' 
        })

        -- Sync both grids
        TriggerEvent('zh-oasis:server:syncAll', src)
        TriggerEvent('zh-oasis:server:syncAll', targetId)
    else
        TriggerClientEvent('ox_lib:notify', src, { title = 'Breach Empty', description = 'Target device manifest has zero cryptographic assets.', type = 'inform' })
    end
end)

-- Tactical Pickpocketing Protocol
RegisterNetEvent('zh-oasis:server:processPickpocket', function(targetId, isPlayer)
    local src = source
    local thief = exports.qbx_core:GetPlayer(src)
    if not thief then return end

    if isPlayer then
        local victim = exports.qbx_core:GetPlayer(targetId)
        if not victim then return end

        -- Exfiltrate Loose Cash (1-5% chance)
        local victimCash = victim.PlayerData.money['cash']
        local amount = math.random(100, 1500)
        
        if victimCash >= amount then
            victim.Functions.RemoveMoney('cash', amount)
            thief.Functions.AddMoney('cash', amount)
            
            TriggerClientEvent('ox_lib:notify', src, { title = 'Assets Recovered', description = 'Exfiltrated $' .. amount .. ' from target.', type = 'success' })
            TriggerClientEvent('ox_lib:notify', targetId, { title = 'Situational Theft', description = 'You feel your pockets grow lighter...', type = 'error' })
        else
            -- Try to steal a random item instead
            local items = exports.ox_inventory:GetInventory(targetId).items
            if #items > 0 then
                local randomSlot = items[math.random(1, #items)]
                if randomSlot then
                    exports.ox_inventory:RemoveItem(targetId, randomSlot.name, 1)
                    exports.ox_inventory:AddItem(src, randomSlot.name, 1)
                    TriggerClientEvent('ox_lib:notify', src, { title = 'Hardware Exfiltrated', description = 'Stole ' .. randomSlot.label .. ' from target.', type = 'success' })
                end
            end
        end
    else
        -- NPC Robbery
        local amount = math.random(12, 16) -- Around 13 dollars
        thief.Functions.AddMoney('cash', amount)
        TriggerClientEvent('ox_lib:notify', src, { title = 'Assets Recovered', description = 'Exfiltrated $' .. amount .. ' from citizen.', type = 'success' })

        -- Rare USB drop (2% chance)
        if math.random(1, 100) <= 2 then
            local usbItem = 'usb_tier1_blank'
            if exports.ox_inventory:CanCarryItem(src, usbItem, 1) then
                exports.ox_inventory:AddItem(src, usbItem, 1)
                TriggerClientEvent('ox_lib:notify', src, { title = 'Hardware Exfiltrated', description = 'Found a Blank USB in their pocket.', type = 'success' })
            end
        end
    end
end)

RegisterNetEvent('zh-oasis:server:failedPickpocketAlert', function(targetId)
    local src = source
    TriggerClientEvent('ox_lib:notify', targetId, { title = 'SECURITY_ALERT', description = 'Someone was just fumbling with your pockets!', type = 'error' })
    exports['zh-oasis-core']:IncreasePlayerThreat(src, 12.0)
end)
