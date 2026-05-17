-- ============================================
-- PROGRESSION SYSTEM - Client
-- Stats sync, level-up notifications
-- ============================================
local PlayerStats = nil

-- ============================================
-- REQUEST ON SPAWN
-- ============================================
CreateThread(function()
    Wait(5000)
    TriggerServerEvent('cc:server:requestStats')
end)

-- ============================================
-- SYNC STATS
-- ============================================
RegisterNetEvent('cc:client:syncStats', function(stats)
    PlayerStats = stats
    SendNUIMessage({
        action = 'syncStats',
        stats = stats,
    })
end)

-- ============================================
-- LEVEL UP NOTIFICATION
-- ============================================
RegisterNetEvent('cc:client:levelUp', function(skillName, newLevel)
    local skillDef = CC.Config.Progression.Skills[skillName]
    local label = skillDef and skillDef.label or skillName

    -- GTA notification
    SetNotificationTextEntry("STRING")
    AddTextComponentSubstringPlayerName("~g~LEVEL UP! ~w~" .. label .. " is now level ~y~" .. newLevel)
    DrawNotification(false, false)

    -- Send to NUI for fancier display
    SendNUIMessage({
        action = 'levelUp',
        skill = skillName,
        level = newLevel,
        label = label,
    })

    -- Play sound
    PlaySoundFrontend(-1, "RANK_UP", "HUD_AWARDS", false)
end)

-- ============================================
-- NUI CALLBACKS
-- ============================================
RegisterNUICallback('requestStats', function(data, cb)
    TriggerServerEvent('cc:server:requestStats')
    cb('ok')
end)

RegisterNUICallback('equip', function(data, cb)
    TriggerServerEvent('cc:server:equip', data.slot, data.item)
    cb('ok')
end)

RegisterNUICallback('unequip', function(data, cb)
    TriggerServerEvent('cc:server:equip', data.slot, nil)
    cb('ok')
end)

-- ============================================
-- EXPORTS
-- ============================================
exports('GetPlayerStats', function()
    return PlayerStats
end)

exports('GetSkillLevel', function(skillName)
    if not PlayerStats or not PlayerStats.skills or not PlayerStats.skills[skillName] then
        return 1
    end
    return PlayerStats.skills[skillName].level
end)
