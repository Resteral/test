local groups = {} -- groupId -> { name, leader, members = { [cid] = rank } }
local invites = {} -- targetCid -> { groupId, senderName, groupName }

-- Load groups from DB
CreateThread(function()
    while not MySQL do Wait(100) end
    MySQL.query([[
        CREATE TABLE IF NOT EXISTS `zh_turf_groups` (
            `id` INT NOT NULL AUTO_INCREMENT,
            `name` VARCHAR(50) NOT NULL,
            `leader` VARCHAR(50) NOT NULL,
            `points` INT DEFAULT 0,
            `hideout_coords` TEXT DEFAULT NULL,
            `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
            PRIMARY KEY (`id`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
    ]])

    MySQL.query([[
        CREATE TABLE IF NOT EXISTS `zh_turf_members` (
            `group_id` INT NOT NULL,
            `citizenid` VARCHAR(50) NOT NULL,
            `rank` VARCHAR(20) DEFAULT 'Member',
            `joined_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
            PRIMARY KEY (`group_id`, `citizenid`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
    ]])

    Wait(1000)
    LoadGroups()
end)

function LoadGroups()
    local dbGroups = MySQL.query.await('SELECT * FROM zh_turf_groups')
    if not dbGroups then return end

    for _, g in ipairs(dbGroups) do
        groups[g.id] = {
            name = g.name,
            leader = g.leader,
            points = g.points or 0,
            hideout = g.hideout_coords and json.decode(g.hideout_coords) or nil,
            members = {}
        }
        
        -- Register group stash
        exports.ox_inventory:RegisterStash('hideout_' .. g.id, 'Group Hideout: ' .. g.name, 100, 500000)
        
        local dbMembers = MySQL.query.await('SELECT * FROM zh_turf_members WHERE group_id = ?', { g.id })
        if dbMembers then
            for _, m in ipairs(dbMembers) do
                groups[g.id].members[m.citizenid] = m.rank
            end
        end
    end
    print('[ZH-Turfs] Loaded ' .. #dbGroups .. ' groups.')
end

-- API
function GetPlayerGroup(citizenid)
    for groupId, group in pairs(groups) do
        if group.members[citizenid] then
            return groupId, group
        end
    end
    return nil
end

function AddGroupPoints(groupId, amount)
    if groups[groupId] then
        groups[groupId].points = groups[groupId].points + amount
        MySQL.update('UPDATE zh_turf_groups SET points = ? WHERE id = ?', { groups[groupId].points, groupId })
        print('[ZH-Turfs] Added ' .. amount .. ' points to group ' .. groups[groupId].name)
    end
end

RegisterNetEvent('zh-turfs:server:placeHideout', function(coords)
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end

    local groupId, group = GetPlayerGroup(player.PlayerData.citizenid)
    if not groupId then return end
    
    if group.leader ~= player.PlayerData.citizenid then
        exports.qbx_core:Notify(src, 'Only the group leader can place a hideout.', 'error')
        return
    end

    groups[groupId].hideout = coords
    MySQL.update('UPDATE zh_turf_groups SET hideout_coords = ? WHERE id = ?', { json.encode(coords), groupId })
    
    exports.qbx_core:Notify(src, 'Hideout established! All members can now see it on their GPS.', 'success')
    TriggerClientEvent('zh-turfs:client:syncHideouts', -1, groups)
end)

RegisterNetEvent('zh-turfs:server:enterHideout', function()
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end

    local groupId, group = GetPlayerGroup(player.PlayerData.citizenid)
    if not groupId or not group.hideout then return end

    -- Teleport to bucketed interior
    -- Interior Coords: vector3(265.9, -1007.4, -101.0)
    SetPlayerRoutingBucket(src, 1000 + groupId)
    SetEntityCoords(GetPlayerPed(src), 265.9, -1007.4, -101.0)
    exports.qbx_core:Notify(src, 'Entering group hideout...', 'inform')
end)

RegisterNetEvent('zh-turfs:server:exitHideout', function()
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end

    local groupId, group = GetPlayerGroup(player.PlayerData.citizenid)
    if not groupId or not group.hideout then return end

    SetPlayerRoutingBucket(src, 0)
    SetEntityCoords(GetPlayerPed(src), group.hideout.x, group.hideout.y, group.hideout.z)
end)

function GetGroupData(groupId)
    return groups[groupId]
end

function GetGroupLeaderboard()
    local list = {}
    for id, g in pairs(groups) do
        table.insert(list, {
            id = id,
            name = g.name,
            points = g.points or 0,
            members = 0 -- Count members
        })
        for _ in pairs(g.members) do list[#list].members = list[#list].members + 1 end
    end
    table.sort(list, function(a, b) return a.points > b.points end)
    return list
end

exports('GetPlayerGroup', GetPlayerGroup)
exports('AddGroupPoints', AddGroupPoints)
exports('GetGroupData', GetGroupData)
exports('GetGroupLeaderboard', GetGroupLeaderboard)

-- NUI Callbacks
RegisterNetEvent('zh-turfs:server:renameGroup', function(newName)
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end

    local groupId, group = GetPlayerGroup(player.PlayerData.citizenid)
    if not groupId or group.members[player.PlayerData.citizenid] ~= 'Leader' then
        exports.qbx_core:Notify(src, 'Only the leader can rename the group!', 'error')
        return
    end

    if #newName < 3 or #newName > 20 then
        exports.qbx_core:Notify(src, 'Group name must be between 3 and 20 characters.', 'error')
        return
    end

    groups[groupId].name = newName
    MySQL.update('UPDATE zh_turf_groups SET name = ? WHERE id = ?', { newName, groupId })
    
    exports.qbx_core:Notify(src, 'Group renamed to ' .. newName, 'success')
    TriggerClientEvent('zh-turfs:client:updateUI', -1) -- Update for everyone to see new name on turfs
end)

RegisterNetEvent('zh-turfs:server:createGroup', function(name)
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end

    local cid = player.PlayerData.citizenid
    if GetPlayerGroup(cid) then
        exports.qbx_core:Notify(src, 'You are already in a group!', 'error')
        return
    end

    local id = MySQL.insert.await('INSERT INTO zh_turf_groups (name, leader) VALUES (?, ?)', { name, cid })
    MySQL.insert.await('INSERT INTO zh_turf_members (group_id, citizenid, rank) VALUES (?, ?, ?)', { id, cid, 'Leader' })

    groups[id] = {
        name = name,
        leader = cid,
        points = 0,
        members = { [cid] = 'Leader' }
    }

    exports.qbx_core:Notify(src, 'Group "' .. name .. '" established!', 'success')
    TriggerClientEvent('zh-turfs:client:updateUI', src)
end)

RegisterNetEvent('zh-turfs:server:sendInvite', function(targetId)
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    local target = exports.qbx_core:GetPlayer(targetId)
    
    if not player or not target then return end

    local groupId, group = GetPlayerGroup(player.PlayerData.citizenid)
    if not groupId or group.members[player.PlayerData.citizenid] ~= 'Leader' then
        exports.qbx_core:Notify(src, 'Only the leader can invite members!', 'error')
        return
    end

    local targetCid = target.PlayerData.citizenid
    if GetPlayerGroup(targetCid) then
        exports.qbx_core:Notify(src, 'Target is already in a group!', 'error')
        return
    end

    invites[targetCid] = {
        groupId = groupId,
        senderName = player.PlayerData.charinfo.firstname .. ' ' .. player.PlayerData.charinfo.lastname,
        groupName = group.name
    }

    exports.qbx_core:Notify(src, 'Invite sent to ' .. target.PlayerData.charinfo.firstname, 'success')
    exports.qbx_core:Notify(targetId, 'You have been invited to join ' .. group.name, 'inform')
    TriggerClientEvent('zh-turfs:client:updateUI', targetId)
end)

RegisterNetEvent('zh-turfs:server:acceptInvite', function()
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end

    local cid = player.PlayerData.citizenid
    local invite = invites[cid]
    if not invite then return end

    MySQL.insert.await('INSERT INTO zh_turf_members (group_id, citizenid, rank) VALUES (?, ?, ?)', { invite.groupId, cid, 'Member' })
    groups[invite.groupId].members[cid] = 'Member'
    
    invites[cid] = nil
    exports.qbx_core:Notify(src, 'You joined ' .. invite.groupName, 'success')
    TriggerClientEvent('zh-turfs:client:updateUI', src)
end)
