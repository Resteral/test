local qbx = exports.qbx_core

-- Default Stock Manifest
local DefaultGunStock = {
    { name = 'WEAPON_PISTOL', label = 'Pistol', price = 2500, count = 10, enabled = true },
    { name = 'WEAPON_APPISTOL', label = 'AP Pistol', price = 7500, count = 5, enabled = true },
    { name = 'ammo-9', label = '9mm Rounds', price = 50, count = 100, enabled = true },
    { name = 'at_flashlight', label = 'Tactical Flashlight', price = 500, count = 10, enabled = true }
}

-- In-memory cache (should be moved to DB for persistence)
local StoreStock = {}

lib.callback.register('zh-oasis:server:getGunShopStock', function(source, storeId)
    if not StoreStock[storeId] then
        StoreStock[storeId] = json.decode(json.encode(DefaultGunStock))
    end
    
    local filtered = {}
    for _, item in ipairs(StoreStock[storeId]) do
        if item.enabled then table.insert(filtered, item) end
    end
    return filtered
end)

RegisterServerEvent('zh-oasis:server:buyGunShopItem', function(storeId, itemName)
    local src = source
    local player = qbx:GetPlayer(src)
    if not player then return end

    local stock = StoreStock[storeId]
    if not stock then return end

    for _, item in ipairs(stock) do
        if item.name == itemName then
            if item.count > 0 then
                local moneyType = 'cash'
                local price = item.price
                local hasNetwork = player.PlayerData.metadata['zh_unlocked_skills'] and player.PlayerData.metadata['zh_unlocked_skills']['market_network']
                if hasNetwork then
                    price = math.floor(price * 0.85)
                end

                if player.PlayerData.money[moneyType] >= price then
                    player.Functions.RemoveMoney(moneyType, price, "gunshop-purchase")
                    exports.ox_inventory:AddItem(src, item.name, 1)
                    item.count = item.count - 1
                    if hasNetwork then
                        lib.notify(src, { title = 'Black Market Network', description = '15% discount applied! You acquired ' .. item.label, type = 'success' })
                    else
                        lib.notify(src, { title = 'Purchase Complete', description = 'You acquired ' .. item.label, type = 'success' })
                    end
                else
                    lib.notify(src, { title = 'Insufficient Funds', description = 'You need more cash for this asset.', type = 'error' })
                end
            else
                lib.notify(src, { title = 'Out of Stock', description = 'This manifest is depleted.', type = 'error' })
            end
            break
        end
    end
end)

RegisterServerEvent('zh-oasis:server:updateGunShopPrices', function(storeId, newPrices)
    local src = source
    local player = qbx:GetPlayer(src)
    if not player or player.PlayerData.metadata['zh_business_owner'] ~= storeId then return end

    if StoreStock[storeId] then
        for _, item in ipairs(StoreStock[storeId]) do
            if newPrices[item.name] then
                item.price = newPrices[item.name]
            end
        end
        lib.notify(src, { title = 'Prices Updated', description = 'Store manifest retail values updated.', type = 'success' })
    end
end)
