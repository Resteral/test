local activeTraces = {}
local HACKING_XP_PER_LEVEL = 500

-- Skill Tree Configuration
local SKILL_TREE = {
    range = { label = "Signal Range", max = 5, baseBenefit = 2.0, perkPerLevel = 1.5 },
    speed = { label = "Processing Speed", max = 5, baseBenefit = 0, perkPerLevel = 10 }, -- 10% reduction per level
    stealth = { label = "Stealth/Encryption", max = 5, baseBenefit = 0, perkPerLevel = 15 } -- 15% more time before trace
}

-- Add Hacking XP
RegisterNetEvent('zh-hacker:server:addXP', function(amount)
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end

    local metadata = player.PlayerData.metadata
    local xp = metadata['hacking_xp'] or 0
    local level = metadata['hacking_level'] or 1
    local skillPoints = metadata['hacking_skill_points'] or 0

    xp = xp + amount
    local leveledUp = false

    while xp >= (level * HACKING_XP_PER_LEVEL) do
        xp = xp - (level * HACKING_XP_PER_LEVEL)
        level = level + 1
        skillPoints = skillPoints + 1
        leveledUp = true
    end

    player.Functions.SetMetaData('hacking_xp', xp)
    player.Functions.SetMetaData('hacking_level', level)
    player.Functions.SetMetaData('hacking_skill_points', skillPoints)

    if leveledUp then
        exports.qbx_core:Notify(src, "HACKING LEVEL UP! You reached Level " .. level .. " and earned 1 Skill Point.", "success")
    end
    
    exports.qbx_core:Notify(src, string.format("+%d Hacking XP", amount), "inform")
end)

-- Upgrade Skill
RegisterNetEvent('zh-hacker:server:upgradeSkill', function(skillId)
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end

    local metadata = player.PlayerData.metadata
    local skillPoints = metadata['hacking_skill_points'] or 0
    local skills = metadata['hacking_skills'] or { range = 0, speed = 0, stealth = 0 }

    if skillPoints <= 0 then
        exports.qbx_core:Notify(src, "You do not have any skill points available.", "error")
        return
    end

    if not SKILL_TREE[skillId] then return end
    
    local currentLevel = skills[skillId] or 0
    if currentLevel >= SKILL_TREE[skillId].max then
        exports.qbx_core:Notify(src, "This skill is already at max level.", "error")
        return
    end

    skills[skillId] = currentLevel + 1
    skillPoints = skillPoints - 1

    player.Functions.SetMetaData('hacking_skills', skills)
    player.Functions.SetMetaData('hacking_skill_points', skillPoints)

    exports.qbx_core:Notify(src, string.format("Upgraded %s to Level %d.", SKILL_TREE[skillId].label, skills[skillId]), "success")
end)

lib.callback.register('zh-hacker:server:getHackingData', function(source)
    local player = exports.qbx_core:GetPlayer(source)
    if not player then return nil end
    
    return {
        xp = player.PlayerData.metadata['hacking_xp'] or 0,
        level = player.PlayerData.metadata['hacking_level'] or 1,
        points = player.PlayerData.metadata['hacking_skill_points'] or 0,
        skills = player.PlayerData.metadata['hacking_skills'] or { range = 0, speed = 0, stealth = 0 },
        nextLevelXP = (player.PlayerData.metadata['hacking_level'] or 1) * HACKING_XP_PER_LEVEL
    }
end)

RegisterNetEvent('zh-hacker-os:server:cc_skim', function()
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end

    -- Siphon Funds ($100 - $500)
    local amount = math.random(100, 500)
    player.Functions.AddMoney('cash', amount, 'cc-skim')
    exports.qbx_core:Notify(src, 'Account breached. Successfully siphoned $' .. amount .. '.', 'success')

    -- Hacking XP
    TriggerEvent('zh-hacker:server:addXP', 50)

    -- Leave a Trace (Location of the hacker)
    local coords = GetEntityCoords(GetPlayerPed(src))
    local traceId = #activeTraces + 1
    activeTraces[traceId] = {
        id = traceId,
        coords = coords,
        time = os.time()
    }

    -- Global notification for other hackers/police
    TriggerClientEvent('zh-hacker-os:client:signalDetected', -1, coords)
    exports.txAdmin:logger(('Player %s performed a CC Skim at %s'):format(GetPlayerName(src), coords))
end)

lib.callback.register('zh-hacker-os:server:getActiveTraces', function()
    -- Only return traces from the last 15 minutes
    local validTraces = {}
    local now = os.time()
    for _, trace in pairs(activeTraces) do
        if now - trace.time < 900 then
            table.insert(validTraces, trace)
        end
    end
    return validTraces
end)

