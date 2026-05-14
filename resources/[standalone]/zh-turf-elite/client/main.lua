RegisterCommand('turfs', function()
    ToggleUI()
end)

-- F7 Shortcut for business management
RegisterKeyMapping('turfs', 'Open Turf/Group Menu', 'keyboard', 'F7')

-- F6 Shortcut for Syndicate Management
RegisterCommand('syndicate_menu', function()
    OpenSyndicateMenu()
end)
RegisterKeyMapping('syndicate_menu', 'Open Syndicate Dashboard', 'keyboard', 'F6')

function OpenSyndicateMenu()
    lib.callback('zh-turfs:server:getUIData', false, function(data)
        if not data or not data.group then
            return lib.notify({title = 'Syndicate Profile', description = 'No active syndicate signal detected.', type = 'error'})
        end

        lib.registerContext({
            id = 'syndicate_dashboard',
            title = 'SYNDICATE_DASHBOARD: ' .. data.group.name:upper(),
            options = {
                {
                    title = 'Group Status',
                    description = 'Influence: ' .. (data.stats.influence or "0%") .. ' | RC Balance: ' .. (data.stats.profit or 0) .. ' RC',
                    icon = 'fas fa-dna',
                    readOnly = true
                },
                {
                    title = 'Operational Pockets',
                    description = 'Manage held territories and businesses.',
                    icon = 'fas fa-map-location-dot',
                    menu = 'syndicate_assets'
                },
                {
                    title = 'Syndicate Leaderboards',
                    description = 'Review the hierarchy of Ransom City cells.',
                    icon = 'fas fa-trophy',
                    menu = 'syndicate_leaderboard'
                },
                {
                    title = 'Invite Operative',
                    description = 'Signal nearest candidate for recruitment.',
                    icon = 'fas fa-user-plus',
                    onSelect = function()
                        local player, distance = lib.getClosestPlayer()
                        if player and distance < 3.0 then
                            TriggerServerEvent('zh-turfs:server:sendInvite', GetPlayerServerId(player))
                        else
                            lib.notify({title = 'Recruitment Failed', description = 'No viable candidates within signal range.', type = 'error'})
                        end
                    end
                }
            }
        })

        -- Submenu for Leaderboard
        local leaderboardOptions = {}
        if data.leaderboard and #data.leaderboard > 0 then
            for i, group in ipairs(data.leaderboard) do
                table.insert(leaderboardOptions, {
                    title = '#' .. i .. ' // ' .. group.name:upper(),
                    description = 'Influence: ' .. (group.influence or "0%") .. ' | RC Holdings: ' .. (group.profit or 0) .. ' RC',
                    icon = i == 1 and 'fas fa-crown' or 'fas fa-shield-halved',
                    readOnly = true
                })
            end
        else
            table.insert(leaderboardOptions, {title = 'No active group signals manifest.', readOnly = true})
        end

        lib.registerContext({
            id = 'syndicate_leaderboard',
            title = 'SYNDICATE_HIERARCHY',
            menu = 'syndicate_dashboard',
            options = leaderboardOptions
        })

        -- Submenu for Assets
        local assetOptions = {}
        if data.businesses and #data.businesses > 0 then
            for _, b in ipairs(data.businesses) do
                table.insert(assetOptions, {
                    title = b.label,
                    description = 'Status: ' .. b.status:upper() .. ' | Revenue: ' .. (b.revenue or 0) .. ' RC',
                    icon = 'fas fa-building',
                    onSelect = function()
                        SetNewWaypoint(b.coords.x, b.coords.y)
                        lib.notify({title = 'Asset Located', description = 'Tactical waypoint set for ' .. b.label, type = 'success'})
                    end
                })
            end
        else
            table.insert(assetOptions, {title = 'No active assets manifest.', readOnly = true})
        end

        lib.registerContext({
            id = 'syndicate_assets',
            title = 'SYNDICATE_ASSETS',
            menu = 'syndicate_dashboard',
            options = assetOptions
        })

        lib.showContext('syndicate_dashboard')
    end)
