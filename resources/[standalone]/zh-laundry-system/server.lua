local activeWasher = {}

RegisterNetEvent('zh-laundry:server:startProcess', function(amount, type)
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end

    local itemName = (type == 'blood') and 'black_money' or 'dirty_money'
    local timer = (type == 'blood') and 180000 or 60000 -- 3m vs 1m (Faster for testing)

    local count = exports.ox_inventory:Search(src, 'count', itemName)
    if count < amount then return exports.qbx_core:Notify(src, "Insufficient " .. itemName:gsub('_', ' '), "error") end

    if exports.ox_inventory:RemoveItem(src, itemName, amount) then
        local displayType = (type == 'blood') and "Blood Money" or "Dirty Money"
        exports.qbx_core:Notify(src, "Wash cycle initialized for " .. displayType .. ". Secure exfiltration in progress.", "success")
        
        SetTimeout(timer, function()
            local fee = (type == 'blood') and 0.25 or 0.10 -- 25% for blood, 10% for dirty
            local cleanAmount = math.floor(amount * (1.0 - fee))
            
            player.Functions.AddMoney('cash', cleanAmount, "Syndicate Laundry: " .. displayType)
            exports.qbx_core:Notify(src, "Wash cycle complete. Clean assets exfiltrated: $" .. cleanAmount, "success")
            
            -- Synergy with Battlepass/XP
            TriggerEvent('zh-battlepass:server:addXP', src, 150)
            
            -- Log to Discord/Audit
            exports['zh-admin-nexus']:LogFinancial('LAUNDRY', ('Operative %s washed %d %s (Cleaned: %d)'):format(player.PlayerData.citizenid, amount, displayType, cleanAmount))
        end)
    end
end)
