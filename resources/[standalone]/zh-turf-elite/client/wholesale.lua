local wholesaleCoords = vector4(1206.8, -3250.2, 5.5, 90.0)
local wholesalePed = nil

CreateThread(function()
    -- Spawn Wholesale Buyer
    local model = `s_m_m_dockwork_01`
    lib.requestModel(model)
    wholesalePed = CreatePed(0, model, wholesaleCoords.x, wholesaleCoords.y, wholesaleCoords.z, wholesaleCoords.w, false, false)
    SetEntityInvincible(wholesalePed, true)
    FreezeEntityPosition(wholesalePed, true)
    SetBlockingOfNonTemporaryEvents(wholesalePed, true)

    exports.ox_target:addLocalEntity(wholesalePed, {
        {
            name = 'wholesale_sell',
            icon = 'fas fa-box-open',
            label = 'Sell Bulk Shipment',
            onSelect = function()
                OpenWholesaleMenu()
            end
        }
    })
end)

function OpenWholesaleMenu()
    local inventory = exports.ox_inventory:GetPlayerItems()
    local options = {}

    local drugs = {
        { item = 'weed_baggy', label = 'Weed Baggies', min = 50, price = 400 },
        { item = 'pure_meth', label = 'Pure Meth', min = 20, price = 1500 },
        { item = 'stolen_tv', label = 'Electronics Shipment', min = 5, price = 2000 }
    }

    for _, d in ipairs(drugs) do
        local count = exports.ox_inventory:Search('count', d.item)
        if count >= d.min then
            table.insert(options, {
                title = 'Sell ' .. d.label,
                description = 'Min. ' .. d.min .. ' units required. You have ' .. count,
                icon = 'fas fa-hand-holding-dollar',
                onSelect = function()
                    TriggerServerEvent('zh-turfs:server:wholesaleSell', d.item, count, d.price)
                end
            })
        end
    end

    if #options == 0 then
        lib.notify({ title = 'The Captain', description = 'I don\'t deal in pocket change. Come back with a real shipment.', type = 'error' })
        return
    end

    lib.registerContext({
        id = 'wholesale_menu',
        title = 'The Docks Wholesale',
        options = options
    })
    lib.showContext('wholesale_menu')
end
