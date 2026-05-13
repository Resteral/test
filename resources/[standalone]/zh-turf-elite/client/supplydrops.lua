local dropObject = nil
local dropBlip = nil

RegisterNetEvent('zh-turfs:client:spawnSupplyDrop', function(coords)
    -- Create Blip
    dropBlip = AddBlipForCoord(coords.x, coords.y, coords.z)
    SetBlipSprite(dropBlip, 478)
    SetBlipColour(dropBlip, 1)
    SetBlipScale(dropBlip, 1.0)
    SetBlipAsShortRange(dropBlip, false)
    BeginTextCommandSetBlipName("STRING")
    AddTextComponentString("Illegal Supply Drop")
    EndTextCommandSetBlipName(dropBlip)
    SetBlipRoute(dropBlip, true)

    -- Spawn Object
    local model = `prop_drop_armour_01`
    lib.requestModel(model)
    dropObject = CreateObject(model, coords.x, coords.y, coords.z - 1.0, false, false, false)
    PlaceObjectOnGroundProperly(dropObject)
    FreezeEntityPosition(dropObject, true)

    exports.ox_target:addLocalEntity(dropObject, {
        {
            name = 'claim_drop',
            icon = 'fas fa-box-open',
            label = 'Claim Supply Drop',
            onSelect = function()
                ClaimDrop()
            end
        }
    })
end)

function ClaimDrop()
    if lib.progressBar({
        duration = 15000,
        label = 'Unlocking Crate...',
        useWhileDead = false,
        canCancel = true,
        disable = { move = true },
        anim = { dict = 'anim@amb@business@weed@weed_inspecting_lo_med_hi@', clip = 'weed_stand_check_low_bin_01' }
    }) then
        TriggerServerEvent('zh-turfs:server:claimSupplyDrop')
    end
end

RegisterNetEvent('zh-turfs:client:removeSupplyDrop', function()
    if dropBlip then RemoveBlip(dropBlip) dropBlip = nil end
    if dropObject then DeleteEntity(dropObject) dropObject = nil end
end)
