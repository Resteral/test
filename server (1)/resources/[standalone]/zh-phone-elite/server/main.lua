-- Ransom Elite OS Server Logic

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

-- Digital Heist Logic
RegisterNetEvent('zh-phone:server:trackTarget', function(targetId)
    local src = source
    local target = exports.qbx_core:GetPlayer(targetId)
    if not target then return end

    local targetCoords = GetEntityCoords(GetPlayerPed(targetId))
    TriggerClientEvent('zh-phone:client:setGPS', src, {
        x = targetCoords.x,
        y = targetCoords.y,
        label = "TARGET_SIGNAL_LOCK"
    })
    exports.qbx_core:Notify(src, "Signal lock established. Target location pinned.", "success")
end)

RegisterNetEvent('zh-phone:server:completeBreach', function(targetId, type)
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    local target = exports.qbx_core:GetPlayer(targetId)
    if not player or not target then return end

    if type == 'sim' then
        -- Clones contacts/messages to an item or provides intel
        local info = {
            owner = target.PlayerData.charinfo.firstname .. ' ' .. target.PlayerData.charinfo.lastname,
            phone = target.PlayerData.charinfo.phone,
            citizenid = target.PlayerData.citizenid
        }
        exports.ox_inventory:AddItem(src, 'cloned_sim', 1, info)
        exports.qbx_core:Notify(src, "SIM Card data cloned successfully.", "success")
    elseif type == 'bank' then
        local amount = math.random(500, 5000)
        if target.Functions.RemoveMoney('bank', amount, 'Mobile Hack') then
            player.Functions.AddMoney('bank', amount, 'Mobile Hack Reward')
            exports.qbx_core:Notify(src, "Successfully exfiltrated $" .. amount .. " from target account.", "success")
            exports.qbx_core:Notify(targetId, "SECURITY_ALERT: Unauthorized remote withdrawal detected.", "error")
        else
            exports.qbx_core:Notify(src, "Target account lacks sufficient accessible funds.", "error")
        end
    elseif type == 'intel' then
        -- Could provide recent locations or other metadata
        exports.qbx_core:Notify(src, "Intel exfiltrated: Target's recent coordinates received.", "success")
    elseif type == 'markers' then
        -- In a real scenario, this would fetch from a database or metadata
        -- For now, we simulate receiving the target's active pins
        exports.qbx_core:Notify(src, "Map Data Extracted: High-value drop zones and turf pins acquired.", "success")
        -- We could trigger a client event to actually show pins on the attacker's map
        TriggerClientEvent('zh-phone:client:receiveStolenMarkers', src, { {x = 100.0, y = 100.0, label = "STOLEN: Safehouse"} })
    elseif type == 'notes' then
        local noteData = "ENCRYPTED_LOG: 'The shipment is hidden in the North Boneyard...'"
        exports.ox_inventory:AddItem(src, 'decrypted_notes', 1, { note = noteData, source = target.PlayerData.charinfo.firstname })
        exports.qbx_core:Notify(src, "Encrypted notes exfiltrated and decrypted.", "success")
    end

    -- Add Hacking XP
    TriggerEvent('zh-phone:server:addHackingXP', src, 50)
end)

RegisterNetEvent('zh-phone:server:addHackingXP', function(src, amount)
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end
    
    local currentXP = player.PlayerData.metadata['zh_hacking_xp'] or 0
    local newXP = currentXP + amount
    player.Functions.SetMetaData('zh_hacking_xp', newXP)
    
    local level = math.floor(newXP / 1000)
    exports.qbx_core:Notify(src, "Hacking Skill Increased: " .. amount .. " XP (Total: " .. newXP .. " | Lvl: " .. level .. ")", "inform")
end)

