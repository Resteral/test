local QBCore = exports['qbx_core']:GetCoreObject()
print('^2[zh-turfs] ^7Heist system initialized.')

local heistActive = false

-- PDM Heist Targets
local heistTargets = {
    keypad = {
        coords = vector3(-37.8, -1106.6, 27.2),
        label = 'Hack Alarm System',
        item = 'hacking_laptop',
        icon = 'fas fa-laptop-code'
    },
    safe = {
        coords = vector3(-39.0, -1113.8, 27.0),
        label = 'Melt Safe Lock',
        item = 'thermite',
        icon = 'fas fa-fire'
    },
    pdm_desk = {
        coords = vector3(-38.5, -1109.5, 27.2),
        label = 'Search Desk for Codes',
        icon = 'fas fa-search'
    },
    casino_vault = {
        coords = vector3(991.6, -2.4, -156.0),
        label = 'Drill Outer Vault Door',
        item = 'drill_standard',
        icon = 'fas fa-bore-hole'
    },
    casino_inner = {
        coords = vector3(994.0, 5.0, -156.0),
        label = 'Bypass Inner Security',
        item = 'laser_cutter',
        icon = 'fas fa-bolt'
    },
    casino_loot = {
        coords = vector3(996.0, 8.0, -156.0),
        label = 'Drill Main Safe',
        item = 'drill_diamond',
        icon = 'fas fa-gem'
    },
    train_crate = {
        coords = vector3(2820.0, 4800.0, 48.0), -- Example tracks location
        label = 'Secure Supply Crate',
        item = 'signal_jammer',
        icon = 'fas fa-box-open'
    }
}

CreateThread(function()
    -- PDM Keypad
    exports.ox_target:addBoxZone({
        coords = heistTargets.keypad.coords,
        size = vec3(0.5, 0.5, 0.5),
        rotation = 0,
        options = {
            {
                name = 'pdm_hack',
                icon = heistTargets.keypad.icon,
                label = heistTargets.keypad.label,
                items = heistTargets.keypad.item,
                onSelect = function()
                    StartPDMHeist()
                end
            }
        }
    })

    -- PDM Desk Search
    exports.ox_target:addBoxZone({
        coords = heistTargets.pdm_desk.coords,
        size = vec3(1.0, 1.0, 1.0),
        rotation = 0,
        options = {
            {
                name = 'pdm_search_desk',
                icon = heistTargets.pdm_desk.icon,
                label = heistTargets.pdm_desk.label,
                onSelect = function()
                    SearchPDMDesk()
                end
            }
        }
    })

    -- Casino Vault
    exports.ox_target:addBoxZone({
        coords = heistTargets.casino_vault.coords,
        size = vec3(2.0, 2.0, 2.0),
        rotation = 0,
        options = {
            {
                name = 'casino_drill',
                icon = heistTargets.casino_vault.icon,
                label = heistTargets.casino_vault.label,
                items = heistTargets.casino_vault.item,
                onSelect = function()
                    StartCasinoHeist()
                end
            }
        }
    })

    -- Train Heist
    exports.ox_target:addBoxZone({
        coords = heistTargets.train_crate.coords,
        size = vec3(3.0, 3.0, 2.0),
        rotation = 0,
        options = {
            {
                name = 'train_raid',
                icon = heistTargets.train_crate.icon,
                label = heistTargets.train_crate.label,
                items = heistTargets.train_crate.item,
                onSelect = function()
                    StartTrainHeist()
                end
            }
        }
    })
end)

local pdmCode = nil

function SearchPDMDesk()
    if lib.progressBar({
        duration = 5000,
        label = 'Searching through files...',
        useWhileDead = false,
        canCancel = true,
        disable = { move = true }
    }) then
        pdmCode = math.random(1000, 9999)
        lib.notify({ title = 'Code Found', description = 'You found a sticky note: ' .. pdmCode, type = 'inform', duration = 10000 })
    end
end

function StartHybridHack(type, difficulty, cb)
    -- Step 1: Memory/Simon Hack via Phone
    TriggerEvent('zh-phone:client:startHackerGame', type, difficulty, function(success)
        if success then
            -- Step 2: Immediate Timing Skill Check
            local skillSuccess = lib.skillCheck({difficulty, difficulty}, {'w', 'a', 's', 'd'})
            cb(skillSuccess)
        else
            cb(false)
        end
    end)
