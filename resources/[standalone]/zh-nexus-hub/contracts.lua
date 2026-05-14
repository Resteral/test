local contracts = {} -- cid -> contracts table

lib.callback.register('zh-phone:server:getContracts', function(source)
    local player = exports.qbx_core:GetPlayer(source)
    if not player then return {} end
    local cid = player.PlayerData.citizenid
    return contracts[cid] or {}
end)

RegisterNetEvent('zh-phone:server:acceptContract', function(data)
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end
    local cid = player.PlayerData.citizenid
    
    if contracts[cid] then
        for _, c in ipairs(contracts[cid]) do
            if c.id == data.id then
                c.status = 'active'
                exports.qbx_core:Notify(src, "Contract Established: " .. c.title, "success")
                break
            end
        end
    end
end)

-- Function to generate a random criminal contract
function GenerateCriminalContract(cid, opName)
    if not contracts[cid] then contracts[cid] = {} end
    
    local contractTypes = {
        { title = "Narcotic Distribution", desc = "The local cell needs 10x 'weed_baggy' delivered to the Davis drop zone.", reward = 250, item = "weed_baggy", amount = 10 },
        { title = "Hardware Recovery", desc = "Retrieve 5x 'electronic_scrap' from the city docks and bring them back.", reward = 150, item = "electronic_scrap", amount = 5 },
        { title = "Financial Cleansing", desc = "Bring $5,000 in 'markedbills' to be laundered through the syndicate network.", reward = 500, item = "markedbills", amount = 1 }
    }
    
    local type = contractTypes[math.random(#contractTypes)]
    local contractId = "CON_" .. math.random(1000, 9999)
    
    table.insert(contracts[cid], {
        id = contractId,
        title = type.title,
        description = type.desc,
        reward = type.reward,
        status = 'pending',
        issuer = opName
    })
    
    return contractId
end

RegisterNetEvent('zh-nexus:server:completeContract', function(opName)
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end
    local cid = player.PlayerData.citizenid
    
    if not contracts[cid] then return end
    
    for i, c in ipairs(contracts[cid]) do
        if c.issuer == opName and c.status == 'active' then
            -- Verify Objective (Item Check)
            local hasItems = true
            if c.item and c.amount then
                local count = exports.ox_inventory:GetItemCount(src, c.item)
                if count < c.amount then
                    hasItems = false
                    exports.qbx_core:Notify(src, "Incomplete Objective: Missing required tactical assets.", "error")
                else
                    exports.ox_inventory:RemoveItem(src, c.item, c.amount)
                end
            end
            
            if hasItems then
                -- Reward
                player.Functions.AddMoney('cash', c.reward, "Contract Completion")
                exports.qbx_core:Notify(src, "Contract Fulfilled: " .. c.title .. " // Reward manifest: " .. c.reward .. " RC", "success")
                table.remove(contracts[cid], i)
                break
            end
        end
    end
end)

exports('GenerateContract', GenerateCriminalContract)
