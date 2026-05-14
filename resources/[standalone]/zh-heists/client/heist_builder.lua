-- ZH-Heists: Dynamic Heist Architect (Client)
local editingHeist = nil

RegisterCommand('heist_editor', function()
    local group = exports.qbx_core:GetPlayerData().group or 'user'
    if group ~= 'admin' and group ~= 'god' then return end

    lib.registerContext({
        id = 'heist_builder_menu',
        title = 'HEIST_ARCHITECT_SYSTEM',
        options = {
            {
                title = 'Select Heist Category',
                description = 'Currently Editing: ' .. (editingHeist or 'NONE'),
                onSelect = function()
                    local input = lib.inputDialog('Heist Selection', {
                        { type = 'select', label = 'Target Location', options = {
                            { value = 'casino', label = 'Diamond Casino' },
                            { value = 'jewelry', label = 'Vangelico Jewelry' },
                            { value = 'clothing', label = 'Luxury Boutique' },
                            { value = 'custom', label = 'Custom Facility' }
                        }}
                    })
                    if input then editingHeist = input[1] end
                end
            },
            {
                title = 'Deploy Hacking Terminal',
                description = 'Place at current location.',
                icon = 'fas fa-laptop-code',
                disabled = not editingHeist,
                onSelect = function()
                    PlaceNode('hack')
                end
            },
            {
                title = 'Deploy Vault Drill Point',
                description = 'Place at current location.',
                icon = 'fas fa-bore-hole',
                disabled = not editingHeist,
                onSelect = function()
                    PlaceNode('drill')
                end
            },
            {
                title = 'Deploy Loot Stack',
                description = 'Place at current location.',
                icon = 'fas fa-sack-dollar',
                disabled = not editingHeist,
                onSelect = function()
                    PlaceNode('loot')
                end
            },
            {
                title = 'Deploy Smash Point',
                description = 'Place at jewelry case.',
                icon = 'fas fa-hammer',
                disabled = not editingHeist,
                onSelect = function()
                    PlaceNode('smash')
                end
            }
        }
    })
    lib.showContext('heist_builder_menu')
end)

function PlaceNode(type)
    local coords = GetEntityCoords(PlayerPedId())
    TriggerServerEvent('zh-heists:server:saveNode', editingHeist, type, coords, {})
end

-- Initialize Target points for custom heists
CreateThread(function()
    local nodes = lib.callback.await('zh-heists:server:getNodes', false)
    if not nodes then return end

    for _, node in ipairs(nodes) do
        local coords = json.decode(node.coords)
        local nodeType = node.node_type
        
        local label = "Interact"
        local icon = "fas fa-fingerprint"
        
        if nodeType == 'hack' then
            label = "Hack Terminal"
            icon = "fas fa-laptop-code"
        elseif nodeType == 'drill' then
            label = "Drill Vault"
            icon = "fas fa-bore-hole"
        elseif nodeType == 'loot' then
            label = "Loot Valuables"
            icon = "fas fa-sack-dollar"
        end

        exports.ox_target:addSphereZone({
            coords = vec3(coords.x, coords.y, coords.z),
            radius = 1.0,
            debug = false,
            options = {
                {
                    name = 'heist_node_' .. node.id,
                    icon = icon,
                    label = label,
                    onSelect = function()
                        TriggerEvent('zh-heists:client:processNode', node)
                    end
                }
            }
        })
    end
end)

RegisterNetEvent('zh-heists:client:processNode', function(node)
    local ped = PlayerPedId()
    
    if node.node_type == 'hack' then
        -- Physical Requirements
        local hasLaptop = exports.ox_inventory:Search('count', 'hacking_laptop') > 0
        local hasUSB = exports.ox_inventory:Search('count', 'security_usb') > 0
        
        if not hasLaptop then
            return lib.notify({title = 'Hardware Missing', description = 'A Hacking Laptop is required to interface with this terminal.', type = 'error'})
        end

        -- Software Requirements check (Metadata on USB)
        local softwareNeeded = 'decryptor_v1'
        if node.heist_type == 'casino' then softwareNeeded = 'casino_bypass_v2' end
        if node.heist_type == 'jewelry' then softwareNeeded = 'jewelry_v1' end
        if node.heist_type == 'custom' then softwareNeeded = 'custom_v1' end

        local usbData = exports.ox_inventory:GetSlotWithItem('security_usb')
        if not usbData or usbData.metadata.software ~= softwareNeeded then
            return lib.notify({title = 'Protocol Error', description = 'Your Security USB does not contain the required "' .. softwareNeeded .. '" payload.', type = 'error'})
        end

        -- Start Minigame with Props
        local laptopProp = CreateObject(`prop_laptop_01a`, coords.x, coords.y, coords.z, true, true, false)
        AttachEntityToEntity(laptopProp, ped, GetPedBoneIndex(ped, 57005), 0.13, 0.08, 0.0, -90.0, 0.0, 0.0, true, true, false, true, 1, true)
        
        TaskPlayAnim(ped, 'anim@heists@ornate_bank@hack', 'hack_enter', 8.0, 1.0, -1, 1, 0, false, false, false)
        Wait(2000)
        TaskPlayAnim(ped, 'anim@heists@ornate_bank@hack', 'hack_loop', 8.0, 1.0, -1, 1, 0, false, false, false)

        exports['zh-phone-elite']:StartHacking(function(success)
            StopAnimTask(ped, 'anim@heists@ornate_bank@hack', 'hack_loop', 1.0)
            DeleteObject(laptopProp)
            if success then
                lib.notify({title = 'Access Granted', description = 'Security protocols bypassed.', type = 'success'})
                TriggerServerEvent('zh-heists:server:nodeSuccess', node.id)
            else
                lib.notify({title = 'Breach Failed', description = 'Security trace detected. Aborting...', type = 'error'})
            end
        end)
    elseif node.node_type == 'drill' then
        -- Trigger drilling UI
        TriggerEvent('zh-heists:client:startDrilling')
    elseif node.node_type == 'smash' then
        if not exports.ox_inventory:Search('count', 'hammer') > 0 then
            return lib.notify({title = 'Equipment Missing', description = 'A heavy hammer is required to breach this display.', type = 'error'})
        end

        TaskPlayAnim(ped, 'missheist_jewel', 'smash_case', 8.0, 1.0, -1, 2, 0, false, false, false)
        Wait(2000)
        StopAnimTask(ped, 'missheist_jewel', 'smash_case', 1.0)
        TriggerServerEvent('zh-heist:server:lootNode', node.id)
    end
end)
