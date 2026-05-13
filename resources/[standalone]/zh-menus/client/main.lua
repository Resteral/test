-- ZH Menus: Main Client Logic
RegisterNetEvent('zh-menus:client:receiveInvoice', function(senderId, amount, reason)
    local alert = lib.alertDialog({
        header = 'Incoming Invoice',
        content = ('Mechanic (ID: %s) has sent you an invoice.\n\nReason: %s\nAmount: $%s'):format(senderId, reason, amount),
        centered = true,
        cancel = true,
        labels = {
            confirm = 'Pay Now',
            cancel = 'Refuse'
        }
    })

    if alert == 'confirm' then
        TriggerServerEvent('zh-menus:server:payInvoice', senderId, amount, reason)
    else
        exports.qbx_core:Notify("You refused the invoice.", "inform")
        TriggerServerEvent('qbx_core:Notify', senderId, "Player refused the invoice.", "error")
    end
end)

-- Battle Pass Event (UI Implementation needed)
RegisterNetEvent('zh-menus:client:openBattlePass', function()
    -- Redirect to Oasis Hub with Battle Pass Tab open
    ExecuteCommand('oasis')
    -- We'll add a tab for Battle Pass in zh-oasis-hub
end)
