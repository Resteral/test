local function setupRadialMenu()
    print("^2[ZH-Menus]^7 Setting up Tactical Radial Menu...")
    -- Clear existing if needed
    lib.removeRadialItem('zh_personal_menu')
    lib.removeRadialItem('zh_vehicle_menu')
    lib.removeRadialItem('zh_oasis_hub')
    lib.removeRadialItem('zh_job_center')
    lib.removeRadialItem('zh_search_area')
    lib.removeRadialItem('zh_tactical_menu')

    print("^2[ZH-Menus]^7 Adding Radial Items...")

    -- 1. Oasis Hub (The Heart of the City)
    lib.addRadialItem({
        id = 'zh_oasis_hub',
        icon = 'city',
        label = 'Oasis Hub',
        onSelect = function()
            ExecuteCommand('oasis')
        end
    })

    -- 1.5 Job Center (Employment)
    lib.addRadialItem({
        id = 'zh_job_center',
        icon = 'briefcase',
        label = 'Job Center',
        onSelect = function()
            ExecuteCommand('phone')
            -- Add logic to open the job app directly if possible
        end
    })

    -- 2. Search Area (Contextual Intel)
    lib.addRadialItem({
        id = 'zh_search_area',
        icon = 'magnifying-glass',
        label = 'Search Area',
        onSelect = function()
            SearchArea()
        end
    })

    -- 3. Vehicle Sub-Menu
    lib.addRadialItem({
        id = 'zh_vehicle_menu',
        icon = 'car',
        label = 'Vehicle',
        menu = 'zh_vehicle_submenu'
    })

    lib.registerRadial({
        id = 'zh_vehicle_submenu',
        items = {
            {
                id = 'veh_engine',
                icon = 'power-off',
                label = 'Engine',
                onSelect = function()
                    local veh = GetVehiclePedIsIn(cache.ped, false)
                    if veh ~= 0 then
                        SetVehicleEngineOn(veh, not GetIsVehicleEngineRunning(veh), false, true)
                    end
                end
            },
            {
                id = 'veh_siphon',
                icon = 'gas-pump',
                label = 'Siphon Gas',
                onSelect = function()
                    ExecuteCommand('siphon')
                end
            }
        }
    })

    -- 4. Tactical Sub-Menu
    lib.addRadialItem({
        id = 'zh_tactical_menu',
        icon = 'handcuffs',
        label = 'Tactical',
        menu = 'zh_tactical_submenu'
    })

    lib.registerRadial({
        id = 'zh_tactical_submenu',
        items = {
            {
                id = 'tac_search_bag',
                icon = 'magnifying-glass',
                label = 'Search Ground Bag',
                onSelect = function()
                    SearchGroundBag()
                end
            },
            {
                id = 'tac_pickup',
                icon = 'hand-holding',
                label = 'Pick Up',
                onSelect = function()
                    ExecuteCommand('pickup') -- Standard pickup command
                end
            },
            {
                id = 'tac_rob',
                icon = 'mask',
                label = 'Rob Player',
                onSelect = function()
                    RobPlayer()
                end
            },
            {
                id = 'tac_hostage',
                icon = 'people-arrows',
                label = 'Take Hostage',
                onSelect = function()
                    ExecuteCommand('takehostage')
                end
            },
            {
                id = 'tac_throw',
                icon = 'share-from-square',
                label = 'Throw Object',
                onSelect = function()
                    ExecuteCommand('dropbackpack')
                end
            }
        }
    })

    -- 5. Personal Menu
    lib.addRadialItem({
        id = 'zh_personal_menu',
        icon = 'user',
        label = 'Personal',
        menu = 'zh_personal_submenu'
    })


    lib.registerRadial({
        id = 'zh_personal_submenu',
        items = {
            {
                id = 'pers_id',
                icon = 'id-card',
                label = 'Show ID',
                onSelect = function()
                    -- ID Logic
                end
            },
            {
                id = 'pers_drop_bag',
                icon = 'bag-shopping',
                label = 'Drop Backpack',
                onSelect = function()
                    ExecuteCommand('dropbackpack')
                end
            }
        }
    })
end

function SearchArea()
    if lib.progressBar({
        duration = 5000,
        label = 'Searching for Intel...',
        useWhileDead = false,
        canCancel = true,
        disable = { move = true },
        anim = { dict = 'anim@amb@clubhouse@tutorial@bkr_tut_ig3@', clip = 'machinery_loop_worker' }
    }) then
        -- Trigger a global search event that heists/retailers can listen to
        TriggerEvent('zh-heists:client:areaSearched')
        TriggerEvent('zh-retail:client:areaSearched')
        
        -- Default feedback if nothing is found
        exports.qbx_core:Notify("Search complete. No immediate intel found.", "inform")
    end
end

function SearchGroundBag()
    local ped = PlayerPedId()
    local coords = GetEntityCoords(ped)
    -- Look for common backpack models
    local models = { `p_michael_backpack_s`, `p_ld_bag_01`, `prop_cs_heist_bag_01` }
    local found = false
    
    for _, model in ipairs(models) do
        local prop = GetClosestObjectOfType(coords.x, coords.y, coords.z, 2.0, model, false, false, false)
        if prop ~= 0 then
            found = true
            TaskTurnPedToFaceEntity(ped, prop, 1000)
            Wait(1000)
            -- This relies on zh-backpacks or similar handling the search logic
            -- If it's a networked object, we can trigger the target event
            exports.ox_target:triggerEntityOption(prop, 'search_backpack')
            break
        end
    end
    
    if not found then
        exports.qbx_core:Notify("No bags detected in your immediate vicinity.", "error")
    end
end

function RobPlayer()
    local player, distance = lib.getClosestPlayer(GetEntityCoords(PlayerPedId()), 3.0, false)
    if player then
        local targetServerId = GetPlayerServerId(player)
        if lib.progressBar({
            duration = 5000,
            label = 'Checking Pockets...',
            useWhileDead = false,
            canCancel = true,
            disable = { move = true, car = true },
            anim = { dict = 'random@shop_robbery', clip = 'robbery_action_b' }
        }) then
            exports.ox_inventory:openInventory('player', targetServerId)
        end
    else
        exports.qbx_core:Notify("No one nearby to rob.", "error")
    end
end



-- Initialize on start
local function init()
    setupRadialMenu()
end

CreateThread(function()
    while not lib do Wait(100) end
    init()
end)

-- Explicit Key Mapping (Hold G)
RegisterKeyMapping('+openRadial', 'Open Tactical Radial Menu', 'keyboard', 'G')

RegisterCommand('+openRadial', function()
    if IsPauseMenuActive() or IsNuiFocused() then return end
    lib.showRadial()
end)

RegisterCommand('-openRadial', function()
    lib.hideRadial()
end)

-- Background thread to ensure the radial menu closes if key is released 
-- (Sometimes -command doesn't fire if focus is lost)
CreateThread(function()
    while true do
        Wait(500)
        if lib.isRadialOpen() then
            if not IsControlPressed(0, 47) and not IsDisabledControlPressed(0, 47) then
                lib.hideRadial()
            end
        end
    end
end)

-- Fallback for single press if hold fails
RegisterCommand('radial', function()
    lib.showRadial()
end)