local softwareManifest = {
    ['market_access'] = { price = 500, tier = 0 },
    ['data_extraction'] = { price = 1000, tier = 0 }, -- Lite Hack
    ['ping_spoof'] = { price = 1200, tier = 0 },
    ['atm_bypass'] = { price = 5000, tier = 10 },
    ['sim_clone'] = { price = 7500, tier = 15 },
    ['crypto_harvest'] = { price = 10000, tier = 20 }, -- Bitcoin Hack
    ['signal_clone'] = { price = 15000, tier = 25 },
    ['bank_breach'] = { price = 50000, tier = 50 } -- Bank Transfer Hack
}

RegisterNetEvent('zh-phone:server:purchaseSoftware', function(softwareId, price)
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end

    local meta = softwareManifest[softwareId]
    if not meta then return end

    local currentXP = player.PlayerData.metadata['zh_hacking_xp'] or 0
    local level = math.floor(currentXP / 1000)

    if level < meta.tier then
        return exports.qbx_core:Notify(src, 'Security Clearance Insufficient. Requires Hacking Level ' .. meta.tier, 'error')
    end

    local currentMoney = player.PlayerData.money['bank']
    if currentMoney < price then
        return exports.qbx_core:Notify(src, 'Insufficient funds for software licensing.', 'error')
    end

    local software = player.PlayerData.metadata['zh_software'] or {}
    if software[softwareId] then
        return exports.qbx_core:Notify(src, 'This software is already installed on your device.', 'error')
    end

    if player.Functions.RemoveMoney('bank', price, 'Software Purchase') then
        software[softwareId] = true
        player.Functions.SetMetaData('zh_software', software)
        exports.qbx_core:Notify(src, 'Software: "' .. softwareId .. '" installed successfully.', 'success')
        TriggerClientEvent('zh-phone:client:refreshSoftware', src)
    end
end)

RegisterNetEvent('zh-phone:server:flashUSB', function(softwareId)
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end

    -- Verify software ownership again
    local software = player.PlayerData.metadata['zh_software'] or {}
    if not software[softwareId] then return end

    -- Find a blank USB
    local usb = exports.ox_inventory:GetSlotWithItem(src, 'security_usb')
    if not usb then return end

    -- Update metadata and change name/label
    local info = {
        software = softwareId,
        label = "Security USB: " .. softwareId:upper(),
        description = "Contains encrypted cryptographic payload for specialized breach operations."
    }

    if exports.ox_inventory:RemoveItem(src, 'security_usb', 1, nil, usb.slot) then
        exports.ox_inventory:AddItem(src, 'security_usb', 1, info)
        exports.qbx_core:Notify(src, "USB Flashed successfully with " .. softwareId:upper(), "success")
        TriggerEvent('zh-phone:server:addHackingXP', src, 25) -- Gain XP for flashing
    end
end)

-- --- BITCOIN & DARKWEB SYSTEM ---
lib.callback.register('zh-phone:server:getBankData', function(source)
    local player = exports.qbx_core:GetPlayer(source)
    if not player then return { bank = 0, crypto = 0 } end
    return { 
        bank = player.PlayerData.money['bank'] or 0,
        crypto = player.PlayerData.metadata['zh_crypto_balance'] or 0 
    }
end)

lib.callback.register('zh-phone:server:depositBitcoin', function(source)
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return { success = false } end

    local count = exports.ox_inventory:Search(src, 'count', 'bitcoin')
    if count > 0 then
        if exports.ox_inventory:RemoveItem(src, 'bitcoin', count) then
            local current = player.PlayerData.metadata['zh_crypto_balance'] or 0
            local added = count * 1.0 -- 1 BTC = 1.0 RC
            player.Functions.SetMetaData('zh_crypto_balance', current + added)
            exports.qbx_core:Notify(src, "Deposited " .. count .. " Bitcoin. Received " .. added .. " RC.", "success")
            return { success = true, amount = added }
        end
    end
    exports.qbx_core:Notify(src, "No Bitcoin found in physical inventory.", "error")
    return { success = false }
end)

