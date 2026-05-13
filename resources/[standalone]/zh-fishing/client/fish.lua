-- ============================================================================
-- ZH-FISHING: Underwater Fish Rendering System
-- Renders visible fish swimming beneath the water surface
-- ============================================================================

local underwaterFish = {}     -- Active fish entities in world
local fishSchools = {}        -- School group references
local FISH_UPDATE_INTERVAL = 200
local isNearWater = false

-- ============================================================================
-- FISH ENTITY MANAGEMENT
-- ============================================================================

local function GetWaterDepth(x, y)
    -- Returns water depth at coordinates
    local waterZ = 0.0
    local _, z = GetWaterMapZone(x, y)
    -- Test ground level vs water level
    local foundGround, groundZ = GetGroundZFor_3dCoord(x, y, 100.0)
    if foundGround then
        -- Water level is typically at groundZ + depth
        return math.max(1.0, (groundZ or 0.0) * -1.0)
    end
    return 5.0 -- default depth
end

local function GetFishModelForTier(tier)
    -- Use existing GTA fish/sea creature models
    local models = {
        [0] = 'prop_choc_brk_02',        -- junk item prop
        [1] = 'a_c_fish',                -- basic fish
        [2] = 'a_c_fish',                -- same model, bigger scale
        [3] = 'a_c_fish',                -- bigger
        [4] = 'a_c_dolphin',             -- legendary uses dolphin (biggest)
    }
    return models[tier] or 'a_c_fish'
end

