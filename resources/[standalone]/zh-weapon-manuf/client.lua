local activeBench = nil

exports.ox_target:addModel(`prop_toolchest_03`, {
    {
        label = "Access Weapon Bench",
        icon = "fas fa-hammer",
        onSelect = function()
            OpenManufMenu()
        end,
        canInteract = function()
            return GetInteriorFromEntity(cache.ped) ~= 0
        end
    }
})

function OpenManufMenu()
    lib.registerContext({
        id = 'weapon_manuf',
        title = 'RANSOM_ARMORY_FORGE',
        options = {
            {
                title = 'Forge Syndicate Pistol',
                description = 'Requires: 15x Iron, 5x Weapon Parts',
                icon = 'fas fa-gun',
                onSelect = function()
                    StartForging('WEAPON_PISTOL')
                end
            },
            {
                title = 'Forge Syndicate SMG',
                description = 'Requires: 25x Steel, 10x Tactical Rails',
                icon = 'fas fa-gun',
                onSelect = function()
                    StartForging('WEAPON_SMG')
                end
            },
            {
                title = 'Assemble Kevlar Plate',
                description = 'Requires: 10x Steel, 5x Industrial Plastic',
                icon = 'fas fa-shield-halved',
                onSelect = function()
                    StartForging('kevlar_plate')
                end
            },
            {
                title = 'Mold Ballistic Helmet',
                description = 'Requires: 5x Steel, 10x Industrial Plastic',
                icon = 'fas fa-helmet-safety',
                onSelect = function()
                    StartForging('tactical_helmet')
                end
            }
        }
    })
    lib.showContext('weapon_manuf')
end

function StartForging(weaponModel)
    if lib.progressBar({
        duration = 45000,
        label = "Forging " .. weaponModel .. "...",
        useWhileDead = false,
        canCancel = true,
        anim = { dict = 'amb@world_human_hammering@male@base', clip = 'base' }
    }) then
        TriggerServerEvent('zh-weapon-manuf:server:finishForge', weaponModel)
    end
end
