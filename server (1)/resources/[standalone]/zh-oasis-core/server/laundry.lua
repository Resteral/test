-- Ransom Tactical Money Laundering Server Logic
RegisterNetEvent('zh-oasis:server:cleanMoney', function(count)
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end

    -- Verify player actually has the bills
    local hasBills = exports.ox_inventory:Search(src, 'count', 'marked_bills')
    if hasBills < count then return end

    -- Calculation Logic (15% Fee)
    local fee = 0.15
    local cleanAmount = math.floor(count * (1.0 - fee))

    -- Exfiltrate Assets
    if exports.ox_inventory:RemoveItem(src, 'marked_bills', count) then
        player.Functions.AddMoney('cash', cleanAmount)
        TriggerClientEvent('ox_lib:notify', src, { 
            title = 'ASSETS_CLEANED', 
            description = 'Successfully laundered $' .. count .. ' (Net: $' .. cleanAmount .. ').', 
            type = 'success' 
        })
        
        -- Document the activity in the SQL manifest
        MySQL.insert('INSERT INTO zh_criminal_activity (citizenid, activity_type, details) VALUES (?, ?, ?)', {
            player.PlayerData.citizenid,
            'MONEY_LAUNDERING',
            'Laundered $' .. count .. ' marked bills.'
        })
    end
end)
