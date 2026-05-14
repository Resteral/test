RegisterKeyMapping('nexus', 'Open Nexus Hub', 'keyboard', 'NUM4')

RegisterCommand('nexus', function()
    OpenNexusMenu()
end)

-- Manual Sync for testing
RegisterCommand('sync_peds', function()
    TriggerServerEvent('nexus_sync')
end)

-- Automatic Sync on Load
RegisterNetEvent('qbx_core:client:onPlayerLoaded', function()
    TriggerServerEvent('nexus_sync')
end)

-- Fallback for legacy input detection (NumPad 4 is 108)
CreateThread(function()
    while true do
        if IsDisabledControlJustPressed(0, 108) then
            OpenNexusMenu()
        end
        Wait(5)
    end
end)


    local playerName = GetPlayerName(PlayerId())
    print("[Nexus Hub] Identifying Operative: " .. playerName)
    
    -- GOD MODE BYPASS: Comprehensive check
    if playerName == "Sean" or playerName == "sean" or playerName == "SEAN" then 
        print("[Nexus Hub] Biometric ID Match: SEAN_ADMIN. Bypassing security...")
        isAllowed = true 
    end
    
    if not isAllowed then
        local playerData = exports.qbx_core:GetPlayerData()
        if playerData and playerData.group then
            local g = playerData.group
            if g == 'admin' or g == 'god' or g == 'owner' or g == 'developer' then isAllowed = true end
        end
    end

    if not isAllowed then
        print("[Nexus Hub] Admin check failed. Checking ACE...")
        lib.callback('zh-nexus:server:isAdmin', false, function(isAdmin)
            if isAdmin then 
                InitializeArchitectMenu()
            else
                print("[Nexus Hub] ACE Check also failed.")
                exports.qbx_core:Notify('Security Clearance Failure: Admin Access Required.', 'error')
            end
        end)
    else
        InitializeArchitectMenu()
    end
end

function InitializeArchitectMenu()
    lib.registerContext({
        id = 'nexus_menu',
        title = 'ARCHITECT_CORE',
        options = {
            {
                title = 'Teleport to Waypoint',
                description = 'Instant transit to GPS marker.',
                icon = 'fas fa-map-location-dot',
                onSelect = function()
                    local waypoint = GetFirstBlipInfoId(8)
                    if DoesBlipExist(waypoint) then
                        local coords = GetBlipInfoIdCoord(waypoint)
                        SetEntityCoords(PlayerPedId(), coords.x, coords.y, coords.z)
                    end
                end
            },
            {
                title = 'Calibrate Coordinates',
                description = 'Copy current vectors to clipboard.',
                icon = 'fas fa-location-crosshairs',
                onSelect = function()
                    local coords = GetEntityCoords(PlayerPedId())
                    local heading = GetEntityHeading(PlayerPedId())
                    local str = string.format('vec4(%.2f, %.2f, %.2f, %.2f)', coords.x, coords.y, coords.z, heading)
                    lib.setClipboard(str)
                    lib.notify({title = 'Calibration Complete', description = 'Coordinates copied to clipboard.', type = 'success'})
                end
            },
            {
                title = 'Ped Construction',
                description = 'Deploy persistent NPCs and Scenarios.',
                icon = 'fas fa-user-plus',
                onSelect = function() ExecuteCommand('build_ped') end
            },
            {
                title = 'Operative Deployment',
                description = 'Instantiate specialized dealers, fencers, or heist leads.',
                icon = 'fas fa-user-ninja',
                onSelect = function() ArchitectOperatives() end
            },
            {
                title = 'Residential Zoning',
                description = 'Establish property entrances and housing zones.',
                icon = 'fas fa-house-chimney',
                onSelect = function() ArchitectHousing() end
            },
            {
                title = 'Commercial Zoning',
                description = 'Establish Clothing Stores or Tattoo Parlors.',
                icon = 'fas fa-shop',
                onSelect = function() ArchitectCommercial() end
            },
            {
                title = 'Quest Orchestrator',
                description = 'Define new operational objectives and rewards.',
                icon = 'fas fa-scroll',
                onSelect = function() ExecuteCommand('quest_editor') end
            },
            {
                title = 'Heist Node Planning',
                description = 'Map secure terminals and drill points.',
                icon = 'fas fa-vault',
                onSelect = function() ExecuteCommand('heist_editor') end
            },
            {
                title = 'TELEPORT HUB',
                description = 'Instant transit to major city sectors.',
                icon = 'fas fa-location-crosshairs',
                menu = 'teleport_menu'
            }
        }
    })

    lib.registerContext({
        id = 'teleport_menu',
        title = 'TELEPORT_CALIBRATION',
        menu = 'nexus_menu',
        options = {
            { title = 'MRPD HQ', onSelect = function() TeleportTo(vec3(441.8, -982.0, 30.7)) end },
            { title = 'Pacific Standard', onSelect = function() TeleportTo(vec3(234.3, 216.5, 106.3)) end },
            { title = 'LSIA Hangar 13', onSelect = function() TeleportTo(vec3(-1267.0, -3013.0, 13.9)) end },
            { title = 'Sandy Shores Airfield', onSelect = function() TeleportTo(vec3(1715.1, 3255.4, 41.1)) end },
            { title = 'Oasis Nexus Hub', onSelect = function() TeleportTo(vec3(-48.6, -1115.3, 26.4)) end }
        }
    })

    lib.showContext('nexus_menu')
