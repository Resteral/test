RegisterNetEvent('zh-scrapping:server:scrapVehicle', function(netId)
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end

    local vehicle = NetworkGetEntityFromNetworkId(netId)
    if not DoesEntityExist(vehicle) then return end

    -- Remove Vehicle
    DeleteEntity(vehicle)

    -- Payout Materials
    local rewards = {
        { name = 'metal_scrap', amount = math.random(15, 30) },
        { name = 'plastic_scrap', amount = math.random(5, 15) },
        { name = 'electronic_scrap', amount = math.random(2, 8) },
        { name = 'rubber', amount = math.random(5, 10) }
    }

    for _, item in ipairs(rewards) do
        exports.ox_inventory:AddItem(src, item.name, item.amount)
    end

    exports.qbx_core:Notify(src, "Vehicle scrapped. Materials harvested.", "success")
    TriggerServerEvent('zh-oasis:server:addXP', 200, 'Vehicle Salvage Operation')
end)

local itemPrices = {
    metal_scrap = 5,
    plastic_scrap = 3,
    electronic_scrap = 15,
    rubber = 4
}

RegisterNetEvent('zh-scrapping:server:sellItem', function(itemName, amount)
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end

    local price = itemPrices[itemName]
    if not price then return end

    local count = exports.ox_inventory:Search(src, 'count', itemName)
    if count >= amount then
        exports.ox_inventory:RemoveItem(src, itemName, amount)
        local total = amount * price
        player.Functions.AddMoney('cash', total, "Scrapyard Salvage Sale")
        exports.qbx_core:Notify(src, "Sold " .. amount .. " " .. itemName .. " for $" .. total, "success")
        TriggerServerEvent('zh-oasis:server:addXP', 50, 'Scrapyard Transaction')
    end
end)
