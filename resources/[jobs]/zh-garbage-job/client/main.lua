-- ZH Garbage Job: Scavenging Loop
local isWorking = false
local currentTruck = nil
local currentBin = nil
local bagsInTruck = 0
local jobBlip = nil
local hasBag = false

local BinModels = {
    `prop_bin_01a`, `prop_bin_05a`, `prop_bin_06a`, `prop_bin_07a`, `prop_bin_07b`, 
    `prop_bin_08a`, `prop_bin_08open`, `prop_bin_09a`, `prop_bin_10a`, `prop_bin_10b`,
    `prop_bin_11a`, `prop_bin_12a`, `prop_bin_13a`, `prop_bin_14a`, `prop_bin_beach_01d`,
    `p_bin_01_s`, `prop_dumpster_01a`, `prop_dumpster_02a`, `prop_dumpster_02b`, `prop_dumpster_4a`, `prop_dumpster_4b`
}

-- Depot Configuration
local DepotCoords = vec3(-322.25, -1545.9, 31.02)

-- Initialize Depot
CreateThread(function()
    local blip = AddBlipForCoord(DepotCoords)
    SetBlipSprite(blip, 318)
    SetBlipDisplay(blip, 4)
    SetBlipScale(blip, 0.8)
    SetBlipColour(blip, 25)
    SetBlipAsShortRange(blip, true)
    BeginTextCommandSetBlipName("STRING")
    AddTextComponentString("Garbage Depot")
    EndTextCommandSetBlipName(blip)

    exports.ox_target:addSphereZone({
        coords = DepotCoords,
        radius = 2.0,
        debug = false,
        options = {
            {
                name = 'garbage_start',
                icon = 'fa-solid fa-truck-trash',
                label = 'Start Scavenging Shift',
                onSelect = function()
                    StartGarbageJob()
                end,
                canInteract = function() return not isWorking end
            },
            {
                name = 'garbage_stop',
                icon = 'fa-solid fa-hand-holding-dollar',
                label = 'Finish Shift & Collect Payout',
                onSelect = function()
                    StopGarbageJob()
                end,
                canInteract = function() return isWorking end
            }
        }
    })
end)

function StartGarbageJob()
    isWorking = true
    bagsInTruck = 0
    lib.notify({title = 'Shift Started', description = 'Pick up a truck and find some bins to scavenge.', type = 'success'})
    
    -- Spawn Truck
    lib.callback('zh-garbage:server:spawnTruck', false, function(netId)
        if netId then
            currentTruck = NetToVeh(netId)
            SetVehicleNumberPlateText(currentTruck, "SCVNGER")
            exports.qbx_core:Notify("Truck ready. Scavenge bins for city resources.", "inform")
        end
    end)

    -- Register Target for Bins
    exports.ox_target:addModel(BinModels, {
        {
            name = 'scavenge_bin',
            icon = 'fa-solid fa-hands',
            label = 'Scavenge for Parts',
            onSelect = function(data)
                ScavengeBin(data.entity)
            end,
            canInteract = function() return isWorking and not hasBag end
        }
    })
end

function ScavengeBin(bin)
    if hasBag then return end
    
    local anim = { dict = 'anim@amb@business@weed@weed_inspecting_lo_med_hi@', clip = 'weed_stand_check_low_dump_v2_inspector' }
    
    if lib.progressBar({
        duration = 5000,
        label = 'Searching for scrap...',
        useWhileDead = false,
        canCancel = true,
        anim = anim,
        disable = { move = true, car = true }
    }) then
        hasBag = true
        -- Attach trash bag prop
        local bagModel = `prop_cs_street_binbag_01`
        lib.requestModel(bagModel)
        local pos = GetEntityCoords(cache.ped)
        bagProp = CreateObject(bagModel, pos.x, pos.y, pos.z, true, true, true)
        AttachEntityToEntity(bagProp, cache.ped, GetPedBoneIndex(cache.ped, 57005), 0.12, 0.0, 0.0, 25.0, 270.0, 180.0, true, true, false, true, 1, true)
        
        lib.notify({title = 'Resource Found', description = 'Throw the bag into the back of your truck.', type = 'inform'})
        
        -- Add target to truck to deposit
        exports.ox_target:addLocalEntity(currentTruck, {
            {
                name = 'deposit_trash',
                icon = 'fa-solid fa-arrow-up-from-bracket',
                label = 'Deposit Scavenged Parts',
                onSelect = function()
                    DepositTrash()
                end,
                canInteract = function() return hasBag end
            }
        })
    end
end

function DepositTrash()
    if not hasBag then return end
    
    TaskPlayAnim(cache.ped, "dog_ig_2", "tag_can_dog_01", 8.0, 8.0, -1, 48, 0, false, false, false)
    Wait(1000)
    DeleteEntity(bagProp)
    hasBag = false
    bagsInTruck = bagsInTruck + 1
    
    -- Grant rewards immediately for "parts" or wait until end?
    -- User said "u get scrap and items parts", so I'll give some per bag + bonus at end.
    TriggerServerEvent('zh-garbage:server:rewardBag')
    
    lib.notify({title = 'Bag Deposited', description = 'Truck Capacity: ' .. bagsInTruck .. ' bags.', type = 'success'})
end

function StopGarbageJob()
    if bagsInTruck == 0 then
        lib.notify({title = 'Empty Shift', description = 'You didn\'t collect anything!', type = 'error'})
    else
        TriggerServerEvent('zh-garbage:server:collectPayout', bagsInTruck)
    end
    
    isWorking = false
    if currentTruck then
        DeleteVehicle(currentTruck)
        currentTruck = nil
    end
    bagsInTruck = 0
    exports.ox_target:removeModel(BinModels, 'scavenge_bin')
end
