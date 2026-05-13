local ghostPed = nil
local currentGhostLoc = nil

RegisterNetEvent('zh-nexus:client:updateGhostLoc', function(loc)
    currentGhostLoc = loc
    if ghostPed then
        DeleteEntity(ghostPed)
        ghostPed = nil
    end
end)

-- Spawning the Ghost Ped when near
CreateThread(function()
    while true do
        local sleep = 1000
        if currentGhostLoc then
            local playerCoords = GetEntityCoords(PlayerPedId())
            local dist = #(playerCoords - vec3(currentGhostLoc.x, currentGhostLoc.y, currentGhostLoc.z))
            
            if dist < 50.0 and not ghostPed then
                lib.requestModel(`s_m_m_dockwork_01`)
                ghostPed = CreatePed(4, `s_m_m_dockwork_01`, currentGhostLoc.x, currentGhostLoc.y, currentGhostLoc.z, currentGhostLoc.w, false, false)
                SetEntityInvincible(ghostPed, true)
                SetBlockingOfNonTemporaryEvents(ghostPed, true)
                FreezeEntityPosition(ghostPed, true)
                
                -- Task: Smoking or looking at phone
                TaskStartScenarioInPlace(ghostPed, "WORLD_HUMAN_SMOKING", 0, true)
            elseif dist > 60.0 and ghostPed then
                DeleteEntity(ghostPed)
                ghostPed = nil
            end

            if dist < 3.0 then
                sleep = 0
                lib.showTextUI('[E] - Speak to The Ghost', { position = 'left-center' })
                if IsControlJustPressed(0, 38) then
                    OpenGhostMenu()
                end
            else
                lib.hideTextUI()
            end
        end
        Wait(sleep)
    end
end)

function OpenGhostMenu()
    TriggerServerEvent('zh-nexus:server:foundGhost')
    
    lib.registerContext({
        id = 'ghost_menu',
        title = 'The Ghost - Hardware Export',
        options = {
            {
                title = 'Hacking Laptop',
                description = 'Professional grade decryption hardware. $25,000',
                icon = 'laptop',
                onSelect = function()
                    TriggerServerEvent('zh-nexus:server:buyGhostItem', 'hacking_laptop', 25000)
                end
            },
            {
                title = 'Master Keycard',
                description = 'Bypasses standard bank security. $50,000',
                icon = 'id-card',
                onSelect = function()
                    TriggerServerEvent('zh-nexus:server:buyGhostItem', 'master_keycard', 50000)
                end
            },
            {
                title = 'Thermite Charge',
                description = 'For when you need to get through doors fast. $15,000',
                icon = 'fire',
                onSelect = function()
                    TriggerServerEvent('zh-nexus:server:buyGhostItem', 'thermite', 15000)
                end
            },
            {
                title = 'Standard Drill',
                description = 'Silent and efficient for vault work. $8,000',
                icon = 'screwdriver-wrench',
                onSelect = function()
                    TriggerServerEvent('zh-nexus:server:buyGhostItem', 'drill_standard', 8000)
                end
            }
        }
    })
    lib.showContext('ghost_menu')
end
