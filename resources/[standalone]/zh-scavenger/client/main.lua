-- ZH Scavenger: Gathering Logic
local dumpsterModels = { `prop_dumpster_01a`, `prop_dumpster_02a`, `prop_dumpster_02b`, `prop_dumpster_4a`, `prop_dumpster_4b` }

-- Dumpster Recycling
exports.ox_target:addModel(dumpsterModels, {
    {
        label = "Search for Recyclables",
        icon = "fas fa-recycle",
        onSelect = function(data)
            ScavengeDumpster(data.entity)
        end
    }
})

function ScavengeDumpster(entity)
    if lib.progressBar({
        duration = 5000,
        label = 'Rummaging through bin...',
        useWhileDead = false,
        canCancel = true,
        anim = { dict = 'amb@prop_human_bum_bin@base', clip = 'base' }
    }) then
        TriggerServerEvent('zh-scavenger:server:scavengeReward', 'dumpster')
    end
end

-- Metal Detecting
exports.qbx_core:CreateUseableItem('metal_detector', function()
    local ped = PlayerPedId()
    if IsPedInAnyVehicle(ped) then return end
    
    exports.qbx_core:Notify("Signal scanning initiated. Move across terrain...", "inform")
    StartMetalDetecting()
end)

function StartMetalDetecting()
    local ped = PlayerPedId()
    TaskStartScenarioInPlace(ped, "WORLD_HUMAN_GARDENER_LEAF_BLOWER", 0, true)
    
    SetTimeout(10000, function()
        ClearPedTasks(ped)
        -- Random success based on terrain or just RNG
        TriggerServerEvent('zh-scavenger:server:scavengeReward', 'metal_detector')
    end)
end
