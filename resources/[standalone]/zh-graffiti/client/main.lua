-- ============================================================================
-- ZH-GRAFFITI: Client Main
-- Street Art & Territory Tagging System
-- ============================================================================

local activeTags = {}           -- All loaded tags in world { id = { scaleform, coords, ... } }
local myRep = { xp = 0, level = 0, title = 'Toy' }
local isSpraying = false
local territoryBlips = {}
local nearbyTags = {}

-- ============================================================================
-- INITIALIZATION
-- ============================================================================

CreateThread(function()
    -- Request initial data
    TriggerServerEvent('zh-graffiti:server:requestData')

    -- Create territory blips
    for _, territory in pairs(Config.Territories) do
        local blip = AddBlipForRadius(territory.center, territory.radius)
        SetBlipHighDetail(blip, true)
        SetBlipColour(blip, territory.blip.color)
        SetBlipAlpha(blip, 80)

        local pointBlip = AddBlipForCoord(territory.center)
        SetBlipSprite(pointBlip, territory.blip.sprite)
        SetBlipColour(pointBlip, territory.blip.color)
        SetBlipScale(pointBlip, territory.blip.scale)
        SetBlipAsShortRange(pointBlip, true)
        BeginTextCommandSetBlipName('STRING')
        AddTextComponentSubstringPlayerName(territory.name)
        EndTextCommandSetBlipName(pointBlip)

        territoryBlips[territory.id] = { radius = blip, point = pointBlip }
    end
end)

-- ============================================================================
-- TAG RENDERING (3D text decals in world)
-- ============================================================================

-- We use runtime texture replacement on props for "graffiti on walls"
-- Each tag is a flat plane prop with a colored texture

local function LoadModel(model)
    local hash = GetHashKey(model)
    RequestModel(hash)
    local t = 0
    while not HasModelLoaded(hash) and t < 50 do
        Wait(100)
        t = t + 1
    end
    return hash, HasModelLoaded(hash)
end

local function SpawnTagProp(tag)
    -- Use a flat plane prop as the "canvas"
    local model = 'prop_cs_poster_01' -- flat poster prop
    local hash, loaded = LoadModel(model)

    if not loaded then
        -- Fallback to a simpler prop
        model = 'prop_paper_bag_01'
        hash, loaded = LoadModel(model)
    end

    if not loaded then return nil end

    local obj = CreateObject(hash, tag.x, tag.y, tag.z, false, false, false)
    if not obj or obj == 0 then
        SetModelAsNoLongerNeeded(hash)
        return nil
    end

    FreezeEntityPosition(obj, true)
    SetEntityCollision(obj, false, false)

    -- Set rotation to face outward from wall
    SetEntityRotation(obj, tag.rotX or 0.0, tag.rotY or 0.0, tag.rotZ or 0.0, 2, true)

    -- Scale to graffiti size
    -- Apply color tint if possible
    SetEntityAlpha(obj, 230, false)
    SetModelAsNoLongerNeeded(hash)

    return obj
end

-- ============================================================================
-- MAIN RENDER LOOP: Draw 3D text for nearby tags
-- ============================================================================

