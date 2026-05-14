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

-- Weapon Bench (Tactical Room)
local benchCoords = vec3(461.5, -986.5, 30.7)
exports.ox_target:addSphereZone({
    coords = benchCoords,
    radius = 1.2,
    options = {
        {
            label = "Modify Service Weapon",
            icon = "fas fa-screwdriver-wrench",
            onSelect = function()
                OpenWeaponBench()
            end,
            job = 'police'
        }
    }
})

function OpenWeaponBench()
    local playerWeapon = exports.ox_inventory:GetCurrentWeapon()
    if not playerWeapon then
        lib.notify({title = 'No Weapon', description = 'You must be holding a weapon to modify it.', type = 'error'})
        return
    end

    local components = {
        {
            title = 'Tactical Flashlight',
            description = 'High-lumen flashlight for low-light ops.',
            icon = 'lightbulb',
            onSelect = function()
                TriggerServerEvent('zh-mrpd:server:addAttachment', playerWeapon.slot, 'COMPONENT_AT_PI_FLSH')
            end
        },
        {
            title = 'Suppressor',
            description = 'Tactical noise reduction.',
            icon = 'volume-mute',
            onSelect = function()
                TriggerServerEvent('zh-mrpd:server:addAttachment', playerWeapon.slot, 'COMPONENT_AT_PI_SUPP')
            end
        }
    }

    lib.registerContext({
        id = 'leo_weapon_bench',
        title = 'LEO Weapon Bench',
        options = components
    })
    lib.showContext('leo_weapon_bench')
end

-- Bank Surveillance Terminal (Dispatch Area)
local cameraTerminalCoords = vec3(448.4, -995.1, 30.7)
exports.ox_target:addSphereZone({
    coords = cameraTerminalCoords,
    radius = 1.0,
    options = {
        {
            label = "Monitor Bank Cameras",
            icon = "fas fa-video",
            onSelect = function()
                TriggerEvent('zh-heists:client:showCameraFeed', 'pacific_internal')
            end,
            job = 'police'
        }
    }
})
