local qbx = exports.qbx_core

-- The Broker: Global Stock Persistent State
local GlobalMasterStock = 1
local MasterPrice = 50000 -- RC Balance Requirement

-- The Broker NPC: The Shadow
local BrokerModel = `s_m_m_chemsec_01`
local BrokerCoords = vec4(1196.5, -3112.5, 6.0, 90.0) -- Clandestine Spot near Terminal
local BrokerPed = nil

CreateThread(function()
    local model = GetHashKey('s_m_m_chemsec_01')
    RequestModel(model)
    while not HasModelLoaded(model) do Wait(50) end
    BrokerPed = CreatePed(4, model, BrokerCoords.x, BrokerCoords.y, BrokerCoords.z, BrokerCoords.w, false, true)
    SetModelAsNoLongerNeeded(model)
    if not BrokerPed or BrokerPed == 0 then return end
    SetEntityAsMissionEntity(BrokerPed, true, true)
    SetBlockingOfNonTemporaryEvents(BrokerPed, true)
    SetEntityInvincible(BrokerPed, true)
    FreezeEntityPosition(BrokerPed, true)
    
    exports.ox_target:addLocalEntity(BrokerPed, {
        {
            name = 'talk_to_broker',
            icon = 'fas fa-user-secret',
            label = 'Negotiate with "The Broker"',
            onSelect = function()
                OpenBrokerMenu()
            end
        }
    })
end)

function OpenBrokerMenu()
    lib.callback('zh-oasis:server:getBrokerStock', false, function(stock)
        lib.registerContext({
            id = 'broker_main_menu',
            title = 'THE_BROKER // BLACK_ASSETS',
            options = {
                {
                    title = 'Master Exploit Software',
                    description = 'A self-replicating cryptographic core. Stock: ' .. stock .. '/1',
                    icon = 'fas fa-crown',
                    disabled = stock <= 0,
                    onSelect = function()
                        AttemptMasterPurchase()
                    end
                }
            }
        })
        lib.showContext('broker_main_menu')
    end)
end

function AttemptMasterPurchase()
    local input = lib.inputDialog('Broker Authorization', {
        { type = 'checkbox', label = 'I accept the risk of being followed', required = true }
    })

    if input then
        TriggerServerEvent('zh-oasis:server:purchaseMasterExploit')
    end
end

-- Restock logic handled on server-side to prevent client-side os.time errors
