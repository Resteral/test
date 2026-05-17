-- ══════════════════════════════════════════════════════════════
-- ZH-OASIS: Active Buff Tracker
-- Tracks active effects from consumed foods, drugs, potions
-- and sends them to the inventory NUI when Tab opens
-- ══════════════════════════════════════════════════════════════

local activeBuff = {}

-- Buff definitions — what each consumable does
local BUFF_DEFS = {
    -- Food & Drink
    ['sandwich']        = { label = 'Fed',           icon = 'fa-burger',       type = 'positive', duration = 300, stat = 'hunger',  value = '+35' },
    ['water_bottle']    = { label = 'Hydrated',       icon = 'fa-droplet',      type = 'positive', duration = 180, stat = 'thirst',  value = '+30' },
    ['energy_drink']    = { label = 'Energized',      icon = 'fa-bolt',         type = 'positive', duration = 120, stat = 'speed',   value = '+10%' },
    ['cola']            = { label = 'Caffeinated',    icon = 'fa-mug-hot',      type = 'neutral',  duration = 90,  stat = 'stamina', value = '+5%' },
    -- Medical
    ['adderall']        = { label = 'Adderall',       icon = 'fa-pills',        type = 'neutral',  duration = 180, stat = 'focus',   value = '+20%' },
    ['morphine']        = { label = 'Painkillers',    icon = 'fa-syringe',      type = 'neutral',  duration = 120, stat = 'pain',    value = '-100%' },
    ['bandage']         = { label = 'Bandaged',       icon = 'fa-bandage',      type = 'positive', duration = 60,  stat = 'bleed',   value = 'STOPPED' },
    ['trauma_kit']      = { label = 'Trauma Kit',     icon = 'fa-kit-medical',  type = 'positive', duration = 0,   stat = 'health',  value = '+50hp' },
    -- Drugs
    ['cocaine']         = { label = 'Cocaine High',   icon = 'fa-snowflake',    type = 'negative', duration = 240, stat = 'speed',   value = '+25%' },
    ['coke_baggy']      = { label = 'Cocaine High',   icon = 'fa-snowflake',    type = 'negative', duration = 240, stat = 'speed',   value = '+25%' },
    ['meth']            = { label = 'Meth High',      icon = 'fa-fire',         type = 'negative', duration = 300, stat = 'aggro',   value = 'HIGH' },
    ['meth_baggy']      = { label = 'Meth High',      icon = 'fa-fire',         type = 'negative', duration = 300, stat = 'aggro',   value = 'HIGH' },
    ['pure_meth']       = { label = 'Pure Meth High', icon = 'fa-fire',         type = 'negative', duration = 360, stat = 'speed',   value = '+30%' },
    ['weed_joint']      = { label = 'High',           icon = 'fa-leaf',         type = 'negative', duration = 180, stat = 'vision',  value = 'BLURRED' },
    ['weed_baggy']      = { label = 'High',           icon = 'fa-leaf',         type = 'negative', duration = 180, stat = 'vision',  value = 'BLURRED' },
    ['ransom_drug']     = { label = 'Ransom High',    icon = 'fa-biohazard',    type = 'negative', duration = 200, stat = 'stamina', value = 'MAXED' },
    -- Tactical
    ['armor_repair_kit']= { label = 'Armor Repaired', icon = 'fa-shield',       type = 'positive', duration = 0,   stat = 'armor',   value = '+50' },
    ['chemical_mask']   = { label = 'Gas Protected',  icon = 'fa-head-side-mask', type='positive', duration = 600, stat = 'gas',     value = 'IMMUNE' },
    ['running_shoes']   = { label = 'Sprint Boost',   icon = 'fa-person-running', type='positive', duration = 600, stat = 'speed',   value = '+15%' },
    ['reinforced_gloves']={ label = 'Grip Enhanced',  icon = 'fa-hand',         type = 'positive', duration = 600, stat = 'grip',    value = '+20%' },
    ['tactical_watch']  = { label = 'Tac-Watch On',   icon = 'fa-clock',        type = 'positive', duration = -1,  stat = 'map',     value = 'ACTIVE' },
    ['neural_link']     = { label = 'Neural Link',    icon = 'fa-microchip',    type = 'positive', duration = -1,  stat = 'scan',    value = 'ACTIVE' },
}

-- Gear stat bonus mapping
local GEAR_BONUSES = {
    ['running_shoes']    = { speed = 15, armor = 0,  carry = 0  },
    ['thermal_boots']    = { speed = 0,  armor = 5,  carry = 0  },
    ['reinforced_gloves']= { speed = 0,  armor = 3,  carry = 2  },
    ['scavenger_pack']   = { speed = 0,  armor = 0,  carry = 10 },
    ['tactical_vest']    = { speed = 0,  armor = 20, carry = 0  },
    ['chemical_mask']    = { speed = -5, armor = 5,  carry = 0  },
}

local drugToxicityMap = {
    ['cocaine']      = 30.0,
    ['coke_baggy']   = 30.0,
    ['meth']         = 45.0,
    ['meth_baggy']   = 45.0,
    ['pure_meth']    = 60.0,
    ['weed_joint']   = 15.0,
    ['weed_baggy']   = 15.0,
    ['ransom_drug']  = 40.0
}

