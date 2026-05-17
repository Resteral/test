local lastRobbed = 0
local lootedCases = {}

lib.callback.register('zh-vangelico:server:canRob', function(source)
    local src = source
    local policeCount = exports.qbx_core:GetDutyCountType('leo')
    
    if policeCount < Config.PoliceRequired then
        exports.qbx_core:Notify(src, "Not enough police in the city (" .. Config.PoliceRequired .. " required).", "error")
        return false
    end

    if (os.time() - lastRobbed) < Config.Cooldown then
        exports.qbx_core:Notify(src, "The store security is still on high alert.", "error")
        return false
    end

    return true
end)

RegisterNetEvent('zh-vangelico:server:securityBypassed', function()
    lastRobbed = os.time()
    lootedCases = {}
end)

RegisterNetEvent('zh-vangelico:server:triggerAlarm', function()
    local src = source
    local coords = Config.SecurityPanel
    -- Dispatch Alert
    TriggerEvent('ps-dispatch:server:jewelryRobbery', coords)
    
    -- Sync to Web Dashboard
    local playerName = GetPlayerName(src) or "Unknown Operative"
    TriggerEvent('zh-web-bridge:syncHeist', "Vangelico", playerName, "active")
end)

RegisterNetEvent('zh-vangelico:server:lootCase', function(caseId)
    local src = source
    if lootedCases[caseId] then return end
    
    local case = Config.Cases[caseId]
    if not case then return end

    lootedCases[caseId] = true
    exports.ox_inventory:AddItem(src, case.item, case.amount)
    TriggerServerEvent('zh-oasis:server:addXP', 250, 'Jewelry Store Case Smashed')
end)