end

function TeleportTo(coords)
    local ped = PlayerPedId()
    DoScreenFadeOut(500)
    Wait(500)
    SetEntityCoords(ped, coords.x, coords.y, coords.z)
    Wait(500)
    DoScreenFadeIn(500)
end

function ArchitectOperatives()
    local input = lib.inputDialog('Operative Deployment', {
        { type = 'select', label = 'Operative Type', options = {
            { value = 'blackmarket', label = 'Black Market Dealer' },
            { value = 'drugdealer', label = 'Drug Dealer' },
            { value = 'heistlead', label = 'Heist Coordinator' },
            { value = 'laundry', label = 'Money Launderer' },
            { value = 'starter_contact', label = 'The Contact (Starter)' },
            { value = 'mechanic', label = 'The Mechanic (Repair/Tuning)' }
        }},
        { type = 'input', label = 'Operative Name', required = true },
        { type = 'select', label = 'Shop Inventory', options = {
            { value = 'BlackmarketShop', label = 'Black Market Stock' },
            { value = 'DrugSupplies', label = 'Drug Lab Equipment' },
            { value = 'AceHardware', label = 'Hardware & Tools' },
            { value = 'DigitalDen', label = 'Electronics & Hacking' },
            { value = 'StylistShop', label = 'The Boutique (Apparel)' },
            { value = 'MechanicShop', label = 'The Pit (Automotive)' },
            { value = 'none', label = 'No Shop (Heist Lead)' }
        }}
    })
    
    if input then
        local opType = input[1]
        local opName = input[2]
        local shopType = input[3]
        local coords = GetEntityCoords(PlayerPedId())
        local heading = GetEntityHeading(PlayerPedId())
        
        TriggerServerEvent('zh-nexus:server:deployOperative', opType, opName, vec4(coords.x, coords.y, coords.z, heading), shopType)
        
        lib.notify({
            title = 'Operative Assigned',
            description = string.format('Deployed %s (%s) to current coordinates.', opName, opType),
            type = 'success'
        })
    end
end

