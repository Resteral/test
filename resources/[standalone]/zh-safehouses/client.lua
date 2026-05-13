local safehouseLocation = vec3(265.0, -1000.0, -100.0) -- Shell/Interior

exports.ox_target:addModel(`prop_off_door_01`, {
    {
        label = "Enter Safehouse",
        icon = "fas fa-key",
        onSelect = function()
            EnterSafehouse()
        end
    }
})

function EnterSafehouse()
    DoScreenFadeOut(500)
    Wait(500)
    SetEntityCoords(cache.ped, safehouseLocation.x, safehouseLocation.y, safehouseLocation.z)
    DoScreenFadeIn(500)
    
    lib.notify({title = 'Safehouse Active', description = 'You are now in a low-profile sector. Heat is dissipating.', type = 'success'})
    InitializeSafehouseFeatures()
end

function InitializeSafehouseFeatures()
    -- Stash
    exports.ox_target:addLocalEntity(cache.ped, {
        {
            label = "Encrypted Stash",
            icon = "fas fa-box-open",
            onSelect = function()
                exports.ox_inventory:openInventory('stash', 'safehouse_01')
            end
        },
        {
            label = "Rest on Cot",
            icon = "fas fa-bed",
            onSelect = function()
                StartResting()
            end
        }
    })
end

function StartResting()
    if lib.progressBar({
        duration = 30000,
        label = "Stabilizing vitals...",
        useWhileDead = false,
        canCancel = true,
        anim = { dict = 'missfbi1', clip = 'cops_med_loop' }
    }) then
        SetEntityHealth(cache.ped, GetEntityMaxHealth(cache.ped))
        lib.notify({title = 'Medical Recovery', description = 'Vitals stabilized. 100% Operational.', type = 'success'})
    end
end
