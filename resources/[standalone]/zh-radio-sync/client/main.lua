-- ZH Radio Sync: Smart Bridge Logic
local currentFrequency = 0
local hasBluetooth = false

-- Monitor Inventory for Bluetooth Radio
CreateThread(function()
    while true do
        local count = exports.ox_inventory:Search('count', 'bluetooth_radio')
        hasBluetooth = count > 0
        Wait(5000)
    end
end)

-- Monitor Radio Frequency
CreateThread(function()
    while true do
        local freq = exports['pma-voice']:getRadioFrequency()
        if freq ~= currentFrequency then
            currentFrequency = freq
            if hasBluetooth and currentFrequency > 0 then
                exports.qbx_core:Notify("Bluetooth Sync: Connected to Tactical Freq " .. currentFrequency, "success")
                -- Tell phone to switch to this group
                SendNUIMessage({
                    action = "updateRadioGroup",
                    frequency = currentFrequency
                })
            end
        end
        Wait(2000)
    end
end)

-- Radio Text Command
RegisterCommand('rt', function(source, args)
    if not hasBluetooth then
        exports.qbx_core:Notify("You need a Bluetooth Radio to use tactical texting.", "error")
        return
    end
    
    if currentFrequency == 0 then
        exports.qbx_core:Notify("Not connected to any radio frequency.", "error")
        return
    end

    local message = table.concat(args, " ")
    if message == "" then return end

    TriggerServerEvent('zh-radio-sync:server:sendRadioText', currentFrequency, message)
end)

-- Receive Radio Text from Server
RegisterNetEvent('zh-radio-sync:client:receiveRadioText', function(sender, frequency, message)
    if currentFrequency == frequency and hasBluetooth then
        TriggerEvent('chat:addMessage', {
            color = { 255, 165, 0 },
            multiline = true,
            args = { "[Radio: " .. frequency .. "MHz]", sender .. ": " .. message }
        })
        -- Audible alert
        PlaySoundFrontend(-1, "PIN_BUTTON", "ATM_SOUNDS", 1)
    end

end)
