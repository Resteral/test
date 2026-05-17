-- ══════════════════════════════════════════════════════════════
-- ZH-OASIS: Operative Skill Trees & Reputations
-- Manages Faction standings, perks, and neural enhancements.
-- ══════════════════════════════════════════════════════════════

local qbx = exports.qbx_core

local DrugDealerSkills = {
    { id = 'chem_tolerance', label = 'Chemical Tolerance', desc = 'Double duration of speed & armor buffs from drugs.', cost = 100 },
    { id = 'shadow_smuggling', label = 'Shadow Smuggling', desc = 'Gain +20% price bonus for drug sales inside claimed cell sectors.', cost = 250 },
    { id = 'biometric_hyperdrive', label = 'Biometric Hyperdrive', desc = 'Consuming drugs instantly gives +25 Armor & +15% sprint speed.', cost = 500 },
    { id = 'street_informant', label = 'Street Informant', desc = 'Cuts corner-selling approach wait times by 30% and police alerts by half.', cost = 750 },
    { id = 'overdose_immune', label = 'Overdose Immunization', desc = 'Bypasses negative drug traits and instantly restores +10 HP on drug use.', cost = 1000 }
}

local BlackMarketSkills = {
    { id = 'grave_focus', label = "Gravedigger's Focus", desc = '50% chance to double exhumation payouts and loot yields.', cost = 100 },
    { id = 'market_network', label = 'Black Market Network', desc = 'Slashes the price of all hardware & black market purchases by 15%.', cost = 250 },
    { id = 'arcane_haste', label = 'Arcane Haste', desc = 'Refining materials at the altar grants a +35% movement boost & purple glow.', cost = 500 },
    { id = 'altar_transmute', label = 'Altar Transmutation', desc = 'Enables transmuting 10x Old Bones into 1x rare Neural Crystal at the altar.', cost = 750 },
    { id = 'wraith_stealth', label = 'Wraith Stealth', desc = 'Bypasses grave digging police alerts entirely, and reduces neural casting radar signature.', cost = 1000 }
}

-- Check if player has a specific perk unlocked
function HasSkill(skillId)
    local player = qbx:GetPlayerData()
    local skills = player.metadata and player.metadata['zh_unlocked_skills'] or {}
    return skills[skillId] == true
end

exports('HasSkill', HasSkill)

-- Portal Menu Trigger
RegisterCommand('progression', function()
    OpenProgressionPortal()
end, false)

-- Register in Chat Suggestions
CreateThread(function()
    TriggerEvent('chat:addSuggestion', '/progression', 'Open the Neural Progression & Skill Tree Portal')
end)

function OpenProgressionPortal()
    local data = lib.callback.await('zh-oasis:server:getProgressionData', false)
    if not data then return end

    lib.registerContext({
        id = 'oasis_progression_portal',
        title = 'NEURAL PROGRESSION ARCHITECTURE',
        options = {
            {
                title = 'Ransom Drug Dealer Tree',
                description = string.format('Standing: %d Rep | Click to configure chemical perks.', data.drugDealerRep),
                icon = 'pills',
                onSelect = function()
                    OpenDrugDealerTree(data)
                end
            },
            {
                title = 'Black Market Witchcraft Tree',
                description = string.format('Standing: %d Rep | Click to configure witchcraft perks.', data.blackMarketRep),
                icon = 'wand-sparkles',
                onSelect = function()
                    OpenBlackMarketTree(data)
                end
            }
        }
    })
    lib.showContext('oasis_progression_portal')
end

function OpenDrugDealerTree(data)
    local options = {}
    
    for _, skill in ipairs(DrugDealerSkills) do
        local unlocked = data.skills[skill.id]
        local title = skill.label
        local desc = skill.desc
        
        if unlocked then
            title = '✅ ' .. title
            desc = '[UNLOCKED] ' .. desc
        else
            title = '🔒 ' .. title
            desc = string.format('[COST: %d Rep] %s', skill.cost, desc)
        end
        
        table.insert(options, {
            title = title,
            description = desc,
            disabled = unlocked or (data.drugDealerRep < skill.cost),
            onSelect = function()
                TriggerServerEvent('zh-oasis:server:unlockSkill', 'drugdealer', skill.id, skill.cost)
            end
        })
    end
    
    lib.registerContext({
        id = 'oasis_drugdealer_tree',
        title = 'RANSOM DRUG DEALER SKILL TREE',
        menu = 'oasis_progression_portal',
        options = options
    })
    lib.showContext('oasis_drugdealer_tree')
