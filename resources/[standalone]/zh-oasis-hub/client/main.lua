-- ZH Oasis Hub: Central City Operations
local isHubOpen = false

RegisterCommand('oasis', function()
    OpenOasisHub()
end)

RegisterKeyMapping('oasis', 'Open Oasis Dashboard', 'keyboard', 'K')

function OpenOasisHub()
    if isHubOpen then return end
    
    isHubOpen = true
    SetNuiFocus(true, true)
    
    -- Fetch Stats for NUI
    local player = exports.qbx_core:GetPlayerData()
    lib.callback('zh-oasis:server:getXP', false, function(xp, level, vip)
        lib.callback('zh-oasis:server:getClaimedRewards', false, function(claimed)
            lib.callback('zh-turfs:server:getUIData', false, function(turfData)
                local payload = {
                    name = player.charinfo.firstname .. " " .. player.charinfo.lastname,
                    rep = xp,
                    level = level,
                    vip = vip,
                    money = player.money['bank'] or 0,
                    turfs = turfData.stats.turfCount or 0,
                    claimed = claimed,
                    turfList = turfData.businesses or {}
                }
                
                SendNUIMessage({
                    action = "openHub",
                    payload = payload
                })
            end)
        end)
    end)
end

RegisterNUICallback('claimReward', function(data, cb)
    TriggerServerEvent('zh-oasis:server:claimReward', data.level)
    cb('ok')
end)

RegisterNUICallback('close', function(data, cb)
    SetNuiFocus(false, false)
    isHubOpen = false
    cb('ok')
end)

-- Hub Navigation Notifications
RegisterNUICallback('trackTurf', function(data, cb)
    exports.qbx_core:Notify("Tactical waypoint set for " .. data.name, "success")
    cb('ok')
end)
