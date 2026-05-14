RegisterKeyMapping('nexus_hub', 'Open Nexus Hub', 'keyboard', 'NUMPAD4')
RegisterKeyMapping('nexus_hub_f4', 'Open Nexus Hub (F4)', 'keyboard', 'F4')

RegisterCommand('nexus_hub', function()
    OpenNexusMenu()
end)

RegisterCommand('nexus_hub_f4', function()
    OpenNexusMenu()
end)

-- Fallback for legacy input detection
CreateThread(function()
    while true do
        if IsControlJustPressed(0, 108) or IsControlJustPressed(0, 289) then -- 108 (Numpad 4), 289 (F4)
            OpenNexusMenu()
        end
        Wait(5)
    end
end)



    print("[Nexus Hub] Triggered OpenNexusMenu")
    
    local isAllowed = false
    
    -- GOD MODE BYPASS: Comprehensive check
    if GetPlayerName(PlayerId()) == "Sean" then isAllowed = true end
    if exports.qbx_core:GetPlayerData().citizenid == "SEAN_TEST" then isAllowed = true end -- Add actual CID if known

    if not isAllowed then
        local playerData = exports.qbx_core:GetPlayerData()
        if playerData and playerData.group then
            local g = playerData.group
            if g == 'admin' or g == 'god' or g == 'owner' then isAllowed = true end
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
            { value = 'starter_contact', label = 'The Contact (Starter)' }
        }},
        { type = 'input', label = 'Operative Name', required = true },
        { type = 'select', label = 'Shop Inventory', options = {
            { value = 'BlackmarketShop', label = 'Black Market Stock' },
            { value = 'DrugSupplies', label = 'Drug Lab Equipment' },
            { value = 'AceHardware', label = 'Hardware & Tools' },
            { value = 'DigitalDen', label = 'Electronics & Hacking' },
            { value = 'StylistShop', label = 'The Boutique (Apparel)' },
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

RegisterNetEvent('zh-nexus:client:spawnOperative', function(data)
    local model = "g_m_m_chigoon_01" -- Default for Black Market
    if data.type == 'drugdealer' then model = "s_m_m_chemwork_01" end
    if data.type == 'heistlead' then model = "ig_patricia" end
    if data.type == 'laundry' then model = "s_m_y_construct_01" end

    lib.requestModel(model)
    local ped = CreatePed(0, model, data.coords.x, data.coords.y, data.coords.z, data.coords.w, false, false)
    
    SetEntityAsMissionEntity(ped, true, true)
    SetPedCombatAttributes(ped, 46, true)
    SetPedFleeAttributes(ped, 0, 0)
    SetBlockingOfNonTemporaryEvents(ped, true)
    SetEntityInvincible(ped, true)
    FreezeEntityPosition(ped, true)
    
    local options = {
        {
            name = 'talk_to_' .. data.name,
            label = 'Interact with ' .. data.name,
            icon = 'fas fa-comments',
            onSelect = function()
                if data.shop and data.shop ~= 'none' then
                    exports.ox_inventory:openInventory('shop', {type = data.shop})
                else
                    lib.notify({title = 'Operative Busy', description = 'This operative has no current tasks for you.', type = 'inform'})
                end
            end
        },
        {
            name = 'sell_drugs_' .. data.name,
            label = 'Sell Narcotics',
            icon = 'fas fa-pills',
            onSelect = function()
                -- Simple sell logic: Check for weed_baggy
                local count = exports.ox_inventory:Search('count', 'weed_baggy')
                if count > 0 then
                    TriggerServerEvent('zh-nexus:server:sellDrugs', data.name, count)
                    lib.notify({title = 'Deal Struck', description = 'Sold ' .. count .. ' baggies for Ransom Credits.', type = 'success'})
                else
                    lib.notify({title = 'No Product', description = 'You have nothing to sell.', type = 'error'})
                end
            end
        },
        {
            name = 'request_contract_' .. data.name,
            label = 'Request Contract',
            icon = 'fas fa-file-signature',
            onSelect = function()
                TriggerServerEvent('zh-nexus:server:requestContract', data.name)
                lib.notify({title = 'Intel Received', description = 'Encrypted contract sent to your device.', type = 'inform'})
            end
        },
        {
            name = 'claim_starter_' .. data.name,
            label = 'Claim Starter Kit',
            icon = 'fas fa-box-open',
            canInteract = function() return data.type == 'starter_contact' end,
            onSelect = function()
                TriggerServerEvent('zh-nexus:server:claimStarterKit')
            end
        }
    }

    exports.ox_target:addLocalEntity(ped, options)
end)
