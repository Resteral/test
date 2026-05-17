local qbx = exports.qbx_core

-- =====================================
-- MECHANIC SYSTEM (REPAIRS & CLEANING)
-- =====================================

local function PlayRepairAnim()
    local ped = PlayerPedId()
    lib.requestAnimDict("mini@repair")
    TaskPlayAnim(ped, "mini@repair", "fixing_a_ped", 8.0, -8.0, -1, 1, 0, false, false, false)
end

local function PlayCleanAnim()
    local ped = PlayerPedId()
    lib.requestAnimDict("timetable@floyd@clean_kitchen@base")
    TaskPlayAnim(ped, "timetable@floyd@clean_kitchen@base", "base", 8.0, -8.0, -1, 1, 0, false, false, false)
end

CreateThread(function()
    exports.ox_target:addGlobalVehicle({
        {
            name = 'examine_vehicle',
            icon = 'fas fa-search',
            label = 'Examine Vehicle Status',
            onSelect = function(data)
                local entity = data.entity
                local engine = math.floor(GetVehicleEngineHealth(entity) / 10)
                local body = math.floor(GetVehicleBodyHealth(entity) / 10)
                
                lib.notify({
                    title = 'Diagnostic Scan',
                    description = ('Engine: %s%% | Body: %s%%'):format(engine, body),
                    type = 'inform',
                    icon = 'fas fa-car'
                })
            end
        },
        {
            name = 'field_repair',
            icon = 'fas fa-wrench',
            label = 'Field Repair Engine',
            items = 'repairkit',
            onSelect = function(data)
                local entity = data.entity
                SetVehicleDoorOpen(entity, 4, false, false)
                PlayRepairAnim()
                
                if lib.progressBar({
                    duration = 10000,
                    label = 'Patching Engine Block...',
                    useWhileDead = false,
                    canCancel = true,
                    disable = { move = true, combat = true }
                }) then
                    SetVehicleEngineHealth(entity, 700.0) -- Field repairs only go to 70%
                    SetVehicleDoorShut(entity, 4, false)
                    ClearPedTasks(PlayerPedId())
                    TriggerServerEvent('zh-oasis:server:consumeItem', 'repairkit')
                    lib.notify({ title = 'Repair Successful', description = 'Engine stabilized at 70%.', type = 'success' })
                else
                    ClearPedTasks(PlayerPedId())
                    SetVehicleDoorShut(entity, 4, false)
                end
            end
        },
        {
            name = 'advanced_repair',
            icon = 'fas fa-cogs',
            label = 'Structural & Engine Overhaul',
            items = 'advancedrepairkit',
            groups = 'mechanic', -- Requires mechanic job
            onSelect = function(data)
                local entity = data.entity
                SetVehicleDoorOpen(entity, 4, false, false)
                PlayRepairAnim()
                
                if lib.progressBar({
                    duration = 15000,
                    label = 'Performing Heavy Maintenance...',
                    useWhileDead = false,
                    canCancel = true,
                    disable = { move = true, combat = true }
                }) then
                    SetVehicleFixed(entity)
                    SetVehicleDeformationFixed(entity)
                    SetVehicleUndriveable(entity, false)
                    SetVehicleEngineOn(entity, true, true, false)
                    SetVehicleDoorShut(entity, 4, false)
                    ClearPedTasks(PlayerPedId())
                    TriggerServerEvent('zh-oasis:server:consumeItem', 'advancedrepairkit')
                    lib.notify({ title = 'Overhaul Complete', description = 'Vehicle fully restored.', type = 'success' })
                else
                    ClearPedTasks(PlayerPedId())
                    SetVehicleDoorShut(entity, 4, false)
                end
            end
        },
        {
            name = 'clean_vehicle',
            icon = 'fas fa-soap',
            label = 'Wash Vehicle',
            items = 'cleaningkit',
            onSelect = function(data)
                local entity = data.entity
                PlayCleanAnim()
                
                if lib.progressBar({
                    duration = 6000,
                    label = 'Scrubbing Dirt...',
                    useWhileDead = false,
                    canCancel = true,
                    disable = { move = true, combat = true }
                }) then
                    SetVehicleDirtLevel(entity, 0.0)
                    ClearPedTasks(PlayerPedId())
                    lib.notify({ title = 'Squeaky Clean', type = 'success' })
                else
                    ClearPedTasks(PlayerPedId())
                end
            end
        }
    })
end)

-- =====================================
-- INVOICING SYSTEM (POS)
-- =====================================

CreateThread(function()
    exports.ox_target:addGlobalPlayer({
        {
            name = 'issue_invoice',
            icon = 'fas fa-file-invoice-dollar',
            label = 'Issue Invoice',
            -- Can add specific jobs here, e.g., groups = {'mechanic', 'police', 'burgershot'}
            onSelect = function(data)
                local targetId = GetPlayerServerId(NetworkGetPlayerIndexFromPed(data.entity))
                
                local input = lib.inputDialog('Point of Sale', {
                    {type = 'number', label = 'Amount ($)', description = 'Amount to bill the customer', required = true, min = 1},
                    {type = 'input', label = 'Reason', description = 'Description of services rendered', required = true}
                })
                
                if input and input[1] and input[2] then
                    TriggerServerEvent('zh-oasis:server:sendInvoice', targetId, input[1], input[2])
                end
            end
        }
    })
end)

RegisterNetEvent('zh-oasis:client:receiveInvoice', function(senderId, amount, reason, businessName)
    local alert = lib.alertDialog({
        header = 'Incoming Invoice: ' .. businessName,
        content = ('**Amount:** $%s\n\n**Reason:** %s'):format(amount, reason),
        centered = true,
        cancel = true,
        labels = {
            cancel = 'Refuse Payment',
            confirm = 'Pay Invoice'
        }
    })
    
    if alert == 'confirm' then
        TriggerServerEvent('zh-oasis:server:payInvoice', senderId, amount, reason, businessName)
    else
        TriggerServerEvent('zh-oasis:server:refuseInvoice', senderId)
    end
end)
