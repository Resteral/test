RegisterNetEvent('zh-mrpd:client:openArmory', function()
    local armory = {
        id = 'mrpd_armory',
        title = 'MRPD Tactical Armory',
        options = {
            {
                title = 'Standard Issue Pistol',
                description = 'Regulated firearm for field duty.',
                icon = 'gun',
                onSelect = function()
                    exports.ox_inventory:AddItem('weapon_pistol', 1)
                end
            },
            {
                title = 'Combat PDW',
                description = 'High-capacity suppression for tactical ops.',
                icon = 'gun',
                onSelect = function()
                    exports.ox_inventory:AddItem('weapon_combatpdw', 1)
                end
            },
            {
                title = 'Tactical Vest',
                description = 'Lightweight ballistic protection.',
                icon = 'vest',
                onSelect = function()
                    exports.ox_inventory:AddItem('armor', 1)
                end
            }
        }
    }

    lib.registerContext(armory)
    lib.showContext('mrpd_armory')
end)

-- Locker Room (Static Location)
local lockerCoords = vec3(460.0, -991.0, 30.7)
exports.ox_target:addSphereZone({
    coords = lockerCoords,
    radius = 1.5,
    options = {
        {
            label = "Change Clothes",
            icon = "fas fa-shirt",
            onSelect = function()
                TriggerEvent('illenium-appearance:client:openOutfitMenu')
            end,
            job = 'police'
        }
    }
})
