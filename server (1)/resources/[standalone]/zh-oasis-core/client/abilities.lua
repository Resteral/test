local qbx = exports.qbx_core
local cooldowns = {}
local hasRansomEmpowerment = false

local Abilities = {
    ['dash'] = {
        label = 'Neural Dash',
        level = 1,
        instruction = 'Focus thy mind upon the kinetic energy of the void. Channel the static of the grid into thy locomotive systems.',
        description = 'A short-burst kinetic acceleration.',
        icon = 'fas fa-wind',
        cooldown = 15000,
        execute = function()
            local ped = PlayerPedId()
            local forward = GetEntityForwardVector(ped)
            SetEntityVelocity(ped, forward.x * 20.0, forward.y * 20.0, forward.z)
            AnimpostfxPlay('FocusIn', 500, false)
            PlaySoundFrontend(-1, "FLIGHT_THRESHOLD_PASS", "DLC_HEIST_BIOLAB_PREP_TRACKING_SOUNDS", true)
        end
    },
    ['ghost'] = {
        label = 'Ghost Protocol',
        level = 5,
        instruction = 'Invoke the shadow-code. Wrap thy binary essence in the veil of the forgotten sectors.',
        description = 'Temporary neural invisibility.',
        icon = 'fas fa-ghost',
        cooldown = 60000,
        execute = function()
            local ped = PlayerPedId()
            SetEntityVisible(ped, false, false)
            SetEntityAlpha(ped, 100, false)
            lib.notify({ title = 'GHOST_ACTIVE', description = 'Neural signature suppressed.', type = 'success' })
            
            CreateThread(function()
                Wait(10000)
                SetEntityVisible(ped, true, false)
                ResetEntityAlpha(ped)
                lib.notify({ title = 'GHOST_OFFLINE', description = 'Neural signature visible.', type = 'inform' })
            end)
        end
    },
    ['focus'] = {
        label = 'Combat Focus',
        level = 10,
        instruction = 'Distort the flow of chronos. Accelerate thy neurons beyond the refresh rate of reality.',
        description = 'Heightened neural awareness and reaction speed.',
        icon = 'fas fa-eye',
        cooldown = 45000,
        execute = function()
            AnimpostfxPlay('MinigameTransitionIn', 10000, true)
            SetRunSprintMultiplierForPlayer(PlayerId(), 1.25)
            lib.notify({ title = 'FOCUS_ACTIVE', description = 'Perception accelerated.', type = 'success' })
            
            CreateThread(function()
                Wait(10000)
                AnimpostfxStop('MinigameTransitionIn')
                SetRunSprintMultiplierForPlayer(PlayerId(), 1.0)
                lib.notify({ title = 'FOCUS_OFFLINE', description = 'Perception normalized.', type = 'inform' })
            end)
        end
    }
}

local AbilitySlots = {
    ['primary'] = 'dash',
    ['secondary'] = 'ghost',
    ['utility'] = 'focus'
}

-- Load Saved Binds
CreateThread(function()
    local saved = GetResourceKvpString('oasis_ability_slots')
    if saved then
        AbilitySlots = json.decode(saved)
    end
end)

function SaveBinds()
    SetResourceKvp('oasis_ability_slots', json.encode(AbilitySlots))
end

-- Keybinds
RegisterKeyMapping('oasis_ability_primary', 'Neural Ability: Primary', 'keyboard', 'G')
RegisterKeyMapping('oasis_ability_secondary', 'Neural Ability: Secondary', 'keyboard', 'H')
RegisterKeyMapping('oasis_ability_utility', 'Neural Ability: Utility', 'keyboard', 'J')

RegisterCommand('oasis_ability_primary', function() CastAbility(AbilitySlots.primary) end, false)
RegisterCommand('oasis_ability_secondary', function() CastAbility(AbilitySlots.secondary) end, false)
RegisterCommand('oasis_ability_utility', function() CastAbility(AbilitySlots.utility) end, false)

exports('useGrimoire', function(data)
    local ped = PlayerPedId()
    
    -- Animation: Reading Book
    TaskStartScenarioInPlace(ped, "WORLD_HUMAN_TOURIST_MAP", 0, true)
    
    SetNuiFocus(true, true)
    SendNUIMessage({
        action = 'openGrimoire',
        abilities = Abilities,
        level = GetWitchcraftLevel()
    })
end)

