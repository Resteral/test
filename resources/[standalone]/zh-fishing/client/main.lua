-- ZH-Fishing: Main Casting, Reeling & NUI Logic
local IsFishing = false
local currentRod = nil
local rodProp = nil
local bobberObj = nil
local bobberCoords = nil
local fishingState = 'idle'   -- idle, casting, waiting, nibble, reeling
local biteTimer = nil
local caughtFish = nil

-- Check player's rod
local function GetEquippedRod()
    for _, rod in ipairs(Config.Rods) do
        if exports.ox_inventory:Search('count', rod.item) > 0 then
            return rod
        end
    end
    return nil
end

local function GetEquippedBait()
    for _, bait in ipairs(Config.Bait) do
        if exports.ox_inventory:Search('count', bait.item) > 0 then
            return bait
        end
    end
    return nil
end

-- Spawn rod prop in hand
local function AttachRodProp(ped)
    local model = GetHashKey(Config.Mechanics.rodModel)
    RequestModel(model)
    while not HasModelLoaded(model) do Wait(10) end
    rodProp = CreateObject(model, 0, 0, 0, true, true, false)
    AttachEntityToEntity(rodProp, ped, GetPedBoneIndex(ped, Config.Mechanics.rodBone),
        Config.Mechanics.rodOffset.x, Config.Mechanics.rodOffset.y, Config.Mechanics.rodOffset.z,
        Config.Mechanics.rodRotation.x, Config.Mechanics.rodRotation.y, Config.Mechanics.rodRotation.z,
        true, true, false, true, 1, true)
    SetModelAsNoLongerNeeded(model)
end

local function RemoveRodProp()
    if rodProp and DoesEntityExist(rodProp) then DeleteEntity(rodProp) end
    rodProp = nil
end

local function SpawnBobber(coords)
    local model = GetHashKey(Config.Mechanics.bobberModel)
    RequestModel(model)
    while not HasModelLoaded(model) do Wait(10) end
    bobberObj = CreateObject(model, coords.x, coords.y, coords.z, false, false, false)
    SetEntityCollision(bobberObj, false, false)
    PlaceObjectOnGroundProperly(bobberObj)
    SetModelAsNoLongerNeeded(model)
    bobberCoords = coords
end

local function RemoveBobber()
    if bobberObj and DoesEntityExist(bobberObj) then DeleteEntity(bobberObj) end
    bobberObj = nil
    bobberCoords = nil
end

-- Cast the line
local function StartCast()
    if fishingState ~= 'idle' then return end
    local ped = PlayerPedId()
    fishingState = 'casting'
    IsFishing = true

    -- Play cast animation
    local anims = Config.Mechanics.castAnims
    RequestAnimDict(anims.prepare.dict)
    while not HasAnimDictLoaded(anims.prepare.dict) do Wait(10) end
    TaskPlayAnim(ped, anims.prepare.dict, anims.prepare.clip, 2.0, 2.0, 2000, 49, 0, false, false, false)
    Wait(1500)

    -- Get cast destination (forward from player)
    local fwd = GetEntityForwardVector(ped)
    local pedCoords = GetEntityCoords(ped)
    local castDist = math.min(currentRod.maxCastDistance, 20.0)
    local targetCoords = vector3(
        pedCoords.x + fwd.x * castDist,
        pedCoords.y + fwd.y * castDist,
        pedCoords.z
    )

    -- Check for water at target
    local waterZ = 0.0
    local inWater = GetWaterHeight(targetCoords.x, targetCoords.y, 100.0, waterZ)

    SpawnBobber(targetCoords)

    -- Play idle fishing anim
    RequestAnimDict(anims.idle.dict)
    while not HasAnimDictLoaded(anims.idle.dict) do Wait(10) end
    TaskPlayAnim(ped, anims.idle.dict, anims.idle.clip, 1.0, -1.0, -1, 1, 0, false, false, false)

    fishingState = 'waiting'

    local bait = GetEquippedBait()
    local baitTier = bait and bait.tierBonus or 0

    if bobberCoords then
        AttractFishToBobber(bobberCoords, baitTier)
    end

    -- Open NUI waiting state
    SendNUIMessage({ action = 'showFishing', state = 'waiting' })

    -- Nibble timer
    local delay = math.random(Config.Mechanics.nibbleDelay.min * 1000, Config.Mechanics.nibbleDelay.max * 1000)
    biteTimer = delay
end