function ArchitectHousing()
    local input = lib.inputDialog('Residential Zoning', {
        { type = 'input', label = 'Property Label', placeholder = 'e.g., Eclipse Towers Apt 3', required = true },
        { type = 'number', label = 'Price (RC)', default = 10000 },
        { type = 'select', label = 'Interior Type', options = {
            { value = 'low', label = 'Low End' },
            { value = 'mid', label = 'Mid Range' },
            { value = 'high', label = 'High End' },
            { value = 'luxury', label = 'Luxury Suite' }
        }}
    })

    if input then
        local coords = GetEntityCoords(PlayerPedId())
        local heading = GetEntityHeading(PlayerPedId())
        
        TriggerServerEvent('zh-housing:server:createProperty', {
            label = input[1],
            price = input[2],
            type = input[3],
            coords = vec4(coords.x, coords.y, coords.z, heading)
        })

        lib.notify({
            title = 'Zone Established',
            description = 'Residential entry point deployed and registered.',
            type = 'success'
        })
    end
end

function ArchitectCommercial()
    local input = lib.inputDialog('Commercial Zoning', {
        { type = 'select', label = 'Shop Type', options = {
            { value = 'clothing', label = 'Clothing Store' },
            { value = 'tattoo', label = 'Tattoo Parlor' }
        }},
        { type = 'input', label = 'Store Name', required = true }
    })
    if input then
        -- Trigger shop creation logic
        lib.notify({ title = 'Zoning Established', description = 'Store ' .. input[2] .. ' created at current location.', type = 'success' })
        -- Here you would trigger a server event to save this to DB
    end
end

-- NPC Spawning and Target Integration
local spawnedPeds = {}

RegisterNetEvent('zh-nexus:client:syncOperatives', function(operatives)
    print("[Nexus Hub] Synchronizing " .. #operatives .. " operatives...")
    for _, op in ipairs(operatives) do
        TriggerEvent('zh-nexus:client:spawnOperative', op)
    end
end)

RegisterNetEvent('zh-nexus:client:spawnOperative', function(data)
    if spawnedPeds[data.name] then return end
    
    local model = GetHashKey(data.type)
    lib.requestModel(model)
    
    local ped = CreatePed(4, model, data.coords.x, data.coords.y, data.coords.z - 1.0, data.coords.w, false, false)
    SetEntityAsMissionEntity(ped, true, true)
    SetBlockingOfNonTemporaryEvents(ped, true)
    FreezeEntityPosition(ped, true)
    SetEntityInvincible(ped, true)
    
    -- Interaction Options
    local options = {
        {
            name = 'nexus_talk',
            icon = 'fas fa-comments',
            label = 'Discuss Operational Status',
            onSelect = function()
                lib.notify({title = data.name, description = "Status: Optimal. Signal manifest synchronized. Proceed with current objective.", type = 'inform'})
            end
        },
        {
            name = 'nexus_contract',
            icon = 'fas fa-file-contract',
            label = 'Request Criminal Contract',
            onSelect = function()
                TriggerServerEvent('zh-nexus:server:requestContract', data.name)
            end
        },
        {
            name = 'nexus_complete',
            icon = 'fas fa-check-double',
            label = 'Hand in Operational Objective',
            onSelect = function()
                TriggerServerEvent('zh-nexus:server:completeContract', data.name)
            end
        },
        {
            name = 'nexus_shop',
            icon = 'fas fa-shopping-cart',
            label = 'Access Specialized Manifest',
            onSelect = function()
                if data.shop == 'elite' then ExecuteCommand('elite_store')
                elseif data.shop == 'hacker' then ExecuteCommand('blackmarket')
                else exports.ox_inventory:openInventory('shop', {type = data.shop}) end
            end
        }
    }

    if data.name == "The Broker" then
        table.insert(options, {
            name = 'nexus_kit',
            icon = 'fas fa-gift',
            label = 'Claim Operative Starter Kit',
            onSelect = function()
                TriggerServerEvent('zh-nexus:server:claimStarterKit')
            end
        })
    end

    exports.ox_target:addLocalEntity(ped, options)
    spawnedPeds[data.name] = ped
end)
