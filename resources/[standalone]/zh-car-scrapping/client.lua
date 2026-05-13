exports.ox_target:addGlobalVehicle({
    {
        label = "Scrap Vehicle",
        icon = "fas fa-cut",
        item = "angle_grinder",
        onSelect = function(data)
            ScrapVehicle(data.entity)
        end,
        canInteract = function(entity)
            return GetVehicleNumberOfPassengers(entity) == 0 and IsVehicleStopped(entity)
        end
    }
})

function ScrapVehicle(entity)
    if lib.progressBar({
        duration = 15000,
        label = "Scrapping vehicle for parts...",
        useWhileDead = false,
        canCancel = true,
        anim = {
            dict = 'anim@amb@business@weed@weed_inspecting_lo_med_hi@',
            clip = 'weed_stand_checkitem_lookat_hi_npc'
        },
        prop = {
            model = `prop_tool_grinder`,
            bone = 28422,
            pos = vec3(0.05, 0.01, -0.02),
            rot = vec3(80.0, 0.0, 0.0)
        }
    }) then
        local netId = VehToNet(entity)
        TriggerServerEvent('zh-scrapping:server:scrapVehicle', netId)
    end
end

RegisterNetEvent('zh-scrapping:client:openSellMenu', function()
    local items = {
        { name = 'metal_scrap', label = 'Metal Scrap', price = 5 },
        { name = 'plastic_scrap', label = 'Plastic Scrap', price = 3 },
        { name = 'electronic_scrap', label = 'Electronic Scrap', price = 15 },
        { name = 'rubber', label = 'Rubber', price = 4 }
    }

    local menu = {
        id = 'scrapyard_sell_menu',
        title = 'Scrapyard Salvage Buyback',
        options = {}
    }

    for _, item in ipairs(items) do
        local count = exports.ox_inventory:Search('count', item.name)
        table.insert(menu.options, {
            title = 'Sell ' .. item.label,
            description = 'Price per unit: $' .. item.price .. ' | You have: ' .. count,
            icon = 'dollar-sign',
            disabled = count <= 0,
            onSelect = function()
                local amount = lib.inputDialog('Sell ' .. item.label, {
                    {type = 'number', label = 'Amount', default = count, min = 1, max = count}
                })
                if amount then
                    TriggerServerEvent('zh-scrapping:server:sellItem', item.name, amount[1])
                end
            end
        })
    end

    lib.registerContext(menu)
    lib.showContext('scrapyard_sell_menu')
end)
