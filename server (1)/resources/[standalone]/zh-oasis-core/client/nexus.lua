-- Nexus Architect Core (NUMPAD 4)
local isNexusOpen = false

RegisterKeyMapping('toggle_nexus', 'Toggle Nexus Architect Core', 'keyboard', 'NUMPAD4')

RegisterCommand('toggle_nexus', function()
    ToggleNexus()
end)

function ToggleNexus()
    isNexusOpen = not isNexusOpen
    
    if isNexusOpen then
        local player = exports.qbx_core:GetPlayerData()
        
        -- Build the Nexus Context Menu
        local nexusOptions = {
            {
                title = 'Syndicate Terminal',
                description = 'Access group management and operations',
                icon = 'fas fa-users',
                onSelect = function()
                    TriggerEvent('zh-oasis:client:openUnifiedMenu')
                end
            },
            {
                title = 'Point of Sale (POS)',
                description = 'Invoice a nearby citizen for services',
                icon = 'fas fa-cash-register',
                onSelect = function()
                    local input = lib.inputDialog('Create Invoice', {
                        { type = 'number', label = 'Citizen ID (Server ID)', required = true },
                        { type = 'number', label = 'Amount ($)', required = true },
                        { type = 'input', label = 'Reason/Item', required = true }
                    })
                    if input then
                        TriggerServerEvent('zh-banking:server:sendInvoice', input[1], input[2], input[3])
                    end
                end
            },
            {
                title = 'Hardware Assembly',
                description = 'Access the mobile crafting interface',
                icon = 'fas fa-hammer',
                onSelect = function()
                    OpenCategoryMenu()
                end
            }
        }
        
        -- Add Admin Tools if permitted
        if player.permission == 'god' or player.permission == 'admin' then
            table.insert(nexusOptions, {
                title = 'Admin Architect Core',
                description = 'System manipulation and telemetry',
                icon = 'fas fa-server',
                menu = 'nexus_admin_menu'
            })
        end

        lib.registerContext({
            id = 'nexus_main_menu',
            title = 'NEXUS // MAIN_CORE',
            onExit = function() isNexusOpen = false end,
            options = nexusOptions
        })

        lib.showContext('nexus_main_menu')
    else
        lib.hideContext()
    end
end

-- Invoice Receiver Logic
RegisterNetEvent('zh-banking:client:receiveInvoice', function(billerId, billerName, amount, reason)
    local alert = lib.alertDialog({
        header = 'INVOICE RECEIVED',
        content = string.format('**Business:** %s\n**Amount:** $%s\n**Reason:** %s\n\nDo you accept this charge?', billerName, amount, reason),
        centered = true,
        cancel = true,
        labels = {
            cancel = 'Refuse',
            confirm = 'Pay Invoice'
        }
    })
    
    if alert == 'confirm' then
        TriggerServerEvent('zh-banking:server:payInvoice', billerId, amount, reason, true)
    else
        TriggerServerEvent('zh-banking:server:payInvoice', billerId, amount, reason, false)
    end
end)

