local cam = nil
local previewBase = nil
local previewCharm = nil
local isEditing = false

RegisterCommand('editchain', function()
    if isEditing then return end
    StartEditing()
end)

function StartEditing()
    isEditing = true
    SetNuiFocus(true, true)
    SendNUIMessage({ action = 'open' })

    -- Camera setup
    local playerPed = PlayerPedId()
    cam = CreateCam("DEFAULT_SCRIPTED_CAMERA", true)
    local headCoords = GetPedBoneCoords(playerPed, 31086, 0.0, 0.0, 0.0)
    SetCamCoord(cam, headCoords.x + 0.5, headCoords.y + 0.5, headCoords.z + 0.2)
    PointCamAtCoord(cam, headCoords.x, headCoords.y, headCoords.z)
    SetCamActive(cam, true)
    RenderScriptCams(true, true, 500, true, true)
    
    -- Animation
    TaskStartScenarioInPlace(playerPed, "WORLD_HUMAN_STAND_MOBILE", 0, true)
end

RegisterNUICallback('updatePreview', function(data)
    local playerPed = PlayerPedId()
    
    -- Cleanup old
    if previewBase then DeleteEntity(previewBase) end
    if previewCharm then DeleteEntity(previewCharm) end

    -- Load Models
    lib.requestModel(data.base)
    lib.requestModel(data.charm)

    -- Spawn Base
    previewBase = CreateObject(GetHashKey(data.base), 0, 0, 0, true, true, true)
    AttachEntityToEntity(previewBase, playerPed, GetPedBoneIndex(playerPed, 10706), 0.1, 0.0, -0.05, 0.0, 0.0, 0.0, true, true, false, true, 1, true)

    -- Spawn Charm
    previewCharm = CreateObject(GetHashKey(data.charm), 0, 0, 0, true, true, true)
    AttachEntityToEntity(previewCharm, playerPed, GetPedBoneIndex(playerPed, 10706), data.off.x, data.off.y, data.off.z, data.rot.x, data.rot.y, data.rot.z, true, true, false, true, 1, true)
end)

RegisterNUICallback('saveDesign', function(data)
    TriggerServerEvent('zh-chain-editor:server:mintChain', data)
    StopEditing()
end)

RegisterNUICallback('close', function()
    StopEditing()
end)

function StopEditing()
    isEditing = false
    SetNuiFocus(false, false)
    RenderScriptCams(false, true, 500, true, true)
    DestroyCam(cam, false)
    ClearPedTasks(PlayerPedId())
    -- Keep the preview or delete? 
    -- Usually we delete and wait for the inventory to apply it
end

local activeBase = nil
local activeCharm = nil

RegisterNetEvent('zh-chain-editor:client:toggleChain', function(metadata)
    local playerPed = PlayerPedId()
    
    if activeBase then
        DeleteEntity(activeBase)
        DeleteEntity(activeCharm)
        activeBase = nil
        activeCharm = nil
        lib.notify({ title = 'Jewelry Removed', type = 'inform' })
    else
        lib.requestModel(metadata.base)
        lib.requestModel(metadata.charm)

        activeBase = CreateObject(GetHashKey(metadata.base), 0, 0, 0, true, true, true)
        AttachEntityToEntity(activeBase, playerPed, GetPedBoneIndex(playerPed, 10706), 0.1, 0.0, -0.05, 0.0, 0.0, 0.0, true, true, false, true, 1, true)

        activeCharm = CreateObject(GetHashKey(metadata.charm), 0, 0, 0, true, true, true)
        AttachEntityToEntity(activeCharm, playerPed, GetPedBoneIndex(playerPed, 10706), metadata.off.x, metadata.off.y, metadata.off.z, metadata.rot.x, metadata.rot.y, metadata.rot.z, true, true, false, true, 1, true)
        
        lib.notify({ title = 'Jewelry Equipped', description = 'Your custom piece is now visible.', type = 'success' })
    end
end)

AddEventHandler('onResourceStop', function(resource)
    if resource == GetCurrentResourceName() then
        if previewBase then DeleteEntity(previewBase) end
        if previewCharm then DeleteEntity(previewCharm) end
        if activeBase then DeleteEntity(activeBase) end
        if activeCharm then DeleteEntity(activeCharm) end
    end
end)
