local function openMechanicMenu()
    lib.registerContext({
        id = 'mechanic_f6_menu',
        title = 'LS Customs - Mechanic Services',
        options = {
            {
                title = 'Vehicle Status',
                description = 'Check health of current vehicle.',
                icon = 'info-circle',
                onSelect = function()
                    ExecuteCommand('checkveh')
                end
            },
            {
                title = 'Send Invoice (POS)',
                description = 'Bill the closest player for services.',
                icon = 'file-invoice-dollar',
                onSelect = function()
                    local player, distance = lib.getClosestPlayer(GetEntityCoords(cache.ped), 3.0, false)
                    if player then
                        local input = lib.inputDialog('Mechanic Invoice', {
                            {type = 'number', label = 'Amount', icon = 'dollar-sign', required = true},
                            {type = 'input', label = 'Description', icon = 'pen', required = true},
                        })
                        if input then
                            TriggerServerEvent('zh-menus:server:sendInvoice', GetPlayerServerId(player), input[1], input[2])
                        end
                    else
                        lib.notify({title = 'No Player Nearby', type = 'error'})
                    end
                end
            },
            {
                title = 'Quick Repair',
                description = 'Apply a patch to the engine.',
                icon = 'wrench',
                onSelect = function()
                    ExecuteCommand('repair')
                end
            },
            {
                title = 'Toggle Duty',
                description = 'Go on/off duty.',
                icon = 'clock',
                onSelect = function()
                    ExecuteCommand('duty')
                end
            }
        }
    })
    lib.showContext('mechanic_f6_menu')
end

local function openPoliceMenu()
    lib.registerContext({
        id = 'police_f6_menu',
        title = 'Police Department',
        options = {
            {
                title = 'Cuff/Uncuff',
                icon = 'handcuffs',
                onSelect = function()
                    local player, distance = lib.getClosestPlayer(GetEntityCoords(cache.ped), 2.0, false)
                    if player then
                        TriggerEvent('police:client:CuffPlayerSoft')
                    else
                        lib.notify({title = 'No Player Nearby', type = 'error'})
                    end
                end
            },
            {
                title = 'Escort Player',
                icon = 'user-friends',
                onSelect = function()
                    local player, distance = lib.getClosestPlayer(GetEntityCoords(cache.ped), 2.0, false)
                    if player then
                        TriggerServerEvent('police:server:EscortPlayer', GetPlayerServerId(player))
                    else
                        lib.notify({title = 'No Player Nearby', type = 'error'})
                    end
                end
            },
            {
                title = 'Search Person',
                icon = 'magnifying-glass',
                onSelect = function()
                    local player, distance = lib.getClosestPlayer(GetEntityCoords(cache.ped), 2.0, false)
                    if player then
                        TriggerServerEvent('police:server:SearchPlayer', GetPlayerServerId(player))
                        exports.ox_inventory:openInventory('player', GetPlayerServerId(player))
                    else
                        lib.notify({title = 'No Player Nearby', type = 'error'})
                    end
                end
            },
            {
                title = 'Issue Fine',
                icon = 'file-invoice-dollar',
                onSelect = function()
                    local player, distance = lib.getClosestPlayer(GetEntityCoords(cache.ped), 3.0, false)
                    if player then
                        local input = lib.inputDialog('City Fine', {
                            {type = 'number', label = 'Amount', icon = 'dollar-sign', required = true},
                        })
                        if input then
                            TriggerServerEvent('police:server:BillPlayer', GetPlayerServerId(player), input[1])
                        end
                    end
                end
            },
            {
                title = 'Impound Vehicle',
                icon = 'car-burst',
                onSelect = function()
                    local vehicle = lib.getClosestVehicle(GetEntityCoords(cache.ped), 5.0, false)
                    if vehicle then
                        TriggerEvent('police:client:ImpoundVehicle')
                    else
                        lib.notify({title = 'No Vehicle Nearby', type = 'error'})
                    end
                end
            }
        }
    })
    lib.showContext('police_f6_menu')
end

local function openRealtorMenu()
    lib.registerContext({
        id = 'realtor_f6_menu',
        title = 'Oasis Real Estate',
        options = {
            {
                title = 'Create Listing',
                description = 'Add a new property to the market.',
                icon = 'plus',
                onSelect = function()
                    TriggerEvent('zh-housing:client:createListing')
                end
            },
            {
                title = 'Manage Active Properties',
                description = 'View and edit existing listings.',
                icon = 'house-user',
                onSelect = function()
                    TriggerEvent('zh-housing:client:manageProperties')
                end
            },
            {
                title = 'Client Management',
                description = 'Give keys or transfer ownership.',
                icon = 'users',
                onSelect = function()
                    local player, distance = lib.getClosestPlayer(GetEntityCoords(cache.ped), 3.0, false)
                    if player then
                        TriggerEvent('zh-housing:client:realtorClientActions', GetPlayerServerId(player))
                    else
                        lib.notify({title = 'No Client Nearby', type = 'error'})
                    end
                end
            }
        }
    })
    lib.showContext('realtor_f6_menu')
