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

-- Initialize House Targets & Blips
RegisterNetEvent('zh-housing:client:syncHouses', function(houses)
    for id, data in pairs(houses) do
        -- Add Blip
        if not data.owner then
            local blip = AddBlipForCoord(data.entrance.x, data.entrance.y, data.entrance.z)
            SetBlipSprite(blip, 350) -- House icon
            SetBlipDisplay(blip, 4)
            SetBlipScale(blip, 0.6)
            SetBlipColour(blip, 2) -- Green for sale
            SetBlipAsShortRange(blip, true)
            BeginTextCommandSetBlipName("STRING")
            AddTextComponentString("FOR SALE: " .. data.label)
            EndTextCommandSetBlipName(blip)
        end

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

-- INTERNAL HOUSE INTERACTIONS (Laundering, Bitcoin, Drugs)

-- Money Laundering (Washing Machine)
exports.ox_target:addModel(`prop_washing_m_01`, {
    {
        label = "Clean Dirty Cash",
        icon = "fas fa-soap",
        onSelect = function()
            LaunderMoney()
        end,
        canInteract = function()
            return currentHouse ~= nil
        end
    }
})

function LaunderMoney()
    local count = exports.ox_inventory:Search('count', 'blood_money')
    if count <= 0 then
        lib.notify({title = 'Nothing to wash', description = 'You have no marked bills.', type = 'error'})
        return
    end

    if lib.progressBar({
        duration = 30000,
        label = "Scrubbing serial numbers...",
        useWhileDead = false,
        canCancel = true,
        anim = { dict = 'anim@amb@clubhouse@tutorial@bkr_tut_ig3@', clip = 'machinery_loop_worker' }
    }) then
        TriggerServerEvent('zh-housing:server:launderMoney', count)
    end
end

-- Bitcoin Mining (Server Rack)
exports.ox_target:addModel(`v_res_tre_serverrack`, {
    {
        label = "Manage Mining Operation",
        icon = "fas fa-microchip",
        onSelect = function()
            TriggerEvent('zh-bitcoin:client:openMenu')
        end,
        canInteract = function()
            return currentHouse ~= nil
        end
    },
    {
        label = "Siphon Bitcoin Assets",
        icon = "fas fa-user-secret",
        item = "hacking_laptop",
        onSelect = function()
            TriggerEvent('zh-bitcoin:client:startHack')
        end,
        canInteract = function()
            return currentHouse ~= nil
        end
    },
    {
        label = "SEIZE DIGITAL ASSETS",
        icon = "fas fa-shield-halved",
        onSelect = function(data)
            RaidAssets(data.entity, 'bitcoin')
        end,
        job = 'police'
    }
})

-- Drug Stash Raiding
exports.ox_target:addModel(`prop_drug_package_02`, {
    {
        label = "SEIZE ILLICIT SUBSTANCES",
        icon = "fas fa-shield-halved",
        onSelect = function(data)
            RaidAssets(data.entity, 'drugs')
        end,
        job = 'police'
    }
})

function RaidAssets(entity, type)
    if lib.progressBar({
        duration = 10000,
        label = "Seizing assets for evidence...",
        useWhileDead = false,
        canCancel = true,
        anim = { dict = 'mp_arresting', clip = 'a_uncuff' }
    }) then
        DeleteEntity(entity)
        TriggerServerEvent('zh-housing:server:raidAsset', type)
        lib.notify({title = 'Assets Seized', description = 'Evidence has been secured.', type = 'success'})
    end
end

-- EXPORTS
exports('IsNearAnyHouse', function()
    local ped = cache.ped
    local coords = GetEntityCoords(ped)
    local houses = lib.callback.await('zh-housing:server:getHouses', false)
    
    for _, data in pairs(houses) do
        local dist = #(coords - vec3(data.entrance.x, data.entrance.y, data.entrance.z))
        if dist < 10.0 then
            return true
        end
    end
    return false
end)
