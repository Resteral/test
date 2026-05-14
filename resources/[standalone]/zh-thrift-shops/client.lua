-- ZH Thrift & Pawn System
local qbx = exports.qbx_core

local thriftLocations = {
    vector3(180.2, -1319.1, 29.3), -- Binco/Thrift near Davis
    vector3(-709.8, -153.2, 37.4), -- Portola Drive Area
}

local function setupThriftShops()
    for i, coords in ipairs(thriftLocations) do
        exports.ox_target:addSphereZone({
            coords = coords,
            radius = 1.5,
            debug = false,
            options = {
                {
                    name = 'thrift_sell',
                    icon = 'fas fa-hand-holding-dollar',
                    label = 'Sell Thrifted Apparel ($25)',
                    action = function()
                        TriggerServerEvent('zh-thrift:server:sellItem', 'starter_clothing', 25)
                    end
                }
            }
        })
    end
end

-- Pawn Shop Configuration
local pawnLocations = {
    vector3(412.3, 314.1, 103.0), -- Pawn Shop
}

local function setupPawnShops()
    for i, coords in ipairs(pawnLocations) do
        exports.ox_target:addSphereZone({
            coords = coords,
            radius = 2.0,
            debug = false,
            options = {
                {
                    name = 'pawn_sell',
                    icon = 'fas fa-coins',
                    label = 'Pawn Valuable Items',
                    action = function()
                        -- Open a menu to sell items like chains, watches, etc.
                        lib.registerContext({
                            id = 'pawn_menu',
                            title = 'Elite Pawn Terminal',
                            options = {
                                {
                                    title = 'Pawn Syndicate Gold Chain',
                                    description = 'Current Market Value: $5,000',
                                    onSelect = function()
                                        TriggerServerEvent('zh-thrift:server:sellItem', 'syndicate_chain', 5000)
                                    end
                                },
                                {
                                    title = 'Pawn Stolen Jewelry',
                                    description = 'Exchange loose valuables for cash',
                                    onSelect = function()
                                        TriggerServerEvent('zh-thrift:server:sellValuables')
                                    end
                                }
                            }
                        })
                        lib.showContext('pawn_menu')
                    end
                }
            }
        })
    end
end

CreateThread(function()
    setupThriftShops()
    setupPawnShops()
end)
