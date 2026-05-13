-- ZH Syndicate: Advanced Logic & Blip Management
local policeBlips = {}

-- Ghost Mode: Suppression Loop
CreateThread(function()
    while true do
        Wait(1000)
        local players = GetActivePlayers()
        for _, player in ipairs(players) do
            local serverId = GetPlayerServerId(player)
            local isGhosted = Player(serverId).state.isGhosted
            
            local ped = GetPlayerPed(player)
            local blip = GetBlipFromEntity(ped)
            
            if isGhosted then
                if DoesBlipExist(blip) then
                    SetBlipAlpha(blip, 0)
                    SetBlipDisplay(blip, 0)
                end
            else
                if DoesBlipExist(blip) then
                    SetBlipAlpha(blip, 255)
                    SetBlipDisplay(blip, 4)
                end
            end
        end
    end
end)

-- Police Scanner: Blip Sync
RegisterNetEvent('zh-menus:client:syncPoliceBlips', function(policeData)
    -- Clear old blips
    for _, blip in ipairs(policeBlips) do
        if DoesBlipExist(blip) then RemoveBlip(blip) end
    end
    policeBlips = {}

    -- Create new blips
    for _, data in ipairs(policeData) do
        local blip = AddBlipForCoord(data.coords.x, data.coords.y, data.coords.z)
        SetBlipSprite(blip, 60)
        SetBlipColour(blip, 3)
        SetBlipScale(blip, 0.8)
        SetBlipAsShortRange(blip, true)
        
        BeginTextCommandSetBlipName("STRING")
        AddTextComponentString("POLICE_UNIT")
        EndTextCommandSetBlipName(blip)
        
        table.insert(policeBlips, blip)
    end

    -- Auto-clear after 5 minutes
    SetTimeout(300000, function()
        for _, blip in ipairs(policeBlips) do
            if DoesBlipExist(blip) then RemoveBlip(blip) end
        end
        policeBlips = {}
        lib.notify({title = 'Scanner Lost', description = 'Police frequency lost. Signal encrypted.', type = 'inform'})
    end)
end)

-- Airdrop Sequence
RegisterNetEvent('zh-menus:client:startAirdrop', function(targetCoords)
    local model = `miljet`
    lib.requestModel(model)

    local spawnCoords = targetCoords + vec3(1000.0, 0.0, 150.0)
    local plane = CreateVehicle(model, spawnCoords.x, spawnCoords.y, spawnCoords.z, 0.0, false, false)
    SetEntityInvincible(plane, true)
    
    -- Fly to target
    TaskVehicleDriveToCoord(GetPedInVehicleSeat(plane, -1), plane, targetCoords.x, targetCoords.y, 150.0, 100.0, 1.0, model, 786603, 10.0, true)

    -- Monitoring Loop
    CreateThread(function()
        local dropped = false
        while DoesEntityExist(plane) do
            Wait(500)
            local dist = #(GetEntityCoords(plane) - vec3(targetCoords.x, targetCoords.y, 150.0))
            if dist < 50.0 and not dropped then
                dropped = true
                DropCrate(GetEntityCoords(plane))
            end
            
            if dist > 1500.0 and dropped then
                DeleteEntity(plane)
                break
            end
        end
    end)
end)

function DropCrate(coords)
    local crateModel = `prop_mil_crate_01`
    lib.requestModel(crateModel)
    
    local crate = CreateObject(crateModel, coords.x, coords.y, coords.z, true, true, true)
    SetEntityLodDist(crate, 1000)
    ActivatePhysics(crate)
    SetDamping(crate, 2, 0.1) -- Slow fall simulation
    
    -- Add flare on ground once landed
    CreateThread(function()
        while GetEntityHeightAboveGround(crate) > 1.5 do Wait(500) end
        
        local crateCoords = GetEntityCoords(crate)
        PlaceObjectOnGroundProperly(crate)
        FreezeEntityPosition(crate, true)
        
        -- Create Smoke Flare
        UseParticleFxAssetNextCall("core")
        local fx = StartParticleFxLoopedOnEntity("exp_grd_flare", crate, 0.0, 0.0, 0.5, 0.0, 0.0, 0.0, 2.0, false, false, false)
        
        -- Add Target
        exports.ox_target:addLocalEntity(crate, {
            {
                label = "Search Supply Crate",
                icon = "fas fa-box-open",
                onSelect = function()
                    SearchAirdrop(crate)
                end
            }
        })
    end)
end

function SearchAirdrop(crate)
    if lib.progressBar({
        duration = 15000,
        label = "Prying open supply crate...",
        useWhileDead = false,
        canCancel = true,
        anim = { dict = 'anim@amb@business@weed@weed_inspecting_lo_med_hi@', clip = 'weed_stand_checkitem_lookat_hi_npc' }
    }) then
        TriggerServerEvent('zh-inventory:server:lootCache') -- Reuse existing loot logic
        DeleteEntity(crate)
    end
end
