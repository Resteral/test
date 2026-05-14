-- ZH Debug Suite: Tactical Asset Testing
RegisterCommand('test_arsenal', function(source)
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player or (player.PlayerData.group ~= 'admin' and player.PlayerData.group ~= 'god') then return end

    -- 1. Custom Branded Gun
    local gunMeta = {
        serial = "TEST-9999",
        brand = "GHOST_OPERATIONS",
        description = "DEBUG_ASSET: Specialized Syndicate Armory Stamp."
    }
    exports.ox_inventory:AddItem(src, 'WEAPON_PISTOL', 1, gunMeta)

    -- 2. Custom Chain
    local chainMeta = {
        label = "Diamond Syndicate Chain",
        description = "Custom-made luxury jewelry.",
        quality = "Elite"
    }
    exports.ox_inventory:AddItem(src, 'gold_chain', 1, chainMeta)

    -- 3. Custom Clothing Design
    local designMeta = {
        id = "DEBUG_DESIGN",
        label = "Midnight Tactical Suit",
        clothing = { torso = 1, pants = 1 },
        description = "Architected via Tailor Elite System."
    }
    exports.ox_inventory:AddItem(src, 'custom_design', 1, designMeta)

    -- 4. Heist Tools
    exports.ox_inventory:AddItem(src, 'hacking_laptop', 1)
    exports.ox_inventory:AddItem(src, 'security_usb', 1)
    exports.ox_inventory:AddItem(src, 'hammer', 1)
    exports.ox_inventory:AddItem(src, 'vinnumber_kit', 1)

    TriggerClientEvent('qbx_core:client:Notify', src, "Tactical Testing Suite Deployed. Check your inventory.", "success")
end)

RegisterCommand('test_software', function(source)
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end

    local software = {
        decryptor_v1 = true,
        casino_bypass_v2 = true,
        jewelry_v1 = true
    }
    player.Functions.SetMetaData('zh_software', software)
    TriggerClientEvent('qbx_core:client:Notify', src, "All Security Protocols installed on your device.", "success")
end)
