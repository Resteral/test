-- ============================================
-- BACKPACK SYSTEM - Client
-- Prop attachment, open/close backpack UI
-- ============================================
local equippedBackpack = nil    -- { itemName, backpackId, propHandle, propInfo }
local backpackOpen = false
local currentBackpackId = nil

-- ============================================
-- EQUIP BACKPACK (attach prop to player)
-- ============================================
RegisterNetEvent('inventory:client:equipBackpack', function(itemName, backpackId, propInfo)
    -- Remove old prop if any
    RemoveBackpackProp()

    local ped = PlayerPedId()
    local model = GetHashKey(propInfo.propModel)

    RequestModel(model)
    local timeout = 0
    while not HasModelLoaded(model) and timeout < 50 do
        Wait(100)
        timeout = timeout + 1
    end

    if not HasModelLoaded(model) then
        print("[Backpack] Failed to load model: " .. propInfo.propModel)
        return
    end

    local boneIndex = GetPedBoneIndex(ped, GetHashKey(propInfo.propBone))
    local off = propInfo.propOffset or { x = 0.0, y = -0.08, z = 0.0 }
    local rot = propInfo.propRotation or { x = 0.0, y = 90.0, z = 180.0 }

    local prop = CreateObject(model, 0.0, 0.0, 0.0, true, true, false)
    AttachEntityToEntity(prop, ped, boneIndex,
        off.x, off.y, off.z,
        rot.x, rot.y, rot.z,
        true, true, false, true, 1, true)

    SetModelAsNoLongerNeeded(model)

    equippedBackpack = {
        itemName = itemName,
        backpackId = backpackId,
        propHandle = prop,
        propInfo = propInfo,
    }

    -- Notification
    SetNotificationTextEntry("STRING")
    AddTextComponentSubstringPlayerName("~g~Backpack equipped")
    DrawNotification(false, false)
end)

-- ============================================
-- UNEQUIP BACKPACK
-- ============================================
RegisterNetEvent('inventory:client:unequipBackpack', function()
    RemoveBackpackProp()
    equippedBackpack = nil

    SetNotificationTextEntry("STRING")
    AddTextComponentSubstringPlayerName("~w~Backpack removed")
    DrawNotification(false, false)
end)

function RemoveBackpackProp()
    if equippedBackpack and equippedBackpack.propHandle then
        if DoesEntityExist(equippedBackpack.propHandle) then
            DetachEntity(equippedBackpack.propHandle, true, false)
            DeleteEntity(equippedBackpack.propHandle)
        end
    end
end

-- Re-attach prop when player model changes (respawn, ped swap)
CreateThread(function()
    local lastPed = 0
    while true do
        Wait(2000)
        local ped = PlayerPedId()
        if equippedBackpack and ped ~= lastPed and lastPed ~= 0 then
            -- Ped changed, reattach
            RemoveBackpackProp()
            local info = equippedBackpack.propInfo
            TriggerEvent('inventory:client:equipBackpack_internal', equippedBackpack.itemName, equippedBackpack.backpackId, info)
        end
        lastPed = ped
    end
end)

-- Internal event for re-attach
RegisterNetEvent('inventory:client:equipBackpack_internal', function(itemName, backpackId, propInfo)
    local ped = PlayerPedId()
    local model = GetHashKey(propInfo.propModel)

    RequestModel(model)
    local timeout = 0
    while not HasModelLoaded(model) and timeout < 50 do
        Wait(100)
        timeout = timeout + 1
    end
    if not HasModelLoaded(model) then return end

    local boneIndex = GetPedBoneIndex(ped, GetHashKey(propInfo.propBone))
    local off = propInfo.propOffset or { x = 0.0, y = -0.08, z = 0.0 }
    local rot = propInfo.propRotation or { x = 0.0, y = 90.0, z = 180.0 }

    local prop = CreateObject(model, 0.0, 0.0, 0.0, true, true, false)
    AttachEntityToEntity(prop, ped, boneIndex,
        off.x, off.y, off.z,
        rot.x, rot.y, rot.z,
        true, true, false, true, 1, true)

    SetModelAsNoLongerNeeded(model)

    equippedBackpack.propHandle = prop
end)

-- ============================================
-- OPEN BACKPACK NUI
-- ============================================
RegisterNetEvent('inventory:client:openBackpack', function(bpData)
    backpackOpen = true
    currentBackpackId = bpData.backpackId

    SendNUIMessage({
        action = 'openBackpack',
        data = bpData,
    })
end)

-- Close backpack
RegisterNUICallback('closeBackpack', function(data, cb)
    backpackOpen = false
    currentBackpackId = nil
    SendNUIMessage({ action = 'closeBackpack' })
    cb('ok')
end)

-- Refresh backpack data
RegisterNetEvent('inventory:client:refreshBackpack', function(bpData)
    if backpackOpen then
        SendNUIMessage({
            action = 'refreshBackpack',
            data = bpData,
        })
    end
end)

-- ============================================
-- NUI CALLBACKS FOR BACKPACK OPERATIONS
-- ============================================

-- Open backpack from inventory slot
RegisterNUICallback('openBackpack', function(data, cb)
    TriggerServerEvent('inventory:server:openBackpack', data.slot)
    cb('ok')
end)

-- Equip backpack from inventory slot
RegisterNUICallback('equipBackpack', function(data, cb)
    TriggerServerEvent('inventory:server:equipBackpack', data.slot)
    cb('ok')
end)

-- Unequip backpack
RegisterNUICallback('unequipBackpack', function(data, cb)
    TriggerServerEvent('inventory:server:unequipBackpack')
    cb('ok')
end)

-- Move item from main inventory to backpack
RegisterNUICallback('moveToBackpack', function(data, cb)
    TriggerServerEvent('inventory:server:moveToBackpack', data.invSlot, data.bpSlot, data.backpackId)
    cb('ok')
end)

-- Move item from backpack to main inventory
RegisterNUICallback('moveFromBackpack', function(data, cb)
    TriggerServerEvent('inventory:server:moveFromBackpack', data.bpSlot, data.invSlot, data.backpackId)
    cb('ok')
end)

-- Move within backpack
RegisterNUICallback('moveBPSlot', function(data, cb)
    TriggerServerEvent('inventory:server:moveBPSlot', data.from, data.to, data.backpackId)
    cb('ok')
end)

-- ============================================
-- EXPORTS
-- ============================================
exports('GetEquippedBackpack', function()
    return equippedBackpack
end)

exports('IsBackpackOpen', function()
    return backpackOpen
end)

-- Clean up on resource stop
AddEventHandler('onResourceStop', function(resourceName)
    if GetCurrentResourceName() ~= resourceName then return end
    RemoveBackpackProp()
end)
