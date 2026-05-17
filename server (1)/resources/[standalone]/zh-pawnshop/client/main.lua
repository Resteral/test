local QBCore = exports['qbx_core']
local isMenuOpen = false
local pedSpawned = false
local pedHandle = nil

-- NUI Callbacks
RegisterNUICallback('close', function(data, cb)
    isMenuOpen = false
    SetNuiFocus(false, false)
    cb('ok')
end)

RegisterNUICallback('getInventory', function(data, cb)
    -- Fetch the player's inventory from ox_inventory to let them select items to sell
    local inventory = exports.ox_inventory:GetPlayerItems()
    cb(inventory)
end)

RegisterNUICallback('getListings', function(data, cb)
    lib.callback('zh-pawnshop:server:getListings', false, function(listings)
        cb(listings)
    end)
end)

RegisterNUICallback('getMyItems', function(data, cb)
    lib.callback('zh-pawnshop:server:getMyItems', false, function(items)
        cb(items)
    end)
end)

RegisterNUICallback('listItem', function(data, cb)
    local slot = data.slot
    local price = tonumber(data.price)
    local amount = tonumber(data.amount)
    local currency = data.currency or 'money'

    if not price or price <= 0 or not amount or amount <= 0 then
        QBCore:Notify('Invalid price or amount.', 'error')
        cb({success = false})
        return
    end

    lib.callback('zh-pawnshop:server:listItem', false, function(success, msg)
        if success then
            QBCore:Notify(msg, 'success')
        else
            QBCore:Notify(msg, 'error')
        end
        cb({success = success})
    end, slot, price, amount, currency)
end)

RegisterNUICallback('buyItem', function(data, cb)
    local listingId = data.id

    lib.callback('zh-pawnshop:server:buyItem', false, function(success, msg)
        if success then
            QBCore:Notify(msg, 'success')
        else
            QBCore:Notify(msg, 'error')
        end
        cb({success = success})
    end, listingId)
end)

RegisterNUICallback('claimItem', function(data, cb)
    local listingId = data.id

    lib.callback('zh-pawnshop:server:claimItem', false, function(success, msg)
        if success then
            QBCore:Notify(msg, 'success')
        else
            QBCore:Notify(msg, 'error')
        end
        cb({success = success})
    end, listingId)
end)

RegisterNUICallback('cancelListing', function(data, cb)
    local listingId = data.id

    lib.callback('zh-pawnshop:server:cancelListing', false, function(success, msg)
        if success then
            QBCore:Notify(msg, 'success')
        else
            QBCore:Notify(msg, 'error')
        end
        cb({success = success})
    end, listingId)
end)

local function OpenPawnShop()
    if isMenuOpen then return end
    isMenuOpen = true
    SetNuiFocus(true, true)
    SendNUIMessage({
        action = 'open',
        commission = Config.CommissionRate
    })
end

-- Initialization
CreateThread(function()
    -- Create Blip
    if Config.Blip.enabled then
        local blip = AddBlipForCoord(Config.PawnShopLocation.x, Config.PawnShopLocation.y, Config.PawnShopLocation.z)
        SetBlipSprite(blip, Config.Blip.sprite)
        SetBlipDisplay(blip, 4)
        SetBlipScale(blip, Config.Blip.scale)
        SetBlipColour(blip, Config.Blip.color)
        SetBlipAsShortRange(blip, true)
        BeginTextCommandSetBlipName("STRING")
        AddTextComponentString(Config.Blip.label)
        EndTextCommandSetBlipName(blip)
    end

    -- Create Ped & Target
    lib.requestModel(Config.TargetModel)
    pedHandle = CreatePed(0, Config.TargetModel, Config.PawnShopLocation.x, Config.PawnShopLocation.y, Config.PawnShopLocation.z - 1.0, 0.0, false, false)
    FreezeEntityPosition(pedHandle, true)
    SetEntityInvincible(pedHandle, true)
    SetBlockingOfNonTemporaryEvents(pedHandle, true)
    
    exports.ox_target:addLocalEntity(pedHandle, {
        {
            name = 'pawn_shop_access',
            icon = 'fa-solid fa-gem',
            label = 'Access Pawn Shop',
            onSelect = function()
                OpenPawnShop()
            end
        }
    })

    -- Add target to standard convenience store / liquor store clerks
    exports.ox_target:addModel('mp_m_shopkeep_01', {
        {
            name = 'pawn_shop_access_clerk',
            icon = 'fa-solid fa-gem',
            label = 'Access Consignment Vault',
            onSelect = function()
                OpenPawnShop()
            end
        }
    })
end)

AddEventHandler('onResourceStop', function(resourceName)
    if resourceName == GetCurrentResourceName() then
        if pedHandle and DoesEntityExist(pedHandle) then
            DeleteEntity(pedHandle)
        end
    end
end)
