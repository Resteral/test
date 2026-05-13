exports.ox_target:addGlobalPed({
    {
        label = "Offer Narcotics",
        icon = "fas fa-hand-holding-dollar",
        onSelect = function(data)
            OfferDrugs(data.entity)
        end,
        canInteract = function(entity)
            return not IsPedAPlayer(entity) and not IsPedInAnyVehicle(entity)
        end
    }
})

function OfferDrugs(entity)
    local hasRansom = exports.ox_inventory:Search('count', 'ransom_drug')
    
    if hasRansom > 0 then
        if lib.progressBar({
            duration = 5000,
            label = "Negotiating deal...",
            useWhileDead = false,
            canCancel = true,
            anim = { dict = 'mp_common', clip = 'givetake2_a' }
        }) then
            TriggerServerEvent('zh-drugs:server:sellToNPC', 'ransom_drug')
        end
    else
        lib.notify({title = 'No Product', description = 'You have nothing to sell.', type = 'error'})
    end
end