CreateThread(function()
    while true do
        local sleep = 500
        local ped = cache.ped
        local pedCoords = GetEntityCoords(ped)

        for _, tag in pairs(nearbyTags) do
            local tagCoords = vector3(tag.x, tag.y, tag.z)
            local dist = #(pedCoords - tagCoords)

            if dist < 15.0 then
                sleep = 0
                local scale = math.max(0.2, 1.0 - (dist / 15.0))

                -- Draw the graffiti design as 3D text
                local designIcon = '🎨'
                for _, d in pairs(Config.Designs) do
                    if d.id == tag.design then
                        designIcon = d.icon
                        break
                    end
                end

                local displayText = tag.customText or designIcon
                local r, g, b = HexToRGB(tag.color or '#FF0000')

                -- Draw marker at tag location (flat circle on wall)
                DrawMarker(
                    9,                          -- Type: flat plane
                    tag.x, tag.y, tag.z,
                    0.0, 0.0, 0.0,
                    tag.rotX or 0.0, tag.rotY or 0.0, tag.rotZ or 0.0,
                    0.8, 0.8, 0.8,             -- Scale
                    r, g, b, 180,              -- Color + alpha
                    false, false, 2, false, nil, nil, false
                )

                -- Draw text above it
                if dist < 8.0 then
                    local textZ = tag.z + 0.5
                    SetTextScale(0.0, 0.35 * scale)
                    SetTextFont(0)
                    SetTextProportional(true)
                    SetTextColour(r, g, b, 255)
                    SetTextDropshadow(2, 0, 0, 0, 255)
                    SetTextEdge(1, 0, 0, 0, 255)
                    SetTextEntry('STRING')

                    local label = displayText
                    if tag.crew then
                        label = label .. ' [' .. tag.crew .. ']'
                    end
                    AddTextComponentString(label)

                    SetDrawOrigin(tag.x, tag.y, textZ, 0)
                    DrawText(0.0, 0.0)
                    ClearDrawOrigin()

                    -- Show "by" line
                    if dist < 4.0 and tag.artistName then
                        SetTextScale(0.0, 0.22)
                        SetTextFont(0)
                        SetTextColour(200, 200, 200, 200)
                        SetTextDropshadow(1, 0, 0, 0, 200)
                        SetTextEntry('STRING')
                        AddTextComponentString('by ' .. tag.artistName)
                        SetDrawOrigin(tag.x, tag.y, textZ - 0.15, 0)
                        DrawText(0.0, 0.0)
                        ClearDrawOrigin()
                    end
                end

                -- Interaction when very close
                if dist < Config.Tagging.maxDistance then
                    -- Show help text
                    BeginTextCommandDisplayHelp('STRING')
                    AddTextComponentSubstringPlayerName('~INPUT_CONTEXT~ View Tag')
                    EndTextCommandDisplayHelp(0, false, true, -1)
                end
            end
        end

        Wait(sleep)
    end
end)

-- ============================================================================
-- HEX TO RGB HELPER
-- ============================================================================

function HexToRGB(hex)
    hex = hex:gsub('#', '')
    return tonumber(hex:sub(1,2), 16) or 255,
           tonumber(hex:sub(3,4), 16) or 0,
           tonumber(hex:sub(5,6), 16) or 0
end

-- ============================================================================
-- SPRAY GRAFFITI (Main action)
-- ============================================================================

local function GetWallInFront()
    local ped = cache.ped
    local coords = GetEntityCoords(ped)
    local forward = GetEntityForwardVector(ped)
    local endCoords = coords + forward * 2.0

    local ray = StartShapeTestRay(coords.x, coords.y, coords.z + 0.5,
                                   endCoords.x, endCoords.y, endCoords.z + 0.5,
                                   1 + 16, ped, 0) -- World + objects
    local _, hit, hitCoords, surfaceNormal = GetShapeTestResult(ray)

    if hit == 1 then
        -- Calculate rotation from surface normal
        local rotX = math.deg(math.asin(surfaceNormal.z))
        local rotY = 0.0
        local rotZ = math.deg(math.atan(surfaceNormal.y, surfaceNormal.x)) - 90.0

        return {
            coords = hitCoords + surfaceNormal * 0.05, -- Offset slightly from wall
            normal = surfaceNormal,
            rotX = rotX,
            rotY = rotY,
            rotZ = rotZ,
        }
    end

    return nil
end

