-- ZH Banking Elite: Physical Card ATM Interaction
local atmProps = { `prop_atm_01`, `prop_atm_02`, `prop_atm_03`, `prop_fleeca_atm` }

exports.ox_target:addModel(atmProps, {
    {
        label = "Insert Bank Card",
        icon = "fas fa-credit-card",
        onSelect = function(data)
            local hasCard = exports.ox_inventory:Search('count', {'visa_card', 'mastercard'})
            if hasCard > 0 then
                -- Inform server of ATM use for skimming check
                TriggerServerEvent('zh-banking:server:atmUsed', GetEntityCoords(data.entity))
                OpenATMMenu()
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
