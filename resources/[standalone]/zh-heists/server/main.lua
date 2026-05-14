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

-- Pacific Heist Logic
RegisterNetEvent('zh-heist:server:startPacificAlarm', function()
    -- Trigger global police alert if dispatch is present
    if exports['zh-police-dispatch'] then
        exports['zh-police-dispatch']:TriggerAlarm('Pacific Standard Bank', 'Armed Robbery In Progress')
    end

    -- Give access to cameras to MRPD
    local players = exports.qbx_core:GetPlayers()
    for _, playerId in ipairs(players) do
        local player = exports.qbx_core:GetPlayer(playerId)
        if player and player.PlayerData.job.name == 'police' then
            TriggerClientEvent('qbx_core:client:Notify', playerId, "BANK ALARM: Pacific Standard Camera Feeds are now ONLINE. Use /bankcams to monitor.", "inform")
            -- We could also trigger a specific event to enable a NUI app or similar
        end
    end
end)

RegisterNetEvent('zh-heist:server:openPacificGate', function(coords)
    -- In a real scenario, you'd use a doorlock system like ox_doorlock
    -- For now, we notify other clients or just log the breach
    print("Pacific Gate Breached at: " .. tostring(coords))
end)

local lootedStacks = {}

RegisterNetEvent('zh-heist:server:lootPacificStack', function(id)
    local src = source
    if lootedStacks[id] then return end -- Anti-cheat simple check
    
    lootedStacks[id] = true
    
    local amount = math.random(25000, 50000)
    local gold = math.random(1, 3)
    
    exports.ox_inventory:AddItem(src, 'markedbills', amount)
    exports.ox_inventory:AddItem(src, 'gold_bar', gold)
    
    TriggerClientEvent('qbx_core:client:Notify', src, "Secured $" .. amount .. " in Marked Bills.", "success")
end)

RegisterNetEvent('zh-heist:server:lootDepositBox', function(id)
    local src = source
    
    local chance = math.random(1, 100)
    local item = "visa_card"
    if chance > 80 then
        item = "mastercard"
    end
    
    exports.ox_inventory:AddItem(src, item, 1)
    exports.ox_inventory:AddItem(src, 'markedbills', math.random(5000, 15000))
    
    -- Rare Parts Loot (Pacific = T2/T3)
    local partChance = math.random(1, 100)
    if partChance > 90 then
        exports.ox_inventory:AddItem(src, 'servo_module_t3', 1)
    elseif partChance > 80 then
        exports.ox_inventory:AddItem(src, 'shoe_sole_t3', 1)
    elseif partChance > 70 then
        exports.ox_inventory:AddItem(src, 'glove_mesh_t3', 1)
    elseif partChance > 50 then
        local t2Items = {'servo_module_t2', 'shoe_sole_t2', 'glove_mesh_t2'}
        exports.ox_inventory:AddItem(src, t2Items[math.random(1, #t2Items)], 1)
    end
    
    if math.random(1, 100) > 90 then
        exports.ox_inventory:AddItem(src, 'gold_bar', 1)
    end
    
    TriggerClientEvent('qbx_core:client:Notify', src, "Secured high-tier banking card and valuables.", "success")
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

    -- Extra chance for parts (Shoe Store = T1/T2/T3)
    local partChance = math.random(1, 100)
    if partChance > 98 then
        exports.ox_inventory:AddItem(src, 'shoe_sole_t3', 1)
        TriggerClientEvent('qbx_core:client:Notify', src, "LEGENDARY FIND! Recovered a Masterwork Shoe Sole.", "success")
    elseif partChance > 90 then
        exports.ox_inventory:AddItem(src, 'shoe_sole_t2', 1)
        TriggerClientEvent('qbx_core:client:Notify', src, "Found a reinforced carbon sole!", "success")
    elseif partChance > 70 then
        exports.ox_inventory:AddItem(src, 'shoe_sole_t1', 1)
    elseif partChance > 60 then
        exports.ox_inventory:AddItem(src, 'servo_module_t1', 1)
    end
end)