end

function OpenBlackMarketTree(data)
    local options = {}
    
    for _, skill in ipairs(BlackMarketSkills) do
        local unlocked = data.skills[skill.id]
        local title = skill.label
        local desc = skill.desc
        
        if unlocked then
            title = '✅ ' .. title
            desc = '[UNLOCKED] ' .. desc
        else
            title = '🔒 ' .. title
            desc = string.format('[COST: %d Rep] %s', skill.cost, desc)
        end
        
        table.insert(options, {
            title = title,
            description = desc,
            disabled = unlocked or (data.blackMarketRep < skill.cost),
            onSelect = function()
                TriggerServerEvent('zh-oasis:server:unlockSkill', 'blackmarket', skill.id, skill.cost)
            end
        })
    end
    
    lib.registerContext({
        id = 'oasis_blackmarket_tree',
        title = 'BLACK MARKET WITCHCRAFT TREE',
        menu = 'oasis_progression_portal',
        options = options
    })
    lib.showContext('oasis_blackmarket_tree')
end

-- Client VFX / SFX Handlers
RegisterNetEvent('zh-oasis:client:playSkillUnlockEffect', function()
    local ped = PlayerPedId()
    lib.requestNamedPtfxAsset('scr_agencyheist')
    UseParticleFxAssetNextCall('scr_agencyheist')
    StartNetworkedParticleFxNonLoopedOnEntity('scr_fbi_flare', ped, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 1.0, false, false, false)
    PlaySoundFrontend(-1, "CHECKPOINT_NORMAL", "HUD_MINI_GAME_SOUNDSET", true)
end)

RegisterNetEvent('zh-oasis:client:triggerArcaneHaste', function()
    local ped = PlayerPedId()
    SetRunSprintMultiplierForPlayer(PlayerId(), 1.35)
    AnimpostfxPlay('MinigameTransitionOut', 15000, true) -- Premium purple/magenta screen glow ripple
    PlaySoundFrontend(-1, "FLIGHT_THRESHOLD_PASS", "DLC_HEIST_BIOLAB_PREP_TRACKING_SOUNDS", true)
    lib.notify({ title = 'ARCANE_HASTE', description = 'Thy vessel is temporarily hyper-charged by void resonance.', type = 'success' })
    
    CreateThread(function()
        Wait(15000)
        SetRunSprintMultiplierForPlayer(PlayerId(), 1.0)
        AnimpostfxStop('MinigameTransitionOut')
    end)
end)

-- ══════════════════════════════════════════════════════════════
-- ATHLETICS LOCOMOTIVE PROGRESSION
-- Allows players to level up running over time to max speed.
-- ══════════════════════════════════════════════════════════════

local AthleticsLevel = 1

RegisterNetEvent('QBCore:Client:OnPlayerLoaded', function()
    TriggerServerEvent('zh-oasis:server:requestAthleticsLevel')
end)

CreateThread(function()
    Wait(2000)
    TriggerServerEvent('zh-oasis:server:requestAthleticsLevel')
end)

RegisterNetEvent('zh-oasis:client:updateAthleticsSpeed', function(level)
    AthleticsLevel = level
end)

-- Continuous Sprint Speed & XP Accumulator Loop
CreateThread(function()
    local nextSync = 0
    local xpAccumulated = 0

    while true do
        local ped = PlayerPedId()

        -- Check every second for locomotive XP
        if IsPedSprinting(ped) or IsPedRunning(ped) then
            xpAccumulated = xpAccumulated + 2
            
            local now = GetGameTimer()
            if now > nextSync then
                nextSync = now + 10000 -- Sync every 10 seconds of active movement
                TriggerServerEvent('zh-oasis:server:addAthleticsXP', xpAccumulated)
                xpAccumulated = 0
            end
        end

        -- Calculate and apply athletic velocity multiplier (Levels 1 to 5 yields +0% to +20%)
        local baseMult = 1.0 + (AthleticsLevel - 1) * 0.05
        
        -- Cap GTA sprint threshold safety limits
        if baseMult > 1.25 then baseMult = 1.25 end
        
        if IsPedSprinting(ped) then
            SetRunSprintMultiplierForPlayer(PlayerId(), baseMult)
        end

        Wait(1000)
    end
end)
