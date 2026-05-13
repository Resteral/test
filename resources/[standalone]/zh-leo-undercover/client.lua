local undercoverVehicles = {
    { model = `buffalos`, label = 'Undercover Buffalo STX' },
    { model = `jubilee`, label = 'Stealth Jubilee' },
    { model = `granger2`, label = 'Undercover Granger 3600' }
}

RegisterCommand('undercover', function()
    -- Check if LEO
    OpenUndercoverGarage()
end)

function OpenUndercoverGarage()
    local options = {}
    for _, v in ipairs(undercoverVehicles) do
        table.insert(options, {
            title = v.label,
            description = 'Equipped with Hidden Sirens and Tactical GPS.',
            icon = 'fas fa-car-side',
            onSelect = function()
                SpawnUndercover(v.model)
            end
        })
    end

    lib.registerContext({
        id = 'leo_undercover',
        title = 'RANSOM_GHOST_FLEET',
        options = options
    })
    lib.showContext('leo_undercover')
end

function SpawnUndercover(model)
    lib.requestModel(model)
    local ped = cache.ped
    local coords = GetEntityCoords(ped)
    local heading = GetEntityHeading(ped)

    local veh = CreateVehicle(model, coords.x, coords.y, coords.z, heading, true, false)
    SetVehicleModKit(veh, 0)
    SetVehicleLivery(veh, 0) -- Force civilian look
    SetVehicleNumberPlateText(veh, "RANSOM")
    
    -- Hidden Sirens Logic (Standard script integration)
    Entity(veh).state:set('isUndercover', true, true)
    
    lib.notify({title = 'Fleet Deployed', description = 'Undercover unit active. Maintain stealth.', type = 'success'})
end
