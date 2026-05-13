local executiveEstates = {
    { id = 'eclipse_penthouse', label = 'Eclipse Towers Penthouse', coords = vec3(-600.0, 50.0, 100.0), type = 'HighEnd' },
    { id = 'vinewood_mansion', label = 'Vinewood Hills Estate', coords = vec3(-300.0, 600.0, 150.0), type = 'Mansion' }
}

exports.ox_target:addBoxZone({
    coords = vec3(-614.0, 40.0, 97.0), -- Eclipse Entrance
    size = vec3(2.0, 2.0, 2.0),
    rotation = 0.0,
    options = {
        {
            label = "Enter Executive Estate",
            icon = "fas fa-building",
            onSelect = function()
                OpenEstateMenu('eclipse_penthouse')
            end
        }
    }
})

function OpenEstateMenu(id)
    lib.registerContext({
        id = 'estate_mgmt',
        title = 'RANSOM_EXECUTIVE_ESTATE',
        options = {
            {
                title = 'Enter Residence',
                description = 'Access primary luxury interior.',
                icon = 'fas fa-door-open',
                onSelect = function()
                    EnterResidence(id)
                end
            },
            {
                title = 'Private Garage',
                description = 'Deploy vehicles from your high-capacity fleet.',
                icon = 'fas fa-car',
                onSelect = function()
                    -- Garage Logic
                end
            },
            {
                title = 'Helipad Access',
                description = 'Call in aerial support or private transport.',
                icon = 'fas fa-helicopter',
                onSelect = function()
                    -- Helipad Logic
                end
            },
            {
                title = 'Operational Hub',
                description = 'Sync with Ransom Command and Home Income.',
                icon = 'fas fa-laptop-code',
                onSelect = function()
                    ExecuteCommand('phone:nexus')
                end
            }
        }
    })
    lib.showContext('estate_mgmt')
end

function EnterResidence(id)
    DoScreenFadeOut(500)
    Wait(500)
    -- Teleport to Luxury IPL
    DoScreenFadeIn(500)
    lib.notify({title = 'Welcome Home', description = 'Executive protocols active. Security synchronized.', type = 'success'})
end
