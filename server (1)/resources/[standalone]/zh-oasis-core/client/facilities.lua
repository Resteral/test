local qbx = exports.qbx_core

-- Bitcoin Miner Interaction
CreateThread(function()
    exports.ox_target:addModel(`v_res_tre_serverrack`, {
        {
            name = 'manage_miner',
            icon = 'fab fa-bitcoin',
            label = 'Manage BTC Farm',
            onSelect = function(data)
                local entity = data.entity
                local netId = NetworkGetNetworkIdFromEntity(entity)
                lib.callback('zh-oasis:server:getMinerStats', false, function(stats)
                    if stats then
                        SendNUIMessage({
                            action = 'openMinerUI',
                            payload = { balance = stats.balance }
                        })
                        SetNuiFocus(true, true)
                        -- Store the active miner
                        SetResourceKvp('active_miner', tostring(netId))
                    end
                end, netId)
            end
        },
        {
            name = 'hack_miner',
            icon = 'fas fa-usb',
            label = 'Insert USB (Steal BTC)',
            items = {'usb_tier1', 'usb_tier2', 'usb_tier3'}, -- Needs one of these
            onSelect = function(data)
                local entity = data.entity
                local netId = NetworkGetNetworkIdFromEntity(entity)
                -- Start a hacking minigame or progress bar
                if lib.progressBar({
                    duration = 8000,
                    label = 'Deploying Malicious Payload...',
                    useWhileDead = false,
                    canCancel = true,
                    disable = { move = true, combat = true },
                    anim = { dict = 'anim@heists@prison_heiststation@cop_reactions', clip = 'cop_b_idle' }
                }) then
                    TriggerServerEvent('zh-oasis:server:stealBitcoin', netId)
                end
            end
        }
    })
end)

-- Money Laundry Machine Interaction
CreateThread(function()
    exports.ox_target:addModel(`prop_washer_01`, {
        {
            name = 'wash_money',
            icon = 'fas fa-soap',
            label = 'Wash Illicit Cash',
            onSelect = function(data)
                SendNUIMessage({
                    action = 'openLaundryUI'
                })
                SetNuiFocus(true, true)
            end
        }
    })
end)

-- Crafting Bench Interaction
CreateThread(function()
    exports.ox_target:addModel({`prop_tool_bench_02`, `crafting_bench`}, {
        {
            name = 'use_crafting_bench',
            icon = 'fas fa-hammer',
            label = 'Access Armory Workbench',
            onSelect = function(data)
                local currentWep = exports.ox_inventory:getCurrentWeapon()
                local wepName = currentWep and currentWep.label or 'WEAPON_UNARMED'
                
                SetNuiFocus(true, true)
                SendNUIMessage({
                    action = 'openWorkbench',
                    weapon = wepName
                })
            end
        }
    })
end)

-- NUI Callbacks
RegisterNUICallback('collectBitcoin', function(data, cb)
    local netId = GetResourceKvpString('active_miner')
    if netId then
        TriggerServerEvent('zh-oasis:server:collectBitcoin', tonumber(netId))
    end
    cb('ok')
end)

RegisterNUICallback('startLaundry', function(data, cb)
    local amount = data.amount
    if amount and amount > 0 then
        TriggerServerEvent('zh-oasis:server:washCashMachine', amount)
    end
    cb('ok')
end)

RegisterNUICallback('closeUI', function(data, cb)
    if data.ui == 'miner' or data.ui == 'laundry' then
        SetNuiFocus(false, false)
    end
    cb('ok')
end)
