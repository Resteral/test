-- Oasis HUD: Tactical Suppression & Transparency
CreateThread(function()
    -- Hide Default GTA/QBCore HUD components
    local hideComponents = { 1, 2, 3, 4, 6, 7, 8, 9, 10, 13, 14, 17, 20, 21, 22 }
    
    -- Attempt to hide other framework HUDs
    TriggerEvent('hud:client:UpdateHud', false) -- Common QBCore HUD toggle
    TriggerEvent('qbx_hud:client:hideHud') -- QBX specific hide
    
    while true do
        -- Force Minimap Persistence
        if not IsRadarEnabled() then
            DisplayRadar(true)
        end
        
        -- Force Square Minimap
        SetRadarBigmapEnabled(false, false)
        SetRadarZoom(1100)
        
        -- Hide GTA Components
        for _, component in ipairs(hideComponents) do
            HideHudComponentThisFrame(component)
        end
        
        -- Hide crosshair if not aiming (optional, can be commented out)
        -- if not IsPlayerFreeAiming(PlayerId()) then
        --     HideHudComponentThisFrame(14)
        -- end
        
        Wait(0)
    end
end)

-- Status & Location Update Loop
CreateThread(function()
    while true do
        local ped = PlayerPedId()
        if DoesEntityExist(ped) then
            local coords = GetEntityCoords(ped)
            local health = (GetEntityHealth(ped) - 100)
            local armor = GetPedArmour(ped)
            
            -- Get Survival Data from QBX
            local playerData = exports.qbx_core:GetPlayerData()
            local hunger = (playerData and playerData.metadata and playerData.metadata.hunger) or 100
            local thirst = (playerData and playerData.metadata and playerData.metadata.thirst) or 100
            
            -- Get Street and Zone
            local streetHash, _ = GetStreetNameAtCoord(coords.x, coords.y, coords.z)
            local streetName = GetStreetNameFromHashKey(streetHash)
            local zoneLabel = GetLabelText(GetNameOfZone(coords.x, coords.y, coords.z))
            
            -- Simplified Postal Calculation
            local postal = math.floor(8000 + (coords.x / 100) + (coords.y / 100))

            -- Send data to NUI
            SendNUIMessage({
                type = "updateStatus",
                health = health,
                armor = armor,
                hunger = hunger,
                thirst = thirst,
                stamina = 100 - GetPlayerSprintStaminaRemaining(PlayerId()),
                postal = postal,
                street = streetName,
                zone = zoneLabel
            })
        end
        Wait(250)
    end
end)

-- HUD Customization Command
RegisterCommand('hud', function()
    lib.registerContext({
        id = 'oasis_hud_settings',
        title = 'OASIS // HUD_CUSTOMIZATION',
        options = {
            {
                title = 'Visual Themes',
                description = 'Change the HUD color profile',
                menu = 'hud_themes'
            },
            {
                title = 'HUD Layout',
                description = 'Choose between Standard, Minimal, or Tactical Arcs',
                menu = 'hud_layouts'
            },
            {
                title = 'Toggle Minimap',
                description = 'Force Enable/Disable Radar',
                onSelect = function()
                    local state = not IsRadarEnabled()
                    DisplayRadar(state)
                    exports.qbx_core:Notify('Minimap ' .. (state and 'Enabled' or 'Disabled'), 'inform')
                end
            },
            {
                title = 'Reset NUI Focus',
                description = 'In case cursor gets stuck',
                onSelect = function()
                    SetNuiFocus(false, false)
                    exports.qbx_core:Notify('Focus Reset', 'success')
                end
            }
        }
    })

    lib.registerContext({
        id = 'hud_layouts',
        title = 'HUD_LAYOUTS',
        menu = 'oasis_hud_settings',
        options = {
            { title = 'Standard (Bars)', onSelect = function() SendNUIMessage({type = "setLayout", layout = "standard"}) end },
            { title = 'Minimal (Icons)', onSelect = function() SendNUIMessage({type = "setLayout", layout = "minimal"}) end },
            { title = 'Tactical (Crosshair Arcs)', onSelect = function() 
                SendNUIMessage({type = "setLayout", layout = "tactical"}) 
                ExecuteCommand('crosshair tactical') -- Sync with crosshair script
            end },
        }
    })

    lib.registerContext({
        id = 'hud_themes',
        title = 'HUD_THEMES',
        menu = 'oasis_hud_settings',
        options = {
            { title = 'Oasis Gold (Standard)', onSelect = function() SendNUIMessage({type = "setTheme", theme = "theme-standard"}) end },
            { title = 'Azure Night', onSelect = function() SendNUIMessage({type = "setTheme", theme = "theme-azure"}) end },
            { title = 'Crimson Fury', onSelect = function() SendNUIMessage({type = "setTheme", theme = "theme-crimson"}) end },
            { title = 'Emerald Ghost', onSelect = function() SendNUIMessage({type = "setTheme", theme = "theme-emerald"}) end },
        }
    })

    lib.showContext('oasis_hud_settings')
end)

-- Emergency Cursor Fix
RegisterCommand('fixcursor', function()
    SetNuiFocus(false, false)
    exports.qbx_core:Notify('Cursor focus reset', 'success')
end)

-- Postal Command
RegisterCommand('postal', function(source, args)
    if args[1] then
        local postalNum = tonumber(args[1])
        local targetX = (postalNum - 8000) * 100
        SetNewWaypoint(targetX, 0.0)
        exports.qbx_core:Notify('Waypoint set to Postal: ' .. postalNum, 'success')
    else
        exports.qbx_core:Notify('Usage: /postal [number]', 'error')
    end
end)

-- Custom City Blips
CreateThread(function()
    local oasisLocations = {
        { name = "Nexus Assembly Hub", coords = vec3(723.1, -1088.8, 22.2), sprite = 475, color = 46 },
        { name = "Oasis Blackmarket", coords = vec3(1205.5, -3115.1, 5.5), sprite = 110, color = 5 },
        { name = "The Ghost Hideout", coords = vec3(-1150.0, -1525.5, 4.4), sprite = 84, color = 1 },
    }

    for _, loc in ipairs(oasisLocations) do
        local blip = AddBlipForCoord(loc.coords.x, loc.coords.y, loc.coords.z)
        SetBlipSprite(blip, loc.sprite)
        SetBlipDisplay(blip, 4)
        SetBlipScale(blip, 0.8)
        SetBlipColour(blip, loc.color)
        SetBlipAsShortRange(blip, true)
        BeginTextCommandSetBlipName("STRING")
        AddTextComponentString(loc.name)
        EndTextCommandSetBlipName(blip)
    end
end)
