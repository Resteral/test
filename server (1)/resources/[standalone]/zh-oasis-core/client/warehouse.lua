local qbx = exports.qbx_core

-- Using instanced routing buckets, we'll teleport players to a standard GTA interior
local WAREHOUSE_INTERIOR = vec3(1048.5, -3100.5, -39.0) -- Standard underground garage
local EXIT_DOOR = vec3(1048.5, -3097.0, -39.0) -- Approximate exit

local Warehouses = {
    { id = 'wh_01', price = 50000, coords = vec3(112.5, -1960.5, 20.5), name = "Grove St Warehouse" },
    { id = 'wh_02', price = 75000, coords = vec3(-46.5, -2520.5, 7.5), name = "Cypress Warehouse" },
    { id = 'wh_03', price = 120000, coords = vec3(850.5, -3200.5, 6.0), name = "Port Warehouse" }
}

local currentWarehouse = nil

CreateThread(function()
    for _, wh in ipairs(Warehouses) do
        -- Draw Marker or Target
        exports.ox_target:addSphereZone({
            coords = wh.coords,
            radius = 1.5,
            debug = false,
            options = {
                {
                    name = 'enter_wh_'..wh.id,
                    icon = 'fas fa-door-open',
                    label = 'Enter ' .. wh.name,
                    onSelect = function()
                        TriggerServerEvent('zh-oasis:server:enterWarehouse', wh.id)
                    end
                },
                {
                    name = 'buy_wh_'..wh.id,
                    icon = 'fas fa-file-signature',
                    label = 'Purchase Warehouse ($'..wh.price..')',
                    onSelect = function()
                        -- Prompt for Individual vs Group
                        local input = lib.inputDialog('Property Acquisition', {
                            {type = 'select', label = 'Ownership Type', description = 'Who can access this warehouse?', options = {
                                {value = 'individual', label = 'Individual (Only You)'},
                                {value = 'group', label = 'Cell Group (All Members)'}
                            }, required = true}
                        })
                        if input and input[1] then
                            TriggerServerEvent('zh-oasis:server:buyWarehouse', wh.id, wh.price, input[1])
                        end
                    end
                },
                {
                    name = 'configure_security_'..wh.id,
                    icon = 'fas fa-shield-alt',
                    label = 'Configure Security Firewall',
                    onSelect = function()
                        -- Only owner can configure
                        lib.callback('zh-oasis:server:isWarehouseOwner', false, function(isOwner)
                            if isOwner then
                                local input = lib.inputDialog('Firewall Configuration', {
                                    {type = 'select', label = 'Vulnerability Vector', description = 'Select which exploit your firewall is VULNERABLE to (blocks the others).', options = {
                                        {value = 'alpha', label = 'Alpha Protocol'},
                                        {value = 'beta', label = 'Beta Exploit'},
                                        {value = 'omega', label = 'Omega Worm'}
                                    }, required = true}
                                })
                                if input and input[1] then
                                    TriggerServerEvent('zh-oasis:server:setWarehouseSecurity', wh.id, input[1])
                                end
                            else
                                lib.notify({ title = 'Access Denied', description = 'You do not own this property.', type = 'error'})
                            end
                        end, wh.id)
                    end
                },
                {
                    name = 'sabotage_cctv_'..wh.id,
                    icon = 'fas fa-video-slash',
                    label = 'Sabotage CCTV Network',
                    items = {'usb_tier2', 'usb_tier3'},
                    onSelect = function()
                        local success = lib.skillCheck({'medium', 'hard', 'hard', 'hard'}, {'w', 'a', 's', 'd'})
                        if success then
                            lib.notify({ title = 'Network Disconnected', description = 'Camera feeds killed for 10 minutes.', type = 'success'})
                            TriggerServerEvent('zh-oasis:server:sabotageCCTV', wh.id)
                        else
                            lib.notify({ title = 'Intrusion Failed', description = 'Firewall deflected the exploit. Owner alerted.', type = 'error'})
                            TriggerServerEvent('zh-oasis:server:alertCCTV', wh.id, "Sabotage Attempt Failed")
                        end
                    end
                },
                {
                    name = 'rob_wh_'..wh.id,
                    icon = 'fas fa-microchip',
                    label = 'Deploy Electronic Exploit',
                    items = {'usb_tier1', 'usb_tier2', 'usb_tier3'},
                    onSelect = function()
                        -- Hacking Minigame
                        local success = lib.skillCheck({'medium', 'hard', 'hard', 'hard'}, {'w', 'a', 's', 'd'})
                        if success then
                            -- Tell server to check payload
                            TriggerServerEvent('zh-oasis:server:breachWarehouse', wh.id)
                        else
                            lib.notify({ title = 'Intrusion Failed', description = 'The firewall deflected the exploit. CCTV triggered.', type = 'error'})
                            TriggerServerEvent('zh-oasis:server:alertCCTV', wh.id, "Failed Lock Bypass Attempt")
                        end
                    end
                }
            }
        })
    end

    -- Exit Target
    exports.ox_target:addSphereZone({
        coords = EXIT_DOOR,
        radius = 2.0,
        options = {
            {
                name = 'exit_wh',
                icon = 'fas fa-door-closed',
                label = 'Exit Warehouse',
                onSelect = function()
                    if currentWarehouse then
                        TriggerServerEvent('zh-oasis:server:exitWarehouse', currentWarehouse)
                        currentWarehouse = nil
                    end
                end
            }
        }
    })
end)

RegisterNetEvent('zh-oasis:client:teleportToWarehouse', function(whId, isExit)
    DoScreenFadeOut(500)
    Wait(600)
    
    if isExit then
        -- Find coords
        for _, wh in ipairs(Warehouses) do
            if wh.id == whId then
                SetEntityCoords(PlayerPedId(), wh.coords.x, wh.coords.y, wh.coords.z)
                break
            end
        end
    else
        currentWarehouse = whId
        SetEntityCoords(PlayerPedId(), WAREHOUSE_INTERIOR.x, WAREHOUSE_INTERIOR.y, WAREHOUSE_INTERIOR.z)
    end
    
    Wait(500)
    DoScreenFadeIn(500)
end)
