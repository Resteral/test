-- ZH-Heists: VIN Scratching System
local function ScratchVIN(entity)
    if not exports.ox_inventory:Search('count', 'vinnumber_kit') > 0 then
        lib.notify({title = 'Missing Equipment', description = 'You need a VIN Alteration Kit to perform this action.', type = 'error'})
        return
    end

    if lib.progressBar({
        duration = 10000,
        label = 'Scratching VIN Number...',
        useWhileDead = false,
        canCancel = true,
        disable = { move = true, car = true, combat = true },
        anim = { dict = 'anim@amb@clubhouse@tutorial@bkr_tut_ig3@', clip = 'machinic_loop_mechandplayer' }
    }) then
        TriggerServerEvent('zh-heist:server:scratchVIN', NetworkGetNetworkIdFromEntity(entity))
    else
        lib.notify({title = 'Aborted', description = 'VIN alteration cancelled.', type = 'inform'})
    end
end

exports.ox_target:addGlobalVehicle({
    {
        name = 'scratch_vin',
        icon = 'fas fa-eraser',
        label = 'Scratch VIN Number',
        canInteract = function(entity)
            -- Only allow on non-scratched vehicles (optional check)
            return not Entity(entity).state.vinScratched
        end,
        onSelect = function(data)
            ScratchVIN(data.entity)
        end
    }
})
