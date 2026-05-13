local houses = {}

-- Helper to check if production should run
function CanProduce(ownerCid)
    local player = exports.qbx_core:GetPlayerByCitizenId(ownerCid)
    if player then return true end -- Owner is online

    -- Check for Group Hideout Persistence
    local house = MySQL.single.await('SELECT group_name, is_hideout FROM zh_houses WHERE owner_cid = ?', { ownerCid })
    if house and house.is_hideout and house.group_name then
        local groupMembers = exports.qbx_core:GetPlayers()
        for _, src in ipairs(groupMembers) do
            local member = exports.qbx_core:GetPlayer(src)
            if member and member.PlayerData.gang.name == house.group_name then
                return true -- A group member is online, keep production running!
            end
        end
    end

    return false -- No one is home, shutdown production.
end

exports('CanProduce', CanProduce)

-- Raid Protection
lib.callback.register('zh-housing:server:canRaid', function(source, houseId)
    local house = MySQL.single.await('SELECT owner_cid FROM zh_houses WHERE id = ?', { houseId })
    if not house then return false end

    local owner = exports.qbx_core:GetPlayerByCitizenId(house.owner_cid)
    if not owner then
        return false, "Property owner is currently offline. Anti-offline raid protection is ACTIVE."
    end

    return true
end)
