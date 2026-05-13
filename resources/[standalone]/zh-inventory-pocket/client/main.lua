local isOpen = false

local function openInventory()
    if isOpen then return end
    
    local inventory = exports.ox_inventory:GetPlayerInventory()
    local playerData = exports.qbx_core:GetPlayerData()
    local maxSlots = Player(cache.serverId).state.maxSlots or 5
    local weight = exports.ox_inventory:GetPlayerWeight()
    local maxWeight = exports.ox_inventory:GetPlayerMaxWeight()

    SendNUIMessage({
        action = "openInventory",
        items = inventory,
        maxSlots = maxSlots,
        weight = weight,
        maxWeight = maxWeight
    })
    
    SetNuiFocus(true, true)
    isOpen = true
end

local function closeInventory()
    SendNUIMessage({ action = "close" })
    SetNuiFocus(false, false)
    isOpen = false
end

-- Keybind for TAB
lib.addKeybind({
    name = 'open_pocket_inventory',
    description = 'Open Oasis Pocket Inventory',
    defaultKey = 'TAB',
    onPressed = function()
        openInventory()
    end
})

-- NUI Callbacks
RegisterNUICallback('close', function(_, cb)
    closeInventory()
    cb('ok')
end)

RegisterNUICallback('useItem', function(data, cb)
    TriggerServerEvent('zh-inventory-pocket:server:useItem', data.slot)
    cb('ok')
end)

RegisterNUICallback('dropItem', function(data, cb)
    TriggerServerEvent('zh-inventory-pocket:server:dropItem', data.slot)
    cb('ok')
end)

-- Disable default ox_inventory key handling
CreateThread(function()
    while true do
        Wait(0)
        if isOpen then
            DisableControlAction(0, 37, true) -- TAB
            DisableControlAction(0, 192, true) -- ~
            DisableControlAction(0, 24, true) -- Attack
            DisableControlAction(0, 25, true) -- Aim
        end
    end
end)
