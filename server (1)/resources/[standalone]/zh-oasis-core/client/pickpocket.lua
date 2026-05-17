-- Ransom Tactical Pickpocketing Manifest
local isPickpocketing = false

exports.ox_target:addGlobalPlayer({
    {
        name = 'pickpocket_player',
        icon = 'fas fa-hand-holding-dollar',
        label = 'Exfiltrate Operative Pockets',
        canInteract = function(entity)
            return not IsPedInAnyVehicle(entity, true) and not isPickpocketing
        end,
        onSelect = function(data)
            local targetId = GetPlayerServerId(NetworkGetPlayerIndexFromPed(data.entity))
            InitiatePickpocket(targetId, true)
        end
    }
})

exports.ox_target:addGlobalPed({
    {
        name = 'pickpocket_npc',
        icon = 'fas fa-mask',
        label = 'Pickpocket Citizen',
        canInteract = function(entity)
            return not IsPedInAnyVehicle(entity, true) and not isPickpocketing and not IsPedAPlayer(entity)
        end,
        onSelect = function(data)
            InitiatePickpocket(data.entity, false)
        end
    }
})

function InitiatePickpocket(targetId, isPlayer)
    isPickpocketing = true
    local ped = PlayerPedId()
    
    -- Tactical Pickpocket Animation
    lib.requestAnimDict('mp_ped_interaction')
    TaskPlayAnim(ped, 'mp_ped_interaction', 'handshake_guy_a', 8.0, -8.0, 3000, 49, 0, false, false, false)
    
    exports.qbx_core:Notify("Carefully reaching into target's manifest...", "inform")

    -- Skill Check for Stealth
    if lib.skillCheck({'hard'}, {'w', 'a', 's', 'd'}) then
        if lib.progressBar({
            duration = 4000,
            label = 'Exfiltrating Loose Assets...',
            useWhileDead = false,
            canCancel = true,
            disable = { move = true, combat = true }
        }) then
            TriggerServerEvent('zh-oasis:server:processPickpocket', targetId, isPlayer)
        end
    else
        exports.qbx_core:Notify("Fumbled exfiltration! Target alerted.", "error")
        if isPlayer then
            TriggerServerEvent('zh-oasis:server:failedPickpocketAlert', targetId)
        end
    end
    
    isPickpocketing = false
end
