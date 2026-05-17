-- OASIS_UNIFIED_CORE // TACTICAL_BLIP_MANIFEST
-- Synchronizes high-fidelity world markers and Syndicate Turf conquests.

local Blips = {
    { coords = vec3(1205.5, -3115.1, 5.5), label = "BLACK_MARKET", sprite = 605, color = 47, scale = 0.8 },
    { coords = vec3(-1154.2, -1520.1, 10.2), label = "LAUNDRY_HUB", sprite = 500, color = 5, scale = 0.7 },
    { coords = vec3(200.5, -1000.1, 20.5), label = "BROKER_HUB", sprite = 459, color = 81, scale = 0.8 },
    -- Ammunation Network
    { coords = vec3(12.0, -1104.0, 30.0), label = "AMMUNATION_DOWNTOWN", sprite = 110, color = 1, scale = 0.7 },
    { coords = vec3(812.0, -2160.0, 30.0), label = "AMMUNATION_SOUTH", sprite = 110, color = 1, scale = 0.7 },
    { coords = vec3(-662.0, -935.0, 22.0), label = "AMMUNATION_ROCKFORD", sprite = 110, color = 1, scale = 0.7 },
    { coords = vec3(-330.0, 6084.0, 31.0), label = "AMMUNATION_PALETO", sprite = 110, color = 1, scale = 0.7 },
    { coords = vec3(1693.0, 3760.0, 35.0), label = "AMMUNATION_SANDY", sprite = 110, color = 1, scale = 0.7 }
}

Citizen.CreateThread(function()
    for _, info in ipairs(Blips) do
        local blip = AddBlipForCoord(info.coords)
        SetBlipSprite(blip, info.sprite)
        SetBlipDisplay(blip, 4)
        SetBlipScale(blip, info.scale)
        SetBlipColour(blip, info.color)
        SetBlipAsShortRange(blip, true)
        BeginTextCommandSetBlipName("STRING")
        AddTextComponentString(info.label)
        EndTextCommandSetBlipName(blip)
    end
    
    -- Request initial dynamic data from server
    Wait(2000)
    TriggerServerEvent('zh-oasis:server:requestTurfSync')
    TriggerServerEvent('zh-housing:server:requestSafehouseSync')
end)

-- ── Turf/Sector Conquest System ───────────────────────────────────
local turfBlips = {}

RegisterNetEvent('zh-oasis:client:syncTurfBlips', function(sectors)
    -- Remove old turf blips
    for k, blip in pairs(turfBlips) do
        if DoesBlipExist(blip) then
            RemoveBlip(blip)
        end
    end
    turfBlips = {}

    -- Spawn updated turf blips
    for key, info in pairs(sectors) do
        local blip = AddBlipForCoord(info.coords.x, info.coords.y, info.coords.z)
        SetBlipSprite(blip, info.sprite)
        SetBlipDisplay(blip, 4)
        SetBlipScale(blip, 0.9)
        
        if info.currentOwner ~= "UNALIGNED" then
            SetBlipColour(blip, 47) -- Glowing Amber theme color
            SetBlipAsShortRange(blip, false)
            SetBlipFlashTimer(blip, 3000)
            SetBlipFlashInterval(blip, 1000)
        else
            SetBlipColour(blip, 4) -- Default White/Grey
            SetBlipAsShortRange(blip, true)
        end

        local displayLabel = string.format("[%s] %s", info.currentOwner, info.label)
        BeginTextCommandSetBlipName("STRING")
        AddTextComponentString(displayLabel)
        EndTextCommandSetBlipName(blip)
        
        turfBlips[key] = blip
    end
end)

local TurfLocations = {
    docks = { coords = vec3(1205.5, -3115.1, 5.5), label = "TACTICAL_DOCKS" },
    vault = { coords = vec3(255.0, 220.0, 106.0), label = "FIDELITY_VAULT" },
    market = { coords = vec3(114.7, -1960.5, 20.3), label = "BLACK_MARKET_GRID" },
    laundry = { coords = vec3(-1055.5, -1450.2, 5.0), label = "LAUNDRY_HUB" },
    outpost = { coords = vec3(1693.0, 3760.0, 35.0), label = "SPECTRE_OUTPOST" }
}

RegisterCommand('claimturf', function()
    local ped = PlayerPedId()
    local coords = GetEntityCoords(ped)
    local closestSector = nil
    local closestDist = 20.0 -- 20m capture range

    for key, info in pairs(TurfLocations) do
        local dist = #(coords - info.coords)
        if dist < closestDist then
            closestDist = dist
            closestSector = key
        end
    end

    if closestSector then
        TriggerServerEvent('zh-oasis:server:claimTurf', closestSector)
    else
        lib.notify({ title = 'OUT OF RANGE', description = 'You are not close enough to any claimable turf sectors.', type = 'error' })
    end
end, false)

-- ── Dynamic Safehouse Blips ──────────────────────────────────────
local safehouseBlips = {}

RegisterNetEvent('zh-oasis:client:syncSafehouseBlips', function(houses)
    -- Remove old blips
    for _, blip in ipairs(safehouseBlips) do
        if DoesBlipExist(blip) then
            RemoveBlip(blip)
        end
    end
    safehouseBlips = {}

    -- Spawn new blips
    for _, house in ipairs(houses) do
        local blip = AddBlipForCoord(house.coords.x, house.coords.y, house.coords.z)
        SetBlipSprite(blip, 40) -- Safehouse icon
        SetBlipColour(blip, 47) -- Amber color for group safehouse
        SetBlipScale(blip, 0.75)
        SetBlipAsShortRange(blip, true)
        BeginTextCommandSetBlipName("STRING")
        AddTextComponentString("CELL_SAFEHOUSE: " .. house.label)
        EndTextCommandSetBlipName(blip)
        
        table.insert(safehouseBlips, blip)
    end
end)