end

function ToggleUI()
    isOpen = not isOpen
    SetNuiFocus(isOpen, isOpen)
    
    if isOpen then
        -- Request data from server
        lib.callback('zh-turfs:server:getUIData', false, function(data)
            SendNUIMessage({
                action = 'show',
                payload = data
            })
        end)
    else
        SendNUIMessage({ action = 'hide' })
    end
end

RegisterNUICallback('close', function()
    ToggleUI()
end)

RegisterNUICallback('createGroup', function(data)
    TriggerServerEvent('zh-turfs:server:createGroup', data.name)
end)

RegisterNUICallback('sendInvite', function(data)
    TriggerServerEvent('zh-turfs:server:sendInvite', data.id)
end)

RegisterNUICallback('setGps', function(data)
    lib.callback('zh-turfs:server:getTurfCoords', false, function(coords)
        if coords then
            SetNewWaypoint(coords.x, coords.y)
            lib.notify({ type = 'success', description = 'GPS set to turf area.' })
        end
    end, data.id)
end)

RegisterNUICallback('collectCash', function(data)
    TriggerServerEvent('zh-turfs:server:collectBusinessCash', data.id)
end)

RegisterNUICallback('setGpsToBiz', function(data)
    lib.callback('zh-turfs:server:getBusinessCoords', false, function(coords)
        if coords then
            SetNewWaypoint(coords.x, coords.y)
            lib.notify({ type = 'success', description = 'GPS set to business location.' })
        end
    end, data.id)
end)

RegisterNUICallback('buyUpgrade', function(data)
    TriggerServerEvent('zh-turfs:server:buyBusinessUpgrade', data.id)
end)

RegisterNUICallback('buyItem', function(data)
    TriggerServerEvent('zh-turfs:server:buyStoreItem', data.name)
end)

RegisterNetEvent('zh-turfs:client:updateUI', function()
    if isOpen then
        lib.callback('zh-turfs:server:getUIData', false, function(data)
            SendNUIMessage({
                action = 'show',
                payload = data
            })
        end)
    end
end)

-- Business Builder Tool
RegisterCommand('createbiz', function()
    local ped = cache.ped
    local coords = GetEntityCoords(ped)
    
    local input = lib.inputDialog('Establish New Business', {
        {type = 'input', label = 'Business Name', placeholder = 'e.g. Benny\'s Customs', required = true},
        {type = 'number', label = 'Purchase Price', icon = 'dollar-sign', required = true},
        {type = 'select', label = 'Revenue Type', options = {
            {value = 'mechanical', label = 'Mechanical (Repairs)'},
            {value = 'retail', label = 'Retail (Item Sales)'},
            {value = 'service', label = 'Service (Passive)'}
        }, required = true}
    })

    if not input then return end

    TriggerServerEvent('zh-turfs:server:registerBusiness', {
        label = input[1],
        price = input[2],
        type = input[3],
        coords = coords
    })
    lib.notify({title = 'Business Established', description = 'Commercial listing is now active.', type = 'success'})
end)

-- Business Blips Sync
RegisterNetEvent('zh-turfs:client:syncBusinesses', function(businesses)
    for _, biz in pairs(businesses) do
        local blip = AddBlipForCoord(biz.coords.x, biz.coords.y, biz.coords.z)
        SetBlipSprite(blip, 106) -- Business icon
        SetBlipScale(blip, 0.7)
        
        if biz.owner then
            SetBlipColour(blip, 3) -- Blue (Owned)
            BeginTextCommandSetBlipName("STRING")
            AddTextComponentString("BUSINESS: " .. biz.label)
            EndTextCommandSetBlipName(blip)
        else
            SetBlipColour(blip, 2) -- Green (For Sale)
            BeginTextCommandSetBlipName("STRING")
            AddTextComponentString("FOR SALE: " .. biz.label)
            EndTextCommandSetBlipName(blip)
        end
        SetBlipAsShortRange(blip, true)
    end
end)
