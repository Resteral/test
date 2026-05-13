-- ZH Menus: F1 Radial Menu Implementation
local function setupRadialMenu()
    -- Clear existing if needed (standard practice for hot-reloads)
    lib.removeRadialItem('zh_personal_menu')
    lib.removeRadialItem('zh_vehicle_menu')
    lib.removeRadialItem('zh_oasis_hub')
    lib.removeRadialItem('zh_battle_pass')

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

    -- 2. Battle Pass (Progression)
    lib.addRadialItem({
        id = 'zh_battle_pass',
        icon = 'star',
        label = 'Battle Pass',
        onSelect = function()
            TriggerEvent('zh-menus:client:openBattlePass')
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
                id = 'veh_doors',
                icon = 'door-open',
                label = 'Doors',
                onSelect = function()
                    -- Open door logic
                end
            }
        }
    })

    -- 4. Personal Menu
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
                id = 'pers_phone',
                icon = 'phone',
                label = 'Open Phone',
                onSelect = function()
                    ExecuteCommand('phone')
                end
            }
        }
    })
end

-- Initialize on start
CreateThread(function()
    setupRadialMenu()
end)
