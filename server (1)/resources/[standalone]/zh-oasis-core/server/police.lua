RegisterServerEvent('zh-oasis:server:getPoliceCount', function()
    local src = source
    local players = exports.qbx_core:GetQBPlayers()
    local count = 0
    for _, v in pairs(players) do
        if v.PlayerData.job.name == 'police' and v.PlayerData.job.onduty then
            count = count + 1
        end
    end
    
    TriggerClientEvent('ox_lib:notify', src, {
        title = 'INFRASTRUCTURE_LINK',
        description = 'Active Law Enforcement Units in Sector: ' .. count,
        type = 'inform'
    })
end)

-- Police Rank Thresholds
local Ranks = {
    [0] = { label = 'Cadet', threshold = 0 },
    [1] = { label = 'Officer', threshold = 10 },
    [2] = { label = 'Sergeant', threshold = 25 },
    [3] = { label = 'Lieutenant', threshold = 50 },
    [4] = { label = 'Captain', threshold = 100 }
}

-- Arrest Tracker Protocol
RegisterNetEvent('zh-oasis:server:processArrest', function(targetId)
    local src = source
    local officer = qbx:GetPlayer(src)
    local suspect = qbx:GetPlayer(targetId)
    
    if not officer or not suspect then return end
    if officer.PlayerData.job.name ~= 'police' then return end

    -- Record the arrest in metadata
    local currentArrests = officer.PlayerData.metadata['oasis_arrests'] or 0
    local newTotal = currentArrests + 1
    officer.Functions.SetMetaData('oasis_arrests', newTotal)
    
    TriggerClientEvent('ox_lib:notify', src, { 
        title = 'Arrest Documented', 
        description = 'Total successful apprehensions: ' .. newTotal, 
        type = 'success' 
    })

    -- Automatic Promotion Logic
    CheckPromotion(src, newTotal)
    
    -- Sync for NUI (Phone/HUD)
    TriggerEvent('zh-oasis:server:syncAll', src)
end)

function CheckPromotion(src, arrestCount)
    local player = qbx:GetPlayer(src)
    local currentGrade = player.PlayerData.job.grade.level
    
    local targetGrade = 0
    for grade, data in pairs(Ranks) do
        if arrestCount >= data.threshold then
            targetGrade = grade
        end
    end

    if targetGrade > currentGrade then
        player.Functions.SetJob('police', targetGrade)
        TriggerClientEvent('ox_lib:notify', src, { 
            title = 'PROMOTION_AUTHORIZED', 
            description = 'You have been promoted to ' .. Ranks[targetGrade].label .. '!', 
            type = 'success' 
        })
        -- Visual effect/Sound for promotion
        TriggerClientEvent('zh-oasis:client:promotionEffect', src)
    end
end

-- MDT Plate Search Protocol
lib.callback.register('zh-oasis:server:mdtSearchPlate', function(source, plate)
    local result = MySQL.single.await('SELECT * FROM player_vehicles WHERE plate = ?', { plate })
    if result then
        local owner = exports.qbx_core:GetPlayerByCitizenId(result.citizenid)
        local ownerName = "UNKNOWN_OPERATIVE"
        if owner then
            ownerName = owner.PlayerData.charinfo.firstname .. " " .. owner.PlayerData.charinfo.lastname
        else
            -- If offline, try to get name from players table
            local pData = MySQL.single.await('SELECT charinfo FROM players WHERE citizenid = ?', { result.citizenid })
            if pData then
                local charinfo = json.decode(pData.charinfo)
                ownerName = charinfo.firstname .. " " .. charinfo.lastname
            end
        end
        
        return {
            found = true,
            plate = result.plate,
            owner = ownerName,
            model = result.vehicle,
            status = 'VALID'
        }
    else
        return { found = false }
    end
end)

-- Admin/Test: Become Cop
RegisterCommand('join_oasis_security', function(source)
    local src = source
    local player = qbx:GetPlayer(src)
    player.Functions.SetJob('police', 0)
    player.Functions.SetMetaData('oasis_arrests', 0)
    TriggerClientEvent('ox_lib:notify', src, { title = 'Oasis Security', description = 'You are now an authorized Oasis Security Cadet.', type = 'inform' })
end)

RegisterNetEvent('zh-oasis:server:quitJob', function()
    local src = source
    local player = qbx:GetPlayer(src)
    if player then
        player.Functions.SetJob('unemployed', 0)
        TriggerClientEvent('ox_lib:notify', src, { title = 'Resignation Accepted', description = 'You have resigned from your current position.', type = 'inform' })
    end
end)
