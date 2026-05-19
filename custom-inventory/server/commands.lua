-- ============================================
-- ADMIN COMMANDS
-- ============================================

-- Give item: /giveitem [player_id] [item_name] [amount]
RegisterCommand('giveitem', function(source, args)
    if source ~= 0 then
        -- Check if player is admin (replace with your admin system)
        if not IsPlayerAceAllowed(source, 'command.giveitem') then
            TriggerClientEvent('inventory:client:notify', source, 'No permission', 'error')
            return
        end
    end

    local targetId = tonumber(args[1])
    local itemName = args[2]
    local amount = tonumber(args[3]) or 1

    if not targetId or not itemName then
        if source == 0 then
            print("Usage: /giveitem [player_id] [item_name] [amount]")
        end
        return
    end

    local def = INV.GetItemDef(itemName)
    if not def then
        local msg = "Unknown item: " .. itemName
        if source == 0 then print(msg) else
            TriggerClientEvent('inventory:client:notify', source, msg, 'error')
        end
        return
    end

    local ok, err = AddItem(targetId, itemName, amount)
    if ok then
        local msg = ("Gave %sx %s to player %s"):format(amount, def.label, targetId)
        if source == 0 then print(msg) else
            TriggerClientEvent('inventory:client:notify', source, msg, 'success')
        end
        TriggerClientEvent('inventory:client:notify', targetId, ("Received %sx %s"):format(amount, def.label), 'success')
    else
        local msg = "Failed: " .. (err or "unknown error")
        if source == 0 then print(msg) else
            TriggerClientEvent('inventory:client:notify', source, msg, 'error')
        end
    end
end, false)

-- Remove item: /removeitem [player_id] [item_name] [amount]
RegisterCommand('removeitem', function(source, args)
    if source ~= 0 and not IsPlayerAceAllowed(source, 'command.removeitem') then
        TriggerClientEvent('inventory:client:notify', source, 'No permission', 'error')
        return
    end

    local targetId = tonumber(args[1])
    local itemName = args[2]
    local amount = tonumber(args[3]) or 1

    if not targetId or not itemName then return end

    local ok, err = RemoveItem(targetId, itemName, amount)
    if ok then
        local msg = ("Removed %sx %s from player %s"):format(amount, itemName, targetId)
        if source == 0 then print(msg) else
            TriggerClientEvent('inventory:client:notify', source, msg, 'success')
        end
    end
end, false)

-- Clear inventory: /clearinv [player_id]
RegisterCommand('clearinv', function(source, args)
    if source ~= 0 and not IsPlayerAceAllowed(source, 'command.clearinv') then
        TriggerClientEvent('inventory:client:notify', source, 'No permission', 'error')
        return
    end

    local targetId = tonumber(args[1])
    if not targetId then return end

    ClearInventory(targetId)

    local msg = "Cleared inventory for player " .. targetId
    if source == 0 then print(msg) else
        TriggerClientEvent('inventory:client:notify', source, msg, 'success')
    end
end, false)

-- Inspect inventory: /invinspect [player_id]
RegisterCommand('invinspect', function(source, args)
    if source ~= 0 and not IsPlayerAceAllowed(source, 'command.invinspect') then return end

    local targetId = tonumber(args[1])
    if not targetId then return end

    local inv = GetInventory(targetId)
    if not inv then
        print("Player " .. targetId .. " has no inventory")
        return
    end

    print("=== Inventory for player " .. targetId .. " ===")
    for i, slot in pairs(inv.slots) do
        if slot then
            print(("  Slot %d: %s x%d"):format(i, slot.item, slot.count))
        end
    end
end, false)
