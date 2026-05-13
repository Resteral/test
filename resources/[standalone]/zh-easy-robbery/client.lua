-- Target all Cash Registers
exports.ox_target:addModel(`prop_till_01`, {
    {
        label = "Loot Register",
        icon = "fas fa-sack-dollar",
        onSelect = function(data)
            RobRegister(data.entity)
        end
    }
})

-- Backroom Heist Logic
local hasAccessCode = false

-- Office Computer
exports.ox_target:addModel({`prop_monitor_01`, `prop_laptop_01`}, {
    {
        label = "Extract Admin Code",
        icon = "fas fa-usb",
        item = "encrypted_usb",
        onSelect = function()
            ExtractCode()
        end
    }
})

function ExtractCode()
    if lib.progressBar({
        duration = 10000,
        label = "Extracting data to USB...",
        useWhileDead = false,
        canCancel = true,
        anim = { dict = 'anim@amb@business@weed@weed_inspecting_lo_med_hi@', clip = 'weed_stand_checkitem_lookat_hi_npc' }
    }) then
        exports['ultra-voltlab']:Begin(function(result)
            if result == 1 then
                hasAccessCode = true
                lib.notify({title = 'Success', description = 'Access code extracted to USB.', type = 'success'})
            end
        end)
    end
end

-- Store Safe
exports.ox_target:addModel(`prop_ld_int_safe_01`, {
    {
        label = "Bypass Safe Terminal",
        icon = "fas fa-keyboard",
        item = "hacking_laptop",
        onSelect = function(data)
            RobSafe(data.entity)
        end,
        canInteract = function()
            return hasAccessCode
        end
    }
})

function RobSafe(entity)
    if not hasAccessCode then return end

    exports['mhacking']:ShowHacking()
    exports['mhacking']:Start(6, 30, function(success)
        exports['mhacking']:HideHacking()
        if success then
            if lib.progressBar({
                duration = 20000,
                label = "Brute forcing safe combination...",
                useWhileDead = false,
                canCancel = true,
                anim = { dict = 'anim@amb@business@weed@weed_inspecting_lo_med_hi@', clip = 'weed_stand_checkitem_lookat_hi_npc' }
            }) then
                hasAccessCode = false
                TriggerServerEvent('zh-robbery:server:lootSafe', GetEntityCoords(entity))
            end
        end
    end)
end

function RobRegister(entity)
    local ped = cache.ped
    
    -- Trigger Security Minigame
    exports['mhacking']:ShowHacking()
    exports['mhacking']:Start(4, 20, function(success)
        exports['mhacking']:HideHacking()
        if success then
            if lib.progressBar({
                duration = 8000,
                label = "Prying open register...",
                useWhileDead = false,
                canCancel = true,
                anim = { dict = 'anim@amb@business@weed@weed_inspecting_lo_med_hi@', clip = 'weed_stand_checkitem_lookat_hi_npc' }
            }) then
                TriggerServerEvent('zh-robbery:server:lootRegister', GetEntityCoords(entity))
            end
        else
            lib.notify({title = 'Lockdown', description = 'Security system locked. Move away.', type = 'error'})
            TriggerServerEvent('zh-robbery:server:failedRegister', GetEntityCoords(entity))
        end
    end)
end
