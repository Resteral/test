local turfs = {
    { id = 'vespucci', name = 'Vespucci Beach', coords = vector3(-1222.0, -1500.0, 4.0), radius = 150.0, bonus = '+10% Sell Price' },
    { id = 'grove', name = 'Grove Street', coords = vector3(100.0, -1900.0, 20.0), radius = 100.0, bonus = '+20% Growth Speed' },
    { id = 'sandy', name = 'Sandy Shores', coords = vector3(1900.0, 3700.0, 32.0), radius = 200.0, bonus = '+15% Purity' }
}

local turfControl = {} -- turfId -> { groupId, influence }

-- Initialize turf status
for _, t in ipairs(turfs) do
    turfControl[t.id] = { groupId = nil, influence = 0 }
end

-- Logic to increase influence
-- This could be triggered by selling drugs in the area
RegisterNetEvent('zh-turfs:server:activityInTurf', function(turfId, amount)
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end

    local groupId, group = exports['zh-turfs']:GetPlayerGroup(player.PlayerData.citizenid)
    if not groupId then return end

    local current = turfControl[turfId]
    if current.groupId == groupId then
        current.influence = math.min(100, current.influence + amount)
    else
        current.influence = current.influence - amount
        if current.influence <= 0 then
            current.groupId = groupId
            current.influence = amount
            TriggerClientEvent('ox_lib:notify', -1, {
                title = 'Turf Update',
                description = group.name .. ' has taken control of ' .. turfId,
                type = 'warning'
            })
        end
    end
end)

-- Fetch for NUI
exports('GetTurfs', function()
    local data = {}
    for _, t in ipairs(turfs) do
        local control = turfControl[t.id]
        local groupName = 'Neutral'
        if control.groupId and groups[control.groupId] then
            groupName = groups[control.groupId].name
        end

        table.insert(data, {
            id = t.id,
            name = t.name,
            controlledBy = groupName,
            bonus = t.bonus,
            coords = t.coords
        })
    end
    return data
end)