-- Called by consumable use — register a buff
function RegisterBuff(itemName)
    local def = BUFF_DEFS[itemName]
    if not def then return end

    -- Remove existing same-type buff
    for i, b in ipairs(activeBuff) do
        if b.label == def.label then table.remove(activeBuff, i); break end
    end

    local isDrug = (itemName == 'cocaine' or itemName == 'meth' or itemName == 'weed_joint' or itemName == 'coke_baggy' or itemName == 'meth_baggy' or itemName == 'weed_baggy' or itemName == 'pure_meth' or itemName == 'ransom_drug')

    -- Apply Drug Toxicity Event
    if isDrug then
        local toxAmount = drugToxicityMap[itemName] or 25.0
        if itemName == 'ransom_drug' then
            TriggerEvent('zh-oasis:client:setToxicity', 99.0)
            TriggerEvent('zh-oasis:client:grantRansomEmpowerment', 200)
        else
            TriggerEvent('zh-oasis:client:addToxicity', toxAmount)
        end
    end

    -- Perk Check: Chemical Tolerance (Double duration)
    local duration = def.duration
    if isDrug and HasSkill('chem_tolerance') then
        duration = duration * 2
        lib.notify({ title = 'CHEMICAL_TOLERANCE', description = 'Neural static extension: Consumable duration doubled!', type = 'success' })
    end

    -- Perk Check: Biometric Hyperdrive (+25 Armor, +15% Speed, Adrenaline VFX)
    if isDrug and HasSkill('biometric_hyperdrive') then
        local ped = PlayerPedId()
        SetPedArmour(ped, math.min(GetPedArmour(ped) + 25, 100))
        SetRunSprintMultiplierForPlayer(PlayerId(), 1.15)
        AnimpostfxPlay('FocusIn', 1500, false)
        PlaySoundFrontend(-1, "FLIGHT_THRESHOLD_PASS", "DLC_HEIST_BIOLAB_PREP_TRACKING_SOUNDS", true)
        lib.notify({ title = 'BIOMETRIC_HYPERDRIVE', description = 'Vitals surge: +25 Armor & +15% movement velocity!', type = 'success' })
        
        CreateThread(function()
            Wait(30000)
            SetRunSprintMultiplierForPlayer(PlayerId(), 1.0)
        end)
    end

    -- Perk Check: Overdose Immunization (+10 HP instantly)
    if isDrug and HasSkill('overdose_immune') then
        local ped = PlayerPedId()
        SetEntityHealth(ped, math.min(GetEntityHealth(ped) + 10, GetEntityMaxHealth(ped)))
        lib.notify({ title = 'IMMUNIZATION_SURGE', description = 'Neural block activated: +10 HP restored.', type = 'success' })
    end

    if duration > 0 then
        table.insert(activeBuff, {
            label    = def.label,
            icon     = def.icon,
            type     = def.type,
            stat     = def.stat,
            value    = def.value,
            expires  = GetGameTimer() + (duration * 1000)
        })
    elseif duration == 0 then
        -- Instant effect, show briefly
        table.insert(activeBuff, {
            label    = def.label,
            icon     = def.icon,
            type     = def.type,
            stat     = def.stat,
            value    = def.value,
            expires  = GetGameTimer() + 10000
        })
    end
    -- duration == -1 means permanent while equipped (handled separately)
end

-- Calculate gear stat bonuses from current inventory
function GetGearBonuses()
    local bonuses = { speed = 0, armor = 0, carry = 0 }
    local success, items = pcall(function() return exports.ox_inventory:Search('slots') end)
    if success and items then
        for _, item in pairs(items) do
            if item and item.name then
                local bonus = GEAR_BONUSES[item.name]
                if bonus then
                    bonuses.speed = bonuses.speed + (bonus.speed or 0)
                    bonuses.armor = bonuses.armor + (bonus.armor or 0)
                    bonuses.carry = bonuses.carry + (bonus.carry or 0)
                end
            end
        end
    end
    return bonuses
end

-- Purge expired buffs and return active list for NUI
function GetActiveBuff()
    local now = GetGameTimer()
    local out = {}
    for i = #activeBuff, 1, -1 do
        local b = activeBuff[i]
        if b.expires > 0 and now > b.expires then
            table.remove(activeBuff, i)
        else
            local remaining = b.expires > 0 and math.floor((b.expires - now) / 1000) or -1
            table.insert(out, {
                label    = b.label,
                icon     = b.icon,
                type     = b.type,
                stat     = b.stat,
                value    = b.value,
                remaining = remaining
            })
        end
    end
    return out
end

-- Hook into ox_inventory item use events
-- Wrap usable items to register buffs
CreateThread(function()
    Wait(2000) -- let ox_inventory load first

    for itemName, def in pairs(BUFF_DEFS) do
        --local existingUse = exports.ox_inventory:getItemUseCallback(itemName)
        local existingUse = true
        if not existingUse then
            -- Register buff-only use (for items without existing callbacks)
            exports.ox_inventory:registerHook('swapItems', function(payload)
                if payload.toInventory == 'player' then return end
            end)
        end
    end
end)

-- Listen for item use events from ox_inventory
AddEventHandler('ox_inventory:usedItem', function(item)
    if item and item.name then
        RegisterBuff(item.name)
    end
end)

-- Export so inventory.lua can pull buffs on Tab open
exports('getActiveBuff', function()
    return GetActiveBuff()
end)

exports('getGearBonuses', function()
    return GetGearBonuses()
end)