local function PickRandomFish(rodTier, baitTier)
    -- Weighted random fish selection based on rod + bait tier
    local effectiveTier = rodTier + (baitTier or 0)
    local candidates = {}
    local totalWeight = 0

    for _, fish in pairs(Config.Fish) do
        if fish.tier <= effectiveTier then
            local weight = fish.rarity
            -- Boost rare fish chance with better bait
            if fish.tier > 1 and baitTier > 0 then
                weight = weight * (1 + baitTier * 0.3)
            end
            candidates[#candidates + 1] = { fish = fish, weight = weight }
            totalWeight = totalWeight + weight
        end
    end

    if #candidates == 0 then
        return Config.Fish[1] -- fallback sardine
    end

    local roll = math.random() * totalWeight
    local cumulative = 0
    for _, entry in ipairs(candidates) do
        cumulative = cumulative + entry.weight
        if roll <= cumulative then
            return entry.fish
        end
    end

    return candidates[#candidates].fish
end

local function SpawnUnderwaterFish(fishData, coords, depth)
    local model = GetFishModelForTier(fishData.tier)
    local hash = GetHashKey(model)

    RequestModel(hash)
    local timeout = 0
    while not HasModelLoaded(hash) and timeout < 30 do
        Wait(100)
        timeout = timeout + 1
    end

    if not HasModelLoaded(hash) then return nil end

    -- Position fish underwater
    local spawnZ = coords.z - depth * (0.3 + math.random() * 0.5) -- 30-80% of depth
    local obj = CreateObject(hash, coords.x + math.random(-10, 10),
        coords.y + math.random(-10, 10), spawnZ, false, false, false)

    if not obj or obj == 0 then
        SetModelAsNoLongerNeeded(hash)
        return nil
    end

    -- Configure the fish
    SetEntityAlpha(obj, 200, false)
    SetEntityCollision(obj, false, false)
    SetEntityInvincible(obj, true)
    FreezeEntityPosition(obj, false)

    -- Scale based on fish size
    local baseScale = Config.UnderwaterFish.modelSize[fishData.tier] or 0.3
    local fishScale = baseScale * (0.8 + math.random() * 0.4) * fishData.size
    -- Since SetEntityScale doesn't exist, we pick different base sizes via offset

    SetModelAsNoLongerNeeded(hash)

    -- Pick swim pattern
    local patterns = Config.UnderwaterFish.swimPatterns
    local pattern = patterns[math.random(1, #patterns)]

    local fishEntity = {
        handle = obj,
        data = fishData,
        pattern = pattern,
        originX = coords.x,
        originY = coords.y,
        originZ = spawnZ,
        swimAngle = math.random() * math.pi * 2,
        swimSpeed = fishData.speed * (0.7 + math.random() * 0.6),
        wanderRadius = 5.0 + math.random() * 15.0,
        phaseOffset = math.random() * math.pi * 2,
        alive = true,
        attracted = false,   -- Attracted to bait?
        attractedTo = nil,   -- bobber coords
    }

    return fishEntity
end

-- ============================================================================
-- SPAWN FISH AROUND PLAYER (called periodically when near water)
-- ============================================================================

function ManageUnderwaterFish()
    local ped = cache.ped
    local coords = GetEntityCoords(ped)

    -- Check if near water
    isNearWater = false
    for _, zone in pairs(Config.FishingZones) do
        if #(coords - zone.coords) < zone.radius + 50 then
            isNearWater = true
            break
        end
    end

    -- Also check if standing near any water (not just zones)
    if not isNearWater then
        local waterHeight = 0.0
        if TestVerticalProbeAgainstAllWater(coords.x, coords.y, coords.z + 2.0, waterHeight) then
            isNearWater = true
        end
    end

    if not isNearWater then
        -- Clean up fish far away
        for id, fish in pairs(underwaterFish) do
            if fish.handle and DoesEntityExist(fish.handle) then
                DeleteEntity(fish.handle)
            end
            underwaterFish[id] = nil
        end
        return
    end

    -- Count existing fish
    local count = 0
    for _ in pairs(underwaterFish) do count = count + 1 end

    -- Spawn new fish if below max
    while count < Config.UnderwaterFish.maxFishVisible do
        local angle = math.random() * math.pi * 2
        local dist = math.random() * Config.UnderwaterFish.spawnRadius
        local spawnX = coords.x + math.cos(angle) * dist
        local spawnY = coords.y + math.sin(angle) * dist

        -- Get water surface height
        local waterZ = 0.0
        local success = GetWaterHeight(spawnX, spawnY, 100.0, waterZ)
        if not success then
            waterZ = coords.z - 2.0 -- fallback
        end

        -- Pick a random fish to display (weighted toward common)
        local fishData = Config.Fish[math.random(1, #Config.Fish)]
        local spawnCoords = vector3(spawnX, spawnY, waterZ)

        local fish = SpawnUnderwaterFish(fishData, spawnCoords, math.random(3, 20))
        if fish then
            local id = 'fish_' .. (#underwaterFish + 1) .. '_' .. math.random(10000)
            underwaterFish[id] = fish
            count = count + 1
        else
            break -- Can't spawn more, model loading issue
        end
    end

    -- Remove fish that swam too far
    for id, fish in pairs(underwaterFish) do
        if fish.handle and DoesEntityExist(fish.handle) then
            local fishCoords = GetEntityCoords(fish.handle)
            if #(fishCoords - coords) > Config.UnderwaterFish.spawnRadius + 30 then
                DeleteEntity(fish.handle)
                underwaterFish[id] = nil
            end
        else
            underwaterFish[id] = nil
        end
    end
end

-- ============================================================================
-- FISH SWIM AI (updates fish movement every frame)
-- ============================================================================

CreateThread(function()
    while true do
        local sleep = FISH_UPDATE_INTERVAL

        if isNearWater then
            sleep = 0 -- Run every frame for smooth movement

            local gameTime = GetGameTimer() / 1000.0

            for id, fish in pairs(underwaterFish) do
                if not fish.alive or not fish.handle or not DoesEntityExist(fish.handle) then
                    underwaterFish[id] = nil
                    goto continue
                end

                local newX, newY, newZ
                local t = gameTime + fish.phaseOffset
                local speed = fish.swimSpeed * 0.01

                if fish.attracted and fish.attractedTo then
                    -- Swim toward bait/bobber
                    local fishCoords = GetEntityCoords(fish.handle)
                    local dirX = fish.attractedTo.x - fishCoords.x
                    local dirY = fish.attractedTo.y - fishCoords.y
                    local dirZ = (fish.attractedTo.z - 0.5) - fishCoords.z
                    local dist = math.sqrt(dirX * dirX + dirY * dirY + dirZ * dirZ)

                    if dist > 0.5 then
                        newX = fishCoords.x + (dirX / dist) * speed * 2
                        newY = fishCoords.y + (dirY / dist) * speed * 2
                        newZ = fishCoords.z + (dirZ / dist) * speed
                    else
                        -- Arrived at bait - hover near it
                        newX = fishCoords.x + math.sin(t * 3) * 0.1
                        newY = fishCoords.y + math.cos(t * 3) * 0.1
                        newZ = fishCoords.z + math.sin(t * 2) * 0.05
                    end

                    SetEntityHeading(fish.handle, math.deg(math.atan(dirY, dirX)) - 90.0)
                else
                    -- Natural swimming patterns
                    if fish.pattern == 'straight' then
                        fish.swimAngle = fish.swimAngle + 0.001
                        newX = fish.originX + math.cos(fish.swimAngle) * t * speed * 5
                        newY = fish.originY + math.sin(fish.swimAngle) * t * speed * 5
                        newZ = fish.originZ + math.sin(t * 0.5) * 0.3

                    elseif fish.pattern == 'circle' then
                        local radius = fish.wanderRadius * 0.5
                        newX = fish.originX + math.cos(t * speed * 2) * radius
                        newY = fish.originY + math.sin(t * speed * 2) * radius
                        newZ = fish.originZ + math.sin(t) * 0.5

                    elseif fish.pattern == 'zigzag' then
                        local progress = t * speed * 3
                        newX = fish.originX + progress + math.sin(progress * 3) * 3
                        newY = fish.originY + math.cos(fish.swimAngle) * progress
                        newZ = fish.originZ + math.sin(t * 1.5) * 0.4

                    elseif fish.pattern == 'hover' then
                        newX = fish.originX + math.sin(t * 0.3) * 2
                        newY = fish.originY + math.cos(t * 0.4) * 2
                        newZ = fish.originZ + math.sin(t * 0.5) * 0.3

                    elseif fish.pattern == 'school' then
                        -- School pattern: tight group movement
                        local centerX = fish.originX + math.cos(t * speed) * fish.wanderRadius * 0.3
                        local centerY = fish.originY + math.sin(t * speed) * fish.wanderRadius * 0.3
                        newX = centerX + math.sin(t * 5 + fish.phaseOffset) * 1.5
                        newY = centerY + math.cos(t * 5 + fish.phaseOffset) * 1.5
                        newZ = fish.originZ + math.sin(t * 2 + fish.phaseOffset) * 0.3
                    end

                    -- Update heading to face movement direction
                    local currentCoords = GetEntityCoords(fish.handle)
                    if newX and newY then
                        local dx = newX - currentCoords.x
                        local dy = newY - currentCoords.y
                        if math.abs(dx) > 0.01 or math.abs(dy) > 0.01 then
                            SetEntityHeading(fish.handle, math.deg(math.atan(dy, dx)))
                        end
                    end
                end

                -- Apply new position
                if newX and newY and newZ then
                    SetEntityCoordsNoOffset(fish.handle, newX, newY, newZ, false, false, false)
                end

                -- Apply color tint based on tier (for underwater glow effect)
                local tier = fish.data.tier
                local color = Config.UnderwaterFish.colors[tier] or Config.UnderwaterFish.colors[1]
                local glow = Config.UnderwaterFish.glowIntensity[tier] or 0

                -- Use SetEntityDrawOutline for rare+ fish to make them glow
                if glow > 0 then
                    -- Check if player is fishing to show outlines
                    if IsFishing then
                        SetEntityDrawOutline(fish.handle, true)
                        SetEntityDrawOutlineColor(color.r, color.g, color.b, glow)
                    else
                        SetEntityDrawOutline(fish.handle, false)
                    end
                end

                ::continue::
            end
        end

        Wait(sleep)
    end
end)

-- ============================================================================
-- PERIODIC SPAWN MANAGEMENT
-- ============================================================================

CreateThread(function()
    while true do
        ManageUnderwaterFish()
        Wait(3000) -- Refresh fish population every 3 seconds
    end
end)

-- ============================================================================
-- ATTRACT FISH TO BAIT (called when bobber is in water)
-- ============================================================================

function AttractFishToBobber(bobberCoords, baitTier)
    local attracted = 0
    local maxAttract = 3 + baitTier -- Better bait attracts more fish

    -- Sort fish by distance to bobber
    local sorted = {}
    for id, fish in pairs(underwaterFish) do
        if fish.handle and DoesEntityExist(fish.handle) then
            local fishCoords = GetEntityCoords(fish.handle)
            local dist = #(fishCoords - bobberCoords)
            sorted[#sorted + 1] = { id = id, fish = fish, dist = dist }
        end
    end

    table.sort(sorted, function(a, b) return a.dist < b.dist end)

    local attractRadius = Config.Bait[baitTier] and Config.Bait[baitTier].attractRadius or 8.0

    for _, entry in ipairs(sorted) do
        if attracted >= maxAttract then break end
        if entry.dist < attractRadius then
            entry.fish.attracted = true
            entry.fish.attractedTo = bobberCoords
            attracted = attracted + 1
        end
    end

    return attracted
end

function ReleaseFishAttraction()
    for _, fish in pairs(underwaterFish) do
        fish.attracted = false
        fish.attractedTo = nil
    end
end

-- ============================================================================
-- GET NEAREST FISH TO BOBBER (for determining what bites)
-- ============================================================================

function GetNearestFishToBobber(bobberCoords, rodTier, baitTier)
    local closest = nil
    local closestDist = 999.0

    for _, fish in pairs(underwaterFish) do
        if fish.attracted and fish.handle and DoesEntityExist(fish.handle) then
            local fishCoords = GetEntityCoords(fish.handle)
            local dist = #(fishCoords - bobberCoords)
            if dist < closestDist then
                -- Check if rod can catch this tier
                if fish.data.tier <= rodTier then
                    closest = fish
                    closestDist = dist
                end
            end
        end
    end

    if closest and closestDist < 3.0 then
        return closest
    end

    -- Fallback: pick random fish within tier range
    return nil, PickRandomFish(rodTier, baitTier or 0)
end

-- ============================================================================
-- CLEANUP
-- ============================================================================

AddEventHandler('onResourceStop', function(resourceName)
    if resourceName ~= GetCurrentResourceName() then return end
    for _, fish in pairs(underwaterFish) do
        if fish.handle and DoesEntityExist(fish.handle) then
            DeleteEntity(fish.handle)
        end
    end
    underwaterFish = {}
end)

-- Expose for main.lua
_G.GetNearestFishToBobber = GetNearestFishToBobber
_G.AttractFishToBobber = AttractFishToBobber
_G.ReleaseFishAttraction = ReleaseFishAttraction
_G.PickRandomFish = PickRandomFish