-- Fish bites
local function TriggerBite()
    if fishingState ~= 'waiting' then return end
    fishingState = 'nibble'

    local ped = PlayerPedId()
    local bait = GetEquippedBait()
    local baitTier = bait and bait.tierBonus or 0

    caughtFish = PickRandomFish(currentRod.tier, baitTier)

    -- Bobber animation (dunk)
    if bobberObj and DoesEntityExist(bobberObj) then
        SetEntityCoordsNoOffset(bobberObj,
            bobberCoords.x, bobberCoords.y, bobberCoords.z - 0.3, false, false, false)
    end

    -- Notify NUI
    SendNUIMessage({ action = 'showFishing', state = 'bite', fish = caughtFish })

    -- Shake controller if supported
    SetControlNormal(0, 172, 1.0)

    -- React window
    local reacted = false
    local windowStart = GetGameTimer()
    while GetGameTimer() - windowStart < Config.Mechanics.hookWindow * 1000 do
        if IsControlJustPressed(0, 51) or IsControlJustPressed(0, 241) then -- E or scroll up
            reacted = true
            break
        end
        Wait(0)
    end

    if reacted then
        StartReel()
    else
        -- Missed
        fishingState = 'idle'
        caughtFish = nil
        RemoveBobber()
        SendNUIMessage({ action = 'showFishing', state = 'missed' })
        exports.qbx_core:Notify("The fish got away!", "error")
        Wait(1500)
        SendNUIMessage({ action = 'hideFishing' })
    end
end

-- Reel in mini-game
local function StartReel()
    fishingState = 'reeling'
    local tension = 0.0
    local progress = 0.0
    local tier = caughtFish and caughtFish.tier or 1
    local duration = (Config.Mechanics.reelMinigameDuration.min + tier * 3.0) * 1000
    local startTime = GetGameTimer()

    SendNUIMessage({ action = 'showFishing', state = 'reeling', fishName = caughtFish and caughtFish.name or 'Unknown' })

    while fishingState == 'reeling' do
        local dt = GetFrameTime()

        -- Reel input
        if IsControlPressed(0, 51) or IsControlPressed(0, 241) then
            tension = tension + Config.Mechanics.tensionReelGain * dt
            progress = progress + 2.0 * dt
        end

        -- Fish pulls back
        tension = tension + (Config.Mechanics.tensionFishPull * tier * dt)
        tension = tension - Config.Mechanics.tensionDecay * dt
        tension = math.max(0, math.min(tension, Config.Mechanics.tensionMax))

        -- Update NUI bar
        SendNUIMessage({
            action = 'updateReel',
            tension = tension / Config.Mechanics.tensionMax,
            progress = progress / (duration / 1000)
        })

        -- Line snapped
        if tension >= Config.Mechanics.lineSnapThreshold then
            fishingState = 'idle'
            SendNUIMessage({ action = 'showFishing', state = 'snapped' })
            exports.qbx_core:Notify("Line snapped! Fish escaped.", "error")
            break
        end

        -- Caught!
        if progress >= (duration / 1000) then
            fishingState = 'idle'
            FinishCatch()
            break
        end

        Wait(0)
    end

    RemoveBobber()
    ReleaseFishAttraction()
end

function FinishCatch()
    if not caughtFish then return end

    local ped = PlayerPedId()
    local anims = Config.Mechanics.castAnims
    RequestAnimDict(anims.catch.dict)
    while not HasAnimDictLoaded(anims.catch.dict) do Wait(10) end
    TaskPlayAnim(ped, anims.catch.dict, anims.catch.clip, 3.0, 3.0, 2000, 49, 0, false, false, false)

    -- Award fish via server
    TriggerServerEvent('zh-fishing:server:catchFish', caughtFish.id, caughtFish.tier, caughtFish.price)

    -- Show success NUI
    SendNUIMessage({ action = 'showFishing', state = 'caught', fish = caughtFish })
    Wait(3000)
    SendNUIMessage({ action = 'hideFishing' })

    caughtFish = nil
end

-- Stop fishing
local function StopFishing()
    IsFishing = false
    fishingState = 'idle'
    caughtFish = nil
    local ped = PlayerPedId()
    ClearPedTasks(ped)
    RemoveRodProp()
    RemoveBobber()
    ReleaseFishAttraction()
    SendNUIMessage({ action = 'hideFishing' })
    exports.qbx_core:Notify("Packed up your gear.", "inform")
end

-- Main fishing loop
local function FishingLoop()
    while IsFishing do
        if fishingState == 'waiting' and biteTimer then
            biteTimer = biteTimer - GetFrameTime() * 1000
            if biteTimer <= 0 then
                biteTimer = nil
                TriggerBite()
            end
        end

        -- Cancel fishing
        if IsControlJustPressed(0, 202) then -- Backspace/cancel
            StopFishing()
            break
        end

        Wait(0)
    end
