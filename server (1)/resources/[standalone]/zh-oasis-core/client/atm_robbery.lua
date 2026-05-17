local qbx = exports.qbx_core
local isRopeAttached = false
local currentATM = nil
local attachedVehicle = nil

local ATMModels = { `prop_atm_01`, `prop_atm_02`, `prop_atm_03`, `prop_fleeca_atm` }

CreateThread(function()
    exports.ox_target:addModel(ATMModels, {
        {
            name = 'attach_rope_atm',
            icon = 'fas fa-link',
            label = 'Attach Tow Rope',
            items = 'heavy_rope',
            canInteract = function() return not isRopeAttached end,
            onSelect = function(data)
                AttachRopeToATM(data.entity)
            end
        },
        {
            name = 'hack_atm',
            icon = 'fas fa-laptop-code',
            label = 'Bypass ATM Security',
            items = 'hacking_usb',
            canInteract = function(entity) return GetEntityModel(entity) == `prop_atm_02` and not IsEntityAttached(entity) and not Entity(entity).state.isHacked end,
            onSelect = function(data)
                HackATM(data.entity)
            end
        },
        {
            name = 'drill_atm',
            icon = 'fas fa-bore-hole',
            label = 'Drill ATM Vault',
            items = 'industrial_drill',
            canInteract = function(entity) return GetEntityModel(entity) == `prop_atm_02` and not IsEntityAttached(entity) and Entity(entity).state.isHacked end,
            onSelect = function(data)
                DrillATM(data.entity)
            end
        }
    })
end)

-- ... (Keep AttachRope functions) ...

function HackATM(entity)
    local ped = PlayerPedId()
    local bonus = exports['zh-oasis-core']:GetHackingBonus()
    
    TaskStartScenarioInPlace(ped, 'WORLD_HUMAN_STAND_MOBILE', 0, true)
    
    -- Visual: Hacking Overlay
    AnimpostfxPlay('MinigameTransitionIn', 0, true)
    
    if lib.progressBar({
        duration = math.floor(5000 * bonus),
        label = 'Injecting brute-force payload...',
        useWhileDead = false,
        canCancel = true,
    }) then
        -- Minigame: Sequence of skill checks
        if lib.skillCheck({'easy', 'medium', 'hard'}, {'w', 'a', 's', 'd'}) then
            Entity(entity).state:set('isHacked', true, true)
            lib.notify({ title = 'Security Breached', description = 'ATM firewall offline.', type = 'success' })
            PlaySoundFrontend(-1, "Hack_Success", "DLC_HEIST_BIOLAB_PREP_TRACKING_SOUNDS", true)
        else
            lib.notify({ title = 'Counter-Measures Tripped', description = 'Encryption reset!', type = 'error' })
            PlaySoundFrontend(-1, "Hack_Failed", "DLC_HEIST_BIOLAB_PREP_TRACKING_SOUNDS", true)
        end
    end
    AnimpostfxStop('MinigameTransitionIn')
    ClearPedTasks(ped)
end

function DrillATM(entity)
    -- Minigame: Balance the drill
    if lib.skillCheck({'medium', 'hard'}, {'w', 's'}) then
        -- Visual: Sparks
        local coords = GetEntityCoords(entity)
        RequestNamedPtfxAsset('scr_heist_fleeca')
        while not HasNamedPtfxAssetLoaded('scr_heist_fleeca') do Wait(10) end
        
        if lib.progressBar({
            duration = 10000,
            label = 'Drilling ATM casing...',
            useWhileDead = false,
            canCancel = true,
            disable = { move = true, combat = true },
            anim = { dict = 'anim@heists@fleeca_bank@drilling', clip = 'drill_right_end' },
            prop = { model = `hei_prop_heist_drill`, bone = 28422, pos = vec3(0.0, 0.0, 0.0), rot = vec3(0.0, 0.0, 0.0) }
        }) then
            UseParticleFxAssetNextCall('scr_heist_fleeca')
            local sparks = StartParticleFxLoopedAtCoord('scr_drill_sparks', coords.x, coords.y, coords.z + 1.0, 0.0, 0.0, 0.0, 1.0, false, false, false, false)
            
            Wait(2000)
            StopParticleFxLooped(sparks, false)
            TriggerServerEvent('zh-oasis:server:lootATM', NetworkGetNetworkIdFromEntity(entity))

            -- Mission Progress Check
            local active = exports.qbx_core:GetPlayerData().metadata['zh_active_mission']
            if active and active.id == 'breach' then
                active.progress = active.progress + 1
                if active.progress >= 2 then
                    TriggerServerEvent('zh-oasis:server:completeMission', 'breach')
                else
                    TriggerServerEvent('qbx_core:server:SetMetaData', 'zh_active_mission', active)
                    lib.notify({ title = 'Breach Detected', description = 'Neural strength verified (' .. active.progress .. '/2).', type = 'inform' })
                end
            end
        end
    else
        lib.notify({ title = 'Drill Overheated', description = 'The bit snapped!', type = 'error' })
        PlaySoundFrontend(-1, "Drill_Pin_Break", "DLC_HEIST_FLEECA_SOUNDS", true)
    end
end
