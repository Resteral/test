RegisterNetEvent('zh-darkweb:server:buy', function(id)
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end

    local price = 0
    local item = ''
    if id == 'exploit_v1' then price = 0.0012; item = 'exploit_card_v1'
    elseif id == 'interceptor' then price = 0.0035; item = 'phone_interceptor'
    elseif id == 'cloner' then price = 0.0028; item = 'keyfob_cloner' end

    -- Check Bitcoin Balance (Integrate with zh-bitcoin)
    -- local btc = exports['zh-bitcoin']:GetBalance(src)
    -- For now, assume success for testing or check a generic meta
    
    exports.ox_inventory:AddItem(src, item, 1)
    exports.qbx_core:Notify(src, "Digital payload downloaded: " .. item, "success")
end)

RegisterNetEvent('zh-darkweb:server:getPhoneNumber', function(targetId)
    local src = source
    local target = exports.qbx_core:GetPlayer(targetId)
    if not target then return end

    local phoneNumber = target.PlayerData.charinfo.phone
    exports.qbx_core:Notify(src, "Intercepted Frequency. Target Number: " .. phoneNumber, "success")
end)
