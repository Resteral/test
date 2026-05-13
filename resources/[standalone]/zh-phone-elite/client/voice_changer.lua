-- ZH Phone Elite: Voice Changer for Calls
local activePreset = 'none'
local hasVoiceChanger = false

local PRESETS = {
    none        = { label = 'Normal',       desc = 'No voice modification.' },
    robot       = { label = 'ROBOT',        desc = 'Heavy metallic distortion. Unrecognizable.' },
    deep        = { label = 'DEEP_FREQ',    desc = 'Pitch shifted down. Sinister and commanding.' },
    chipmunk    = { label = 'CHIPMUNK',     desc = 'Pitch shifted up. Erratic and unpredictable.' },
    whisper     = { label = 'GHOST',        desc = 'Breathy, low-volume rasp.' },
    distorted   = { label = 'CORRUPTED',    desc = 'Heavy clipping distortion. Untraceable.' },
    alien       = { label = 'ALIEN_FREQ',   desc = 'Ring modulation. Otherworldly.' },
}

-- When item is used, open preset selector
exports.qbx_core:CreateUseableItem('voice_changer', function()
    hasVoiceChanger = true
    OpenVoiceChangerMenu()
end)

function OpenVoiceChangerMenu()
    local options = {
        {
            title = 'STATUS: ' .. (activePreset == 'none' and 'NORMAL' or PRESETS[activePreset].label),
            description = 'Current voice modification applied to all calls.',
            disabled = true
        }
    }

    for id, preset in pairs(PRESETS) do
        local isActive = id == activePreset
        table.insert(options, {
            title = (isActive and '▶ ' or '') .. preset.label,
            description = preset.desc,
            icon = isActive and 'check-circle' or 'microphone',
            onSelect = function()
                activePreset = id
                ApplyVoicePreset(id)
            end
        })
    end

    lib.registerContext({
        id = 'voice_changer_menu',
        title = 'VOICE_MODULATOR // SELECT_PRESET',
        options = options
    })
    lib.showContext('voice_changer_menu')
end

function ApplyVoicePreset(presetId)
    -- Push preset to NUI audio processor
    SendNUIMessage({
        action = 'setVoicePreset',
        preset = presetId
    })

    if presetId == 'none' then
        exports.qbx_core:Notify("Voice modulation disabled. Transmitting natural signal.", "inform")
    else
        exports.qbx_core:Notify("Voice preset active: " .. PRESETS[presetId].label, "success")
    end

    -- Store in state so it persists through calls
    LocalPlayer.state:set('voicePreset', presetId, false)
end

-- Re-apply preset when a call begins
RegisterNetEvent('zh-phone:client:callStarted', function()
    if activePreset ~= 'none' then
        ApplyVoicePreset(activePreset)
    end
end)

-- Reset on call end (optional: comment out to persist)
RegisterNetEvent('zh-phone:client:callEnded', function()
    SendNUIMessage({ action = 'setVoicePreset', preset = 'none' })
end)
