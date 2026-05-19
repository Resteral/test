-- Server side logic if needed for item usage (e.g. using a USB item to trigger the hack)
-- Assuming QB-Core or ESX structure if you want to add item usage later.

-- Example for QB-Core (Uncomment to use)
/*
local QBCore = exports['qb-core']:GetCoreObject()

QBCore.Functions.CreateUseableItem("hacking_usb", function(source, item)
    local Player = QBCore.Functions.GetPlayer(source)
    if Player then
        TriggerClientEvent('usb-hacking:client:startHackItem', source)
    end
end)
*/