RegisterNetEvent('zh-graffiti:client:openSprayMenu', function()
    if isSpraying then return end

    -- Check for spray can
    local hasSpray = false
    local selectedColor = '#FF0000'
    local selectedColorName = 'Red'

    for _, color in pairs(Config.SprayCanColors) do
        local count = exports.ox_inventory:Search('count', color.item)
        if count and count > 0 then
            hasSpray = true
            selectedColor = color.hex
            selectedColorName = color.name
            break
        end
    end

    if not hasSpray then
        lib.notify({ description = 'You need a spray can! Buy one from a hardware store.', type = 'error' })
        return
    end

    -- Check wall
    local wall = GetWallInFront()
    if not wall then
        lib.notify({ description = 'Face a wall to spray!', type = 'error' })
        return
    end

    -- Build design options
    local options = {}
    for _, design in pairs(Config.Designs) do
        local locked = myRep.level < design.unlockLevel
        options[#options + 1] = {
            title = design.icon .. ' ' .. design.name,
            description = locked and ('Unlock at Level ' .. design.unlockLevel) or 'Ready to spray',
            disabled = locked,
            onSelect = function()
                if design.id == 'custom' then
                    local input = lib.inputDialog('Custom Graffiti', {
                        { type = 'input', label = 'Text (max 20 chars)', required = true, max = 20 },
                    })
                    if input then
                        StartSpraying(wall, design.id, selectedColor, selectedColorName, input[1])
                    end
                else
                    StartSpraying(wall, design.id, selectedColor, selectedColorName)
                end
            end,
        }
    end

    -- Color picker
    local colorOptions = {}
    for _, color in pairs(Config.SprayCanColors) do
        local count = exports.ox_inventory:Search('count', color.item)
        if count and count > 0 then
            colorOptions[#colorOptions + 1] = {
                title = color.name .. ' (' .. count .. ')',
                description = 'Select this color',
                onSelect = function()
                    selectedColor = color.hex
                    selectedColorName = color.name
                    lib.notify({ description = 'Color: ' .. color.name, type = 'inform' })
                end,
            }
        end
    end

    if #colorOptions > 1 then
        table.insert(options, 1, {
            title = '🎨 Change Color (Current: ' .. selectedColorName .. ')',
            description = 'Pick a different spray color',
            onSelect = function()
                lib.registerContext({
                    id = 'zh_graffiti_colors',
                    title = '🎨 Spray Colors',
                    menu = 'zh_graffiti_menu',
                    options = colorOptions,
                })
                lib.showContext('zh_graffiti_colors')
            end,
        })
    end

    lib.registerContext({
        id = 'zh_graffiti_menu',
        title = '🎨 Graffiti (' .. myRep.title .. ' - Lvl ' .. myRep.level .. ')',
        options = options,
    })
    lib.showContext('zh_graffiti_menu')
end)

