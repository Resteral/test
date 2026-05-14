-- ZH Oasis Hub: Group Banking & Blood Money Laundering
local GroupAccounts = {} -- { [groupId] = { balance = 0, leader = cid, managers = {cid1, cid2...} } }

-- Load group accounts from DB on startup
CreateThread(function()
    Wait(1000)
    MySQL.query([[
        CREATE TABLE IF NOT EXISTS `zh_group_accounts` (
            `group_id` VARCHAR(50) PRIMARY KEY,
            `balance` INT DEFAULT 0,
            `leader_cid` VARCHAR(50) DEFAULT NULL,
            `managers` LONGTEXT DEFAULT '[]'
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
    ]])
    local results = MySQL.query.await('SELECT * FROM zh_group_accounts')
    if results then
        for _, row in ipairs(results) do
            GroupAccounts[row.group_id] = {
                balance = row.balance,
                leader = row.leader_cid,
                managers = json.decode(row.managers or '[]')
            }
        end
    end
end)

-- Save helper
local function SaveGroupAccount(groupId)
    local data = GroupAccounts[groupId]
    if not data then return end
    MySQL.update('INSERT INTO zh_group_accounts (group_id, balance, leader_cid, managers) VALUES (?, ?, ?, ?) ON DUPLICATE KEY UPDATE balance = ?, managers = ?', 
    {groupId, data.balance, data.leader, json.encode(data.managers), data.balance, json.encode(data.managers)})
end

-- ============================================================================
-- GROUP BANKING EXPORTS
-- ============================================================================

exports('GetGroupBalance', function(groupId)
    return GroupAccounts[groupId] and GroupAccounts[groupId].balance or 0
end)

exports('AddGroupFunds', function(groupId, amount)
    if not GroupAccounts[groupId] then return false end
    GroupAccounts[groupId].balance = GroupAccounts[groupId].balance + amount
    SaveGroupAccount(groupId)
    return true
end)

exports('RemoveGroupFunds', function(groupId, amount)
    if not GroupAccounts[groupId] or GroupAccounts[groupId].balance < amount then return false end
    GroupAccounts[groupId].balance = GroupAccounts[groupId].balance - amount
    SaveGroupAccount(groupId)
    return true
end)

-- ============================================================================
-- LAUNDERING PIPELINE
-- ============================================================================

-- Wash Blood Money (Slow, contributes to group stash)
RegisterNetEvent('zh-oasis:server:washBloodMoney', function(groupId, amount)
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end

    local bloodCount = exports.ox_inventory:GetItemCount(src, 'blood_money')
    local toWash = math.min(amount, bloodCount)

    if toWash <= 0 then return end

    exports.ox_inventory:RemoveItem(src, 'blood_money', toWash)

    -- Laundering takes time (Simulated here, could be a real timer)
    exports.qbx_core:Notify(src, "Laundering blood money... this will take significant time.", "inform")
    
    SetTimeout(300000, function() -- 5 minutes for blood money
        local netAmount = math.floor(toWash * 0.8) -- 20% "wash fee"
        local groupCut = math.floor(netAmount * 0.15) -- 15% goes to permanent gang stash
        local playerAmount = netAmount - groupCut

        -- Add to player bank
        player.Functions.AddMoney('bank', playerAmount, "Washed Blood Money")
        
        -- Add to group stash
        if GroupAccounts[groupId] then
            GroupAccounts[groupId].balance = GroupAccounts[groupId].balance + groupCut
            SaveGroupAccount(groupId)
            exports.qbx_core:Notify(src, string.format("Washing complete. Received $%d. Group Stash +$%d.", playerAmount, groupCut), "success")
        else
            exports.qbx_core:Notify(src, string.format("Washing complete. Received $%d. (No group found for stash cut)", playerAmount), "success")
        end
    end)
end)

-- Wash Dirty Money (Quick, no group stash contribution)
RegisterNetEvent('zh-oasis:server:washDirtyMoney', function(amount)
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end

    local dirtyCount = player.PlayerData.money['black_money'] or 0
    local toWash = math.min(amount, dirtyCount)

    if toWash <= 0 then return end

    player.Functions.RemoveMoney('black_money', toWash, "Dirty money wash")

    exports.qbx_core:Notify(src, "Washing dirty money... (Express Service)", "inform")

    SetTimeout(30000, function() -- 30 seconds for dirty money
        local washed = math.floor(toWash * 0.9) -- 10% wash fee
        player.Functions.AddMoney('bank', washed, "Washed Dirty Money")
        exports.qbx_core:Notify(src, string.format("Dirty money washed. Received $%d clean.", washed), "success")
    end)
end)

-- ============================================================================
-- BANK ACCESS (Group Management)
-- ============================================================================

RegisterNetEvent('zh-oasis:server:manageGroupAccount', function(action, targetCid)
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end
    
    local groupId = player.PlayerData.job.name -- Assuming group is tied to job
    local group = GroupAccounts[groupId]
    
    if not group or group.leader ~= player.PlayerData.citizenid then
        exports.qbx_core:Notify(src, "You are not the leader of this group account.", "error")
        return
    end

    if action == 'addManager' then
        if #group.managers >= 4 then
            exports.qbx_core:Notify(src, "Maximum of 4 managers reached.", "error")
            return
        end
        table.insert(group.managers, targetCid)
        SaveGroupAccount(groupId)
        exports.qbx_core:Notify(src, "Manager added.", "success")
    elseif action == 'removeManager' then
        for i, cid in ipairs(group.managers) do
            if cid == targetCid then
                table.remove(group.managers, i)
                SaveGroupAccount(groupId)
                exports.qbx_core:Notify(src, "Manager removed.", "success")
                return
            end
        end
    end
end)
