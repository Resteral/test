local isMenuOpen = false
local activeDuis = {}

RegisterCommand('customgraphics', function()
    local ped = PlayerPedId()
    if IsPedInAnyVehicle(ped, false) then
        SetNuiFocus(true, true)
        SendNUIMessage({
            action = 'open'
        })
        isMenuOpen = true
    else
        TriggerEvent('chat:addMessage', {
            color = {255, 0, 0},
            multiline = true,
            args = {"System", "You must be in a vehicle to apply graphics."}
        })
    end
end, false)

RegisterNUICallback('close', function(data, cb)
    SetNuiFocus(false, false)
    isMenuOpen = false
    cb('ok')
end)

RegisterNUICallback('applyGraphic', function(data, cb)
    local ped = PlayerPedId()
    local veh = GetVehiclePedIsIn(ped, false)
    
    if veh ~= 0 then
        local url = data.url
        local originalTextureName = data.textureName
        print("[Custom Graphics] Attempting to apply graphic: " .. url .. " to texture: " .. originalTextureName)
        
        if NetworkGetEntityIsNetworked(veh) then
            local netId = NetworkGetNetworkIdFromEntity(veh)
            if netId ~= 0 then
                print("[Custom Graphics] Broadcasting to server for vehicle netId: " .. tostring(netId))
                TriggerServerEvent('zh-custom-graphics:server:applyGraphic', netId, url, originalTextureName)
            else
                print("[Custom Graphics] Vehicle is networked but netId is 0, applying locally.")
                ApplyCustomGraphicToVehicle(veh, url, originalTextureName)
            end
        else
            print("[Custom Graphics] Vehicle is not networked, applying locally.")
            ApplyCustomGraphicToVehicle(veh, url, originalTextureName)
        end
    else
        print("[Custom Graphics] Error: Not in a vehicle.")
    end
    cb('ok')
end)

-- Event received from server to apply graphic to a specific vehicle for all clients
RegisterNetEvent('zh-custom-graphics:client:applyGraphic')
AddEventHandler('zh-custom-graphics:client:applyGraphic', function(netId, url, targetTexture)
    if NetworkDoesEntityExistWithNetworkId(netId) then
        local veh = NetToVeh(netId)
        if veh ~= 0 then
            ApplyCustomGraphicToVehicle(veh, url, targetTexture)
        end
    end
end)

function ApplyCustomGraphicToVehicle(veh, url, targetTexture)
    Citizen.CreateThread(function()
        local plate = GetVehicleNumberPlateText(veh)
        if not plate then plate = "default" end
        -- Remove spaces from plate to ensure clean texture names
        plate = string.gsub(plate, "%s+", "")
        
        local uniqueId = tostring(GetGameTimer())
        -- We create a unique name for the DUI and TXD using GameTimer to avoid conflicts if they apply multiple times
        -- CRITICAL: FiveM texture dictionaries and names must often be strictly lowercase!
        local txdName = string.lower("custom_livery_" .. plate .. "_" .. uniqueId)
        local txnName = string.lower("livery_tex_" .. plate .. "_" .. uniqueId)
        targetTexture = string.lower(targetTexture)
        
        print("[Custom Graphics] Applying to plate: " .. plate .. " TXD: " .. txdName .. " TXN: " .. txnName)
        
        -- Cleanup old DUI if replacing
        if activeDuis[plate] then
            print("[Custom Graphics] Cleaning up old DUI for this vehicle")
            DestroyDui(activeDuis[plate].dui)
            -- We don't destroy the TXD here because there's no native to destroy TXD, it gets garbage collected or stays in memory.
            -- This is why we use a unique GameTimer suffix.
            activeDuis[plate] = nil
        end
        
        -- Create the Runtime TXD
        local txd = CreateRuntimeTxd(txdName)
        print("[Custom Graphics] TXD Handle: " .. tostring(txd))
        
        -- Create the DUI (1024x1024 for reasonable resolution without lag)
        print("[Custom Graphics] Creating DUI from URL...")
        local duiObj = CreateDui(url, 1024, 1024)
        local duiObjHandle = GetDuiHandle(duiObj)
        print("[Custom Graphics] DUI Handle: " .. tostring(duiObjHandle))
        
        -- Wait a bit for the DUI to load the webpage/image
        Wait(1500) -- Increased wait time slightly
        
        -- Create the Runtime Texture from the DUI
        print("[Custom Graphics] Creating Runtime Texture...")
        local tx = CreateRuntimeTextureFromDuiHandle(txd, txnName, duiObjHandle)
        print("[Custom Graphics] TX Handle: " .. tostring(tx))
        
        -- Force the vehicle to render a livery layer
        SetVehicleModKit(veh, 0)
        local modCount = GetNumVehicleMods(veh, 48)
        if modCount > 0 then
            print("[Custom Graphics] Vehicle uses ModType 48 for liveries. Setting to index 0.")
            SetVehicleMod(veh, 48, 0, false)
        else
            print("[Custom Graphics] Vehicle uses native liveries. Setting to index 0.")
            SetVehicleLivery(veh, 0) 
        end
        
        -- Apply it to the vehicle
        print("[Custom Graphics] Replacing texture on vehicle: " .. targetTexture)
        AddReplaceTexture(veh, targetTexture, txdName, txnName)
        
        -- Store the DUI so we can manage it later
        activeDuis[plate] = {
            dui = duiObj,
            txd = txdName,
            txn = txnName,
            originalTexture = targetTexture
        }
        print("[Custom Graphics] ApplyCustomGraphicToVehicle finished successfully!")
    end)
end
