-- Neural Data Breach Interaction
exports.ox_target:addGlobalPlayer({
    {
        name = 'usb_breach',
        icon = 'fas fa-usb-drive',
        label = 'Insert Hacking USB',
        items = {'usb_adapter', 'hacking_usb'},
        canInteract = function(entity)
            return not IsPedInAnyVehicle(entity, true)
        end,
        onSelect = function(data)
            local targetId = GetPlayerServerId(NetworkGetPlayerIndexFromPed(data.entity))
            InitiateUSBBreach(targetId)
        end
    }
})

function InitiateUSBBreach(targetId)
    local ped = PlayerPedId()
    
    -- Stealth Hacking Animation
    lib.requestAnimDict('mp_arresting')
    TaskPlayAnim(ped, 'mp_arresting', 'a_uncuff', 8.0, -8.0, 5000, 49, 0, false, false, false)
    
    exports.qbx_core:Notify("Injecting Cryptographic Payloads...", "inform")

    -- Multi-Tier Security Bypass (Puzzle)
    local success = nil
    local p = promise.new()
    exports['usb-hacking']:StartHackMinigame('number_sequence', 3, function(res)
        p:resolve(res)
    end)
    success = Citizen.Await(p)

    if success then
        if lib.progressBar({
            duration = 5000,
            label = 'Exfiltrating Data Manifest...',
            useWhileDead = false,
            canCancel = true,
            disable = { move = true, combat = true }
        }) then
            TriggerServerEvent('zh-oasis:server:exfiltrateData', targetId)
        end
    else
        exports.qbx_core:Notify("Encryption Lock-out: Breach Aborted.", "error")
        -- Alert the victim of the failed attempt
        TriggerServerEvent('zh-oasis:server:failedBreachAlert', targetId)
    end
end
