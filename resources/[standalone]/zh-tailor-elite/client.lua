-- ZH-Tailor Elite: Client Interface
local tailoringActive = false

-- Tailor NPC Location (Can be moved via Nexus)
local tailorCoords = vec3(-166.7, -303.4, 39.7) -- Suburban as default

CreateThread(function()
    exports.ox_target:addSphereZone({
        coords = tailorCoords,
        radius = 1.0,
        options = {
            {
                name = 'tailor_menu',
                icon = 'fas fa-scissors',
                label = 'Interact with Master Tailor',
                onSelect = function()
                    OpenTailorMenu()
                end
            }
        }
    })
end)

function OpenTailorMenu()
    lib.registerContext({
        id = 'tailor_main',
        title = 'THE_SILK_ROAD_TAILOR',
        options = {
            {
                title = 'Architect Custom Attire',
                description = 'Requires 5x Luxury Fabric.',
                icon = 'fas fa-pen-nib',
                onSelect = function()
                    StartTailoringProcess()
                end
            },
            {
                title = 'Boutique POS System',
                description = 'Liquidate stolen luxury goods for cash.',
                icon = 'fas fa-cash-register',
                onSelect = function()
                    OpenPOSMenu()
                end
            },
            {
                title = 'Exchange Stolen Goods',
                description = 'Trade high-tier clothing items for boutique tokens.',
                icon = 'fas fa-right-left',
                onSelect = function()
                    ExchangeGoods()
                end
            }
        }
    })
    lib.showContext('tailor_main')
end

function OpenPOSMenu()
    local inventory = exports.ox_inventory:Search('slots')
    local sellableItems = {
        ['stolen_suit'] = 1500,
        ['luxury_fabric'] = 200,
        ['designer_watch'] = 3000
    }

    local options = {}
    for _, item in pairs(inventory) do
        if sellableItems[item.name] then
            table.insert(options, {
                title = 'Sell ' .. item.label,
                description = 'Value: $' .. sellableItems[item.name],
                icon = 'fas fa-dollar-sign',
                onSelect = function()
                    TriggerServerEvent('zh-tailor:server:sellItem', item.name, sellableItems[item.name])
                end
            })
        end
    end

    if #options == 0 then
        return lib.notify({title = 'POS Empty', description = 'You have no luxury goods to liquidate.', type = 'error'})
    end

    lib.registerContext({
        id = 'boutique_pos_menu',
        title = 'BOUTIQUE_LIQUIDATION',
        options = options
    })
    lib.showContext('boutique_pos_menu')
end

function StartTailoringProcess()
    local input = lib.inputDialog('Attire Architect', {
        { type = 'input', label = 'Design Label', placeholder = 'e.g. Midnight Suit', required = true },
        { type = 'select', label = 'Torso Type', options = {
            { value = 1, label = 'Tactical Jacket' },
            { value = 2, label = 'Luxury Blazer' },
            { value = 3, label = 'Silk Shirt' }
        }}
    })

    if input then
        -- In a real system, you'd open a full clothing menu
        -- For now, we simulate a design being created
        local design = {
            label = input[1],
            torso = input[2],
            -- Other components...
        }
        TriggerServerEvent('zh-tailor:server:craftDesign', design)
    end
end

RegisterNetEvent('zh-tailor:client:applyDesign', function(clothing)
    local ped = PlayerPedId()
    -- Apply components based on clothing data
    -- SetPedComponentVariation(ped, 11, clothing.torso, 0, 0)
    lib.notify({title = 'Fitting Complete', description = 'You are now wearing your custom design.', type = 'success'})
end)

function ExchangeGoods()
    -- Logic to swap 'stolen_suit' for money or other items
    lib.notify({title = 'Exchange Active', description = 'The tailor is assessing your inventory...', type = 'inform'})
end
