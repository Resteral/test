RegisterNetEvent('zh-mrpd:server:addAttachment', function(slot, component)
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end

    if player.PlayerData.job.name ~= 'police' then return end

    local success = exports.ox_inventory:AddComponent(src, slot, component)
    if success then
        exports.qbx_core:Notify(src, "Tactical component installed.", "success")
    else
        exports.qbx_core:Notify(src, "Incompatible weapon component.", "error")
    end
end)
