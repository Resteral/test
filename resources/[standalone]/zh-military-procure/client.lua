local militaryVehicles = {
    { model = `insurgent`, label = 'Insurgent LAPV', price = 2500000 },
    { model = `technical`, label = 'Technical (Machine Gun)', price = 1200000 },
    { model = `barrage`, label = 'Barrage (Tactical)', price = 3000000 },
    { model = `buzzard2`, label = 'Buzzard Attack Chopper', price = 5000000 }
}

exports.ox_target:addBoxZone({
    coords = vec3(-1100.0, -3100.0, 13.0), -- Secret Hangar
    size = vec3(2.0, 2.0, 2.0),
    rotation = 0.0,
    options = {
        {
            label = "Consult Arms Dealer",
            icon = "fas fa-shield-virus",
            onSelect = function()
                OpenMilitaryMarket()
            end
        }
    }
})

function OpenMilitaryMarket()
    -- Hypothetical check for Group XP
    local groupXP = 50000 -- Would fetch from zh-syndicate-hq
    if groupXP < 25000 then
        lib.notify({title = 'Access Denied', description = 'Your organization lacks the operational influence for heavy procurement.', type = 'error'})
        return
    end

    local options = {}
    for _, v in ipairs(militaryVehicles) do
        table.insert(options, {
            title = v.label,
            description = 'Unit Cost: $' .. v.price,
            icon = 'fas fa-truck-monster',
            onSelect = function()
                TriggerServerEvent('zh-military:server:purchase', v.model, v.price)
            end
        })
    end

    lib.registerContext({
        id = 'military_market',
        title = 'RANSOM_HEAVY_ASSETS',
        options = options
    })
    lib.showContext('military_market')
end