RegisterNUICallback('closeGrimoire', function(_, cb)
    SetNuiFocus(false, false)
    ClearPedTasks(PlayerPedId())
    cb('ok')
end)

RegisterNUICallback('castAbility', function(data, cb)
    CastAbility(data.id)
    cb('ok')
end)

function ConfigureBinds()
    local options = {}
    for slot, current in pairs(AbilitySlots) do
        table.insert(options, {
            title = 'Slot: ' .. slot:upper(),
            description = 'Current: ' .. (Abilities[current] and Abilities[current].label or 'Empty'),
            onSelect = function()
                AssignAbilityToSlot(slot)
            end
        })
    end
    
    lib.registerContext({
        id = 'oasis_bind_config',
        title = 'TACTICAL SLOT MAPPING',
        options = options,
        menu = 'oasis_abilities_menu'
    })
    lib.showContext('oasis_bind_config')
end

function AssignAbilityToSlot(slot)
    local options = {}
    for id, ability in pairs(Abilities) do
        table.insert(options, {
            title = ability.label,
            onSelect = function()
                AbilitySlots[slot] = id
                SaveBinds()
                lib.notify({ title = 'Slot Synchronized', description = ability.label .. ' assigned to ' .. slot .. ' slot.', type = 'success' })
            end
        })
    end
    
    lib.registerContext({
        id = 'oasis_ability_assign',
        title = 'SELECT ABILITY',
        options = options,
        menu = 'oasis_bind_config'
    })
    lib.showContext('oasis_ability_assign')
end

function GetWitchcraftLevel()
    -- Assuming tactical_level is used as Witchcraft level
    return 1
end

RegisterNetEvent('zh-oasis:client:grantRansomEmpowerment', function(duration)
    hasRansomEmpowerment = true
    
    -- Automatically slot abilities for instant hotkey use (G, H, J)
    AbilitySlots.primary = 'dash'
    AbilitySlots.secondary = 'ghost'
    AbilitySlots.utility = 'focus'
    
    lib.notify({ title = 'NEURAL OVERCLOCK', description = 'Thy neural pathways are fully bypassed. Elite abilities unlocked!', type = 'success' })
    AnimpostfxPlay('FocusIn', 2000, false)
    
    CreateThread(function()
        Wait(duration * 1000)
        hasRansomEmpowerment = false
        lib.notify({ title = 'NEURAL DECAY', description = 'Thy biological amplification has faded. Abilities locked.', type = 'error' })
    end)
end)

function CastAbility(id)
    local ability = Abilities[id]
    if not ability then return end
    
    local level = GetWitchcraftLevel()
    if hasRansomEmpowerment then
        level = 99 -- Full bypass of level check!
    end
    
    if level < ability.level then
        lib.notify({ title = 'NEURAL_REJECTION', description = 'Thy mind lacks the manifest level (' .. ability.level .. ') to channel this essence.', type = 'error' })
        return
    end

    local now = GetGameTimer()
    if cooldowns[id] and now < cooldowns[id] then
        local remaining = math.ceil((cooldowns[id] - now) / 1000)
        lib.notify({ title = 'NEURAL_COOLING', description = 'Ability synchronized in ' .. remaining .. 's', type = 'error' })
        return
    end
    
    cooldowns[id] = now + ability.cooldown
    ability.execute()
end

-- Radial Menu Integration
CreateThread(function()
    while true do
        local hasGrimoire = false
        local success, count = pcall(function() return exports.ox_inventory:Search('count', 'tactical_manual') end)
        if success and count and count > 0 then
            hasGrimoire = true
        end
        
        if hasGrimoire or hasRansomEmpowerment then
            lib.addRadialItem({
                {
                    id = 'neural_abilities',
                    label = 'Neural Abilities',
                    icon = 'brain',
                    menu = 'neural_abilities_submenu'
                }
            })
            
            local submenu = {}
            for id, ability in pairs(Abilities) do
                table.insert(submenu, {
                    label = ability.label,
                    icon = ability.icon:gsub('fas fa-', ''),
                    onSelect = function()
                        CastAbility(id)
                    end
                })
            end
            
            lib.registerRadial({
                id = 'neural_abilities_submenu',
                items = submenu
            })
        else
            lib.removeRadialItem('neural_abilities')
        end
        
        Wait(5000) -- Periodic check to reduce load
    end
end)