function OpenAdminNexus()
    lib.registerContext({
        id = 'nexus_admin_menu',
        title = 'NEXUS // ADMIN_ARCHITECT',
        options = {
            {
                title = 'Get Coordinates',
                description = 'Copy current vector3 and heading to console',
                icon = 'fas fa-location-crosshairs',
                onSelect = function()
                    local coords = GetEntityCoords(PlayerPedId())
                    local heading = GetEntityHeading(PlayerPedId())
                    print(string.format('vec4(%0.2f, %0.2f, %0.2f, %0.2f)', coords.x, coords.y, coords.z, heading))
                    lib.notify({ title = 'Telemetry Copied', description = 'Coordinates manifest in F8 console.', type = 'success' })
                end
            },
            {
                title = 'Teleport to Waypoint',
                description = 'Instant vector shift to GPS target',
                icon = 'fas fa-bolt',
                onSelect = function()
                    local waypoint = GetFirstBlipInfoId(8)
                    if DoesBlipExist(waypoint) then
                        local coords = GetBlipInfoIdCoord(waypoint)
                        SetEntityCoords(PlayerPedId(), coords.x, coords.y, coords.z, false, false, false, false)
                        lib.notify({ title = 'Shift Complete', description = 'Vector transition successful.', type = 'success' })
                    else
                        lib.notify({ title = 'Signal Lost', description = 'No waypoint manifest on GPS.', type = 'error' })
                    end
                end
            },
            {
                title = 'Spawn Heist Manifest',
                description = 'Instantiate heist NPCs and Crates at vector',
                icon = 'fas fa-box-open',
                onSelect = function()
                    -- Trigger heist spawn logic
                    lib.notify({ title = 'Manifest Injected', description = 'Heist assets instantiated at current vector.', type = 'inform' })
                end
            },
            {
                title = 'Operational Locations',
                description = 'Teleport to key operative sectors',
                icon = 'fas fa-map-location-dot',
                menu = 'nexus_admin_locations'
            }
        }
    })

    lib.registerContext({
        id = 'nexus_admin_locations',
        title = 'NEXUS // OPERATIONAL_GRID',
        menu = 'nexus_admin_menu',
        options = {
            {
                title = 'The Fixer (Initiation)',
                description = 'Sector: Davis // Initiation Quest NPC',
                onSelect = function() SetEntityCoords(PlayerPedId(), 115.5, -1960.2, 21.0) end
            },
            {
                title = 'The Source (Intel)',
                description = 'Sector: Pillbox Alley // Hardware Intel NPC',
                onSelect = function() SetEntityCoords(PlayerPedId(), 75.5, -815.2, 31.2) end
            },
            {
                title = 'The Broker (Master Asset)',
                description = 'Sector: Terminal // Global Stock Dealer',
                onSelect = function() SetEntityCoords(PlayerPedId(), 1196.5, -3112.5, 6.0) end
            },
            {
                title = 'Digital Den (Terminal)',
                description = 'Sector: Little Seoul // Hacking Terminal',
                onSelect = function() SetEntityCoords(PlayerPedId(), -657.2, -858.9, 24.5) end
            },
            {
                title = 'Industrial Warehouse',
                description = 'Sector: La Mesa // USB Scavenging Crates',
                onSelect = function() SetEntityCoords(PlayerPedId(), 850.5, -2100.2, 30.5) end
            }
        }
    })
    lib.showContext('nexus_admin_menu')
end

RegisterNUICallback('triggerNexus', function(data, cb)
    ToggleNexus()
    cb('ok')
end)

RegisterNUICallback('advanceHeist', function(data, cb)
    TriggerServerEvent('zh-nexus:server:advanceStep')
    cb('ok')
end)

RegisterNUICallback('createGroup', function(data, cb)
    local input = lib.inputDialog('Create Syndicate Cell', {
        { type = 'input', label = 'Cell Name (Manifest)', placeholder = 'e.g. PHANTOM_CORP', required = true }
    })
    
    if input then
        TriggerServerEvent('zh-nexus:server:initializeGroup', input[1])
    end
    cb('ok')
end)

-- Beautiful Cell Manifestation Dialog and Effects
RegisterNetEvent('zh-oasis:client:openCellCreateDialog', function()
    local input = lib.inputDialog('MANIFEST NEW SYNDICATE CELL', {
        {
            type = 'input',
            label = 'Cell Designation',
            placeholder = 'e.g. SHADOW_UNIT',
            required = true,
            min = 3,
            max = 20,
            icon = 'fingerprint'
        }
    })

    if not input or not input[1] then return end
    
    local cellName = input[1]:gsub("%s+", "_"):upper()
    TriggerServerEvent('zh-oasis:server:submitCellCreate', cellName)
end)

RegisterNetEvent('zh-oasis:client:cellCreatedEffect', function()
    -- Play futuristic screen flash
    StartScreenEffect('SuccessNeutral', 0, false)
    -- Play premium mechanical chimes
    PlaySoundFrontend(-1, "LEADERBOARD", "HUD_MINI_GAME_SOUNDS", 1)
end)

