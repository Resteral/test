-- Warehouse Looting (Industrial USBs)
local WarehouseCrates = {
    vec3(850.5, -2100.2, 30.5), -- La Mesa Example
    vec3(855.2, -2105.7, 30.5)
}

CreateThread(function()
    for _, coords in ipairs(WarehouseCrates) do
        exports.ox_target:addSphereZone({
            coords = coords,
            radius = 1.2,
            options = {
                {
                    name = 'loot_usb',
                    icon = 'fas fa-box-open',
                    label = 'Scavenge for Industrial USBs',
                    onSelect = function()
                        LootWarehouseCrate()
                    end
                }
            }
        })
    end
end)

function LootWarehouseCrate()
    if lib.progressBar({
        duration = 5000,
        label = 'Searching Industrial Crate...',
        useWhileDead = false,
        canCancel = true,
        disable = { move = true, combat = true },
        anim = { dict = 'anim@amb@business@weed@weed_inspecting_lo_med_hi@', clip = 'weed_stand_check_low_01_inspector' }
    }) then
        TriggerServerEvent('zh-oasis:server:lootWarehouseUSB')
    end
end

-- Digital Den: The Cryptographer
local TechNPCModel = `u_m_y_prodigel`
local TechNPCCoords = vec4(-657.2, -858.9, 24.5, 0.0)
local TechPed = nil

CreateThread(function()
    local model = GetHashKey('u_m_y_prodigel')
    RequestModel(model)
    while not HasModelLoaded(model) do Wait(50) end
    TechPed = CreatePed(4, model, TechNPCCoords.x, TechNPCCoords.y, TechNPCCoords.z, TechNPCCoords.w, false, true)
    SetModelAsNoLongerNeeded(model)
    if not TechPed or TechPed == 0 then return end
    SetEntityAsMissionEntity(TechPed, true, true)
    SetBlockingOfNonTemporaryEvents(TechPed, true)
    SetEntityInvincible(TechPed, true)
    FreezeEntityPosition(TechPed, true)
    
    exports.ox_target:addLocalEntity(TechPed, {
        {
            name = 'access_terminal',
            icon = 'fas fa-laptop-code',
            label = 'Access Hacking Terminal',
            items = 'hacking_laptop',
            onSelect = function()
                StartSignalInjection()
            end
        }
    })
end)

function StartSignalInjection()
    exports.qbx_core:Notify("Connecting Laptop to Digital Den Uplink...", "inform")
    
    -- The "Specific Thing": Signal Injection Mini-game
    -- Must match 3 signals in a row
    local successCount = 0
    for i = 1, 3 do
        if lib.skillCheck('hard', {'w', 'a', 's', 'd'}) then
            successCount = successCount + 1
            exports.qbx_core:Notify("Signal Bandwidth Manifested: " .. successCount .. "/3", "success")
        else
            exports.qbx_core:Notify("Signal Interference Detected. Connection Dropped.", "error")
            return
        end
    end

    if successCount == 3 then
        if lib.progressBar({
            duration = 10000,
            label = 'Downloading Cryptographic Payloads...',
            useWhileDead = false,
            canCancel = true,
            disable = { move = true, combat = true }
        }) then
            TriggerServerEvent('zh-oasis:server:downloadHacks')
        end
    end
end
