local activeWasher = {}

RegisterNetEvent('zh-laundry:server:startProcess', function(amount, type)
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end

    local itemName = (type == 'blood') and 'black_money' or 'dirty_money'
    local timer = (type == 'blood') and 900000 or 120000 -- 15m vs 2m

    if exports.ox_inventory:RemoveItem(src, itemName, amount) then
        local displayType = (type == 'blood') and "Blood Money" or "Dirty Money"
        exports.qbx_core:Notify(src, "Cycle started for " .. displayType .. ". Completion in " .. (timer/60000) .. " minutes.", "success")
        
        SetTimeout(timer, function()
            local cleanAmount = math.floor(amount * 0.85) -- Improved 15% Fee for Dirty
            if type == 'blood' then cleanAmount = math.floor(amount * 0.80) end -- 20% for Blood
            
            player.Functions.AddMoney('cash', cleanAmount, "Laundered " .. displayType)
            
            exports.qbx_core:Notify(src, "Wash cycle complete. Clean cash retrieved: $" .. cleanAmount, "success")
            TriggerServerEvent('zh-oasis:server:addXP', 250, 'Financial Cleansing')
            
            -- Log to Discord
            exports['zh-warehouses']:SendToDiscord("Ransom Laundry", "CID: " .. player.PlayerData.citizenid .. " washed $" .. amount .. " " .. displayType .. " (Clean: $" .. cleanAmount .. ")", 65280)
        end)
    end
end)
