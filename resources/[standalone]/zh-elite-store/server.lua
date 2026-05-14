-- ZH Elite Store: Server Logic
RegisterNetEvent('zh-elite-store:server:buyItem', function(data)
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end

    local price = data.price
    local itemId = data.id

    if player.PlayerData.money['cash'] >= price then
        if player.Functions.RemoveMoney('cash', price, 'Elite Store Purchase') then
            -- Dispatch Drone instead of direct add
            TriggerEvent('zh-drone:server:requestDrop', {
                id = itemId,
                label = itemId:gsub('_', ' '):upper(),
                amount = 1
            }, src)
        end
    else
        exports.qbx_core:Notify(src, "Insufficient cash for this asset.", "error")
    end
end)

lib.callback.register('zh-elite-store:server:getCash', function(source)
    local player = exports.qbx_core:GetPlayer(source)
    if not player then return 0 end
    return player.PlayerData.money['cash'] or 0
end)