end

    end
end

function StartPDMHeist()
    print('[zh-turfs] Attempting to start PDM Heist...')
    if not pdmCode then
        lib.notify({ title = 'Locked', description = 'The keypad is protected by a 4-digit code. Search the offices.', type = 'error' })
        return
    end

    local input = lib.inputDialog('Security Override', {
        { type = 'number', label = 'Enter 4-Digit Code', description = 'Found on a sticky note nearby', icon = 'fas fa-key' }
    })

    if not input or tonumber(input[1]) ~= pdmCode then
        lib.notify({ title = 'Access Denied', description = 'Invalid security code!', type = 'error' })
        return
    end

    -- Use Memory Hybrid Hack for PDM
    StartHybridHack('memory', 'medium', function(success)
        if success then
            lib.notify({ title = 'Heist Started', description = 'Alarm system disabled. Head to the back office.', type = 'success' })
            TriggerServerEvent('zh-turfs:server:heistUpdate', 'pdm', 'hacked')
            SpawnHeistGuards(vec3(-41.0, -1110.0, 26.4), 2, `s_m_m_security_01`, `WEAPON_PISTOL`)
            SetupSafeInteraction()
        else
            lib.notify({ title = 'Hack Failed', description = 'Security system locked you out!', type = 'error' })
            TriggerServerEvent('zh-turfs:server:heistUpdate', 'pdm', 'failed')
        end
    end)
end

function SetupSafeInteraction()
    exports.ox_target:addBoxZone({
        coords = heistTargets.safe.coords,
        size = vec3(0.8, 0.8, 0.8),
        rotation = 0,
        options = {
            {
                name = 'pdm_safe',
                icon = heistTargets.safe.icon,
                label = heistTargets.safe.label,
                items = heistTargets.safe.item,
                onSelect = function()
                    MeltSafe()
                end
            }
        }
    })
end

function MeltSafe()
    -- Animation & Progress Bar
    if lib.progressBar({
        duration = 10000,
        label = 'Applying Thermite...',
        useWhileDead = false,
        canCancel = true,
        disable = { car = true, move = true },
        anim = { dict = 'anim@heists@ornate_bank@thermal_charge', clip = 'thermal_charge' }
    }) then
        -- Minigame 2: Lockpicking/Melting (Skill Circle)
        local success = lib.skillCheck({'medium', 'medium', 'hard'}, {'1', '2', '3', '4'})
        
        if success then
            TriggerServerEvent('zh-turfs:server:completeHeist', 'pdm')
            lib.notify({ title = 'Success', description = 'The safe is open! Grab the loot.', type = 'success' })
        else
            lib.notify({ title = 'Failed', description = 'You ruined the charge!', type = 'error' })
        end
    end
end

-- NPC Guard Helper
function SpawnHeistGuards(coords, count, model, weapon)
    lib.requestModel(model)
    local playerPed = PlayerPedId()
    
    for i = 1, count do
        local offset = vec3(math.random(-2, 2), math.random(-2, 2), 0)
        local guard = CreatePed(4, model, coords.x + offset.x, coords.y + offset.y, coords.z, 0.0, true, false)
        
        GiveWeaponToPed(guard, weapon, 255, false, true)
        SetPedArmour(guard, 100)
        SetPedAsEnemy(guard, true)
        SetPedCombatAttributes(guard, 46, true) -- Can fight unarmed
        SetPedCombatAttributes(guard, 5, true)  -- Can use cover
        SetPedRelationshipGroupHash(guard, `HATES_PLAYER`)
        
        TaskCombatPed(guard, playerPed, 0, 16)
        
        -- Cleanup after 5 minutes
        SetEntityAsMissionEntity(guard, true, true)
        SetTimeout(300000, function()
            if DoesEntityExist(guard) then DeleteEntity(guard) end
        end)
    end
end

