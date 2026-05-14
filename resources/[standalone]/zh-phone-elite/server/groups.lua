local qbx = exports.qbx_core

-- Initialize Tables
MySQL.ready(function()
    MySQL.query([[
        CREATE TABLE IF NOT EXISTS zh_groups (
            id INT AUTO_INCREMENT PRIMARY KEY,
            name VARCHAR(50) NOT NULL,
            owner VARCHAR(50) NOT NULL,
            icon VARCHAR(50) DEFAULT 'fas fa-users',
            recruiting TINYINT(1) DEFAULT 1,
            xp INT DEFAULT 0
        )
    ]])
    MySQL.query([[
        CREATE TABLE IF NOT EXISTS zh_group_members (
            group_id INT,
            citizenid VARCHAR(50),
            rank INT DEFAULT 0,
            PRIMARY KEY (group_id, citizenid)
        )
    ]])
end)

-- Callbacks
lib.callback.register('zh-groups:server:getMyGroup', function(source)
    local src = source
    local player = qbx:GetPlayer(src)
    local cid = player.PlayerData.citizenid

    local memberInfo = MySQL.single.await('SELECT * FROM zh_group_members WHERE citizenid = ?', {cid})
    if not memberInfo then return nil end

    local groupInfo = MySQL.single.await('SELECT * FROM zh_groups WHERE id = ?', {memberInfo.group_id})
    if groupInfo then
        groupInfo.rank = memberInfo.rank
        groupInfo.members = MySQL.scalar.await('SELECT COUNT(*) FROM zh_group_members WHERE group_id = ?', {groupInfo.id})
    end
    return groupInfo
end)

lib.callback.register('zh-groups:server:getAvailableGroups', function(source)
    return MySQL.query.await('SELECT * FROM zh_groups WHERE recruiting = 1')
end)

-- Events
RegisterNetEvent('zh-groups:server:createGroup', function(name)
    local src = source
    local player = qbx:GetPlayer(src)
    local cid = player.PlayerData.citizenid

    -- Check if already in a group
    local existing = MySQL.scalar.await('SELECT group_id FROM zh_group_members WHERE citizenid = ?', {cid})
    if existing then return qbx:Notify(src, 'You are already in a syndicate.', 'error') end

    local id = MySQL.insert.await('INSERT INTO zh_groups (name, owner) VALUES (?, ?)', {name, cid})
    if id then
        MySQL.insert.await('INSERT INTO zh_group_members (group_id, citizenid, rank) VALUES (?, ?, ?)', {id, cid, 2}) -- Rank 2 is Owner
        qbx:Notify(src, 'Syndicate "' .. name .. '" established.', 'success')
    end
end)

RegisterNetEvent('zh-groups:server:updateGroup', function(data)
    local src = source
    local player = qbx:GetPlayer(src)
    local cid = player.PlayerData.citizenid

    local member = MySQL.single.await('SELECT * FROM zh_group_members WHERE citizenid = ?', {cid})
    if not member or member.rank < 1 then return end -- Must be Officer/Owner

    MySQL.update.await('UPDATE zh_groups SET name = ?, icon = ?, recruiting = ? WHERE id = ?', {
        data.name, data.icon, data.recruiting and 1 or 0, member.group_id
    })
    qbx:Notify(src, 'Syndicate records updated.', 'success')
end)

RegisterNetEvent('zh-groups:server:joinGroup', function(groupId)
    local src = source
    local player = qbx:GetPlayer(src)
    local cid = player.PlayerData.citizenid

    local existing = MySQL.scalar.await('SELECT group_id FROM zh_group_members WHERE citizenid = ?', {cid})
    if existing then return qbx:Notify(src, 'You are already in a syndicate.', 'error') end

    MySQL.insert.await('INSERT INTO zh_group_members (group_id, citizenid) VALUES (?, ?)', {groupId, cid})
    qbx:Notify(src, 'Joined Syndicate.', 'success')
end)

lib.callback.register('zh-groups:server:getLeaderboard', function(source)
    return MySQL.query.await('SELECT name, xp, icon FROM zh_groups ORDER BY xp DESC LIMIT 10')
end)
