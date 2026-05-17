local qbx = exports.qbx_core

local GunStores = {
    { coords = vec4(12.0, -1104.0, 28.8, 340.0), id = "ammu_downtown" },
    { coords = vec4(812.0, -2160.0, 28.6, 0.0), id = "ammu_south" },
    { coords = vec4(-662.0, -935.0, 20.8, 180.0), id = "ammu_rockford" },
    { coords = vec4(-330.0, 6084.0, 30.4, 220.0), id = "ammu_paleto" },
    { coords = vec4(1693.0, 3760.0, 33.7, 225.0), id = "ammu_sandy" }
}

local GunStorePeds = {}

CreateThread(function()
    local model = GetHashKey('s_m_y_ammucity_01')
    RequestModel(model)
    while not HasModelLoaded(model) do Wait(50) end

    for _, store in ipairs(GunStores) do
        local ped = CreatePed(4, model, store.coords.x, store.coords.y, store.coords.z, store.coords.w, false, true)
        SetEntityAsMissionEntity(ped, true, true)
        SetBlockingOfNonTemporaryEvents(ped, true)
        SetEntityInvincible(ped, true)
        FreezeEntityPosition(ped, true)
        
        exports.ox_target:addLocalEntity(ped, {
            {
                name = 'open_gunshop',
                icon = 'fas fa-gun',
                label = 'Purchase Armaments',
                onSelect = function()
                    OpenGunShop(store.id)
                end
            },
            {
                name = 'manage_gunshop',
                icon = 'fas fa-user-tie',
                label = 'Manage Inventory (Owner)',
                onSelect = function()
                    OpenGunShopManagement(store.id)
                end,
                canInteract = function()
                    local player = qbx:GetPlayerData()
                    return player.metadata['zh_business_owner'] == store.id
                end
            }
        })
        table.insert(GunStorePeds, ped)
    end
end)

function OpenGunShop(storeId)
    lib.callback('zh-oasis:server:getGunShopStock', false, function(items)
        local options = {}
        for _, item in ipairs(items) do
            table.insert(options, {
                title = item.label,
                description = "Price: $" .. item.price .. " | Stock: " .. item.count,
                icon = 'fas fa-shield-halved',
                onSelect = function()
                    TriggerServerEvent('zh-oasis:server:buyGunShopItem', storeId, item.name)
                end
            })
        end
        
        lib.registerContext({
            id = 'gunshop_menu',
            title = 'AMMUNATION // DISPENSARY',
            options = options
        })
        lib.showContext('gunshop_menu')
    end, storeId)
end

function OpenGunShopManagement(storeId)
    lib.callback('zh-oasis:server:getGunShopStock', false, function(items)
        local options = {
            {
                title = 'Set Asset Price',
                description = 'Adjust the retail value of items in this sector.',
                icon = 'fas fa-tags',
                onSelect = function()
                    UpdatePriceMenu(storeId, items)
                end
            },
            {
                title = 'Authorize Stock Manifest',
                description = 'Enable/Disable specific hardware for sale.',
                icon = 'fas fa-check-double',
                onSelect = function()
                    UpdateStockMenu(storeId, items)
                end
            }
        }
        
        lib.registerContext({
            id = 'gunshop_mgmt',
            title = 'GUNSTORE_MANAGEMENT',
            options = options
        })
        lib.showContext('gunshop_mgmt')
    end, storeId)
end

function UpdatePriceMenu(storeId, items)
    local inputOptions = {}
    for _, item in ipairs(items) do
        table.insert(inputOptions, { type = 'number', label = item.label .. " Price ($)", default = item.price })
    end
    
    local input = lib.inputDialog('Price Adjustment Manifest', inputOptions)
    if input then
        local newPrices = {}
        for i, val in ipairs(input) do
            newPrices[items[i].name] = val
        end
        TriggerServerEvent('zh-oasis:server:updateGunShopPrices', storeId, newPrices)
    end
end
