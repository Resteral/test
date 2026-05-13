exports.ox_target:addGlobalPlayer({
    {
        label = "Search Person",
        icon = "fas fa-hand-holding-dollar",
        onSelect = function(data)
            SearchPerson(data.entity)
        end,
        canInteract = function(entity)
            -- Check if hands up or incapacitated
            return IsEntityPlayingAnim(entity, "missminuteman_1ig_2", "handsup_enter", 3) or IsPedDeadOrDying(entity)
        end
    }
})

function SearchPerson(entity)
    local serverId = GetPlayerServerId(NetworkGetPlayerIndexFromPed(entity))
    
    if lib.progressBar({
        duration = 5000,
        label = "Searching pockets...",
        useWhileDead = false,
        canCancel = true,
        anim = { dict = 'mp_common', clip = 'givetake2_a' }
    }) then
        exports.ox_inventory:openInventory('player', serverId)
        lib.notify({title = 'Access Gained', description = 'You are now searching ' .. serverId, type = 'success'})
    end
end