function StartSpraying(wall, designId, color, colorName, customText)
    if isSpraying then return end
    isSpraying = true

    -- Play spray animation
    local dict = Config.Anims.spray.dict
    RequestAnimDict(dict)
    local t = 0
    while not HasAnimDictLoaded(dict) and t < 50 do
        Wait(100)
        t = t + 1
    end

    local ped = cache.ped

    -- Face the wall
    local heading = GetEntityHeading(ped)
    TaskTurnPedToFaceCoord(ped, wall.coords.x, wall.coords.y, wall.coords.z, 1000)
    Wait(1000)

    -- Attach spray can prop to hand
    local propHash = GetHashKey('prop_cs_spray_can')
    RequestModel(propHash)
    t = 0
    while not HasModelLoaded(propHash) and t < 30 do
        Wait(100)
        t = t + 1
    end

    local sprayProp = nil
    if HasModelLoaded(propHash) then
        local pedCoords = GetEntityCoords(ped)
        sprayProp = CreateObject(propHash, pedCoords.x, pedCoords.y, pedCoords.z, true, true, false)
        AttachEntityToEntity(sprayProp, ped, GetPedBoneIndex(ped, 57005),
            0.12, 0.04, 0.001, -100.0, 0.0, 0.0, true, true, false, true, 1, true)
        SetModelAsNoLongerNeeded(propHash)
    end

    -- Progress bar with spray animation
    TaskPlayAnim(ped, dict, Config.Anims.spray.anim, 8.0, -8.0, Config.Anims.spray.duration, 1, 0, false, false, false)

    -- Spray particle effects
    CreateThread(function()
        local ptfxDict = 'core'
        RequestNamedPtfxAsset(ptfxDict)
        while not HasNamedPtfxAssetLoaded(ptfxDict) do Wait(10) end

        local r, g, b = HexToRGB(color)
        local startTime = GetGameTimer()

        while isSpraying and (GetGameTimer() - startTime) < Config.Anims.spray.duration do
            UseParticleFxAssetNextCall(ptfxDict)
            local fx = StartParticleFxLoopedOnEntity('ent_amb_smoke_foundry', ped,
                0.0, 0.5, 1.2, 0.0, 0.0, 0.0, 0.3, false, false, false)
            if fx then
                SetParticleFxLoopedColour(fx, r/255, g/255, b/255, false)
                Wait(200)
                StopParticleFx(fx, false)
            else
                Wait(200)
            end
        end
    end)

    local success = lib.progressBar({
        duration = Config.Anims.spray.duration,
        label = 'Spraying ' .. (customText or designId) .. '...',
        useWhileDead = false,
        canCancel = true,
        disable = {
            move = true,
            car = true,
            combat = true,
        },
    })

    isSpraying = false
    ClearPedTasks(ped)

    if sprayProp and DoesEntityExist(sprayProp) then
        DeleteEntity(sprayProp)
    end

    if not success then
        lib.notify({ description = 'Spray cancelled!', type = 'error' })
        return
    end

    -- Skillcheck for quality
    local quality = 'normal'
    local skillResult = lib.skillCheck({'easy', 'medium', 'medium'}, {'w', 'a', 's', 'd'})
    if skillResult then
        quality = 'perfect'
        lib.notify({ description = '🎨 Perfect tag! Extra XP earned.', type = 'success' })
    else
        lib.notify({ description = '🎨 Tag placed, but it\'s a bit sloppy.', type = 'inform' })
    end

    -- Determine territory
    local pedCoords = GetEntityCoords(ped)
    local territory = nil
    for _, t in pairs(Config.Territories) do
        if #(pedCoords - t.center) < t.radius then
            territory = t.id
            break
        end
    end

    -- Send to server
    TriggerServerEvent('zh-graffiti:server:placeTag', {
        x = wall.coords.x,
        y = wall.coords.y,
        z = wall.coords.z,
        rotX = wall.rotX,
        rotY = wall.rotY,
        rotZ = wall.rotZ,
        design = designId,
        color = color,
        colorName = colorName,
        customText = customText,
        quality = quality,
        territory = territory,
    })
end

-- ============================================================================
-- CLEAN GRAFFITI (for city workers / police)
-- ============================================================================

RegisterNetEvent('zh-graffiti:client:cleanTag', function(tagId)
    local tag = nearbyTags[tagId]
    if not tag then
        lib.notify({ description = 'Tag not found', type = 'error' })
        return
    end

    local ped = cache.ped
    local dist = #(GetEntityCoords(ped) - vector3(tag.x, tag.y, tag.z))
    if dist > 3.0 then
        lib.notify({ description = 'Get closer to the tag', type = 'error' })
        return
    end

    local success = lib.progressBar({
        duration = 5000,
        label = 'Cleaning graffiti...',
        useWhileDead = false,
        canCancel = true,
        disable = { move = true, car = true, combat = true },
        anim = {
            dict = Config.Anims.clean.dict,
            clip = Config.Anims.clean.anim,
        },
    })

    if not success then
        lib.notify({ description = 'Cleaning cancelled', type = 'error' })
        return
    end

    TriggerServerEvent('zh-graffiti:server:cleanTag', tagId)
end)

-- ============================================================================
-- VIEW REPUTATION STATS
-- ============================================================================

RegisterNetEvent('zh-graffiti:client:viewStats', function()
    lib.registerContext({
        id = 'zh_graffiti_stats',
        title = '🎨 Street Art Rep',
        options = {
            {
                title = '🏷️ ' .. myRep.title,
                description = 'Level ' .. myRep.level,
                icon = 'star',
            },
            {
                title = '⭐ XP: ' .. myRep.xp,
                description = 'Next level: ' .. (Config.Reputation.levelThresholds[myRep.level + 2] or '???') .. ' XP',
                icon = 'chart-line',
                progress = myRep.level > 0 and math.floor(myRep.xp / (Config.Reputation.levelThresholds[myRep.level + 2] or 1) * 100) or 0,
            },
            {
                title = '🖌️ Active Tags: ' .. (myRep.tagCount or 0),
                description = 'Max: ' .. Config.Tagging.maxTagsPerPlayer,
                icon = 'paint-brush',
            },
            {
                title = '🏆 Total Tags: ' .. (myRep.totalTags or 0),
                description = 'Lifetime tags placed',
                icon = 'trophy',
            },
        },
    })
    lib.showContext('zh_graffiti_stats')
end)

