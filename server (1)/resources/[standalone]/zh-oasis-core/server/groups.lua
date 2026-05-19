local qbx = exports.qbx_core

local SyndicateGroups = {} -- [groupName] = { leader = cid, members = {}, revenue = 0, currentStep = 1 }
local CellInvites = {}     -- [targetSource] = groupName

-- ============================================
-- DATABASE INITIALIZATION & SAVE LOGIC
-- ============================================
CreateThread(function()
    Wait(3000) -- Allow self-healing auto-loader to build tables
    local success, rows = pcall(function()
        return MySQL.query.await("SELECT * FROM zh_syndicate_groups")
    end)
    if success and rows then
        for _, row in ipairs(rows) do
            local meta = {}
            if row.metadata then
                meta = json.decode(row.metadata) or {}
            end
            SyndicateGroups[row.group_name] = {
                leader = row.leader_cid,
                members = meta.members or { row.leader_cid },
                revenue = row.revenue_vault or 0,
                currentStep = row.heist_phase or 1
            }
        end
        print(string.format("^2[OasisGroups] Persistent Syndicate Cells loaded: %d cells active in database.^0", #rows))
    end
end)

local function SaveGroupToDB(groupName)
    local group = SyndicateGroups[groupName]
    if not group then return end
    
    local metadata = json.encode({
        members = group.members
    })

    pcall(function()
        MySQL.query.await("INSERT INTO zh_syndicate_groups (group_name, leader_cid, revenue_vault, active_members, heist_phase, metadata) VALUES (?, ?, ?, ?, ?, ?) ON DUPLICATE KEY UPDATE leader_cid = ?, revenue_vault = ?, active_members = ?, heist_phase = ?, metadata = ?", {
            groupName, group.leader, group.revenue, #group.members, group.currentStep, metadata,
            group.leader, group.revenue, #group.members, group.currentStep, metadata
        })
    end)
end

-- ============================================
-- GROUP MANAGEMENT COMMANDS & EVENTS
-- ============================================

local function CreateSyndicateCell(src, groupName)
    local player = qbx:GetPlayer(src)
    if not player then return end

    local currentGroup = player.PlayerData.metadata['zh_group_name'] or "UNALIGNED"
    if currentGroup ~= "UNALIGNED" then
        return TriggerClientEvent('ox_lib:notify', src, { title = 'ALREADY_ALIGNED', description = 'You must leave your current cell first.', type = 'error' })
    end

    if SyndicateGroups[groupName] then
        return TriggerClientEvent('ox_lib:notify', src, { title = 'NAME_TAKEN', description = 'This cell identifier is already active.', type = 'error' })
    end

    local cid = player.PlayerData.citizenid

    SyndicateGroups[groupName] = {
        leader = cid,
        members = { cid },
        revenue = 500000, -- Initial baseline
        currentStep = 1
    }

    player.Functions.SetMetaData('zh_group_name', groupName)
    SaveGroupToDB(groupName)
    
    TriggerEvent('zh-squads:server:syncSquadCache', groupName, {
        leader = cid,
        members = { cid },
        revenue_vault = 500000,
        heist_phase = 1
    })
    
    exports['zh-oasis-hub']:AddXP(src, 1000, "Syndicate Cell Manifested")
    
    -- Cinematic client-side success effects
    TriggerClientEvent('zh-oasis:client:cellCreatedEffect', src)

    -- Beautiful cyber-styled chat card in active tactical green
    TriggerClientEvent('chat:addMessage', src, {
        template = [[
            <div style="background: rgba(10, 12, 18, 0.95); border: 2px solid #00f5c4; border-radius: 12px; padding: 20px; font-family: 'JetBrains Mono', monospace; color: white; box-shadow: 0 0 15px rgba(0, 245, 196, 0.3); margin: 10px 0;">
                <div style="font-weight: 900; color: #00f5c4; letter-spacing: 3px; font-size: 14px; margin-bottom: 12px; text-transform: uppercase; display: flex; align-items: center; gap: 8px;">
                    <span style="font-size: 16px;">✦</span> CELL_MANIFESTED_SUCCESSFULLY
                </div>
                <div style="font-size: 11.5px; border-top: 1px solid rgba(0, 245, 196, 0.2); padding-top: 12px; margin-bottom: 12px; line-height: 1.6;">
                    Syndicate designation <span style="color: #00f5c4; font-weight: bold; background: rgba(0, 245, 196, 0.1); padding: 2px 6px; border-radius: 4px;">{0}</span> has been securely compiled and anchored to the local database grid.
                </div>
                <div style="font-size: 10px; color: rgba(255, 255, 255, 0.4); text-transform: uppercase; font-weight: bold; display: flex; justify-content: space-between;">
                    <span>STATUS: ACTIVE_BRIDGE</span>
                    <span>LEVEL: OPERATIVE_01</span>
                </div>
            </div>
        ]],
        args = { groupName }
    })
    
    TriggerEvent('zh-oasis:server:syncAll', src)
end

-- Create Cell Command
RegisterCommand('cellcreate', function(source, args)
    local src = source
    local groupName = args[1]
    if not groupName or groupName == "" then
        -- Open input dialog on client
        TriggerClientEvent('zh-oasis:client:openCellCreateDialog', src)
        return
    end

    local sanitized = groupName:gsub("%s+", "_"):upper()
    CreateSyndicateCell(src, sanitized)
end, false)

-- Client dialog submission receiver
RegisterNetEvent('zh-oasis:server:submitCellCreate', function(cellName)
    local src = source
    CreateSyndicateCell(src, cellName)
end)

-- Invite Player Command
RegisterCommand('cellinvite', function(source, args)
    local src = source
    local player = qbx:GetPlayer(src)
    if not player then return end

    local groupName = player.PlayerData.metadata['zh_group_name'] or "UNALIGNED"
    if groupName == "UNALIGNED" then
        return TriggerClientEvent('ox_lib:notify', src, { title = 'ACCESS_DENIED', description = 'You are not aligned with any Syndicate Cell.', type = 'error' })
    end

    local group = SyndicateGroups[groupName]
    if not group or group.leader ~= player.PlayerData.citizenid then
        return TriggerClientEvent('ox_lib:notify', src, { title = 'LEADER_ONLY', description = 'Only the Cell leader can recruit operatives.', type = 'error' })
    end

    local targetId = tonumber(args[1])
    if not targetId then
        return TriggerClientEvent('ox_lib:notify', src, { title = 'INVALID_ID', description = 'Specify the Server ID of the operative.', type = 'error' })
    end

    local targetPlayer = qbx:GetPlayer(targetId)
    if not targetPlayer then
        return TriggerClientEvent('ox_lib:notify', src, { title = 'OFFLINE', description = 'Operative not found in active network.', type = 'error' })
    end

    local targetGroup = targetPlayer.PlayerData.metadata['zh_group_name'] or "UNALIGNED"
    if targetGroup ~= "UNALIGNED" then
        return TriggerClientEvent('ox_lib:notify', src, { title = 'ENGAGED', description = 'This operative is already aligned with a cell.', type = 'error' })
    end

    CellInvites[targetId] = groupName
    TriggerClientEvent('ox_lib:notify', src, { title = 'SIGNAL SENT', description = 'Neural invitation broadcasted to target.', type = 'inform' })
    TriggerClientEvent('ox_lib:notify', targetId, { title = 'CELL INVITATION', description = 'You have been invited to join cell: ' .. groupName .. '. Type /celljoin to accept.', type = 'warning' })
end, false)

-- Join Cell Command
RegisterCommand('celljoin', function(source, args)
    local src = source
    local player = qbx:GetPlayer(src)
    if not player then return end

    local groupName = CellInvites[src]
    if not groupName then
        return TriggerClientEvent('ox_lib:notify', src, { title = 'NO_INVITATION', description = 'No active invitations found.', type = 'error' })
    end

    if not SyndicateGroups[groupName] then
        CellInvites[src] = nil
        return TriggerClientEvent('ox_lib:notify', src, { title = 'CELL_VOID', description = 'The inviting cell has disbanded.', type = 'error' })
    end

    local cid = player.PlayerData.citizenid
    table.insert(SyndicateGroups[groupName].members, cid)
    player.Functions.SetMetaData('zh_group_name', groupName)
    
    SaveGroupToDB(groupName)
    CellInvites[src] = nil

    TriggerEvent('zh-squads:server:syncSquadCache', groupName, {
        leader = SyndicateGroups[groupName].leader,
        members = SyndicateGroups[groupName].members,
        revenue_vault = SyndicateGroups[groupName].revenue,
        heist_phase = SyndicateGroups[groupName].currentStep
    })

    TriggerClientEvent('ox_lib:notify', src, { title = 'LINK ESTABLISHED', description = 'You joined ' .. groupName, type = 'success' })
    
    -- Notify members
    for _, mCid in ipairs(SyndicateGroups[groupName].members) do
        local mPlayer = qbx:GetPlayerByCitizenId(mCid)
        if mPlayer and mPlayer.PlayerData.source ~= src then
            TriggerClientEvent('ox_lib:notify', mPlayer.PlayerData.source, { title = 'OPERATIVE JOINED', description = player.PlayerData.charinfo.firstname .. ' has joined the cell.', type = 'inform' })
        end
    end

    TriggerEvent('zh-oasis:server:syncAll', src)
end, false)

-- Kick Operative Command
RegisterCommand('cellkick', function(source, args)
    local src = source
    local player = qbx:GetPlayer(src)
    if not player then return end

    local groupName = player.PlayerData.metadata['zh_group_name'] or "UNALIGNED"
    if groupName == "UNALIGNED" then return end

    local group = SyndicateGroups[groupName]
    if not group or group.leader ~= player.PlayerData.citizenid then
        return TriggerClientEvent('ox_lib:notify', src, { title = 'LEADER_ONLY', description = 'Only the Cell leader can kick operatives.', type = 'error' })
    end

    local targetCid = args[1]
    if not targetCid then
        return TriggerClientEvent('ox_lib:notify', src, { title = 'INVALID_CID', description = 'Usage: /cellkick [citizenid]', type = 'error' })
    end

    if targetCid == player.PlayerData.citizenid then
        return TriggerClientEvent('ox_lib:notify', src, { title = 'ABORTED', description = 'You cannot kick yourself from leadership.', type = 'error' })
    end

    local foundIdx = nil
    for i, mCid in ipairs(group.members) do
        if mCid == targetCid then
            foundIdx = i
            break
        end
    end

    if not foundIdx then
        return TriggerClientEvent('ox_lib:notify', src, { title = 'NOT_FOUND', description = 'Operative is not a member of your cell.', type = 'error' })
    end

    table.remove(group.members, foundIdx)
    SaveGroupToDB(groupName)

    TriggerEvent('zh-squads:server:syncSquadCache', groupName, {
        leader = group.leader,
        members = group.members,
        revenue_vault = group.revenue,
        heist_phase = group.currentStep
    })

    local targetPlayer = qbx:GetPlayerByCitizenId(targetCid)
    if targetPlayer then
        targetPlayer.Functions.SetMetaData('zh_group_name', 'UNALIGNED')
        TriggerClientEvent('ox_lib:notify', targetPlayer.PlayerData.source, { title = 'TERMINATED', description = 'You have been disconnected from cell: ' .. groupName, type = 'error' })
    end

    TriggerClientEvent('ox_lib:notify', src, { title = 'DISCONNECTED', description = 'Operative terminated from cell roster.', type = 'success' })
    TriggerEvent('zh-oasis:server:syncAll', src)
end, false)

-- Leave Cell Command
RegisterCommand('cellleave', function(source, args)
    local src = source
    local player = qbx:GetPlayer(src)
    if not player then return end

    local groupName = player.PlayerData.metadata['zh_group_name'] or "UNALIGNED"
    if groupName == "UNALIGNED" then return end

    local group = SyndicateGroups[groupName]
    if not group then return end

    local cid = player.PlayerData.citizenid

    if group.leader == cid then
        return TriggerClientEvent('ox_lib:notify', src, { title = 'LEADER_BLOCKED', description = 'Leaders cannot leave cells. Use /celldisband to dissolve.', type = 'error' })
    end

    for i, mCid in ipairs(group.members) do
        if mCid == cid then
            table.remove(group.members, i)
            break
        end
    end

    player.Functions.SetMetaData('zh_group_name', 'UNALIGNED')
    SaveGroupToDB(groupName)

    TriggerEvent('zh-squads:server:syncSquadCache', groupName, {
        leader = group.leader,
        members = group.members,
        revenue_vault = group.revenue,
        heist_phase = group.currentStep
    })

    TriggerClientEvent('ox_lib:notify', src, { title = 'LEFT CELL', description = 'Disconnected from cell ' .. groupName, type = 'inform' })
    
    -- Notify members
    for _, mCid in ipairs(group.members) do
        local mPlayer = qbx:GetPlayerByCitizenId(mCid)
        if mPlayer then
            TriggerClientEvent('ox_lib:notify', mPlayer.PlayerData.source, { title = 'MEMBER LEFT', description = player.PlayerData.charinfo.firstname .. ' has left the cell.', type = 'inform' })
        end
    end

    TriggerEvent('zh-oasis:server:syncAll', src)
end, false)

-- Cell Info / Stats Command
RegisterCommand('cell', function(source, args)
    local src = source
    local player = qbx:GetPlayer(src)
    if not player then return end

    local groupName = player.PlayerData.metadata['zh_group_name'] or "UNALIGNED"
    if groupName == "UNALIGNED" then
        return TriggerClientEvent('ox_lib:notify', src, { title = 'UNALIGNED', description = 'You must align with a cell first: /cellcreate [name]', type = 'error' })
    end

    local group = SyndicateGroups[groupName]
    if not group then return end

    -- Gather Roster and Faction telemetry
    local rosterMsg = ""
    for _, mCid in ipairs(group.members) do
        local mPlayer = qbx:GetPlayerByCitizenId(mCid)
        local status = "^1[OFFLINE]^7"
        local name = mCid
        
        if mPlayer then
            status = "^2[ONLINE]^7"
            name = mPlayer.PlayerData.charinfo.firstname .. " " .. mPlayer.PlayerData.charinfo.lastname
        end
        rosterMsg = rosterMsg .. string.format("\n- %s (%s) %s", name, mCid, status)
    end

    -- Faction Stats for requesting player
    local drugRep = player.PlayerData.metadata['zh_rep_drugdealer'] or player.PlayerData.metadata['zh_drug_rep'] or 0
    local drugSales = player.PlayerData.metadata['zh_drug_sales_revenue'] or 0
    local bmRep = player.PlayerData.metadata['zh_rep_blackmarket'] or 0
    local missionsWon = player.PlayerData.metadata['zh_missions_completed'] or 0

    TriggerClientEvent('chat:addMessage', src, {
        template = [[
            <div style="background: rgba(10, 12, 18, 0.95); border: 1px solid #ff9500; border-radius: 12px; padding: 16px; font-family: 'JetBrains Mono', monospace; color: white;">
                <div style="font-weight: 900; color: #ff9500; letter-spacing: 2px; font-size: 13px; margin-bottom: 8px;">SYNDICATE_CELL: {0}</div>
                <div style="font-size: 11px; margin-bottom: 12px;">
                    <div>• LEADER: <span style="color: #ff9500;">{1}</span></div>
                    <div>• VAULT RESERVE: <span style="color: #2ecc71;">${2}</span></div>
                    <div>• OPERATION PHASE: <span style="color: #007aff;">0{3}</span></div>
                </div>
                <div style="font-weight: 700; font-size: 10.5px; border-top: 1px solid rgba(255,255,255,0.1); padding-top: 8px; margin-bottom: 10px;">
                    <div style="color: #ff9500; margin-bottom: 4px;">OPERATIVE FACTION PROFILE:</div>
                    <div>• Drug Sales Revenue: <span style="color: #2ecc71;">${4}</span> (Rep: {5})</div>
                    <div>• Operations Completed: <span style="color: #00f5c4;">{6} wins</span> (Rep: {7})</div>
                </div>
                <div style="font-size: 10.5px; border-top: 1px solid rgba(255,255,255,0.1); padding-top: 8px;">
                    <div style="color: #ff9500;">CELL ROSTER:</div>
                    {8}
                </div>
            </div>
        ]],
        args = { groupName, group.leader, group.revenue, group.currentStep, drugSales, drugRep, missionsWon, bmRep, rosterMsg }
    })
end, false)

-- External cache sync handler
RegisterNetEvent('zh-oasis:server:syncGroupCache', function(groupName, data)
    if data then
        SyndicateGroups[groupName] = {
            leader = data.leader,
            members = data.members,
            revenue = data.revenue_vault or data.revenue or 500000,
            currentStep = data.heist_phase or data.currentStep or 1
        }
    else
        SyndicateGroups[groupName] = nil
    end
end)

-- Backwards compatible hook
RegisterNetEvent('zh-nexus:server:initializeGroup', function(groupName)
    local src = source
    local player = qbx:GetPlayer(src)
    if not player then return end
    
    local cid = player.PlayerData.citizenid

    if not SyndicateGroups[groupName] then
        SyndicateGroups[groupName] = {
            leader = cid,
            members = { cid },
            revenue = 500000, -- Initial baseline
            currentStep = 1
        }
        player.Functions.SetMetaData('zh_group_name', groupName)
        SaveGroupToDB(groupName)
        exports['zh-oasis-hub']:AddXP(src, 1000, "Syndicate Cell Manifested")
        lib.notify(src, { title = 'Nexus Architecture', description = 'Group ' .. groupName .. ' manifest as lead cell.', type = 'success' })
    else
        table.insert(SyndicateGroups[groupName].members, cid)
        player.Functions.SetMetaData('zh_group_name', groupName)
        SaveGroupToDB(groupName)
        lib.notify(src, { title = 'Nexus Link', description = 'Neural link established with ' .. groupName, type = 'inform' })
    end
    
    TriggerEvent('zh-squads:server:syncSquadCache', groupName, {
        leader = SyndicateGroups[groupName].leader,
        members = SyndicateGroups[groupName].members,
        revenue_vault = SyndicateGroups[groupName].revenue,
        heist_phase = SyndicateGroups[groupName].currentStep
    })
    
    TriggerEvent('zh-oasis:server:syncAll', src)
end)

local TurfSectors = {
    docks = { coords = vec3(1205.5, -3115.1, 5.5), label = "TACTICAL_DOCKS", sprite = 478, currentOwner = "UNALIGNED" },
    vault = { coords = vec3(255.0, 220.0, 106.0), label = "FIDELITY_VAULT", sprite = 500, currentOwner = "UNALIGNED" },
    market = { coords = vec3(114.7, -1960.5, 20.3), label = "BLACK_MARKET_GRID", sprite = 605, currentOwner = "UNALIGNED" },
    laundry = { coords = vec3(-1055.5, -1450.2, 5.0), label = "LAUNDRY_HUB", sprite = 459, currentOwner = "UNALIGNED" },
    outpost = { coords = vec3(1693.0, 3760.0, 35.0), label = "SPECTRE_OUTPOST", sprite = 477, currentOwner = "UNALIGNED" }
}

-- Progress Heist Step
RegisterNetEvent('zh-nexus:server:advanceStep', function()
    local src = source
    local player = qbx:GetPlayer(src)
    if not player then return end
    
    local groupName = player.PlayerData.metadata['zh_group_name']
    if groupName and SyndicateGroups[groupName] then
        local group = SyndicateGroups[groupName]
        if group.currentStep < 3 then
            group.currentStep = group.currentStep + 1
            group.revenue = group.revenue + 250000 -- Increase revenue manifest
            
            TurfSectors['vault'].currentOwner = groupName
            TriggerClientEvent('zh-oasis:client:syncTurfBlips', -1, TurfSectors)
            SaveGroupToDB(groupName)
            
            TriggerEvent('zh-squads:server:syncSquadCache', groupName, {
                leader = group.leader,
                members = group.members,
                revenue_vault = group.revenue,
                heist_phase = group.currentStep
            })
            
            for _, mCid in ipairs(group.members) do
                local mPlayer = qbx:GetPlayerByCitizenId(mCid)
                if mPlayer then
                    local mSrc = mPlayer.PlayerData.source
                    pcall(function()
                        exports['zh-oasis-hub']:AddXP(mSrc, 500, "Operation Phase Advanced")
                    end)
                    TriggerClientEvent('ox_lib:notify', mSrc, { 
                        title = 'Plan Update', 
                        description = 'Operation manifest advanced to Phase 0' .. group.currentStep, 
                        type = 'inform' 
                    })
                end
            end
        end
    end
end)

-- Fetch Nexus Telemetry
lib.callback.register('zh-nexus:server:getTelemetry', function(source)
    local player = qbx:GetPlayer(source)
    local groupName = player.PlayerData.metadata['zh_group_name'] or "UNALIGNED"
    
    if SyndicateGroups[groupName] then
        return SyndicateGroups[groupName]
    else
        return { members = {}, revenue = 0, currentStep = 1 }
    end
end)

-- Turf Conquest Net Events
RegisterNetEvent('zh-oasis:server:requestTurfSync', function()
    local src = source
    TriggerClientEvent('zh-oasis:client:syncTurfBlips', src, TurfSectors)
end)

RegisterNetEvent('zh-oasis:server:claimTurf', function(sectorKey)
    local src = source
    local player = qbx:GetPlayer(src)
    if not player then return end

    local groupName = player.PlayerData.metadata['zh_group_name'] or "UNALIGNED"
    if groupName == "UNALIGNED" then
        return TriggerClientEvent('ox_lib:notify', src, { title = 'ACCESS_DENIED', description = 'You must align with a Syndicate Cell first!', type = 'error' })
    end

    if not TurfSectors[sectorKey] then return end

    local sector = TurfSectors[sectorKey]
    local oldOwner = sector.currentOwner

    if oldOwner == groupName then
        return TriggerClientEvent('ox_lib:notify', src, { title = 'SECURED', description = 'Your cell already controls this sector.', type = 'inform' })
    end

    sector.currentOwner = groupName
    
    pcall(function()
        exports['zh-oasis-hub']:AddXP(src, 750, "Sector Claimed: " .. sector.label)
    end)

    local claimMsg = string.format("^3[TURF CONQUEST]^7 Cell ^2%s^7 has claimed the ^3%s^7 sector from ^1%s^7!", groupName, sector.label, oldOwner)
    TriggerClientEvent('chat:addMessage', -1, { args = { claimMsg } })

    TriggerClientEvent('zh-oasis:client:syncTurfBlips', -1, TurfSectors)
end)

exports('GetClaimedSectorBonus', function(playerCoords, playerGroup)
    if not playerGroup or playerGroup == "UNALIGNED" then return 1.0 end
    
    local closestDist = 50.0
    for key, sector in pairs(TurfSectors) do
        local dist = #(playerCoords - sector.coords)
        if dist < closestDist then
            if sector.currentOwner == playerGroup then
                return 1.20 -- +20% Bonus!
            end
        end
    end
    return 1.0
end)

-- Unified settings telemetry callback
lib.callback.register('zh-oasis:server:getUnifiedSettings', function(source)
    local player = qbx:GetPlayer(source)
    if not player then return nil end

    local cid = player.PlayerData.citizenid
    local groupName = player.PlayerData.metadata['zh_group_name'] or "UNALIGNED"

    -- Faction Standing
    local drugRep = player.PlayerData.metadata['zh_rep_drugdealer'] or player.PlayerData.metadata['zh_drug_rep'] or 0
    local drugSales = player.PlayerData.metadata['zh_drug_sales_revenue'] or 0
    local bmRep = player.PlayerData.metadata['zh_rep_blackmarket'] or 0
    local missionsWon = player.PlayerData.metadata['zh_missions_completed'] or 0

    local group = SyndicateGroups[groupName]

    -- Locate closest safehouse
    local ped = GetPlayerPed(source)
    local pCoords = GetEntityCoords(ped)
    local closestHouse = nil
    
    local SafehouseTemplates = {
        paleto = { address = "104 Paleto Boulevard", label = "Paleto Bay Safehouse", coords = vec3(-125.0, 6420.0, 31.0) },
        sandy = { address = "805 Cholla Springs", label = "Sandy Shores Hideout", coords = vec3(1980.0, 3810.0, 32.0) },
        rockford = { address = "3020 Rockford Hills", label = "Rockford Hills Mansion", coords = vec3(-1080.0, -250.0, 37.0) },
        vespucci = { address = "202 Vespucci Beachfront", label = "Vespucci Haven", coords = vec3(-1180.0, -1450.0, 4.0) }
    }
    
    for key, template in pairs(SafehouseTemplates) do
        if #(pCoords - template.coords) < 35.0 then
            closestHouse = {
                key = key,
                label = template.label,
                address = template.address
            }
            break
        end
    end

    local closestHouseUpgrades = nil
    if closestHouse then
        local prop = MySQL.single.await("SELECT interior_data FROM zh_realestate_properties WHERE address = ? LIMIT 1", { closestHouse.address })
        if prop then
            closestHouseUpgrades = json.decode(prop.interior_data) or { cctv = false, deadbolt = false, vault = false }
        end
    end

    return {
        groupName = groupName,
        leader = group and group.leader or nil,
        members = group and group.members or {},
        revenue = group and group.revenue or 0,
        currentStep = group and group.currentStep or 1,
        
        drugRep = drugRep,
        drugSales = drugSales,
        bmRep = bmRep,
        missionsWon = missionsWon,

        closestHouse = closestHouse,
        closestHouseUpgrades = closestHouseUpgrades
    }
end)
