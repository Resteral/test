local activePassive = {}

RegisterNetEvent('zh-home:server:startPassive', function(type)
    local src = source
    local cid = exports.qbx_core:GetPlayer(src).PlayerData.citizenid
    
    if activePassive[cid] then
        exports.qbx_core:Notify(src, "Operational limit reached. Only one active node permitted per citizen.", "error")
        return
    end

    activePassive[cid] = type
    exports.qbx_core:Notify(src, type .. " node initialized. Passive yield will synchronize every 10 minutes.", "success")
end)

CreateThread(function()
    while true do
        Wait(600000) -- 10 Minutes
        for cid, type in pairs(activePassive) do
            local player = exports.qbx_core:GetPlayerByCitizenId(cid)
            if player then
                local amount = 0
                local item = ''
                if type == 'Counterfeit' then
                    amount = math.random(500, 1500)
                    item = 'dirty_money'
                else
                    amount = math.random(200, 800)
                    item = 'cash'
                end
                
                exports.ox_inventory:AddItem(player.PlayerData.source, item, amount)
                exports.qbx_core:Notify(player.PlayerData.source, "Operational yield received: " .. amount .. " " .. item, "success")
            end
        end
    end
end)
