local playerSettings = {}

RegisterNetEvent('zh-threats:server:toggleSetting', function(setting)
    local src = source
    local cid = exports.qbx_core:GetPlayer(src).PlayerData.citizenid
    
    playerSettings[cid] = playerSettings[cid] or { mobile_alerts = true, syndicate_sync = false, discord_logs = true }
    playerSettings[cid][setting] = not playerSettings[cid][setting]
end)

RegisterNetEvent('zh-threats:server:reportThreat', function(propertyId, ownerCid, msg, group)
    local settings = playerSettings[ownerCid] or { mobile_alerts = true, syndicate_sync = true, discord_logs = true }

    if settings.mobile_alerts then
        local ownerSrc = exports.qbx_core:GetSource(ownerCid)
        if ownerSrc then
            TriggerClientEvent('zh-phone:client:CustomNotification', ownerSrc, {
                title = "THREAT MONITOR",
                content = msg,
                icon = "triangle-exclamation",
                color = "#ffa500"
            })
        end
    end

    if settings.syndicate_sync and group then
        TriggerEvent('zh-syndicate:server:notifyGroup', group, msg)
    end

    if settings.discord_logs then
        -- Trigger Global Discord Webhook
        exports['zh-warehouses']:SendToDiscord("Business Threat Detected", msg, 16753920)
    end
end)
