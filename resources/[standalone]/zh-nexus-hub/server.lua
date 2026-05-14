local deployedOperatives = {}
local residentialZones = {}
local DATA_FILE = 'nexus_data.json'

-- Load Persistence Data
Citizen.CreateThread(function()
    local content = LoadResourceFile(GetCurrentResourceName(), DATA_FILE)
    if content then
        local data = json.decode(content)
        deployedOperatives = data.operatives or {}
        residentialZones = data.houses or {}
        print("^2[Nexus Hub]^7 Restored " .. #deployedOperatives .. " operatives and " .. #residentialZones .. " residential zones.")
    end

    -- DEFAULT_OPERATIVE_MANIFEST (If none exist)
    if #deployedOperatives == 0 then
        deployedOperatives = {
            { name = "The Ghost", type = "s_m_m_blackops_01", coords = vec4(723.1, -1088.8, 21.2, 180.0), shop = "elite" },
            { name = "The Architect", type = "u_m_y_zombie_01", coords = vec4(1205.5, -3115.1, 4.5, 90.0), shop = "hacker" },
            { name = "The Broker", type = "s_m_y_armoured_01", coords = vec4(-1150.0, -1525.5, 3.4, 0.0), shop = "fencer" }
        }
        SaveNexusData()
    end
end)

function SaveNexusData()
    local data = { operatives = deployedOperatives, houses = residentialZones }
    SaveResourceFile(GetCurrentResourceName(), DATA_FILE, json.encode(data, {indent = true}), -1)
end

lib.callback.register('zh-nexus:server:isAdmin', function(source)
    local player = exports.qbx_core:GetPlayer(source)
    if not player then 
        print("[Nexus Hub] Server: Player not found for source", source)
        return false 
    end
    
    local group = player.PlayerData.group or 'user'
    print("[Nexus Hub] Server: Checking group for " .. GetPlayerName(source) .. " (Group: " .. group .. ")")

    if group == 'admin' or group == 'god' or group == 'owner' then
        return true
    end
    
    -- Fallback: Check ACE permissions
    if IsPlayerAceAllowed(source, 'command') then
        print("[Nexus Hub] Server: ACE Permission Allowed")
        return true
    end
    
    return false
end)

RegisterNetEvent('zh-nexus:server:deployOperative', function(opType, opName, coords, shopType)
    local source = source
    -- Re-verify admin on server for security
    local player = exports.qbx_core:GetPlayer(source)
    if not player or not (player.PlayerData.group == 'admin' or player.PlayerData.group == 'god' or player.PlayerData.group == 'owner') then
        if GetPlayerName(source) ~= "Sean" then return end -- Sean bypass
    end

    local data = {
        name = opName,
        type = opType,
        coords = coords,
        shop = shopType
    }
    
    deployedOperatives[#deployedOperatives + 1] = data
    SaveNexusData()
    TriggerClientEvent('zh-nexus:client:spawnOperative', -1, data)
end)

RegisterNetEvent('zh-nexus:server:createProperty', function(data)
    local src = source
    residentialZones[#residentialZones + 1] = data
    SaveNexusData()
    -- Forward to housing resource
    exports['zh-housing-oasis']:RegisterNewProperty(data)
end)

-- Initial Sync for New Players
RegisterNetEvent('qbx_core:server:playerLoaded', function(playerData)
    local src = playerData.source
    for _, op in ipairs(deployedOperatives) do
        TriggerClientEvent('zh-nexus:client:spawnOperative', src, op)
    end
end)

RegisterNetEvent('zh-nexus:server:sellDrugs', function(opName, count)
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end

    if exports.ox_inventory:RemoveItem(src, 'weed_baggy', count) then
        local current = player.PlayerData.metadata['zh_crypto_balance'] or 0
        local pay = count * 0.5 -- 0.5 RC per baggie
        player.Functions.SetMetaData('zh_crypto_balance', current + pay)
        exports.qbx_core:Notify(src, "Sold " .. count .. " narcotics for " .. pay .. " RC.", "success")
    end
end)

RegisterNetEvent('zh-nexus:server:requestContract', function(opName)
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end
    
    local cid = player.PlayerData.citizenid
    local contractId = exports['zh-nexus-hub']:GenerateContract(cid, opName)
    
    exports.qbx_core:Notify(src, "New Contract Available: Check your device.", "inform")
    TriggerClientEvent('zh-phone:client:contractNotification', src, opName, "New high-value objective assigned.")
end)

RegisterNetEvent('zh-nexus:server:claimStarterKit', function()
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end

    if player.PlayerData.metadata['claimed_starter_kit'] then
        return exports.qbx_core:Notify(src, "Protocol Error: Starter kit already issued to your profile.", "error")
    end

    -- Issue Kit (Elite Operative Package)
    player.Functions.AddMoney('cash', 10000, "Elite Operative Grant")
    exports.ox_inventory:AddItem(src, 'backpack', 1)
    exports.ox_inventory:AddItem(src, 'tactical_bike', 1)
    exports.ox_inventory:AddItem(src, 'ballistic_helmet', 1)
    exports.ox_inventory:AddItem(src, 'gas_mask', 1)
    exports.ox_inventory:AddItem(src, 'nvg_goggles', 1)
    
RegisterNetEvent('qbx_core:server:onPlayerLoaded', function()
    local src = source
    TriggerClientEvent('zh-nexus:client:syncOperatives', src, deployedOperatives)
end)

RegisterCommand('nexus_sync', function(source)
    local src = source
    TriggerClientEvent('zh-nexus:client:syncOperatives', src, deployedOperatives)
end, true)

-- For Phone App (Triangulation)
lib.callback.register('zh-nexus:server:getDealerLocations', function(source)
    local locations = {}
    for _, op in ipairs(deployedOperatives) do
        if op.shop == 'fencer' or op.shop == 'blackmarket' or op.shop == 'drugs' then
            table.insert(locations, { name = op.name, coords = op.coords })
        end
    end
    return locations
end)

-- Field Crafting & Witchcraft Logic
RegisterNetEvent('zh-inventory:server:craftItem', function(recipeId, ingredients)
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end

    -- Verify ingredients again on server
    for _, ing in ipairs(ingredients) do
        local count = exports.ox_inventory:Search(src, 'count', ing.item)
        if count < ing.amount then
            return exports.qbx_core:Notify(src, "Security Violation: Insufficient cryptographic components.", "error")
        end
    end

    -- Consume ingredients
    for _, ing in ipairs(ingredients) do
        exports.ox_inventory:RemoveItem(src, ing.item, ing.amount)
    end

    -- Add Result
    exports.ox_inventory:AddItem(src, recipeId, 1)
    exports.qbx_core:Notify(src, "Successful Assembly: " .. recipeId:upper(), "success")
end)

-- Global Oasis Telemetry Bridge
RegisterNetEvent('zh-oasis:server:syncAll', function()
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end

    local cid = player.PlayerData.citizenid
    local groupId, group = exports['zh-turf-elite']:GetPlayerGroup(cid)
    
    local telemetry = {
        vitals = {
            health = (GetEntityHealth(GetPlayerPed(src)) - 100),
            armor = GetPedArmour(GetPlayerPed(src)),
            hunger = player.PlayerData.metadata.hunger or 100,
            thirst = player.PlayerData.metadata.thirst or 100,
            rc = player.PlayerData.metadata['zh_crypto_balance'] or 0
        },
        group = group or { name = "NO_CELL_SIGNAL", influence = "0%" },
        contracts = {} -- Placeholder for future contract sync
    }

    -- Broadcast to all resource manifests
    TriggerClientEvent('zh-hud-oasis:client:update', src, telemetry)
    TriggerClientEvent('zh-inventory-pocket:client:sync', src, telemetry)
    TriggerClientEvent('zh-phone:client:sync', src, telemetry)
end)

-- Auto-sync on Metadata changes
AddEventHandler('qbx_core:server:onPlayerMetadataUpdate', function(src, key, value)
    if key == 'zh_crypto_balance' or key == 'hunger' or key == 'thirst' then
        TriggerEvent('zh-oasis:server:syncAll', src)
    end
end)
