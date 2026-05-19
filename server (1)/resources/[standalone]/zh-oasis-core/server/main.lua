local qbx = exports.qbx_core

-- Self-Healing SQL Database Schema Auto-Loader
CreateThread(function()
    Wait(2000) -- Allow oxmysql to fully initialize
    local success, tableCheck = pcall(function()
        return MySQL.query.await("SELECT 1 FROM information_schema.tables WHERE table_schema = DATABASE() AND table_name = 'zh_syndicate_groups' LIMIT 1")
    end)
    if not success or not tableCheck or #tableCheck == 0 then
        print("^3[OasisCore] Database tables not found. Initializing self-healing SQL schema auto-loader...^0")
        local sqlContent = LoadResourceFile(GetCurrentResourceName(), "zh_oasis_tactical.sql")
        if sqlContent then
            -- Clean and split queries
            local queries = {}
            for query in string.gmatch(sqlContent, "([^;]+)") do
                local cleanQuery = query:gsub("^%s*", ""):gsub("%s*$", "")
                if cleanQuery ~= "" then
                    table.insert(queries, cleanQuery)
                end
            end

            -- Execute each query sequentially
            for _, q in ipairs(queries) do
                local ok, err = pcall(function()
                    MySQL.query.await(q)
                end)
                if not ok then
                    print("^1[OasisCore] Error executing SQL query:^7", q, "\n^1Error:^7", err)
                end
            end
            print("^2[OasisCore] SQL Schema Auto-Loader completed successfully. Core tables created!^0")
        else
            print("^1[OasisCore] Failed to load zh_oasis_tactical.sql. Database might need manual initialization.^0")
        end
    else
        print("^2[OasisCore] Database validation passed: 'zh_syndicate_groups' is online. Self-healing columns...^0")
        pcall(function()
            MySQL.query.await("ALTER TABLE `zh_operative_stats` ADD COLUMN IF NOT EXISTS `missions_completed` INT DEFAULT 0")
            MySQL.query.await("ALTER TABLE `zh_drug_market_standing` ADD COLUMN IF NOT EXISTS `total_revenue_earned` INT DEFAULT 0")
        end)
    end
end)

-- Global Oasis Telemetry Bridge
RegisterNetEvent('zh-oasis:server:syncAll', function()
    local src = source
    local player = qbx:GetPlayer(src)
    if not player then return end

    local cid = player.PlayerData.citizenid
    
    -- Gather Situational Data
    local telemetry = {
        health = (GetEntityHealth(GetPlayerPed(src)) - 100),
        armor = GetPedArmour(GetPlayerPed(src)),
        hunger = player.PlayerData.metadata.hunger or 100,
        thirst = player.PlayerData.metadata.thirst or 100,
        rc = player.PlayerData.metadata['zh_crypto_balance'] or 0,
        location = {
            postal = player.PlayerData.metadata.postal or "8000",
            street = player.PlayerData.metadata.street or "UNKNOWN_SECTOR",
            zone = player.PlayerData.metadata.zone or "CALAIS_AVE"
        }
    }

    -- Broadcast to Unified NUI Manifest
    TriggerClientEvent('zh-oasis:client:updateHUD', src, telemetry)
end)

-- Auto-sync on Metadata changes
AddEventHandler('qbx_core:server:onPlayerMetadataUpdate', function(src, key, value)
    if key == 'zh_crypto_balance' or key == 'hunger' or key == 'thirst' then
        TriggerEvent('zh-oasis:server:syncAll', src)
    end
end)

RegisterNetEvent('zh-oasis:server:setVitalsMax', function()
    local src = source
    local player = qbx:GetPlayer(src)
    if not player then return end
    player.Functions.SetMetaData('hunger', 100)
    player.Functions.SetMetaData('thirst', 100)
end)

-- Test: Join Ransom Syndicate
RegisterCommand('join_ransom_syndicate', function(source, args)
    local src = source
    local player = qbx:GetPlayer(src)
    if not player then return end

    local groupName = args[1] or "VOID_CELL"
    
    player.Functions.SetMetaData('zh_group_name', groupName)
    player.Functions.SetMetaData('zh_crypto_balance', 10000)
    player.Functions.SetMetaData('zh_installed_apps', {'phone', 'messages', 'banking', 'settings', 'appstore', 'logistics', 'nexus'})
    
    TriggerClientEvent('ox_lib:notify', src, { title = 'Syndicate Induction', description = 'You have joined ' .. groupName .. '. RC manifest calibrated.', type = 'success' })
    TriggerEvent('zh-oasis:server:syncAll', src)
end)