end

local function openGangLogistics()
    lib.registerContext({
        id = 'gang_logistics_menu',
        title = 'Syndicate Logistics',
        menu = 'gang_f6_menu',
        options = {
            {
                title = 'Armored Transport (Insurgent)',
                description = 'Cost: $500,000 | Heavy protection for group moves.',
                icon = 'shield-halved',
                onSelect = function()
                    TriggerServerEvent('zh-menus:server:purchaseSyndicateVeh', 'insurgent', 500000)
                end
            },
            {
                title = 'Aerial Recon (Frogger)',
                description = 'Cost: $2,500,000 | Tactical air support.',
                icon = 'helicopter',
                onSelect = function()
                    TriggerServerEvent('zh-menus:server:purchaseSyndicateVeh', 'frogger', 2500000)
                end
            },
            {
                title = 'Strategic Cargo (Miljet)',
                description = 'Cost: $5,000,000 | Mass transport for high-tier hauls.',
                icon = 'plane',
                onSelect = function()
                    TriggerServerEvent('zh-menus:server:purchaseSyndicateVeh', 'miljet', 5000000)
                end
            },
            {
                title = 'Off-Road Unit (Trophy Truck)',
                description = 'Cost: $150,000 | Rapid response in rough terrain.',
                icon = 'car-side',
                onSelect = function()
                    TriggerServerEvent('zh-menus:server:purchaseSyndicateVeh', 'trophytruck', 150000)
                end
            },
            {
                title = 'Request Tactical Airdrop',
                description = 'Cost: $50,000 | Request a supply drop from a Miljet.',
                icon = 'parachute-box',
                onSelect = function()
                    TriggerServerEvent('zh-menus:server:requestAirdrop')
                end
            }
        }
    })
    lib.showContext('gang_logistics_menu')
end

local function openGangMenu()
    lib.registerContext({
        id = 'gang_f6_menu',
        title = 'Syndicate Management',
        options = {
            {
                title = 'Syndicate Stats',
                description = 'View current turf and influence.',
                icon = 'chart-line',
                onSelect = function()
                    ExecuteCommand('syndicate')
                end
            },
            {
                title = 'Recruit Member',
                description = 'Invite nearby player to the group.',
                icon = 'user-plus',
                onSelect = function()
                    local player, distance = lib.getClosestPlayer(GetEntityCoords(cache.ped), 3.0, false)
                    if player then
                        TriggerServerEvent('zh-menus:server:inviteToGang', GetPlayerServerId(player))
                    else
                        lib.notify({title = 'No Player Nearby', type = 'error'})
                    end
                end
            },
            {
                title = 'Syndicate Logistics',
                description = 'Purchase tactical assets (Trucks, Air, Off-Road).',
                icon = 'truck-plane',
                onSelect = function()
                    openGangLogistics()
                end
            },
            {
                title = 'Organization Bank',
                description = 'Access shared funds.',
                icon = 'vault',
                onSelect = function()
                    TriggerEvent('Renewed-Banking:client:openGangBank')
                end
            },
            {
                title = 'Underworld Scanner',
                description = 'Intercept police frequencies to view LEO blips.',
                icon = 'radar',
                onSelect = function()
                    TriggerServerEvent('zh-menus:server:usePoliceScanner')
                end
            }
        }
    })
    lib.showContext('gang_f6_menu')
end

-- Key Mapping for F6
RegisterCommand('jobmenu', function()
    local data = exports.qbx_core:GetPlayerData()
    local job = data.job
    local gang = data.gang

    if job.type == 'leo' then
        openPoliceMenu()
    elseif job.name == 'mechanic' then
        openMechanicMenu()
    elseif job.name == 'realestate' then
        openRealtorMenu()
    elseif gang and gang.name ~= 'none' then
        openGangMenu()
    else
        lib.notify({title = 'Access Denied', description = 'No professional tools available.', type = 'error'})
    end
end)

-- Syndicate Vehicle Spawning
RegisterNetEvent('zh-menus:client:spawnSyndicateVeh', function(model)
    local ped = cache.ped
    local coords = GetEntityCoords(ped)
    local heading = GetEntityHeading(ped)
    local forward = GetEntityForwardVector(ped)
    local spawnCoords = coords + (forward * 5.0)

    lib.requestModel(model)
    local vehicle = CreateVehicle(model, spawnCoords.x, spawnCoords.y, spawnCoords.z, heading, true, false)
    
    SetVehicleOnGroundProperly(vehicle)
    SetEntityAsMissionEntity(vehicle, true, true)
    
    -- Add Keys (If using qbx_vehiclekeys or similar)
    TriggerEvent('vehiclekeys:client:SetOwner', GetVehicleNumberPlateText(vehicle))
    
    lib.notify({title = 'Vehicle Delivered', description = model .. ' is ready for extraction.', type = 'success'})
end)
