-- ZH Pop-Up Shops: Client Logic
local myStall = nil

exports('trade_stall', function(data, slot)
    if myStall then 
        return lib.notify({title = 'Operation Error', description = 'You already have an active stall deployed.', type = 'error'})
    end

    local ped = PlayerPedId()
    local coords = GetOffsetFromEntityInWorldCoords(ped, 0.0, 1.5, 0.0)
    
    if lib.progressBar({
        duration = 5000,
        label = 'Deploying Trade Stall...',
        useWhileDead = false,
        canCancel = true,
        disable = { move = true },
        anim = { dict = 'anim@amb@clubhouse@tutorial@bkr_tut_ig3@', clip = 'machinic_loop_mechandplayer' }
    }) then
        local prop = CreateObject(`prop_table_03`, coords.x, coords.y, coords.z - 1.0, true, true, false)
        SetEntityHeading(prop, GetEntityHeading(ped))
        PlaceObjectOnGroundProperly(prop)
        FreezeEntityPosition(prop, true)
        
        myStall = prop
        local netId = NetworkGetNetworkIdFromEntity(prop)
        TriggerServerEvent('zh-popup-shops:server:createShop', netId)
    end
end)

exports.ox_target:addModel(`prop_table_03`, {
    {
        name = 'shop_manage',
        icon = 'fas fa-cog',
        label = 'Manage Stall',
        canInteract = function(entity)
            return entity == myStall
        end,
        onSelect = function(data)
            OpenManagementMenu()
        end
    },
    {
        name = 'shop_buy',
        icon = 'fas fa-cart-shopping',
        label = 'Browse Merchandise',
        canInteract = function(entity)
            return entity ~= myStall
        end,
        onSelect = function(data)
            OpenCustomerMenu(data.entity)
        end
    },
    {
        name = 'shop_pack',
        icon = 'fas fa-box-archive',
        label = 'Pack Up Stall',
        canInteract = function(entity)
            return entity == myStall
        end,
        onSelect = function(data)
            DeleteObject(myStall)
            myStall = nil
            lib.notify({title = 'Stall Packed', description = 'Your merchandise has been secured.', type = 'inform'})
        end
    }
})

function OpenManagementMenu()
    local player = exports.qbx_core:GetPlayerData()
    local shopId = 'popup_shop_' .. player.citizenid

    lib.registerContext({
        id = 'shop_manage_menu',
        title = 'STALL_OPERATIONS',
        options = {
            {
                title = 'Stock Merchandise',
                description = 'Open the inventory to add/remove items.',
                icon = 'fas fa-boxes-stacked',
                onSelect = function()
                    exports.ox_inventory:openInventory('stash', shopId)
                end
            },
            {
                title = 'Set Pricing',
                description = 'Configure prices for your current stock.',
                icon = 'fas fa-tag',
                onSelect = function()
                    SetPricesMenu(shopId)
                end
            }
        }
    })
    lib.showContext('shop_manage_menu')
end

function SetPricesMenu(shopId)
    local items = exports.ox_inventory:GetSlotWithItem(shopId) -- This is a hack, in real ox we'd use GetInventory
    -- For now, let's just ask for item name
    local input = lib.inputDialog('Price Calibration', {
        { type = 'input', label = 'Item Name (Technical)', required = true },
        { type = 'number', label = 'Sale Price ($)', required = true, min = 1 }
    })
    if input then
        TriggerServerEvent('zh-popup-shops:server:updatePrice', shopId, input[1], input[2])
    end
end

function OpenCustomerMenu(entity)
    local netId = NetworkGetNetworkIdFromEntity(entity)
    -- In a real system we'd look up the shopId by netId on server
    -- For demonstration, let's assume one shop per player and we use a callback
    local shopId = 'popup_shop_' .. 'STUB' -- Needs proper netId mapping
    
    -- For now, let's just open the stash as a preview
    lib.notify({title = 'Browsing Stall', description = 'Select an item to view price.', type = 'inform'})
    -- A real implementation would show a menu with prices
end
