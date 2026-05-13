-- ZH Hacker OS: Radio Espionage (Eavesdropping)
local activeBug = nil

-- Plant Bug on Person
exports.ox_target:addGlobalPlayer({
    {
        label = "Plant Radio Bug",
        icon = "fas fa-microchip",
        item = "radio_bug",
        onSelect = function(data)
            local targetServerId = GetPlayerServerId(NetworkGetPlayerIndexFromPed(data.entity))
            PlantRadioBug(targetServerId)
        end
    }
})

function PlantRadioBug(targetId)
    if lib.progressBar({
        duration = 3000,
        label = 'Planting Miniature Bug...',
        useWhileDead = false,
        canCancel = true,
        anim = { dict = 'mp_arresting', clip = 'a_uncuff' }
    }) then
        lib.callback('zh-hacker:server:getRadioChannel', false, function(channel)
            if channel and channel > 0 then
                activeBug = channel
                exports['pma-voice']:setRadioChannel(channel)
                exports['pma-voice']:setVoiceState('radioEnabled', false) -- Ensure Spy is muted
                exports.qbx_core:Notify("Bug Planted. Frequency Intercepted: " .. channel, "success")
            else
                exports.qbx_core:Notify("Target is not on an active radio frequency.", "error")
            end
        end, targetId)
    end
end

-- Monitor Channel
CreateThread(function()
    while true do
        Wait(5000)
        if activeBug then
            -- If spy manually changes channel, lose the bug
            if exports['pma-voice']:getRadioChannel() ~= activeBug then
                activeBug = nil
                exports.qbx_core:Notify("Radio Bug Signal Lost.", "inform")
            end
        end
    end
end)
