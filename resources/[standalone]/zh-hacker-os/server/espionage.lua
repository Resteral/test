-- ZH Hacker OS: Radio Espionage Server Logic
local activeBugs = {} -- [targetId] = spyId

lib.callback.register('zh-hacker:server:getRadioChannel', function(source, targetId)
    local targetSource = tonumber(targetId)
    if not targetSource then return 0 end
    
    local channel = Player(targetSource).state.radioChannel or 0
    if channel > 0 then
        activeBugs[targetSource] = source
    end
    return channel
end)

-- Bug Sweep Logic
RegisterNetEvent('zh-hacker:server:sweepBugs', function()
    local src = source
    if activeBugs[src] then
        local spyId = activeBugs[src]
        activeBugs[src] = nil
        
        -- Notify the Spy
        TriggerClientEvent('qbx_core:client:Notify', spyId, "BUG_SIGNAL_TERMINATED: Counter-measures detected.", "error")
        TriggerClientEvent('zh-hacker:client:terminateEavesdrop', spyId)
        
        exports.qbx_core:Notify(src, "Bug Found and Terminated. Signal clear.", "success")
    else
        exports.qbx_core:Notify(src, "No active bugs detected in this sector.", "inform")
    end
end)
