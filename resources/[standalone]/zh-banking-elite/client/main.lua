-- ZH Banking Elite: Physical Card ATM Interaction
local atmProps = { `prop_atm_01`, `prop_atm_02`, `prop_atm_03`, `prop_fleeca_atm` }

exports.ox_target:addModel(atmProps, {
    {
        label = "Insert Bank Card",
        icon = "fas fa-credit-card",
        onSelect = function(data)
            local hasCard = exports.ox_inventory:Search('count', {'visa_card', 'mastercard'})
            if hasCard > 0 then
                StartATMSequence(data.entity)
            else
                exports.qbx_core:Notify("You need a physical bank card to use this terminal.", "error")
            end
        end
    },
    {
        label = "Attach Card Skimmer",
        icon = "fas fa-microchip",
        item = "card_skimmer",
        onSelect = function(data)
            AttachSkimmer(data.entity)
        end
    },
    {
        label = "Retrieve Skimmer Data",
        icon = "fas fa-database",
        onSelect = function(data)
            TriggerServerEvent('zh-banking:server:retrieveSkimmer', GetEntityCoords(data.entity))
        end
    }
})

function AttachSkimmer(entity)
    if lib.progressBar({
        duration = 10000,
        label = 'Affixing Electronic Skimmer...',
        useWhileDead = false,
        canCancel = true,
        anim = { dict = 'anim@amb@clubhouse@tutorial@bkr_tut_ig3@', clip = 'machinery_loop_worker' }
    }) then
        TriggerServerEvent('zh-banking:server:attachSkimmer', GetEntityCoords(entity))
    end
end

function StartATMSequence(entity)
    local ped = cache.ped
    
    -- Set vulnerability state for nearby attackers
    LocalPlayer.state:set('wallet_out', true, true)
    
    -- Step 1: Wallet Out
    lib.requestAnimDict('missheistdockssetup1ig_5@base')
    TaskPlayAnim(ped, 'missheistdockssetup1ig_5@base', 'workers_setup_amb_commander', 8.0, -8.0, -1, 49, 0, false, false, false)
    
    local wallet = CreateObject(`prop_ld_wallet_01`, 0, 0, 0, true, true, true)
    AttachEntityToEntity(wallet, ped, GetPedBoneIndex(ped, 18905), 0.15, 0.05, 0.02, 80.0, 0.0, 0.0, true, true, false, true, 1, true)
    
    if lib.progressBar({
        duration = 5000, -- Longer duration for "Vulnerability Window"
        label = 'Retrieving Wallet...',
        useWhileDead = false,
        canCancel = true,
    }) then
        -- Step 2: Card Out
        local card = CreateObject(`prop_cs_credit_card`, 0, 0, 0, true, true, true)
        AttachEntityToEntity(card, ped, GetPedBoneIndex(ped, 57005), 0.1, 0.02, -0.01, 90.0, 0.0, 0.0, true, true, false, true, 1, true)
        
        if lib.progressBar({
            duration = 1500,
            label = 'Selecting Card...',
            useWhileDead = false,
            canCancel = true,
        }) then
            -- Step 3: Insert into ATM
            TaskPlayAnim(ped, 'missheistdockssetup1ig_5@base', 'workers_setup_amb_commander', 8.0, -8.0, 1000, 49, 0, false, false, false)
            
            if lib.progressBar({
                duration = 2000,
                label = 'Inserting Card into Terminal...',
                useWhileDead = false,
                canCancel = true,
            }) then
                CleanupATMProps(wallet, card)
                TriggerServerEvent('zh-banking:server:atmUsed', GetEntityCoords(entity))
                OpenATMMenu()
            else
                CleanupATMProps(wallet, card)
            end
        else
            CleanupATMProps(wallet, card)
        end
    else
        CleanupATMProps(wallet, card)
    end
end

function CleanupATMProps(wallet, card)
    LocalPlayer.state:set('wallet_out', false, true)
    if wallet and DoesEntityExist(wallet) then DeleteObject(wallet) end
    if card and DoesEntityExist(card) then DeleteObject(card) end
    ClearPedTasks(cache.ped)
end

-- Attacker Interaction
exports.ox_target:addGlobalPlayer({
    {
        label = "Snatch Wallet",
        icon = "fas fa-hand-rock",
        canInteract = function(entity, distance, data)
            return Entity(entity).state.wallet_out
        end,
        onSelect = function(data)
            TriggerServerEvent('zh-banking:server:initiateSnatch', GetPlayerServerId(data.entity))
        end
    }
})

RegisterNetEvent('zh-banking:client:startSnatchMinigame', function(isAttacker, targetId)
    local ped = cache.ped
    
    -- Cinematic Setup
    lib.requestAnimDict('nm@arm_wrestling')
    TaskPlayAnim(ped, 'nm@arm_wrestling', 'aw_ig_intro_alt1_b', 8.0, -8.0, -1, 49, 0, false, false, false)
    
    -- Asymmetric Difficulty: Defender (Victim) has the advantage
    local difficulty = isAttacker and {'medium', 'medium', 'hard'} or {'easy', 'easy'}
    local success = lib.skillCheck(difficulty, {'w', 'a', 's', 'd'})
    
    if success then
        TriggerServerEvent('zh-banking:server:resolveSnatch', targetId, isAttacker)
        if isAttacker then
            lib.notify({title = 'Success', description = 'You overpowered them and secured the asset!', type = 'success'})
        else
            lib.notify({title = 'Defense Successful', description = 'You maintained control of your belongings.', type = 'success'})
        end
    else
        -- If attacker fails or victim fails
        if isAttacker then
            lib.notify({title = 'Failure', description = 'They were too strong. You were pushed back.', type = 'error'})
        else
            lib.notify({title = 'Defense Failed', description = 'You lost your grip!', type = 'error'})
        end
        TriggerServerEvent('zh-banking:server:resolveSnatch', targetId, false)
    end
    
    ClearPedTasks(ped)
end)

function OpenATMMenu()
    lib.callback('zh-banking:server:getAccounts', false, function(accounts)
        local options = {}
        for _, acc in ipairs(accounts) do
            table.insert(options, {
                title = acc.label .. " (****" .. acc.id:sub(-4) .. ")",
                description = "Balance: $" .. acc.balance,
                onSelect = function()
                    ManageAccount(acc)
                end
            })
        end

        lib.registerContext({
            id = 'atm_main',
            title = 'Oasis ATM Terminal',
            options = options
        })
        lib.showContext('atm_main')
    end)
end

function ManageAccount(acc)
    local input = lib.inputDialog('Withdrawal: ' .. acc.label, {
        { type = 'number', label = 'Amount', description = 'Enter amount to withdraw', icon = 'dollar-sign' }
    })

    if input then
        TriggerServerEvent('zh-banking:server:withdraw', acc.id, input[1])
    end
end
