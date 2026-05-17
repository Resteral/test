-- ============================================
-- WEARABLE SYSTEM - Client
-- Applies stat effects from equipped gear
-- ============================================
local equippedEffects = {}

-- ============================================
-- APPLY WEARABLE EFFECTS
-- ============================================
RegisterNetEvent('cc:client:syncStats', function(stats)
    if not stats or not stats.equipped then return end

    -- Reset previous effects
    local ped = PlayerPedId()

    -- Speed modifier: gather all speed bonuses
    local totalSpeedBonus = 0
    local totalSpeedPenalty = 0

    for slot, itemName in pairs(stats.equipped) do
        if itemName then
            local def = exports['custom-inventory']:GetItemDef(itemName)
            if def then
                -- Speed bonuses
                if def.speedBonus then
                    totalSpeedBonus = totalSpeedBonus + def.speedBonus
                end
                if def.speedPenalty then
                    totalSpeedPenalty = totalSpeedPenalty + def.speedPenalty
                end
            end
        end
    end

    -- Apply speed (1.0 = normal, can range from 0.8 to 1.2ish)
    local finalSpeed = 1.0 + totalSpeedBonus - totalSpeedPenalty
    finalSpeed = math.max(0.7, math.min(1.3, finalSpeed))
    SetRunSprintMultiplierForPlayer(PlayerId(), finalSpeed)

    -- Armor from gear
    local totalArmor = 0
    for slot, itemName in pairs(stats.equipped) do
        if itemName then
            local def = exports['custom-inventory']:GetItemDef(itemName)
            if def and def.armorValue then
                totalArmor = totalArmor + def.armorValue
            end
        end
    end

    if totalArmor > 0 then
        local currentArmor = GetPedArmour(ped)
        if currentArmor < totalArmor then
            SetPedArmour(ped, math.min(totalArmor, 100))
        end
    end
end)

-- ============================================
-- NUI CALLBACKS FOR EQUIP
-- ============================================
RegisterNUICallback('getItemDefs', function(data, cb)
    -- Send item definitions for equipped items display
    local defs = {}
    if data.items then
        for _, itemName in ipairs(data.items) do
            local def = exports['custom-inventory']:GetItemDef(itemName)
            if def then
                defs[itemName] = {
                    label = def.label,
                    description = def.description,
                    image = def.image,
                    tier = def.tier,
                    wearSlot = def.wearSlot,
                    category = def.category,
                }
            end
        end
    end
    cb(json.encode(defs))
end)
