-- ZH Weapon Dealers: Client Logic
local Dealers = {
    {
        id = 'pro_dealer',
        model = `s_m_y_blackops_01`,
        coords = vec4(1166.5, -3194.5, 5.9, 90.0), -- Elysian Island Industrial
        scenario = 'WORLD_HUMAN_GUARD_STAND',
        label = 'Talk to The Professional',
        icon = 'fas fa-briefcase'
    },
    {
        id = 'street_dealer',
        model = `g_m_y_famdnf_01`,
        coords = vec4(116.5, -1960.5, 20.3, 315.0), -- Davis Alleyway
        scenario = 'WORLD_HUMAN_SMOKING_POT',
        label = 'Talk to the Dealer',
        icon = 'fas fa-handshake'
    },
    {
        id = 'heavy_dealer',
        model = `s_m_m_highsec_01`,
        coords = vec4(1205.5, -3115.1, 5.5, 180.0), -- Near Blackmarket location
        scenario = 'WORLD_HUMAN_STAND_GUARD',
        label = 'Access Heavy Ordinance',
        icon = 'fas fa-gun'
    }
}

CreateThread(function()
    for _, dealer in ipairs(Dealers) do
        RequestModel(dealer.model)
        while not HasModelLoaded(dealer.model) do Wait(0) end

        local ped = CreatePed(0, dealer.model, dealer.coords.x, dealer.coords.y, dealer.coords.z - 1.0, dealer.coords.w, false, false)
        SetEntityAsMissionEntity(ped, true, true)
        SetBlockingOfNonTemporaryEvents(ped, true)
        SetEntityInvincible(ped, true)
        FreezeEntityPosition(ped, true)
        
        if dealer.scenario then
            TaskStartScenarioInPlace(ped, dealer.scenario, 0, true)
        end

        exports.ox_target:addLocalEntity(ped, {
            {
                name = 'open_weapon_shop_' .. dealer.id,
                icon = dealer.icon,
                label = dealer.label,
                onSelect = function()
                    local player = exports.qbx_core:GetPlayerData()
                    local rep = (player.metadata and player.metadata.weapon_rep) or 0
                    
                    if rep >= 50 then
                        exports.ox_inventory:openInventory('shop', { type = dealer.id })
                    else
                        lib.notify({
                            title = 'Access Denied',
                            description = 'The Heavy doesn\'t talk to amateurs. Come back when you have 50 Reputation.',
                            type = 'error'
                        })
                    end
                end
            }
        })
    end
end)
