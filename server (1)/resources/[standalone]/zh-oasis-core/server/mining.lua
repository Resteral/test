local qbx = exports.qbx_core

RegisterServerEvent('zh-oasis:server:finishMining', function(coords)
    local src = source
    local player = qbx:GetPlayer(src)
    if not player then return end

    local yieldMult = exports['zh-oasis-core']:GetYieldMultiplier()
    local lootTable = {
        { name = 'iron_ore', chance = 60, min = 2, max = 5 },
        { name = 'copper_ore', chance = 40, min = 1, max = 3 },
        { name = 'titanium_ore', chance = 15, min = 1, max = 2 },
        { name = 'gold_ore', chance = 10, min = 1, max = 2 },
        { name = 'obsidian_fragment', chance = 5, min = 1, max = 1 },
        { name = 'neural_crystal', chance = 1, min = 1, max = 1 }
    }

    for _, item in ipairs(lootTable) do
        if math.random(1, 100) <= item.chance then
            local count = math.floor(math.random(item.min, item.max) * yieldMult)
            if count > 0 then
                exports.ox_inventory:AddItem(src, item.name, count)
                
                if item.chance <= 5 then -- Rare notification
                    TriggerClientEvent('ox_lib:notify', src, {
                        title = 'RARE_DEPOSIT_FOUND',
                        description = 'You have extracted a ' .. item.name .. '!',
                        type = 'success'
                    })
                end

                -- Mission Progress Check
                if item.name == 'titanium_ore' then
                    local active = player.PlayerData.metadata['zh_active_mission']
                    if active and active.id == 'titanium_vault' then
                        active.progress = active.progress + count
                        if active.progress >= 5 then
                            TriggerServerEvent('zh-oasis:server:completeMission', 'titanium_vault')
                        else
                            player.Functions.SetMetaData('zh_active_mission', active)
                            TriggerClientEvent('ox_lib:notify', src, { title = 'Vault Progress', description = 'Titanium secured (' .. active.progress .. '/5).', type = 'inform' })
                        end
                    end
                end
            end
        end
    end

    exports['zh-oasis-hub']:AddXP(src, 75, 'Mining & Extraction')
end)
