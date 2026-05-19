local QBCore = exports['qbx_core']

-- In a real scenario, you'd load/save this to the database.
-- For this setup, we will store it in memory. 
-- Structure: playerRep[citizenid][faction] = { rep = 0, points = 0, drugsSold = 0 }
local playerRep = {}

local function InitPlayerRep(citizenid, faction)
    if not playerRep[citizenid] then playerRep[citizenid] = {} end
    if not playerRep[citizenid][faction] then
        playerRep[citizenid][faction] = { rep = 0, points = 0, drugsSold = 0 }
    end
end

lib.callback.register('zh-groups:server:getPlayerRep', function(source, faction)
    local Player = QBCore:GetPlayer(source)
    if not Player then return { rep = 0, points = 0, drugsSold = 0 } end
    
    local cid = Player.PlayerData.citizenid
    InitPlayerRep(cid, faction)
    
    return playerRep[cid][faction]
end)

RegisterNetEvent('zh-groups:server:startTask', function(npcId, taskId)
    local src = source
    local Player = QBCore:GetPlayer(src)
    if not Player then return end
    
    local npcData = Config.NPCs[npcId]
    local taskData = Config.Tasks[taskId]
    local cid = Player.PlayerData.citizenid
    
    if not npcData or not taskData then return end
    
    InitPlayerRep(cid, npcData.faction)
    local currentRep = playerRep[cid][npcData.faction].rep
    
    if currentRep < taskData.requiredRep then
        TriggerClientEvent('ox_lib:notify', src, { title = npcData.name, description = "You ain't ready for this work yet. Get your rep up.", type = 'error' })
        return
    end
    
    -- In a full script, this would trigger actual mission logic (spawning vehicles, peds, etc)
    -- For now, we simulate completing the task after a short delay for demonstration
    TriggerClientEvent('ox_lib:notify', src, { title = npcData.name, description = "Alright, handle the '" .. taskData.label .. "' job. I'll hit you up when it's done.", type = 'inform' })
    
    SetTimeout(10000, function()
        -- Simulate task completion
        playerRep[cid][npcData.faction].rep = playerRep[cid][npcData.faction].rep + taskData.rewardRep
        playerRep[cid][npcData.faction].points = playerRep[cid][npcData.faction].points + taskData.rewardPoints
        
        TriggerClientEvent('zh-groups:client:taskCompleted', src, npcData.faction, taskData.label, taskData.rewardRep, taskData.rewardPoints)
    end)
end)

RegisterNetEvent('zh-groups:server:offerDrug', function(npcId)
    local src = source
    local Player = QBCore:GetPlayer(src)
    if not Player then return end
    
    local npcData = Config.NPCs[npcId]
    if not npcData then return end
    
    local cid = Player.PlayerData.citizenid
    InitPlayerRep(cid, npcData.faction)
    
    -- Use ox_inventory to check and remove item
    local item = exports.ox_inventory:GetItem(src, npcData.favoriteDrug, nil, false)
    
    if item and item.count > 0 then
        exports.ox_inventory:RemoveItem(src, npcData.favoriteDrug, 1)
        
        -- Reward for giving favorite drug
        playerRep[cid][npcData.faction].rep = playerRep[cid][npcData.faction].rep + 5
        playerRep[cid][npcData.faction].drugsSold = playerRep[cid][npcData.faction].drugsSold + 1
        
        -- Let the client know the drug was accepted so it can update the UI count
        TriggerClientEvent('zh-groups:client:drugAccepted', src, playerRep[cid][npcData.faction].drugsSold)
        
        TriggerClientEvent('ox_lib:notify', src, { title = npcData.name, description = "Ah yeah, that's that good shit. Good looking out. (+5 Rep)", type = 'success' })
        TriggerClientEvent('ox_lib:notify', src, { title = npcData.name, description = "Ah yeah, that's that good shit. Good looking out. (+5 Rep)", type = 'success' })
    else
        TriggerClientEvent('ox_lib:notify', src, { title = npcData.name, description = "You ain't got none of my favorite product. Stop wasting my time.", type = 'error' })
    end
end)