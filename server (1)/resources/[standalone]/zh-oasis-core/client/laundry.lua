-- Ransom Tactical Money Laundering (The Washer)
local washerCoords = vec4(-1055.5, -1450.2, 5.0, 300.0) -- Vespucci Alley

-- 1. Manifest the Washer NPC
CreateThread(function()
    local model = GetHashKey('a_m_m_beach_01')
    RequestModel(model)
    while not HasModelLoaded(model) do Wait(50) end
    local ped = CreatePed(0, model, washerCoords.x, washerCoords.y, washerCoords.z - 1.0, washerCoords.w, false, false)
    SetModelAsNoLongerNeeded(model)
    if not ped or ped == 0 then return end
    SetEntityInvincible(ped, true)
    FreezeEntityPosition(ped, true)
    SetBlockingOfNonTemporaryEvents(ped, true)
    
    exports.ox_target:addLocalEntity(ped, {
        {
            name = 'talk_washer',
            icon = 'fas fa-soap',
            label = 'Negotiate Laundering',
            onSelect = function()
                OpenWasherMenu()
            end
        }
    })
end)

function OpenWasherMenu()
    lib.registerContext({
        id = 'washer_menu',
        title = 'THE_WASHER // ASSET_CLEANING',
        options = {
            {
                title = 'Clean Marked Bills',
                description = 'Fee: 15% // Exfiltrate Clean Assets',
                icon = 'fas fa-sack-dollar',
                onSelect = function()
                    local count = exports.ox_inventory:Search('count', 'marked_bills')
                    if count > 0 then
                        TriggerServerEvent('zh-oasis:server:cleanMoney', count)
                    else
                        lib.notify({ title = 'Zero Assets', description = 'You have no marked bills to clean.', type = 'error' })
                    end
                end
            }
        }
    })
    lib.showContext('washer_menu')
end