-- ============================================================================
-- SERVER SYNC EVENTS
-- ============================================================================

RegisterNetEvent('zh-graffiti:client:syncTags', function(tags)
    nearbyTags = {}
    for _, tag in pairs(tags) do
        nearbyTags[tag.id] = tag
    end
end)

RegisterNetEvent('zh-graffiti:client:newTag', function(tag)
    nearbyTags[tag.id] = tag
end)

RegisterNetEvent('zh-graffiti:client:removeTag', function(tagId)
    nearbyTags[tagId] = nil
end)

RegisterNetEvent('zh-graffiti:client:syncRep', function(rep)
    myRep = rep
end)

RegisterNetEvent('zh-graffiti:client:tagPlaced', function(tag)
    nearbyTags[tag.id] = tag
    lib.notify({ description = '🎨 Tag placed! +' .. Config.Reputation.xpPerTag .. ' XP', type = 'success' })
end)

RegisterNetEvent('zh-graffiti:client:tagCleaned', function(tagId)
    nearbyTags[tagId] = nil
    lib.notify({ description = '🧹 Graffiti cleaned.', type = 'inform' })
end)

RegisterNetEvent('zh-graffiti:client:yourTagCleaned', function()
    lib.notify({ description = '⚠️ Someone cleaned one of your tags!', type = 'error' })
end)

-- ============================================================================
-- TERRITORY WAR EVENTS
-- ============================================================================

RegisterNetEvent('zh-graffiti:client:gangWarStarted', function(territory)
    lib.notify({
        title = '⚔️ GANG WAR',
        description = 'Territory war started in ' .. territory.name .. '!',
        type = 'error',
        duration = 10000,
    })

    -- Flash blip
    if territoryBlips[territory.id] then
        SetBlipFlashes(territoryBlips[territory.id].point, true)
    end
end)

RegisterNetEvent('zh-graffiti:client:gangWarEnded', function(territory, winnerId)
    lib.notify({
        title = '🏁 WAR OVER',
        description = territory.name .. ' war ended! Winner: ' .. (winnerId or 'Draw'),
        type = 'inform',
        duration = 8000,
    })

    if territoryBlips[territory.id] then
        SetBlipFlashes(territoryBlips[territory.id].point, false)
    end
end)

-- ============================================================================
-- USABLE ITEM EXPORT
-- ============================================================================

for _, color in pairs(Config.SprayCanColors) do
    exports(('use_' .. color.item):gsub('-', '_'), function(data, slot)
        TriggerEvent('zh-graffiti:client:openSprayMenu')
    end)
end

-- ============================================================================
-- PERIODIC SYNC
-- ============================================================================

CreateThread(function()
    while true do
        Wait(30000) -- Every 30s
        local coords = GetEntityCoords(cache.ped)
        TriggerServerEvent('zh-graffiti:server:requestNearbyTags', coords)
    end
end)

-- ============================================================================
-- COMMANDS
-- ============================================================================

RegisterCommand('graffiti', function()
    TriggerEvent('zh-graffiti:client:openSprayMenu')
end, false)

RegisterCommand('graffitiStats', function()
    TriggerEvent('zh-graffiti:client:viewStats')
end, false)

-- ============================================================================
-- CLEANUP
-- ============================================================================

AddEventHandler('onResourceStop', function(resource)
    if resource ~= GetCurrentResourceName() then return end
    for id, blips in pairs(territoryBlips) do
        RemoveBlip(blips.radius)
        RemoveBlip(blips.point)
    end
end)
