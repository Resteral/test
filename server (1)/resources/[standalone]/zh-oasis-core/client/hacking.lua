local qbx = exports.qbx_core

-- Event triggered from using the 'hacking_laptop' item in inventory
RegisterNetEvent('zh-oasis:client:useLaptop', function()
    local ped = PlayerPedId()
    
    lib.requestAnimDict("anim@heists@prison_heiststation@cop_reactions")
    TaskPlayAnim(ped, "anim@heists@prison_heiststation@cop_reactions", "cop_b_idle", 8.0, -8.0, -1, 49, 0, false, false, false)
    
    lib.registerContext({
        id = 'hacking_laptop_menu',
        title = 'GhostOS v4.1.1',
        options = {
            {
                title = 'Program Tier 1 Drive',
                description = 'Compiles 1 malicious payload onto a Tier 1 USB.',
                icon = 'fas fa-usb',
                onSelect = function()
                    ClearPedTasks(ped)
                    AttemptDownload('usb_tier1', 1)
                end
            },
            {
                title = 'Program Tier 2 Drive',
                description = 'Compiles 2 malicious payloads onto a Tier 2 USB.',
                icon = 'fas fa-microchip',
                onSelect = function()
                    ClearPedTasks(ped)
                    AttemptDownload('usb_tier2', 2)
                end
            },
            {
                title = 'Program Tier 3 Drive (Master)',
                description = 'Compiles up to 3 payloads onto a Tier 3 USB.',
                icon = 'fas fa-server',
                iconColor = '#8A2BE2',
                onSelect = function()
                    ClearPedTasks(ped)
                    AttemptDownload('usb_tier3', 3)
                end
            },
            {
                title = 'Disconnect',
                icon = 'fas fa-power-off',
                onSelect = function()
                    ClearPedTasks(ped)
                end
            }
        }
    })
    
    lib.showContext('hacking_laptop_menu')
end)

function AttemptDownload(usbItem, payloadCount)
    local hasBlank = exports.ox_inventory:Search('count', usbItem)
    if hasBlank == 0 then
        lib.notify({ title = 'Storage Missing', description = 'You need a blank ' .. usbItem .. ' in your inventory.', type = 'error' })
        return
    end
    
    local ped = PlayerPedId()
    lib.requestAnimDict("anim@heists@prison_heiststation@cop_reactions")
    TaskPlayAnim(ped, "anim@heists@prison_heiststation@cop_reactions", "cop_b_idle", 8.0, -8.0, -1, 49, 0, false, false, false)
    
    if lib.progressBar({
        duration = 8000,
        label = 'Intercepting Dark Web Traffic...',
        useWhileDead = false,
        canCancel = true,
        disable = { move = true, combat = true }
    }) then
        -- Minigame
        local success = nil
        local p = promise.new()
        exports['usb-hacking']:StartHackMinigame('number_sequence', payloadCount + 1, function(res)
            p:resolve(res)
        end)
        success = Citizen.Await(p)
        ClearPedTasks(ped)
        
        if success then
            TriggerServerEvent('zh-oasis:server:compileExploit', true, usbItem, payloadCount)
        else
            lib.notify({ title = 'Download Corrupted', description = 'The compilation failed. Hardware may be damaged.', type = 'error' })
            TriggerServerEvent('zh-oasis:server:compileExploit', false, usbItem, payloadCount)
        end
    else
        ClearPedTasks(ped)
    end
end
