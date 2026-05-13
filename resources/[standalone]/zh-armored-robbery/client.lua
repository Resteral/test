local currentTruck = nil
local isRobbing = false

RegisterNetEvent('zh-robbery:client:spawnTruck', function(coords)
    local model = `stockade`
    lib.requestModel(model)
    currentTruck = CreateVehicle(model, coords.x, coords.y, coords.z, coords.w, true, false)
    SetEntityAsMissionEntity(currentTruck, true, true)
    
    -- Spawn Guards
    SpawnGuards(currentTruck)

    -- Add Target for back doors
    exports.ox_target:addLocalEntity(currentTruck, {
        {
            label = "Breach Back Doors",
            icon = "fas fa-bomb",
            item = "thermite",
            onSelect = function()
                BreachTruck()
            end,
            canInteract = function()
                return not isRobbing
            end
        }
    })
end)

function BreachTruck()
    isRobbing = true
    if lib.progressBar({
        duration = 20000,
        label = "Setting thermite charge...",
        useWhileDead = false,
        canCancel = true,
        anim = { dict = 'anim@amb@business@weed@weed_inspecting_lo_med_hi@', clip = 'weed_stand_checkitem_lookat_hi_npc' }
    }) then
        -- Minigame
        exports['ultra-voltlab']:Begin(function(result)
            if result == 1 then
                SetVehicleDoorBroken(currentTruck, 2, false)
                SetVehicleDoorBroken(currentTruck, 3, false)
                TriggerServerEvent('zh-robbery:server:lootTruck', GetEntityCoords(currentTruck))
            end
            isRobbing = false
        end)
    else
        isRobbing = false
    end
end

function SpawnGuards(veh)
    local model = `s_m_m_security_01`
    lib.requestModel(model)
    for i=1, 2 do
        local ped = CreatePedInsideVehicle(veh, 4, model, i-1, true, false)
        SetPedShootRate(ped, 100)
        SetPedCombatAttributes(ped, 46, true)
        SetPedFleeAttributes(ped, 0, 0)
        GiveWeaponToPed(ped, `WEAPON_CARBINERIFLE`, 250, false, true)
    end
end
