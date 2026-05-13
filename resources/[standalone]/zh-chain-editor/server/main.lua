RegisterNetEvent('zh-chain-editor:server:mintChain', function(data)
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end

    local metadata = {
        base = data.base,
        charm = data.charm,
        off = data.off,
        rot = data.rot,
        description = "A custom-minted jewelry piece."
    }

    if exports.ox_inventory:AddItem(src, 'custom_chain', 1, metadata) then
        exports.qbx_core:Notify(src, 'Your custom piece has been minted!', 'success')
        exports.txAdmin:logger(('Player %s (%s) minted a custom chain: %s + %s'):format(GetPlayerName(src), player.PlayerData.citizenid, data.base, data.charm))
    end
end)

exports('useChain', function(event, item, inventory, slotInfo)
    if event == 'usingItem' then
        TriggerClientEvent('zh-chain-editor:client:toggleChain', inventory.id, item.metadata)
        return false -- Don't consume item
    end
end)
