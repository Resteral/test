RegisterNetEvent('zh-weapon-manuf:server:finishForge', function(weaponModel)
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end

    -- Check Resources (Simplified for demo)
    -- local iron = exports.ox_inventory:Search(src, 'count', 'iron')
    -- if iron < 15 then return end

    -- Get Syndicate Name (Placeholder logic)
    local syndicateName = "Syndicate_Alpha" -- Dynamic based on group membership
    local logoUrl = "nui://zh-syndicate-hq/logos/alpha.png" -- Path to the group logo

    local metadata = {
        serial = "RANSOM-" .. math.random(1111, 9999),
        brand = syndicateName,
        logo = logoUrl,
        description = "Stamped with " .. syndicateName .. " Insignia."
    }

    exports.ox_inventory:AddItem(src, weaponModel, 1, metadata)
    exports.qbx_core:Notify(src, "Weapon forged with organization insignia.", "success")
    
    -- Log to Discord
    exports['zh-warehouses']:SendToDiscord("Armory Production", syndicateName .. " produced " .. weaponModel, 16711680)
end)
