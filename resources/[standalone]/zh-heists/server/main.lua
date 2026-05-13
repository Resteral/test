-- ZH-Heists: Server-Side Management
local shoeItems = {
    ['common_kicks'] = true,
    ['nexus_runners'] = true,
    ['cyber_v3_sneakers'] = true
}

for item, _ in pairs(shoeItems) do
    exports.qbx_core:CreateUseableItem(item, function(source)
        TriggerClientEvent('zh-heists:client:equipShoes', source, item)
    end)
end

-- Money Briefcase Opening Logic (Elite Upgrade)
exports.qbx_core:CreateUseableItem('cash_briefcase', function(source)
    local src = source
    if exports.ox_inventory:RemoveItem(src, 'cash_briefcase', 1) then
        local cashAmount = math.random(50000, 100000)
        local goldBars = math.random(2, 5)
        local chance = math.random(1, 100)

        exports.ox_inventory:AddItem(src, 'money', cashAmount)
        exports.ox_inventory:AddItem(src, 'gold_bar', goldBars)

        if chance > 90 then
            exports.ox_inventory:AddItem(src, 'hacking_laptop', 1)
            TriggerClientEvent('qbx_core:client:Notify', src, "CRITICAL FIND! Found a Hacking Laptop inside.", "success")
        end

        TriggerClientEvent('qbx_core:client:Notify', src, "Briefcase cracked. Secured $" .. cashAmount .. " and " .. goldBars .. " Gold Bars.", "success")
    end
end)

-- Reward Logic for Shoe Robbery
RegisterNetEvent('zh-heist:server:lootShoes', function()
    local src = source
    local chance = math.random(1, 100)
    local item = "common_kicks"

    if chance > 95 then
        item = "cyber_v3_sneakers"
    elseif chance > 70 then
        item = "nexus_runners"
    end

    exports.ox_inventory:AddItem(src, item, 1)
end)