-- Tactical Hardware Synthesis (Compounding)
RegisterNetEvent('zh-oasis:server:combineHardware', function()
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end

    local hasPhone = exports.ox_inventory:Search(src, 'count', 'phone')
    local hasAdapter = exports.ox_inventory:Search(src, 'count', 'usb_adapter')
    local hasUSB = exports.ox_inventory:Search(src, 'count', 'hacking_usb')

    if hasPhone > 0 and hasAdapter > 0 and hasUSB > 0 then
        -- Exfiltrate Individual Assets
        exports.ox_inventory:RemoveItem(src, 'phone', 1)
        exports.ox_inventory:RemoveItem(src, 'usb_adapter', 1)
        exports.ox_inventory:RemoveItem(src, 'hacking_usb', 1)

        -- Instantiate Armed Handheld
        exports.ox_inventory:AddItem(src, 'hacking_handheld_full', 1)
        
        TriggerClientEvent('ox_lib:notify', src, { 
            title = 'SYNERGY_COMPLETE', 
            description = 'Hardware manifest armed. Neural link established.', 
            type = 'success' 
        })
    else
        TriggerClientEvent('ox_lib:notify', src, { 
            title = 'HARDWARE_MISMATCH', 
            description = 'Insufficient assets for compounding. Phone, Adapter, and USB required.', 
            type = 'error' 
        })
    end
end)
RegisterNetEvent('zh-oasis:server:spawnOperativeBundle', function()
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player or (player.permission ~= 'god' and player.permission ~= 'admin') then return end

    local bundle = {
        { name = 'tactical_mask', count = 1 },
        { name = 'tactical_vest', count = 1 },
        { name = 'tactical_bag', count = 1 },
        { name = 'usb_adapter', count = 1 },
        { name = 'hacking_usb', count = 1 },
        { name = 'industrial_drill', count = 1 },
        { name = 'phone', count = 1 }
    }

    for _, item in ipairs(bundle) do
        exports.ox_inventory:AddItem(src, item.name, item.count)
    end

    TriggerClientEvent('ox_lib:notify', src, { title = 'GEAR_INJECTED', description = 'Operative bundle manifest instantiated.', type = 'success' })
end)

RegisterNetEvent('zh-oasis:server:syncTacticalGear', function(gearType, serial)
    local src = source
    local player = qbx:GetPlayer(src)
    if not player then return end
    local activeGear = player.PlayerData.metadata['zh_active_gear'] or {}
    activeGear[gearType] = { linkedSerial = serial, timestamp = os.time() }
    player.Functions.SetMetaData('zh_active_gear', activeGear)
    print(string.format("^2[OasisCore]^7 Operative %s synced %s to serial %s", player.PlayerData.citizenid, gearType, serial))
end)

-- ── Phone: Online Players ─────────────────────────────────────────
lib.callback.register('zh-oasis:server:getOnlinePlayers', function(source)
    local players = {}
    for _, playerId in ipairs(GetPlayers()) do
        local target = qbx:GetPlayer(tonumber(playerId))
        if target then
            table.insert(players, {
                id   = playerId,
                name = target.PlayerData.charinfo.firstname .. ' ' .. target.PlayerData.charinfo.lastname
            })
        end
    end
    return players
end)

-- ── Group System ──────────────────────────────────────────────────
lib.callback.register('zh-oasis:server:getGroupInfo', function(source)
    local player = qbx:GetPlayer(source)
    if not player then return nil end

    local squadId = exports['zh-squads']:GetPlayerSquad(source)
    if not squadId then
        return { name = 'UNALIGNED', members = {}, rank = 'OPERATIVE' }
    end

    local squadData = exports['zh-squads']:GetSquadData(squadId)
    local rawSquad = exports['zh-squads']:GetRawSquadData(squadId)
    if not squadData or not rawSquad then
        return { name = 'UNALIGNED', members = {}, rank = 'OPERATIVE' }
    end

    local members = {}
    for cid, _ in pairs(rawSquad.members) do
        local p = qbx:GetPlayerByCitizenId(cid)
        local pid = p and p.PlayerData.source or 0
        local name = "Offline Operative"
        if p then
            name = p.PlayerData.charinfo.firstname .. ' ' .. p.PlayerData.charinfo.lastname
        else
            local row = MySQL.single.await('SELECT charinfo FROM players WHERE citizenid = ?', {cid})
            if row and row.charinfo then
                local charinfo = json.decode(row.charinfo)
                if charinfo then
                    name = charinfo.firstname .. " " .. charinfo.lastname
                end
            end
        end

        table.insert(members, {
            id = pid,
            name = name,
            rank = (rawSquad.leader == cid) and 'LEADER' or 'OPERATIVE'
        })
    end

    return { 
        name = squadData.name, 
        members = members, 
        rank = (rawSquad.leader == player.PlayerData.citizenid) and 'LEADER' or 'OPERATIVE' 
    }
end)

RegisterNetEvent('zh-oasis:server:createGroup', function(name)
    local src = source
    TriggerEvent('zh-squads:server:createSquad', name)
end)

RegisterNetEvent('zh-oasis:server:leaveGroup', function()
    local src = source
    TriggerEvent('zh-squads:server:leaveSquad')
end)

RegisterNetEvent('zh-oasis:server:inviteToGroup', function(targetId)
    local src = source
    TriggerEvent('zh-squads:server:invitePlayer', tonumber(targetId))
end)

RegisterNetEvent('zh-oasis:server:kickFromGroup', function(targetId)
    local src = source
    TriggerEvent('zh-squads:server:kickMember', targetId)
end)

-- ── RC Transfer (Handled centrally in server/banking.lua) ──────────

-- ── Initiate Custom Call Notification ──────────────────────────────
RegisterNetEvent('zh-phone:server:initiateCall', function(targetId, targetName)
    local src = source
    local player = qbx:GetPlayer(src)
    local target = qbx:GetPlayer(targetId)
    if not player or not target then return end

    local callerName = player.PlayerData.charinfo.firstname .. ' ' .. player.PlayerData.charinfo.lastname
    
    TriggerClientEvent('ox_lib:notify', targetId, {
        title = 'INCOMING SECURE LINK',
        description = callerName .. ' is dialing you on a secure channel...',
        type = 'info',
        duration = 10000
    })

    TriggerClientEvent('zh-phone:client:birdyNotification', targetId, callerName, 'SECURE SIGNAL DECRYPTED: Answer the cellular channel induction.')
end)

