-- ZH Banking Elite: Server-Side Financial Management
local ox_inventory = exports.ox_inventory

-- Account Database (Mock for now, would use oxmysql in production)
local accounts = {}

-- Initialize accounts for testing
RegisterNetEvent('QBCore:Server:OnPlayerLoaded', function()
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    local cid = player.PlayerData.citizenid
    
    if not accounts[cid] then
        accounts[cid] = {
            { id = cid .. "01", label = "Personal", balance = 5000, interest_rate = 0.0 },
            { id = cid .. "02", label = "High-Yield Savings", balance = 1000, interest_rate = 0.05 }, -- 5% Interest
            { id = cid .. "03", label = "Syndicate Offshore", balance = 0, interest_rate = 0.02 }
        }
    end
end)

lib.callback.register('zh-banking:server:getAccounts', function(source)
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    return accounts[player.PlayerData.citizenid] or {}
end)

RegisterNetEvent('zh-banking:server:withdraw', function(accId, amount)
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    local cid = player.PlayerData.citizenid
    
    for _, acc in ipairs(accounts[cid]) do
        if acc.id == accId then
            if acc.balance >= amount then
                acc.balance = acc.balance - amount
                player.Functions.AddMoney('cash', amount, "ATM Withdrawal")
                exports.qbx_core:Notify(src, "Withdrew $" .. amount .. " from " .. acc.label, "success")
            else
                exports.qbx_core:Notify(src, "Insufficient funds in this account.", "error")
            end
            break
        end
    end
end)

-- Interest Accrual (Every 30 Minutes)
CreateThread(function()
    while true do
        Wait(1800000) -- 30 Minutes
        for cid, userAccounts in pairs(accounts) do
            for _, acc in ipairs(userAccounts) do
                if acc.interest_rate > 0 and acc.balance > 0 then
                    local interest = math.floor(acc.balance * (acc.interest_rate / 100))
                    if interest > 0 then
                        acc.balance = acc.balance + interest
                        -- Optional: Notify online players
                    end
                end
            end
        end
        print("^2[ZH-Banking-Elite] ^7Interest accrued across all accounts.")
    end
end)

-- Skimming Logic
local atmSkimmers = {} -- [coords_key] = { owner = cid, records = {} }

local function getCoordsKey(coords)
    return string.format("%.1f_%.1f", coords.x, coords.y)
end

RegisterNetEvent('zh-banking:server:attachSkimmer', function(coords)
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    local key = getCoordsKey(coords)
    
    atmSkimmers[key] = { owner = player.PlayerData.citizenid, records = {} }
    exports.qbx_core:Notify(src, "Skimmer attached and active. Monitoring traffic.", "success")
end)

RegisterNetEvent('zh-banking:server:atmUsed', function(coords)
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    local key = getCoordsKey(coords)
    
    if atmSkimmers[key] then
        local skimmer = atmSkimmers[key]
        if skimmer.owner ~= player.PlayerData.citizenid then
            table.insert(skimmer.records, {
                cid = player.PlayerData.citizenid,
                name = player.PlayerData.charinfo.firstname .. " " .. player.PlayerData.charinfo.lastname,
                time = os.date("%H:%M")
            })
            -- Log the compromise
            print("^1[ZH-Banking-Elite] ^7Data harvested from ATM at " .. key)
        end
    end
end)

RegisterNetEvent('zh-banking:server:retrieveSkimmer', function(coords)
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    local key = getCoordsKey(coords)
    
    if atmSkimmers[key] and atmSkimmers[key].owner == player.PlayerData.citizenid then
        local skimmer = atmSkimmers[key]
        local records = skimmer.records
        
        if #records == 0 then
            exports.qbx_core:Notify(src, "No data harvested yet.", "inform")
        else
            exports.qbx_core:Notify(src, "Retrieved data from " .. #records .. " customers.", "success")
            for _, r in ipairs(records) do
                -- In a real system, you'd give an item or a menu to use the data
                print("Data: " .. r.name .. " (" .. r.cid .. ")")
            end
        end
        
        -- Remove skimmer after retrieval
        atmSkimmers[key] = nil
        exports.ox_inventory:AddItem(src, 'card_skimmer', 1)
    else
        exports.qbx_core:Notify(src, "You do not have authorization to retrieve this data.", "error")
    end
end)

-- Wallet Snatch Logic
RegisterNetEvent('zh-banking:server:initiateSnatch', function(targetId)
    local src = source
    local target = targetId
    
    -- Start synchronized minigame
    TriggerClientEvent('zh-banking:client:startSnatchMinigame', src, true, target)
    TriggerClientEvent('zh-banking:client:startSnatchMinigame', target, false, src)
end)

RegisterNetEvent('zh-banking:server:resolveSnatch', function(targetId, success)
    local src = source
    local attacker = src
    local victim = targetId
    
    if success then
        -- Attacker won, remove wallet from victim and give to attacker
        local walletCount = exports.ox_inventory:GetItemCount(victim, 'wallet')
        if walletCount > 0 then
            exports.ox_inventory:RemoveItem(victim, 'wallet', 1)
            exports.ox_inventory:AddItem(attacker, 'wallet', 1)
            exports.qbx_core:Notify(attacker, "You snatched the wallet!", "success")
            exports.qbx_core:Notify(victim, "Your wallet was stolen!", "error")
        else
            -- Check for visa_card if wallet is abstraction
            exports.ox_inventory:RemoveItem(victim, 'visa_card', 1)
            exports.ox_inventory:AddItem(attacker, 'visa_card', 1)
        end
    end
end)
