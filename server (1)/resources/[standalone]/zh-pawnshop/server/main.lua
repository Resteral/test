local QBCore = exports['qbx_core']

MySQL.ready(function()
    MySQL.Async.execute([[
        CREATE TABLE IF NOT EXISTS `zh_pawnshop` (
            `id` int(11) NOT NULL AUTO_INCREMENT,
            `citizenid` varchar(50) NOT NULL,
            `seller_name` varchar(50) NOT NULL,
            `item_name` varchar(50) NOT NULL,
            `item_label` varchar(100) NOT NULL,
            `amount` int(11) NOT NULL,
            `price` int(11) NOT NULL,
            `metadata` longtext DEFAULT NULL,
            `status` varchar(20) DEFAULT 'listed',
            `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
            PRIMARY KEY (`id`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
    ]])
    local hasCol = MySQL.query.await("SHOW COLUMNS FROM `zh_pawnshop` LIKE 'currency'")
    if not hasCol or #hasCol == 0 then
        MySQL.Async.execute("ALTER TABLE `zh_pawnshop` ADD COLUMN `currency` varchar(20) DEFAULT 'money'", {})
    end
end)

lib.callback.register('zh-pawnshop:server:getListings', function(source)
    local result = MySQL.query.await('SELECT * FROM zh_pawnshop WHERE status = ? ORDER BY created_at DESC', {'listed'})
    for i=1, #result do
        if result[i].metadata then
            result[i].metadata = json.decode(result[i].metadata)
        end
    end
    return result
end)

lib.callback.register('zh-pawnshop:server:getMyItems', function(source)
    local player = QBCore:GetPlayer(source)
    if not player then return {} end
    local cid = player.PlayerData.citizenid

    local result = MySQL.query.await('SELECT * FROM zh_pawnshop WHERE citizenid = ? ORDER BY created_at DESC', {cid})
    for i=1, #result do
        if result[i].metadata then
            result[i].metadata = json.decode(result[i].metadata)
        end
    end
    return result
end)

lib.callback.register('zh-pawnshop:server:listItem', function(source, slot, price, amount, currency)
    local player = QBCore:GetPlayer(source)
    if not player then return false, "Player not found" end

    local cid = player.PlayerData.citizenid
    local charName = player.PlayerData.charinfo.firstname .. ' ' .. player.PlayerData.charinfo.lastname

    local item = exports.ox_inventory:GetSlot(source, slot)
    if not item then return false, "Item not found in that slot" end
    if item.count < amount then return false, "You don't have that many" end

    local metadataStr = item.metadata and json.encode(item.metadata) or nil
    currency = currency or 'money'

    local premiumItems = {
        ['hacking_laptop'] = true,
        ['money_laundry_machine'] = true,
        ['drug_table'] = true,
        ['usb_tier3'] = true,
        ['WEAPON_CERAMICPISTOL'] = true
    }
    if premiumItems[item.name] then
        currency = 'crypto'
    end

    if exports.ox_inventory:RemoveItem(source, item.name, amount, item.metadata, slot) then
        MySQL.insert.await('INSERT INTO zh_pawnshop (citizenid, seller_name, item_name, item_label, amount, price, metadata, status, currency) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)', {
            cid, charName, item.name, item.label or item.name, amount, price, metadataStr, 'listed', currency
        })
        return true, "Item successfully listed in the Pawn Shop"
    else
        return false, "Failed to remove item from inventory"
    end
end)

lib.callback.register('zh-pawnshop:server:buyItem', function(source, listingId)
    local player = QBCore:GetPlayer(source)
    if not player then return false, "Player not found" end

    local listing = MySQL.query.await('SELECT * FROM zh_pawnshop WHERE id = ? AND status = ?', {listingId, 'listed'})
    if not listing or #listing == 0 then return false, "Listing not found or already sold" end
    listing = listing[1]

    if listing.citizenid == player.PlayerData.citizenid then
        return false, "You cannot buy your own item"
    end

    local metadata = listing.metadata and json.decode(listing.metadata) or nil

    if listing.currency == 'crypto' then
        local cards = exports.ox_inventory:GetSlotsWithItem(source, 'crypto_wallet_card')
        if #cards == 0 then
            return false, "You must have a physical Hardware Crypto Wallet Card on your person to buy this."
        end
        local totalCrypto = 0
        for i = 1, #cards do
            local card = cards[i]
            if card.metadata and card.metadata.crypto then
                totalCrypto = totalCrypto + card.metadata.crypto
            end
        end
        if totalCrypto < listing.price then
            return false, ("Insufficient stored cryptocurrency on hardware wallet card. Requires %d RC."):format(listing.price)
        end

        local canCarry = exports.ox_inventory:CanCarryItem(source, listing.item_name, listing.amount)
        if not canCarry then return false, "You can't carry this item" end

        -- Deduct from cards
        local remaining = listing.price
        for i = 1, #cards do
            local card = cards[i]
            if remaining <= 0 then break end
            local cardMetadata = card.metadata or {}
            local cardCrypto = cardMetadata.crypto or 0
            if cardCrypto > 0 then
                local deduct = math.min(cardCrypto, remaining)
                cardMetadata.crypto = cardCrypto - deduct
                cardMetadata.description = string.format("Encrypted hardware cold storage wallet.\nStored Crypto: %d RC", cardMetadata.crypto)
                exports.ox_inventory:SetMetadata(source, card.slot, cardMetadata)
                remaining = remaining - deduct
            end
        end

        exports.ox_inventory:AddItem(source, listing.item_name, listing.amount, metadata)
        MySQL.update.await('UPDATE zh_pawnshop SET status = ? WHERE id = ?', {'sold', listingId})
        
        exports.txAdmin:logger(('Player %s bought pawn item %s for %d RC'):format(GetPlayerName(source), listing.item_name, listing.price))
        return true, "Item purchased successfully using physical crypto cold storage!"
    elseif listing.currency == 'blood_money' then
        local bloodCount = exports.ox_inventory:Search(source, 'count', 'blood_money')
        if bloodCount < listing.price then
            return false, "Not enough Blood Money"
        end

        local canCarry = exports.ox_inventory:CanCarryItem(source, listing.item_name, listing.amount)
        if not canCarry then return false, "You can't carry this item" end

        if exports.ox_inventory:RemoveItem(source, 'blood_money', listing.price) then
            exports.ox_inventory:AddItem(source, listing.item_name, listing.amount, metadata)
            MySQL.update.await('UPDATE zh_pawnshop SET status = ? WHERE id = ?', {'sold', listingId})
            
            exports.txAdmin:logger(('Player %s bought pawn item %s for %s Dirty Cash'):format(GetPlayerName(source), listing.item_name, listing.price))
            return true, "Item purchased successfully using Blood Money!"
        else
            return false, "Transaction failed"
        end
    else
        local money = exports.ox_inventory:Search(source, 'count', 'money')
        if money < listing.price then
            return false, "Not enough money"
        end

        local canCarry = exports.ox_inventory:CanCarryItem(source, listing.item_name, listing.amount)
        if not canCarry then return false, "You can't carry this item" end

        if exports.ox_inventory:RemoveItem(source, 'money', listing.price) then
            exports.ox_inventory:AddItem(source, listing.item_name, listing.amount, metadata)
            
            MySQL.update.await('UPDATE zh_pawnshop SET status = ? WHERE id = ?', {'sold', listingId})
            
            exports.txAdmin:logger(('Player %s bought pawn item %s for $%s'):format(GetPlayerName(source), listing.item_name, listing.price))
            return true, "Item purchased successfully"
        else
            return false, "Transaction failed"
        end
    end
end)

lib.callback.register('zh-pawnshop:server:claimItem', function(source, listingId)
    local player = QBCore:GetPlayer(source)
    if not player then return false, "Player not found" end
    local cid = player.PlayerData.citizenid

    local listing = MySQL.query.await('SELECT * FROM zh_pawnshop WHERE id = ? AND citizenid = ? AND status = ?', {listingId, cid, 'sold'})
    if not listing or #listing == 0 then return false, "Claim not found" end
    listing = listing[1]

    local payout = math.floor(listing.price * (1.0 - Config.CommissionRate))

    if listing.currency == 'crypto' then
        local cards = exports.ox_inventory:GetSlotsWithItem(source, 'crypto_wallet_card')
        if #cards == 0 then
            return false, "You need a physical Hardware Crypto Wallet Card on your person to exfiltrate the crypto payout."
        end
        local card = cards[1]
        local metadata = card.metadata or {}
        metadata.crypto = (metadata.crypto or 0) + payout
        metadata.description = string.format("Encrypted hardware cold storage wallet.\nStored Crypto: %d RC", metadata.crypto)
        exports.ox_inventory:SetMetadata(source, card.slot, metadata)
        MySQL.query.await('DELETE FROM zh_pawnshop WHERE id = ?', {listingId})
        return true, "Successfully exfiltrated payout of " .. payout .. " RC into physical hardware cold storage!"
    elseif listing.currency == 'blood_money' then
        MySQL.query.await('DELETE FROM zh_pawnshop WHERE id = ?', {listingId})
        exports.ox_inventory:AddItem(source, 'blood_money', payout)
        return true, "Successfully claimed " .. payout .. " in Blood Money!"
    else
        MySQL.query.await('DELETE FROM zh_pawnshop WHERE id = ?', {listingId})
        exports.ox_inventory:AddItem(source, 'money', payout)
        return true, "Successfully claimed $" .. payout
    end
end)

lib.callback.register('zh-pawnshop:server:cancelListing', function(source, listingId)
    local player = QBCore:GetPlayer(source)
    if not player then return false, "Player not found" end
    local cid = player.PlayerData.citizenid

    local listing = MySQL.query.await('SELECT * FROM zh_pawnshop WHERE id = ? AND citizenid = ? AND status = ?', {listingId, cid, 'listed'})
    if not listing or #listing == 0 then return false, "Listing not found" end
    listing = listing[1]

    local metadata = listing.metadata and json.decode(listing.metadata) or nil
    local canCarry = exports.ox_inventory:CanCarryItem(source, listing.item_name, listing.amount)
    
    if not canCarry then return false, "You can't carry this item right now" end

    MySQL.query.await('DELETE FROM zh_pawnshop WHERE id = ?', {listingId})
    exports.ox_inventory:AddItem(source, listing.item_name, listing.amount, metadata)
    
    return true, "Listing cancelled and item returned"
end)
