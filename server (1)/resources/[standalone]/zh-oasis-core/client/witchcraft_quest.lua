local AltarModel = GetHashKey('prop_mp_drug_package_01')
local AltarCoords = vec4(314.5, -238.1, 53.0, 160.0) -- Alta Street (Back alley/small park)
local AltarEntity = nil

CreateThread(function()
    -- Load the prop model natively
    RequestModel(AltarModel)
    while not HasModelLoaded(AltarModel) do Wait(10) end

    -- Create the Altar Prop
    AltarEntity = CreateObject(AltarModel, AltarCoords.x, AltarCoords.y, AltarCoords.z - 1.0, false, false, false)
    SetEntityHeading(AltarEntity, AltarCoords.w)
    FreezeEntityPosition(AltarEntity, true)
    SetEntityInvincible(AltarEntity, true)
    SetModelAsNoLongerNeeded(AltarModel)

    -- Interaction: Kneel at Altar
    exports.ox_target:addLocalEntity(AltarEntity, {
        {
            name = 'kneel_altar',
            icon = 'fas fa-hands-praying',
            label = 'Kneel at the Arcane Altar',
            onSelect = function()
                StartWitchcraftQuest()
            end
        }
    })
end)

function StartWitchcraftQuest()
    local level = exports['zh-oasis-core']:GetWitchcraftLevel()
    
    -- Visual: Arcane Glow
    lib.requestNamedPtfxAsset('scr_agencyheist')
    UseParticleFxAssetNextCall('scr_agencyheist')
    StartNetworkedParticleFxNonLoopedAtCoord('scr_fbi_flare', AltarCoords.x, AltarCoords.y, AltarCoords.z, 0.0, 0.0, 0.0, 1.0, false, false, false)

    if level == 1 then
        local alert = lib.alertDialog({
            header = 'THE_ALTAR // RESONANCE_TIER_1',
            content = 'The stones hum with a low-frequency neural static. "Thy mind is a vessel, empty and cold. Seek the residue of the departed to ignite the first spark."',
            centered = true,
            cancel = true,
            labels = { confirm = 'ACCEPT_TASK', cancel = 'LEAVE' }
        })

        if alert == 'confirm' then
            lib.notify({ title = 'Path of the Grave', description = 'Exhume 3 graves to collect Ectoplasmic Residue.', type = 'inform' })
            TriggerServerEvent('zh-oasis:server:startWitchcraftTier', 1)
        end
    elseif level == 2 then
        local alert = lib.alertDialog({
            header = 'THE_ALTAR // RESONANCE_TIER_2',
            content = '"The spark flickers. Now, thou must provide a conduit of solid light. Extract a Neural Crystal from the city\'s depths to anchor thy power."',
            centered = true,
            cancel = true,
            labels = { confirm = 'ACCEPT_TASK', cancel = 'LEAVE' }
        })

        if alert == 'confirm' then
            lib.notify({ title = 'Path of the Crystal', description = 'Extract a Neural Crystal from a geological deposit.', type = 'inform' })
            TriggerServerEvent('zh-oasis:server:startWitchcraftTier', 2)
        end
    elseif level >= 3 then
        -- Arcane Alchemy: Turn rare ores into XP/Power
        ShowArcaneRefinery()
    end
end

function ShowArcaneRefinery()
    local options = {
        {
            title = 'Refine Neural Crystal',
            description = 'Consume 1x Neural Crystal to gain 2000 Witchcraft XP.',
            onSelect = function()
                TriggerServerEvent('zh-oasis:server:refineArcane', 'neural_crystal')
            end
        },
        {
            title = 'Refine Volcanic Obsidian',
            description = 'Consume 2x Obsidian Fragments to gain 1000 Witchcraft XP.',
            onSelect = function()
                TriggerServerEvent('zh-oasis:server:refineArcane', 'obsidian_fragment')
            end
        }
    }

    local hasTransmute = exports['zh-oasis-core']:HasSkill('altar_transmute')
    if hasTransmute then
        table.insert(options, {
            title = 'Transmute Old Bones',
            description = 'Transmute 10x Old Bones into 1x rare Neural Crystal.',
            icon = 'bone',
            onSelect = function()
                TriggerServerEvent('zh-oasis:server:transmuteBones')
            end
        })
    end

    lib.registerContext({
        id = 'arcane_refinery',
        title = 'ARCANE_ALCHEMICAL_REFINERY',
        options = options
    })
    lib.showContext('arcane_refinery')
end