end

-- Useable rod items
for _, rod in ipairs(Config.Rods) do
    local rodData = rod
    exports.qbx_core:CreateUseableItem(rod.item, function()
        if IsFishing then
            StopFishing()
            return
        end

        local ped = PlayerPedId()
        if IsPedInAnyVehicle(ped) then
            exports.qbx_core:Notify("You can't fish from inside a vehicle.", "error")
            return
        end

        currentRod = rodData
        AttachRodProp(ped)
        IsFishing = true
        fishingState = 'idle'

        exports.qbx_core:Notify(string.format("%s equipped. Face the water and press [E] to cast.", rod.name), "success")

        CreateThread(function()
            while IsFishing do
                if fishingState == 'idle' then
                    if IsControlJustPressed(0, 51) then -- E
                        StartCast()
                    end
                    if IsControlJustPressed(0, 202) then -- Backspace
                        StopFishing()
                        break
                    end
                end
                Wait(0)
            end
        end)

        FishingLoop()
    end)
end

-- Sell fish at NPCs
RegisterNetEvent('zh-fishing:client:openSellMenu', function()
    TriggerServerEvent('zh-fishing:server:getSellableInventory')
end)

-- ============================================================================
-- NPC SPAWNING (Shops & Markets)
-- ============================================================================
local spawnedPeds = {}

local function CreateFishingNPCs()
    -- Create Sell Market NPCs
    for i, location in ipairs(Config.SellLocations) do
        local point = lib.points.new({
            coords = location.coords,
            distance = 30,
        })

        function point:onEnter()
            lib.requestModel(location.model)
            local ped = CreatePed(0, location.model, self.coords.x, self.coords.y, self.coords.z - 1.0, location.heading, false, false)
            FreezeEntityPosition(ped, true)
            SetEntityInvincible(ped, true)
            SetBlockingOfNonTemporaryEvents(ped, true)
            TaskStartScenarioInPlace(ped, "WORLD_HUMAN_STAND_MOBILE", 0, true)

            exports.ox_target:addLocalEntity(ped, {
                {
                    name = 'fishing_sell_' .. i,
                    icon = 'fas fa-fish',
                    label = 'Sell All Fish',
                    onSelect = function()
                        TriggerServerEvent('zh-fishing:server:sellAllFish')
                    end
                }
            })
            spawnedPeds[ped] = true
        end

        function point:onExit()
            for ped, _ in pairs(spawnedPeds) do
                if DoesEntityExist(ped) and GetEntityCoords(ped) == location.coords then
                    DeletePed(ped)
                    spawnedPeds[ped] = nil
                end
            end
        end
    end

    -- Create Bait & Tackle Shop NPCs
    for i, shop in ipairs(Config.ShopLocations) do
        local point = lib.points.new({
            coords = shop.coords,
            distance = 30,
        })

        function point:onEnter()
            lib.requestModel(shop.model)
            local ped = CreatePed(0, shop.model, self.coords.x, self.coords.y, self.coords.z - 1.0, shop.heading, false, false)
            FreezeEntityPosition(ped, true)
            SetEntityInvincible(ped, true)
            SetBlockingOfNonTemporaryEvents(ped, true)
            TaskStartScenarioInPlace(ped, "WORLD_HUMAN_STAND_IMPATIENT", 0, true)

            exports.ox_target:addLocalEntity(ped, {
                {
                    name = 'fishing_shop_' .. i,
                    icon = 'fas fa-shopping-basket',
                    label = 'Browse Tackle Shop',
                    onSelect = function()
                        -- Assuming a shop event or ox_inventory shop
                        exports.ox_inventory:openInventory('shop', { type = 'FishingShop', id = i })
                    end
                }
            })
            spawnedPeds[ped] = true
        end

        function point:onExit()
            for ped, _ in pairs(spawnedPeds) do
                if DoesEntityExist(ped) and GetEntityCoords(ped) == shop.coords then
                    DeletePed(ped)
                    spawnedPeds[ped] = nil
                end
            end
        end
    end
end

CreateThread(function()
    CreateFishingNPCs()
end)

AddEventHandler('onResourceStop', function(resource)
    if resource ~= GetCurrentResourceName() then return end
    for ped, _ in pairs(spawnedPeds) do
        if DoesEntityExist(ped) then DeletePed(ped) end
    end
end)
