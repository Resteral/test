exports('useCard', function(data, slot)
    local hasLaptop = exports.ox_inventory:Search('count', 'hacking_laptop')
    
    if hasLaptop > 0 then
        if lib.progressBar({
            duration = 15000,
            label = "Decrypting card security chip...",
            useWhileDead = false,
            canCancel = true,
            anim = { dict = 'anim@amb@clubhouse@tutorial@bkr_tut_ig3@', clip = 'machinery_loop_worker' },
            prop = { model = `prop_laptop_01`, bone = 28422, pos = vec3(0.0, 0.0, 0.0), rot = vec3(0.0, 0.0, 0.0) }
        }) then
            exports['ultra-voltlab']:Begin(function(result)
                if result == 1 then
                    TriggerServerEvent('zh-hacking:server:processCard', slot)
                end
            end)
        end
    else
        lib.notify({title = 'Hardware Required', description = 'You need a Hacking Laptop to exploit this card.', type = 'error'})
    end
end)
