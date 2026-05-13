-- Phone Number Intercepting
exports.ox_target:addGlobalPlayer({
    {
        label = "Intercept Phone Signal",
        icon = "fas fa-tower-broadcast",
        item = "phone_interceptor",
        onSelect = function(data)
            InterceptPhone(data.entity)
        end
    }
})

function InterceptPhone(entity)
    if lib.progressBar({
        duration = 10000,
        label = "Sniffing GSM packets...",
        useWhileDead = false,
        canCancel = true,
        anim = { dict = 'anim@amb@clubhouse@tutorial@bkr_tut_ig3@', clip = 'machinery_loop_worker' }
    }) then
        local serverId = GetPlayerServerId(NetworkGetPlayerIndexFromPed(entity))
        TriggerServerEvent('zh-darkweb:server:getPhoneNumber', serverId)
    end
end

-- Keyfob Hacking
exports.ox_target:addGlobalVehicle({
    {
        label = "Clone Keyfob Signal",
        icon = "fas fa-key",
        item = "keyfob_cloner",
        onSelect = function(data)
            CloneKeyfob(data.entity)
        end
    }
})

function CloneKeyfob(entity)
    if lib.progressBar({
        duration = 15000,
        label = "Cloning rolling code...",
        useWhileDead = false,
        canCancel = true,
        anim = { dict = 'anim@amb@business@weed@weed_inspecting_lo_med_hi@', clip = 'weed_stand_checkitem_lookat_hi_npc' }
    }) then
        exports['ultra-voltlab']:Begin(function(result)
            if result == 1 then
                local plate = GetVehicleNumberPlateText(entity)
                TriggerEvent('vehiclekeys:client:SetOwner', plate) -- Standard key system event
                lib.notify({title = 'Signal Cloned', description = 'Vehicle access granted.', type = 'success'})
            end
        end)
    end
end
