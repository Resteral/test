-- Tactical Carry Restrictions
-- Rule: 1 Backpack + 1 (Briefcase OR Dufflebag)

exports('canCarryItem', function(source, inventory, item, count, metadata)
    if item.name == 'backpack' then
        local count = exports.ox_inventory:Search(source, 'count', 'backpack')
        if count >= 1 then
            return false, "You are already carrying a backpack."
        end
    end

    if item.name == 'briefcase' or item.name == 'dufflebag' then
        local hasBriefcase = exports.ox_inventory:Search(source, 'count', 'briefcase')
        local hasDufflebag = exports.ox_inventory:Search(source, 'count', 'dufflebag')
        
        if hasBriefcase >= 1 or hasDufflebag >= 1 then
            return false, "You cannot carry more than one large tactical container."
        end
    end

    return true
end)
