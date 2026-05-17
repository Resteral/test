-- Intel Dealer: The Source
local SourceModel = `g_m_m_chiboss_01`
local SourceCoords = vec4(75.5, -815.2, 31.2, 160.0) -- Pillbox Alleyway
local SourcePed = nil

CreateThread(function()
    local model = GetHashKey('g_m_m_chiboss_01')
    RequestModel(model)
    while not HasModelLoaded(model) do Wait(50) end
    SourcePed = CreatePed(4, model, SourceCoords.x, SourceCoords.y, SourceCoords.z, SourceCoords.w, false, true)
    SetModelAsNoLongerNeeded(model)
    if not SourcePed or SourcePed == 0 then return end
    SetEntityAsMissionEntity(SourcePed, true, true)
    SetBlockingOfNonTemporaryEvents(SourcePed, true)
    SetEntityInvincible(SourcePed, true)
    FreezeEntityPosition(SourcePed, true)
    
    exports.ox_target:addLocalEntity(SourcePed, {
        {
            name = 'talk_to_source',
            icon = 'fas fa-info-circle',
            label = 'Inquire about "The Hardware"',
            onSelect = function()
                OpenIntelDialogue()
            end
        }
    })
end)

function OpenIntelDialogue()
    lib.registerContext({
        id = 'intel_source_menu',
        title = 'THE_SOURCE // HARDWARE_INTEL',
        options = {
            {
                title = 'Where do I find blank USBs?',
                description = 'Information on industrial hardware procurement',
                icon = 'fas fa-warehouse',
                onSelect = function()
                    lib.alertDialog({
                        header = 'HARDWARE_INTEL: WAREHOUSE',
                        content = 'Industrial USBs are the only hardware stable enough for our payloads. You can scavenge for blank units in the crates at the La Mesa Warehouse. Look for the obsidian casings.',
                        centered = true
                    })
                end
            },
            {
                title = 'How do I download the hacks?',
                description = 'Information on software exfiltration',
                icon = 'fas fa-laptop-code',
                onSelect = function()
                    lib.alertDialog({
                        header = 'HARDWARE_INTEL: DIGITAL_DEN',
                        content = 'Take a Hacking Laptop to the terminal at Digital Den. You\'ll need to pass the signal injection check to bypass their uplink. Once inside, you can download the raw software payloads.',
                        centered = true
                    })
                end
            },
            {
                title = 'How do I program the USBs?',
                description = 'Information on flashing hardware',
                icon = 'fas fa-usb-drive',
                onSelect = function()
                    lib.alertDialog({
                        header = 'HARDWARE_INTEL: FLASHING',
                        content = 'Once you have both a blank USB and a software payload, use your Ransom Elite OS to flash the data. The holographic icon will manifest on the drive once the process is complete.',
                        centered = true
                    })
                end
            }
        }
    })
    lib.showContext('intel_source_menu')
end
