local lib = exports.ox_lib:load()

-- Tactical Extraction Logic
exports('use_adapter', function(data, slot)
    -- Must have a specifically HACKED usb (with software metadata)
    local usb = exports.ox_inventory:GetSlotWithItem(cache.serverId, 'security_usb')
    
    if not usb or not usb.metadata or not usb.metadata.software then
        return lib.notify({
            title = 'SOFTWARE_MISSING', 
            description = 'You need a Security USB pre-loaded with an extraction protocol (Hacked USB).', 
            type = 'error'
        })
    end

    -- Check for a "Host" device to hack
    local hasDevice = exports.ox_inventory:Search('count', 'cloned_sim') > 0 or exports.ox_inventory:Search('count', 'phone') > 1
    
    if not hasDevice then
        return lib.notify({title = 'LINK_FAILED', description = 'No external mobile device detected for interfacing.', type = 'error'})
    end

    if lib.progressBar({
        duration = 15000,
        label = 'Interfacing via ' .. usb.metadata.software:upper() .. '...',
        useWhileDead = false,
        canCancel = true,
        disable = { move = true, car = true, combat = true },
        anim = { dict = 'anim@amb@clubhouse@tutorial@bkr_tut_ig3@', clip = 'machinery_loop_worker' }
    }) then
        TriggerServerEvent('zh-phone:server:extractData', usb.slot)
    end
end)
