local recipes = {
    lockpick = { ingredients = { { item = 'metal_scrap', amount = 5 } }, time = 5000 },
    weed_baggy = { ingredients = { { item = 'weed_raw', amount = 1 }, { item = 'empty_baggy', amount = 1 } }, time = 3000 },
    thermite = { ingredients = { { item = 'metal_scrap', amount = 5 }, { item = 'precursor_a', amount = 2 } }, time = 10000 },
    hacking_laptop = { ingredients = { { item = 'electronic_scrap', amount = 20 }, { item = 'plastic_scrap', amount = 5 } }, time = 20000 },
    master_keycard = { ingredients = { { item = 'electronic_scrap', amount = 50 }, { item = 'hacking_laptop', amount = 1 } }, time = 30000 },
    chem_suit = { ingredients = { { item = 'plastic_scrap', amount = 20 }, { item = 'electronic_scrap', amount = 10 } }, time = 20000 },
    enc_radio = { ingredients = { { item = 'electronic_scrap', amount = 30 }, { item = 'plastic_scrap', amount = 5 } }, time = 15000 },
    group_vest = { ingredients = { { item = 'metal_scrap', amount = 20 }, { item = 'plastic_scrap', amount = 10 } }, time = 25000 },
    gps_tracker = { ingredients = { { item = 'electronic_scrap', amount = 15 }, { item = 'plastic_scrap', amount = 5 } }, time = 10000 },
    drill_standard = { ingredients = { { item = 'metal_scrap', amount = 15 }, { item = 'electronic_scrap', amount = 5 } }, time = 15000 }
}

RegisterNetEvent('zh-phone:server:craftItem', function(recipeId)
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end

    local recipe = recipes[recipeId]
    if not recipe then return end

    -- Check ingredients
    for _, ing in ipairs(recipe.ingredients) do
        local count = exports.ox_inventory:Search(src, 'count', ing.item)
        if count < ing.amount then
            exports.qbx_core:Notify(src, 'Missing ingredients: ' .. ing.item, 'error')
            return
        end
    end

    -- Remove ingredients
    for _, ing in ipairs(recipe.ingredients) do
        exports.ox_inventory:RemoveItem(src, ing.item, ing.amount)
    end

    -- Add item after delay (simulating crafting time)
    SetTimeout(recipe.time, function()
        exports.ox_inventory:AddItem(src, recipeId, 1)
        exports.qbx_core:Notify(src, 'Successfully crafted ' .. recipeId:gsub('_', ' '), 'success')
        exports.txAdmin:logger(('Player %s crafted a %s via Phone Forge.'):format(GetPlayerName(src), recipeId))
    end)
end)

-- Job Center Handler
RegisterNetEvent('zh-phone:server:setJob', function(jobId)
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end

    local oldJob = player.PlayerData.job.name
    player.Functions.SetJob(jobId, 0)
    
    exports.qbx_core:Notify(src, 'Employment updated to: ' .. jobId:upper(), 'success')
    exports.txAdmin:logger(('Player %s (%s) changed job from %s to %s via Phone.'):format(GetPlayerName(src), player.PlayerData.citizenid, oldJob, jobId))
end)

-- Syndicate Data Bridge
lib.callback.register('zh-phone:server:getEmpireData', function(source)
    local src = source
    -- Forwarding request to turf resource
    return exports['zh-turf-elite']:GetEmpireData(src)
end)
-- Birdy (Twitter) System
local tweets = {}
local followers = {} -- followerCid -> { authorCid = true }

lib.callback.register('zh-phone:server:getBirdyTweets', function(source)
    return tweets
end)

RegisterNetEvent('zh-phone:server:postBirdy', function(data)
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end

    local tweet = {
        author = player.PlayerData.charinfo.firstname .. ' ' .. player.PlayerData.charinfo.lastname,
        cid = player.PlayerData.citizenid,
        message = data.message,
        verified = player.PlayerData.job.name == 'police' or player.PlayerData.job.name == 'ambulance',
        time = os.time()
    }

    table.insert(tweets, 1, tweet)
    if #tweets > 50 then table.remove(tweets) end -- Keep last 50

    -- Notify Followers
    local allPlayers = exports.qbx_core:GetQBPlayers()
    for _, target in pairs(allPlayers) do
        local targetCid = target.PlayerData.citizenid
        if followers[targetCid] and followers[targetCid][tweet.cid] then
            TriggerClientEvent('zh-phone:client:birdyNotification', target.PlayerData.source, tweet.author, tweet.message)
        end
    end

    TriggerClientEvent('zh-phone:client:refreshBirdy', -1)
end)

RegisterNetEvent('zh-phone:server:followUser', function(authorCid)
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end

    local cid = player.PlayerData.citizenid
    if not followers[cid] then followers[cid] = {} end
    
    followers[cid][authorCid] = not followers[cid][authorCid] -- Toggle
    
    local status = followers[cid][authorCid] and "Following" or "Unfollowed"
    exports.qbx_core:Notify(src, status .. " user.", "success")
end)
