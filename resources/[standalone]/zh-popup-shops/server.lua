local activeShops = {}

-- Create a unique shop stash when a player places a stall
RegisterNetEvent('zh-popup-shops:server:createShop', function(netId)
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end

    local shopId = 'popup_shop_' .. player.PlayerData.citizenid
    activeShops[shopId] = {
        owner = player.PlayerData.citizenid,
        netId = netId,
        inventory = {},
        prices = {}
    }

    -- Register the stash with ox_inventory
    exports.ox_inventory:RegisterStash(shopId, 'Trade Stall: ' .. player.PlayerData.charinfo.firstname, 50, 100000, player.PlayerData.citizenid)
    
    TriggerClientEvent('qbx_core:client:Notify', src, "Trade Stall Established. Open the management menu to set prices.", "success")
end)

lib.callback.register('zh-popup-shops:server:getPrices', function(source, shopId)
    return activeShops[shopId]?.prices or {}
end)

RegisterNetEvent('zh-popup-shops:server:updatePrice', function(shopId, itemName, price)
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player or activeShops[shopId].owner ~= player.PlayerData.citizenid then return end

    activeShops[shopId].prices[itemName] = price
    TriggerClientEvent('qbx_core:client:Notify', src, "Price for " .. itemName .. " updated to $" .. price, "success")
end)

RegisterNetEvent('zh-popup-shops:server:buyItem', function(shopId, itemName, count)
    local src = source
    local buyer = exports.qbx_core:GetPlayer(src)
    local shop = activeShops[shopId]
    if not buyer or not shop then return end

    local price = shop.prices[itemName] or 0
    if price <= 0 then 
        return TriggerClientEvent('qbx_core:client:Notify', src, "This item is not for sale.", "error")
    end

    local totalPrice = price * count
    if buyer.PlayerData.money['cash'] < totalPrice then
        return TriggerClientEvent('qbx_core:client:Notify', src, "Insufficient cash for this purchase.", "error")
    end

    -- Attempt to remove from shop stash
    local removed = exports.ox_inventory:RemoveItem(shopId, itemName, count)
    if removed then
        buyer.Functions.RemoveMoney('cash', totalPrice, 'Pop-Up Purchase')
        exports.ox_inventory:AddItem(src, itemName, count)
        
        -- Give money to owner (even if offline, in a real system we'd use bank)
        local owner = exports.qbx_core:GetPlayerByCitizenId(shop.owner)
        if owner then
            owner.Functions.AddMoney('bank', totalPrice, 'Pop-Up Shop Sale')
            exports.qbx_core:Notify(owner.PlayerData.source, "An item was sold from your stall! Received $" .. totalPrice, "success")
        end
        
        TriggerClientEvent('qbx_core:client:Notify', src, "Purchase successful: " .. count .. "x " .. itemName, "success")
    else
        TriggerClientEvent('qbx_core:client:Notify', src, "Item out of stock.", "error")
    end
end)