-- Casino Heist Logic (Multi-Stage)
function StartCasinoHeist()
    SpawnHeistGuards(vec3(990.0, -5.0, -156.0), 3, `s_m_y_casino_01`, `WEAPON_SMG`)
    
    if lib.progressBar({
        duration = 15000,
        label = 'Drilling Outer Door...',
        useWhileDead = false,
        canCancel = true,
        disable = { move = true },
        anim = { dict = 'anim@heists@fleeca_bank@drilling', clip = 'drill_straight_idle' },
        prop = { model = `hei_prop_heist_drill`, bone = 57005, pos = vec3(0.15, 0, 0), rot = vec3(0, 90, 0) }
    }) then
        if lib.skillCheck({'medium', 'hard'}, {'w', 'a', 's', 'd'}) then
            lib.notify({ title = 'Stage 1 Complete', description = 'Outer door open. Deploying laser cutter on inner gate...', type = 'success' })
            SetupInnerCasino()
        end
    end
end

function SetupInnerCasino()
    exports.ox_target:addBoxZone({
        coords = heistTargets.casino_inner.coords,
        size = vec3(1.0, 1.0, 2.0),
        rotation = 0,
        options = {
            {
                name = 'casino_inner',
                icon = heistTargets.casino_inner.icon,
                label = heistTargets.casino_inner.label,
                items = heistTargets.casino_inner.item,
                onSelect = function()
                    BypassInnerCasino()
                end
            }
        }
    })
end

function BypassInnerCasino()
    if lib.progressBar({
        duration = 12000,
        label = 'Plasma Cutting...',
        useWhileDead = false,
        canCancel = true,
        disable = { move = true },
        anim = { dict = 'anim@amb@business@weed@weed_inspecting_lo_med_hi@', clip = 'weed_stand_check_low_bin_01' }
    }) then
        -- Use Simon Says Hybrid Hack for Casino Inner
        StartHybridHack('simon', 'hard', function(success)
            if success then
                lib.notify({ title = 'Stage 2 Complete', description = 'Inner gate offline. Use Diamond Drill on the main safe!', type = 'success' })
                SetupMainSafeCasino()
            else
                lib.notify({ title = 'Alarm Tripped', description = 'Security grid detected the breach!', type = 'error' })
            end
        end)
    end
end

function SetupMainSafeCasino()
    exports.ox_target:addBoxZone({
        coords = heistTargets.casino_loot.coords,
        size = vec3(1.0, 1.0, 1.0),
        rotation = 0,
        options = {
            {
                name = 'casino_main',
                icon = heistTargets.casino_loot.icon,
                label = heistTargets.casino_loot.label,
                items = heistTargets.casino_loot.item,
                onSelect = function()
                    FinalCasinoLoot()
                end
            }
        }
    })
end

function FinalCasinoLoot()
    if lib.progressBar({
        duration = 25000,
        label = 'Diamond Drilling Main Safe...',
        useWhileDead = false,
        canCancel = true,
        disable = { move = true },
        anim = { dict = 'anim@heists@fleeca_bank@drilling', clip = 'drill_straight_idle' },
        prop = { model = `hei_prop_heist_drill`, bone = 57005, pos = vec3(0.15, 0, 0), rot = vec3(0, 90, 0) }
    }) then
        if lib.skillCheck({'hard', 'hard', 'extreme'}, {'w', 'a', 's', 'd'}) then
            TriggerServerEvent('zh-turfs:server:completeHeist', 'casino_diamond')
        end
    end
end

-- Train Heist Logic
function StartTrainHeist()
    SpawnHeistGuards(vec3(2825.0, 4805.0, 48.0), 3, `s_m_y_blackops_01`, `WEAPON_CARBINERIFLE`)

    if lib.progressBar({
        duration = 15000,
        label = 'Jaming Signals & Cutting Locks...',
        useWhileDead = false,
        canCancel = true,
        disable = { car = true, move = true },
        anim = { dict = 'anim@amb@business@weed@weed_inspecting_lo_med_hi@', clip = 'weed_stand_check_low_bin_01' }
    }) then
        local success = lib.skillCheck({'medium', 'hard'}, {'1', '2', '3', '4'})
        
        if success then
            TriggerServerEvent('zh-turfs:server:completeHeist', 'train')
        else
            lib.notify({ title = 'Alarm Tripped', description = 'The train security responded too fast!', type = 'error' })
        end
    end
end
