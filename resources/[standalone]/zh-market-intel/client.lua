local appraiserModel = `ig_paper`

CreateThread(function()
    lib.requestModel(appraiserModel)
    local ped = CreatePed(0, appraiserModel, -538.5, -214.8, 36.7, 180.0, false, false)
    SetEntityAsMissionEntity(ped, true, true)
    SetBlockingOfNonTemporaryEvents(ped, true)
    SetEntityInvincible(ped, true)
    FreezeEntityPosition(ped, true)

    exports.ox_target:addLocalEntity(ped, {
        {
            label = "Appraise Rare Item",
            icon = "fas fa-magnifying-glass",
            onSelect = function()
                OpenAppraisal()
            end
        }
    })
end)

function OpenAppraisal()
    local unidentified = exports.ox_inventory:Search('slots', 'unidentified_item')
    
    if #unidentified > 0 then
        if lib.progressBar({
            duration = 10000,
            label = "Inspecting item authenticity...",
            useWhileDead = false,
            canCancel = true,
            anim = { dict = 'anim@amb@business@weed@weed_inspecting_lo_med_hi@', clip = 'weed_stand_checkitem_lookat_hi_npc' }
        }) then
            TriggerServerEvent('zh-market:server:appraise')
        end
    else
        lib.notify({title = 'Nothing to Appraise', description = 'You have no unidentified items.', type = 'error'})
    end
end