lib.callback.register('zh-phone:server:darkwebBuy', function(source, data)
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return { success = false } end

    local balance = player.PlayerData.metadata['zh_crypto_balance'] or 0
    if balance >= data.price then
        player.Functions.SetMetaData('zh_crypto_balance', balance - data.price)
        exports.ox_inventory:AddItem(src, data.item, 1)
        exports.qbx_core:Notify(src, "Purchase Successful: " .. data.item:gsub('_', ' '), "success")
        return { success = true }
    end

    exports.qbx_core:Notify(src, "Insufficient Ransom Credits.", "error")
    return { success = false }
end)

RegisterNetEvent('zh-phone:server:extractData', function(usbSlot)
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end

    local hasAdapter = exports.ox_inventory:Search(src, 'count', 'usb_adapter') > 0
    local usb = exports.ox_inventory:GetSlot(src, usbSlot)
    
    if not hasAdapter or not usb or not usb.metadata.software then 
        exports.qbx_core:Notify(src, "Extraction protocol failed: Hardware/Software mismatch.", "error")
        return 
    end

    local software = usb.metadata.software
    local chance = math.random(1, 100)
    
    if software == 'data_extraction' then -- Lite Hack
        local count = math.random(1, 3)
        exports.ox_inventory:AddItem(src, 'data_pack', count)
        exports.qbx_core:Notify(src, "LITE_HACK_COMPLETE: Exfiltrated " .. count .. " Encrypted Data Packs.", "success")
        TriggerEvent('zh-phone:server:addHackingXP', src, 25)
    
    elseif software == 'crypto_harvest' or software == 'sim_clone' then -- Bitcoin Hack
        if chance > 40 then
            local amount = math.random(1, 4)
            exports.ox_inventory:AddItem(src, 'bitcoin', amount)
            exports.qbx_core:Notify(src, "CRYPTO_HARVEST_SUCCESS: Harvested " .. amount .. " BTC from device memory.", "success")
        else
            exports.qbx_core:Notify(src, "BREACH_FAILED: Secure enclave prevented BTC extraction.", "error")
        end
        TriggerEvent('zh-phone:server:addHackingXP', src, 75)

    elseif software == 'bank_breach' then -- Direct Bank Hack
        local amount = math.random(1000, 5000)
        player.Functions.AddMoney('bank', amount, 'Cyber-Heist Exfiltration')
        exports.qbx_core:Notify(src, "BANK_BREACH_SUCCESS: Transferred $" .. amount .. " to your offshore account.", "success")
        TriggerEvent('zh-phone:server:addHackingXP', src, 150)
    
    end
end)

RegisterNetEvent('zh-phone:server:installApp', function(appId)
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end

    local installedApps = player.PlayerData.metadata['zh_installed_apps'] or {'phone', 'messages', 'banking', 'settings', 'appstore'}
    
    local found = false
    for _, id in ipairs(installedApps) do
        if id == appId then found = true break end
    end

    if not found then
        table.insert(installedApps, appId)
        player.Functions.SetMetaData('zh_installed_apps', installedApps)
        print(string.format("[ZH-Phone] Player %s installed app: %s", GetPlayerName(src), appId))
    end
end)
-- Tactical Grid Data
lib.callback.register('zh-phone:server:getGridData', function(source)
    local players = exports.qbx_core:GetPlayerData()
    local gridData = {}
    local myCoords = GetEntityCoords(GetPlayerPed(source))
    
    for _, src in ipairs(GetPlayers()) do
        local targetPed = GetPlayerPed(src)
        local targetCoords = GetEntityCoords(targetPed)
        local dist = #(myCoords - targetCoords)
        
        if dist < 5000.0 then -- 5km range
            local pData = exports.qbx_core:GetPlayer(tonumber(src))
            if pData then
                table.insert(gridData, {
                    id = src,
                    name = pData.PlayerData.charinfo.firstname .. " " .. pData.PlayerData.charinfo.lastname,
                    status = "OPERATIONAL",
                    dist = math.round(dist)
                })
            end
        end
    end
    return gridData
end)

