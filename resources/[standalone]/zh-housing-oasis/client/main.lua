-- ZH Housing Oasis: Core Logic
local currentHouse = nil
local isEntering = false

-- Realtor Listing Creation
RegisterNetEvent('zh-housing:client:createListing', function()
    local ped = cache.ped
    local coords = GetEntityCoords(ped)
    local heading = GetEntityHeading(ped)

    local input = lib.inputDialog('Create New Property', {
        {type = 'input', label = 'Property Name', placeholder = 'e.g. 124 Luxury Way', required = true},
        {type = 'number', label = 'Price', icon = 'dollar-sign', required = true},
        {type = 'select', label = 'Interior Type', options = {
            {value = 'modern', label = 'Modern Apartment'},
            {value = 'high_end', label = 'High-End Villa'},
            {value = 'mid_tier', label = 'Mid-Tier House'},
            {value = 'industrial', label = 'Industrial Loft'}
        }, required = true}
    })

    if not input then return end

    local propertyData = {
        label = input[1],
        price = input[2],
        type = input[3],
        entrance = vec4(coords.x, coords.y, coords.z, heading)
    }

    TriggerServerEvent('zh-housing:server:createListing', propertyData)
    lib.notify({title = 'Listing Created', description = 'Property added to the Oasis market.', type = 'success'})
end)

-- House Entry/Exit Logic
function EnterHouse(houseId, interiorType)
    if isEntering then return end
    isEntering = true
    
    DoScreenFadeOut(500)
    Wait(600)
    
    -- Teleport to shell/interior
    -- In a real system, we'd spawn a shell. For now, we'll use preset interiors.
    local interiorCoords = GetInteriorCoords(interiorType)
    SetEntityCoords(cache.ped, interiorCoords.x, interiorCoords.y, interiorCoords.z)
    
    currentHouse = houseId
    DoScreenFadeIn(500)
    isEntering = false
    
    lib.notify({title = 'Welcome Home', description = 'You have entered ' .. houseId, type = 'inform'})
end

function GetInteriorCoords(type)
    local interiors = {
        modern = vec3(-1451.63, -541.34, 74.04),
        high_end = vec3(-174.1, 493.1, 137.6), -- Example penthouse
        mid_tier = vec3(347.0, -999.0, -99.0),
        industrial = vec3(1100.0, -3100.0, -99.0)
    }
    return interiors[type] or interiors['modern']
end

-- Initialize House Targets
RegisterNetEvent('zh-housing:client:syncHouses', function(houses)
    for id, data in pairs(houses) do
        exports.ox_target:addSphereZone({
            coords = vec3(data.entrance.x, data.entrance.y, data.entrance.z),
            radius = 1.5,
            options = {
                {
                    label = 'Enter Property',
                    icon = 'door-open',
                    onSelect = function()
                        TriggerServerEvent('zh-housing:server:requestEntry', id)
                    end
                },
                {
                    label = 'Property Details',
                    icon = 'info-circle',
                    onSelect = function()
                        ShowPropertyDetails(data)
                    end
                }
            }
        })
    end
end)

function ShowPropertyDetails(data)
    lib.registerContext({
        id = 'property_details',
        title = data.label,
        options = {
            {title = 'Price', description = '$' .. data.price, icon = 'tag'},
            {title = 'Owner', description = data.owner or 'For Sale', icon = 'user'},
            {
                title = 'Purchase Property',
                icon = 'money-bill-wave',
                onSelect = function()
                    TriggerServerEvent('zh-housing:server:buyProperty', data.id)
                end,
                disabled = data.owner ~= nil
            }
        }
    })
    lib.showContext('property_details')
end
