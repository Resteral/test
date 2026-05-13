-- Pacific Standard Siege
local pacificCoords = vec3(255.0, 225.0, 101.0)
local vaultCoords = vec3(262.2, 223.1, 101.7)

CreateThread(function()
    -- Initial Guard Detail
    SpawnTacticalGuards(pacificCoords, "s_m_m_chemsec_01", "WEAPON_CARBINERIFLE", 6, "HATES_PLAYER")
    
    -- Target: Main Vault Doors
    exports.ox_target:addBoxZone({
        coords = vaultCoords,
        size = vec3(2, 2, 3),
        rotation = 45,
        debug = false,
        options = {
            {
                label = "Breach Vault (Hacking + Thermite)",
                icon = "fas fa-laptop-code",
                onSelect = function()
                    StartPacificHeist()
                end
            }
        }
    })
end)

function StartPacificHeist()
    local hasLaptop = exports.ox_inventory:Search('count', 'hacking_laptop')
    if hasLaptop < 1 then
        exports.qbx_core:Notify("You need a Hacking Laptop to bypass the security grid!", "error")
        return
    end

    -- Phase 1: Security Bypass
    if lib.progressBar({ duration = 15000, label = 'Bypassing Security Grid...', useWhileDead = false, canCancel = true, anim = { dict = 'anim@heists@ornate_bank@hack', clip = 'hack_loop' } }) then
        
        -- Spawn Reinforcements
        exports.qbx_core:Notify("SECURITY COMPROMISED. NO-FLY ZONE ACTIVATED.", "error")
        SpawnTacticalGuards(pacificCoords, "s_m_m_security_01", "WEAPON_SMG", 6, "HATES_PLAYER")
        
        -- Phase 2: Vault Breach
        local success = lib.skillCheck({'hard', 'hard', 'hard', 'hard'}, {'w', 'a', 's', 'd'})
        if success then
            exports.qbx_core:Notify("Vault Unlocked! Secure the gold!", "success")
            TriggerServerEvent('zh-heist:server:lootPacific')
        else
            exports.qbx_core:Notify("Hacking Failed! Security lockdown in progress!", "error")
        end
    end
end
