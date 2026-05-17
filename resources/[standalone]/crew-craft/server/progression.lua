-- ============================================
-- PROGRESSION SYSTEM - Server
-- XP, levels, skills tracking
-- ============================================
local inv = 'custom-inventory'
local PlayerStats = {}

local savePath = GetResourcePath(GetCurrentResourceName()) .. '/saves/'

-- ============================================
-- GET / SET HELPERS
-- ============================================
local function GetIdentifier(source)
    for _, id in ipairs(GetPlayerIdentifiers(source)) do
        if string.find(id, "license:") then return id end
    end
    return "unknown_" .. tostring(source)
end

local function DefaultStats()
    return {
        skills = {
            crafting = { xp = 0, level = 1 },
            cooking = { xp = 0, level = 1 },
            hacking = { xp = 0, level = 1 },
            graverobbing = { xp = 0, level = 1 },
            combat = { xp = 0, level = 1 },
            stealth = { xp = 0, level = 1 },
        },
        totalXP = 0,
        totalCrafted = 0,
        equipped = {
            head = nil,
            body = nil,
            hands = nil,
            feet = nil,
        },
    }
end

local function CalcLevel(xp)
    return math.floor(xp / CC.Config.Progression.XPPerLevel) + 1
end

-- ============================================
-- LOAD / SAVE
-- ============================================
local function LoadStats(identifier)
    os.execute('mkdir "' .. savePath .. '" 2>nul')
    local cleanId = identifier:gsub('[^%w_]', '_')
    local file = io.open(savePath .. cleanId .. '_stats.json', 'r')
    if not file then return nil end
    local content = file:read('*a')
    file:close()
    local ok, data = pcall(json.decode, content)
    if ok and data then return data end
    return nil
end

local function SaveStats(source)
    local stats = PlayerStats[source]
    if not stats or not stats.identifier then return end
    os.execute('mkdir "' .. savePath .. '" 2>nul')
    local cleanId = stats.identifier:gsub('[^%w_]', '_')
    local file = io.open(savePath .. cleanId .. '_stats.json', 'w')
    if file then
        local saveData = {
            skills = stats.skills,
            totalXP = stats.totalXP,
            totalCrafted = stats.totalCrafted,
            equipped = stats.equipped,
        }
        file:write(json.encode(saveData))
        file:close()
    end
end

-- ============================================
-- INIT ON JOIN
-- ============================================
RegisterNetEvent('cc:server:requestStats', function()
    local source = source
    local identifier = GetIdentifier(source)

    if not PlayerStats[source] then
        local loaded = LoadStats(identifier)
        if loaded then
            loaded.identifier = identifier
            PlayerStats[source] = loaded
        else
            local stats = DefaultStats()
            stats.identifier = identifier
            PlayerStats[source] = stats
        end
    end

    TriggerClientEvent('cc:client:syncStats', source, PlayerStats[source])
end)

-- ============================================
-- ADD XP
-- ============================================
function AddSkillXP(source, skillName, amount)
    local stats = PlayerStats[source]
    if not stats then return end
    if not stats.skills[skillName] then return end

    stats.skills[skillName].xp = stats.skills[skillName].xp + amount
    local newLevel = CalcLevel(stats.skills[skillName].xp)
    local oldLevel = stats.skills[skillName].level

    stats.skills[skillName].level = math.min(newLevel, CC.Config.Progression.MaxLevel)
    stats.totalXP = stats.totalXP + amount

    TriggerClientEvent('cc:client:syncStats', source, stats)

    if newLevel > oldLevel then
        TriggerClientEvent('cc:client:levelUp', source, skillName, newLevel)
    end
end

RegisterNetEvent('cc:server:addXP', function(skill, amount)
    AddSkillXP(source, skill, amount)
end)

-- ============================================
-- GET SKILL LEVEL (for other resources)
-- ============================================
function GetSkillLevel(source, skillName)
    local stats = PlayerStats[source]
    if not stats or not stats.skills[skillName] then return 1 end
    return stats.skills[skillName].level
end

-- ============================================
-- EQUIP WEARABLE
-- ============================================
RegisterNetEvent('cc:server:equip', function(slot, itemName)
    local source = source
    local stats = PlayerStats[source]
    if not stats then return end

    -- Validate slot
    local validSlot = false
    for _, s in ipairs(CC.Config.Wearables.Slots) do
        if s == slot then validSlot = true break end
    end
    if not validSlot then return end

    -- Check player has item
    if itemName and not exports[inv]:HasItem(source, itemName, 1) then return end

    -- Unequip current
    local currentItem = stats.equipped[slot]
    if currentItem then
        exports[inv]:AddItem(source, currentItem, 1)
    end

    -- Equip new
    if itemName then
        exports[inv]:RemoveItem(source, itemName, 1)
        stats.equipped[slot] = itemName
    else
        stats.equipped[slot] = nil
    end

    TriggerClientEvent('cc:client:syncStats', source, stats)
end)

-- ============================================
-- AUTO-SAVE
-- ============================================
CreateThread(function()
    while true do
        Wait(60000)
        for source, _ in pairs(PlayerStats) do
            if GetPlayerPing(source) > 0 then
                SaveStats(source)
            else
                PlayerStats[source] = nil
            end
        end
    end
end)

AddEventHandler('playerDropped', function()
    local source = source
    if PlayerStats[source] then
        SaveStats(source)
        PlayerStats[source] = nil
    end
end)

AddEventHandler('onResourceStop', function(resourceName)
    if GetCurrentResourceName() ~= resourceName then return end
    for source, _ in pairs(PlayerStats) do
        SaveStats(source)
    end
end)

print("[^2Crew-Craft^0] Progression loaded")
