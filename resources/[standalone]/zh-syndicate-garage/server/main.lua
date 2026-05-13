-- ZH Syndicate Garage: Server-Side Management
local vehicles = {}

-- Store Vehicle
RegisterNetEvent('zh-garage:server:storeVehicle', function(props, model)
    local src = source
    local playerVeh = GetVehiclePedIsIn(GetPlayerPed(src), false)
    
    if playerVeh ~= 0 then
        DeleteEntity(playerVeh)
        
        -- Save to local state (Using memory for now, needs DB for persistence)
        table.insert(vehicles, {
            id = #vehicles + 1,
            plate = props.plate,
            model = model,
            props = props,
            stored = true
        })
        
        exports.qbx_core:Notify(src, "Vehicle Secured in Syndicate Network.", "success")
    end
end)

-- Get Vehicles
lib.callback.register('zh-garage:server:getVehicles', function(source)
    local results = {}
    for _, v in ipairs(vehicles) do
        if v.stored then table.insert(results, v) end
    end
    return results
end)

-- Spawn Vehicle
RegisterNetEvent('zh-garage:server:spawnVehicle', function(id, spawnCoords)
    local src = source
    local vData = nil
    
    for _, v in ipairs(vehicles) do
        if v.id == id then
            vData = v
            v.stored = false
            break
        end
    end
    
    if vData then
        local veh = CreateVehicleServerSetter(vData.model, 'car', spawnCoords.x, spawnCoords.y, spawnCoords.z, spawnCoords.w)
        
        -- Wait for entity to exist before applying props
        SetTimeout(500, function()
            TriggerClientEvent('zh-garage:client:applyProps', src, veh, vData.props)
        end)
        
        exports.qbx_core:Notify(src, "Vehicle Deployed from Syndicate Fleet.", "success")
    end
end)

-- Apply Performance Mod
RegisterNetEvent('zh-garage:server:applyMod', function(netId, type, level)
    local src = source
    local veh = NetworkGetEntityFromNetworkId(netId)
    
    -- Check for materials (Assuming 5x Electronics for Tuning)
    if exports.ox_inventory:RemoveItem(src, 'electronic_parts', 5) then
        if type == 'engine' then
            SetVehicleMod(veh, 11, level, false)
        elseif type == 'turbo' then
            ToggleVehicleMod(veh, 18, true)
        end
        exports.qbx_core:Notify(src, "Performance Modification Applied.", "success")
    else
        exports.qbx_core:Notify(src, "Insufficient electronic components for this upgrade.", "error")
    end
end)

-- Scrap Vehicle Rewards
RegisterNetEvent('zh-garage:server:scrapVehicle', function()
    local src = source
    local playerVeh = GetVehiclePedIsIn(GetPlayerPed(src), false)
    
    if playerVeh ~= 0 then
        DeleteEntity(playerVeh)
        
        -- Distribute Materials
        local materials = {
            ['scrap_metal'] = math.random(8, 15),
            ['electronic_parts'] = math.random(3, 7),
            ['rubber'] = math.random(5, 10)
        }
        
        for item, count in pairs(materials) do
            exports.ox_inventory:AddItem(src, item, count)
        end
        
        exports.qbx_core:Notify(src, "Vehicle Dismantled. Salvaged " .. materials['scrap_metal'] .. "x Scrap.", "success")
    end
end)
