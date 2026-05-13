-- Database Init
CreateThread(function()
    MySQL.query([[
        CREATE TABLE IF NOT EXISTS `zh_persistent_peds` (
            `id` INT NOT NULL AUTO_INCREMENT,
            `model` VARCHAR(50) NOT NULL,
            `coords` TEXT NOT NULL,
            `scenario` VARCHAR(100) DEFAULT NULL,
            `label` VARCHAR(100) DEFAULT 'Interact',
            PRIMARY KEY (`id`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
    ]])
end)

RegisterNetEvent('zh-ped-builder:server:saveNPC', function(model, coords, heading, scenario, label)
    local coordsData = json.encode({x = coords.x, y = coords.y, z = coords.z, h = heading})
    MySQL.insert('INSERT INTO zh_persistent_peds (model, coords, scenario, label) VALUES (?, ?, ?, ?)', {
        model, coordsData, scenario, label
    })
end)

-- Load NPCs on startup
lib.callback.register('zh-ped-builder:server:getNPCs', function()
    return MySQL.query.await('SELECT * FROM zh_persistent_peds')
end)
