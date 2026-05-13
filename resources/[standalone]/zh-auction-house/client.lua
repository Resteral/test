RegisterCommand('auctions', function()
    ToggleUI()
end)

function ToggleUI()
    isOpen = not isOpen
    SetNuiFocus(isOpen, isOpen)
    if isOpen then
        SendNUIMessage({ action = 'show' })
    else
        SendNUIMessage({ action = 'hide' })
    end
end

RegisterNUICallback('close', function()
    ToggleUI()
end)

RegisterNUICallback('post', function()
    local input = lib.inputDialog('Post Auction Listing', {
        {type = 'input', label = 'Item Name', placeholder = 'e.g. titanium_frame', required = true},
        {type = 'number', label = 'Starting Bid', icon = 'dollar-sign', required = true}
    })

    if not input then return end

    TriggerServerEvent('zh-auctions:server:postListing', input[1], input[2])
end)
