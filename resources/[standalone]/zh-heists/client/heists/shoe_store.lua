-- ZH-Heists: Shoe Store Robbery
local shoeStoreCoords = vec3(-710.0, -153.0, 37.0)
local isRobbing = false

CreateThread(function()
    -- Guard the store
    SpawnTacticalGuards(shoeStoreCoords, "s_m_m_security_01", "WEAPON_PUMPSHOTGUN", 3, "HATES_PLAYER")

    -- Target: Luxury Shoe Display
    exports.ox_target:addBoxZone({
        coords = vec3(-710.1, -153.5, 37.5),
        size = vec3(2, 4, 3),
        rotation = 0,
        debug = false,
        options = {
            {
                label = "Smash & Grab: Luxury Shoes (Crowbar)",
                icon = "fas fa-shoe-prints",
                items = "crowbar",
                onSelect = function()
                    StartShoeRobbery()
                end
            }
        }
    })
end)

function StartShoeRobbery()
    if isRobbing then return end
    isRobbing = true

    if lib.progressBar({
        duration = 10000,
        label = 'Smashing display and looting shoes...',
        useWhileDead = false,
        canCancel = true,
        anim = { dict = 'amb@world_human_hammering@male@base', clip = 'base' }
    }) then
        -- Play Glass Smash sound and effect
        PlaySoundFromCoord(-1, "Glass_Smash", shoeStoreCoords.x, shoeStoreCoords.y, shoeStoreCoords.z, "", 0, 0, 0)
        
        -- Spawn Reinforcements
        SpawnTacticalGuards(shoeStoreCoords, "s_f_y_cop_01", "WEAPON_SMG", 2, "HATES_PLAYER")
        
        -- Reward Logic (Random Tier)
        TriggerServerEvent('zh-heist:server:lootShoes')
        exports.qbx_core:Notify("Luxury footwear secured! Get out of there!", "success")
    end

    isRobbing = false
end
