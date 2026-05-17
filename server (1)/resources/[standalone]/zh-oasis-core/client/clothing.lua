-- Clothing bridge for illenium-appearance

local qbx = exports.qbx_core

RegisterCommand('customclothes', function()
    SetNuiFocus(true, true)
    SendNUIMessage({
        action = 'openClothingMenu'
    })
end, false)

RegisterNUICallback('getClothingData', function(data, cb)
    local ped = PlayerPedId()
    local compId = data.componentId
    
    local drawable = GetPedDrawableVariation(ped, compId)
    local texture = GetPedTextureVariation(ped, compId)
    local maxDrawable = GetNumberOfPedDrawableVariations(ped, compId) - 1
    local maxTexture = GetNumberOfPedTextureVariations(ped, compId, drawable) - 1
    
    if maxDrawable < 0 then maxDrawable = 0 end
    if maxTexture < 0 then maxTexture = 0 end
    
    cb({
        drawableId = drawable,
        maxDrawable = maxDrawable,
        textureId = texture,
        maxTexture = maxTexture
    })
end)

RegisterNUICallback('getMaxTextures', function(data, cb)
    local ped = PlayerPedId()
    local compId = data.componentId
    local drawable = data.drawableId
    
    local maxTexture = GetNumberOfPedTextureVariations(ped, compId, drawable) - 1
    if maxTexture < 0 then maxTexture = 0 end
    
    cb({ maxTexture = maxTexture })
end)

RegisterNUICallback('updatePedClothing', function(data, cb)
    local ped = PlayerPedId()
    SetPedComponentVariation(ped, data.componentId, data.drawableId, data.textureId, 2)
    cb('ok')
end)

RegisterNUICallback('saveClothing', function(data, cb)
    local ped = PlayerPedId()
    SetNuiFocus(false, false)
    
    -- Bridge to illenium-appearance to save the new look
    if GetResourceState('illenium-appearance') == 'started' then
        local appearance = exports['illenium-appearance']:getPedAppearance(ped)
        TriggerServerEvent('illenium-appearance:server:saveAppearance', appearance)
        lib.notify({ title = 'Aesthetics Saved', type = 'success' })
    else
        lib.notify({ title = 'Saved', description = 'Appearance applied locally.', type = 'success' })
    end
    cb('ok')
end)

RegisterNUICallback('cancelClothing', function(data, cb)
    SetNuiFocus(false, false)
    -- If using illenium, reload the saved appearance
    if GetResourceState('illenium-appearance') == 'started' then
        exports['illenium-appearance']:reloadSkin()
    end
    cb('ok')
end)
