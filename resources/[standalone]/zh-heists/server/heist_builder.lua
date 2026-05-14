-- ZH-Heists: Dynamic Heist Architect (Server)
CreateThread(function()
    MySQL.query([[
        CREATE TABLE IF NOT EXISTS `zh_heist_nodes` (
            `id` INT NOT NULL AUTO_INCREMENT,
            `heist_type` VARCHAR(50) NOT NULL, -- 'casino', 'jewelry', 'custom'
            `node_type` VARCHAR(50) NOT NULL, -- 'hack', 'drill', 'loot', 'guard'
            `coords` TEXT NOT NULL,
            `metadata` TEXT DEFAULT NULL,
            PRIMARY KEY (`id`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
    ]])
end)

RegisterNetEvent('zh-heists:server:saveNode', function(heistType, nodeType, coords, metadata)
    local src = source
    local group = exports.qbx_core:GetPlayerData(src).group or 'user'
    if group ~= 'admin' and group ~= 'god' then return end

    local coordsData = json.encode({x = coords.x, y = coords.y, z = coords.z, h = GetEntityHeading(GetPlayerPed(src))})
    MySQL.insert('INSERT INTO zh_heist_nodes (heist_type, node_type, coords, metadata) VALUES (?, ?, ?, ?)', {
        heistType, nodeType, coordsData, json.encode(metadata or {})
    })
    TriggerClientEvent('qbx_core:client:Notify', src, "Node Successfully Registered to Syndicate Architect.", "success")
end)

lib.callback.register('zh-heists:server:getNodes', function()
    return MySQL.query.await('SELECT * FROM zh_heist_nodes')
end)