-- Threat Scanner Data
lib.callback.register('zh-phone:server:getScanData', function(source)
    local myCoords = GetEntityCoords(GetPlayerPed(source))
    local entities = {}
    
    -- Scan for nearby Peds
    local peds = GetGamePool('CPed')
    for _, ped in ipairs(peds) do
        local coords = GetEntityCoords(ped)
        local dist = #(myCoords - coords)
        
        if dist < 50.0 and ped ~= GetPlayerPed(source) then
            local isHostile = GetPedRelationshipGroupHash(ped) == `HATES_PLAYER`
            table.insert(entities, {
                type = IsPedAPlayer(ped) and "OPERATIVE" or "BIO_ENTITY",
                threatLevel = isHostile and "CRITICAL" or "STABLE",
                threatColor = isHostile and "#e74c3c" or "#2ecc71",
                hp = math.round((GetEntityHealth(ped) / GetEntityMaxHealth(ped)) * 100)
            })
        end
    end
    return entities
end)

-- Crate Drop Transaction
RegisterNetEvent('zh-phone:server:requestCrate', function()
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    
    if player.PlayerData.money.crypto >= 10 then
        player.Functions.RemoveMoney('crypto', 10, "Crate Drop Request")
        TriggerClientEvent('zh-drone:client:startDelivery', src)
        TriggerClientEvent('zh-phone:client:showNotification', src, 'Logistics', 'Drone dispatch initiated.')
    else
        TriggerClientEvent('zh-phone:client:showNotification', src, 'Logistics', 'Insufficient Ransom Credits (RC).')
    end
end)

-- Hardware Crypto Wallet Exfiltration (USB Adapter Bridge)
exports.qbx_core:CreateUseableItem('usb_adapter', function(source, item)
    TriggerClientEvent('zh-phone:client:useUsbAdapter', source)
end)

lib.callback.register('zh-phone:server:transferHardwareCrypto', function(source, protocol, amount)
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return false, "Operative signature not found." end

    local cards = exports.ox_inventory:GetSlotsWithItem(src, 'crypto_wallet_card')
    if #cards == 0 then
        return false, "Hardware Crypto Wallet Card missing from physical inventory."
    end
    
    local cardSlot = cards[1].slot
    local currentCardMetadata = cards[1].metadata or {}
    local currentCardCrypto = currentCardMetadata.crypto or 0
    local digitalBalance = player.PlayerData.metadata['zh_crypto_balance'] or 0

    if protocol == 'push' then
        -- Digital (Phone) -> Physical (Card)
        if digitalBalance < amount then
            return false, "Insufficient digital Ransom Credits (RC) balance on phone."
        end

        -- Deduct digital balance
        player.Functions.SetMetaData('zh_crypto_balance', digitalBalance - amount)

        -- Update card metadata
        currentCardMetadata.crypto = currentCardCrypto + amount
        currentCardMetadata.description = string.format("Encrypted hardware cold storage wallet.\nStored Crypto: %d RC", currentCardMetadata.crypto)
        exports.ox_inventory:SetMetadata(src, cardSlot, currentCardMetadata)

        return true, string.format("Exfiltration Successful: Pushed %d RC onto physical card.", amount)

    elseif protocol == 'pull' then
        -- Physical (Card) -> Digital (Phone)
        if currentCardCrypto < amount then
            return false, "Insufficient stored cryptocurrency on hardware wallet card."
        end

        -- Deduct card balance
        currentCardMetadata.crypto = currentCardCrypto - amount
        currentCardMetadata.description = string.format("Encrypted hardware cold storage wallet.\nStored Crypto: %d RC", currentCardMetadata.crypto)
        exports.ox_inventory:SetMetadata(src, cardSlot, currentCardMetadata)

        -- Add digital balance
        player.Functions.SetMetaData('zh_crypto_balance', digitalBalance + amount)

        return true, string.format("Infiltration Successful: Pulled %d RC into secure digital vault.", amount)
    end

    return false, "Invalid bridge protocol selected."
end)
