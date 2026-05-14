RegisterNetEvent('zh-quests:server:checkQuest', function(questId)
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end

    local quest = Config.Quests[questId]
    if not quest then return end

    local questData = player.PlayerData.metadata['oasis_quests'] or {}
    local progress = questData[questId] or 0

    if progress >= quest.stages then
        exports.qbx_core:Notify(src, "You have already completed this mission.", "inform")
        return
    end

    -- Check Requirements
    local hasReqs = true
    for _, req in ipairs(quest.requirements) do
        if req.type == 'item' then
            local count = exports.ox_inventory:Search(src, 'count', req.name)
            if count < req.amount then hasReqs = false break end
        end
    end

    if hasReqs then
        -- Remove Items
        for _, req in ipairs(quest.requirements) do
            if req.type == 'item' then
                exports.ox_inventory:RemoveItem(src, req.name, req.amount)
            end
        end

        -- Give Rewards
        for _, reward in ipairs(quest.rewards) do
            if reward.type == 'item' then
                exports.ox_inventory:AddItem(src, reward.name, reward.amount)
            elseif reward.type == 'money' then
                player.Functions.AddMoney('cash', reward.amount, "Quest Completion: " .. quest.title)
            elseif reward.type == 'xp' then
                TriggerServerEvent('zh-oasis:server:addXP', reward.amount, 'Quest: ' .. quest.title)
            end
        end

        questData[questId] = progress + 1
        player.Functions.SetMetaData('oasis_quests', questData)
        exports.qbx_core:Notify(src, "Objective Complete: " .. quest.title, "success")
        
        -- Refresh Phone if open
        TriggerClientEvent('zh-phone:client:refreshQuests', src)
    else
        exports.qbx_core:Notify(src, "Come back when you have the required items.", "error")
    end
end)

lib.callback.register('zh-quests:server:getQuestData', function(source)
    local player = exports.qbx_core:GetPlayer(source)
    if not player then return {} end

    local questData = player.PlayerData.metadata['oasis_quests'] or {}
    local formattedQuests = {}

    for id, quest in pairs(Config.Quests) do
        local progress = questData[id] or 0
        local status = progress >= quest.stages and 'Completed' or 'Active'
        local progressPct = math.floor((progress / quest.stages) * 100)

        table.insert(formattedQuests, {
            id = id,
            title = quest.title,
            desc = quest.description,
            progress = progressPct,
            status = status
        })
    end

    return formattedQuests
end)
