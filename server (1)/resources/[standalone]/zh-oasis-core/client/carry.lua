local carryingProp = nil
local carryingItem = nil

-- List of heavy items and their prop models
local heavyProps = {
    ['bitcoin_miner'] = `v_res_tre_serverrack`,
    ['heavy_crate'] = `prop_box_wood02a_pu`,
    ['industrial_tire'] = `prop_wheel_tyre`,
    ['money_laundry_machine'] = `prop_washer_01`,
    ['drug_table'] = `bkr_prop_weed_table_01a`,
    ['crafting_bench'] = `crafting_bench`
}

-- Items managed by new-shit persistent prop system (saved to DB)
local persistentItems = {
    ['crafting_bench'] = true,
    ['bitcoin_miner']  = true,
    ['drug_table']     = true,
}

function StartCarryingHeavyProp(itemName, modelHash)
    if carryingProp then return end

    RequestModel(modelHash)
    while not HasModelLoaded(modelHash) do Wait(10) end

    local ped = PlayerPedId()
    local coords = GetEntityCoords(ped)
    
    carryingProp = CreateObject(modelHash, coords.x, coords.y, coords.z, true, true, true)
    carryingItem = itemName
    
    RequestAnimDict("anim@heists@box_carry@")
    while not HasAnimDictLoaded("anim@heists@box_carry@") do Wait(10) end
    
    TaskPlayAnim(ped, "anim@heists@box_carry@", "idle", 8.0, -8.0, -1, 49, 0, false, false, false)
    
    -- Generic attachment offsets for heavy items
    AttachEntityToEntity(carryingProp, ped, GetPedBoneIndex(ped, 60309), 0.0, 0.5, 0.2, 0.0, 0.0, 0.0, true, true, false, true, 1, true)
    
    CreateThread(function()
        while carryingProp do
            Wait(0)
            DisableControlAction(0, 21, true) -- sprint
            DisableControlAction(0, 22, true) -- jump
            DisableControlAction(0, 24, true) -- attack
            DisableControlAction(0, 25, true) -- aim
            
            lib.showTextUI('[E] Place Down | [X] Put Away / Drop')
            
            if not IsEntityPlayingAnim(ped, "anim@heists@box_carry@", "idle", 3) then
                TaskPlayAnim(ped, "anim@heists@box_carry@", "idle", 8.0, -8.0, -1, 49, 0, false, false, false)
            end

            if IsControlJustPressed(0, 38) then -- E to place
                PlaceHeavyProp()
            elseif IsControlJustPressed(0, 73) then -- X to pocket/drop
                PutAwayHeavyProp(itemName)
            end
        end
    end)
end

function PlaceHeavyProp()
    local ped  = PlayerPedId()
    ClearPedTasks(ped)
    lib.hideTextUI()

    if carryingProp then
        local itemName = carryingItem

        if persistentItems[itemName] then
            -- Hand off to new-shit for DB persistence + network sync
            -- new-shit will spawn the networked version; delete this local prop
            local c       = GetEntityCoords(carryingProp)
            local heading = GetEntityHeading(carryingProp)
            DeleteEntity(carryingProp)
            carryingProp = nil
            carryingItem = nil
            -- Server removes item from inventory and saves to DB
            TriggerServerEvent('new-shit:server:placeProp',
                itemName,
                { x = c.x, y = c.y, z = c.z },
                heading,
                'world')
        else
            -- Non-persistent: just place locally as before
            DetachEntity(carryingProp, true, true)
            PlaceObjectOnGroundProperly(carryingProp)
            FreezeEntityPosition(carryingProp, true)
            carryingProp = nil
            carryingItem = nil
        end
    end
end

function PutAwayHeavyProp(itemName)
    local ped = PlayerPedId()
    ClearPedTasks(ped)
    lib.hideTextUI()
    
    if carryingProp then
        DeleteEntity(carryingProp)
        carryingProp = nil
        carryingItem = nil
        
        -- Try to put it back into the inventory
        TriggerServerEvent('zh-oasis:server:returnHeavyItem', itemName)
    end
end

-- Export for items.lua to use when the item is "used" from the pocket
exports('useHeavyItem', function(data, slot)
    local itemName = data.name
    local model = heavyProps[itemName]
    
    if model then
        -- Tell server to remove the item from the pocket
        TriggerServerEvent('zh-oasis:server:removeHeavyItem', itemName, slot.slot)
        
        -- Start carrying the physical prop
        StartCarryingHeavyProp(itemName, model)
    end
end)

-- Setup ox_target for these heavy props globally
CreateThread(function()
    for itemName, modelHash in pairs(heavyProps) do
        exports.ox_target:addModel(modelHash, {
            {
                name = 'pickup_heavy_' .. itemName,
                icon = 'fas fa-hand-holding',
                label = 'Pick Up ' .. itemName,
                onSelect = function(data)
                    -- Delete the world prop
                    local entity = data.entity
                    if DoesEntityExist(entity) then
                        local coords = GetEntityCoords(entity)
                        TriggerServerEvent('zh-oasis:server:deletePlacedProp', NetworkGetNetworkIdFromEntity(entity))
                        -- Fallback delete locally if server event is slow
                        DeleteEntity(entity)
                        -- Start carrying it
                        StartCarryingHeavyProp(itemName, modelHash)
                    end
                end
            }
        })
    end
end)

-- Prevent walking if heavy item is in the pocket inventory
local hasHeavyItemInPocket = false

CreateThread(function()
    while true do
        Wait(1000)
        local hasHeavy = false
        
        -- Get all items from player inventory safely
        local success, items = pcall(function() return exports.ox_inventory:Search('slots') end)
        if success and items then
            for _, item in pairs(items) do
                if item and item.name and heavyProps[item.name] then
                    hasHeavy = true
                    break
                end
            end
        end
        
        hasHeavyItemInPocket = hasHeavy
    end
end)

CreateThread(function()
    local textShowing = false
    while true do
        Wait(0)
        if hasHeavyItemInPocket and not carryingProp then
            DisableControlAction(0, 30, true) -- Move LR
            DisableControlAction(0, 31, true) -- Move UD
            DisableControlAction(0, 21, true) -- Sprint
            DisableControlAction(0, 22, true) -- Jump
            
            if not textShowing then
                lib.showTextUI('Item is too heavy! Open inventory and USE it to carry, or drop it.')
                textShowing = true
            end
        else
            if textShowing and not carryingProp then
                lib.hideTextUI()
                textShowing = false
            end
            Wait(500)
        end
    end
end)

-- ─────────────────────────────────────────────────────────────────────────────
-- BODY CARRY SYSTEM
-- Carry downed / dead players on your shoulder.
-- ─────────────────────────────────────────────────────────────────────────────

local carryingBody  = false
local carriedPlayer = nil
local carriedPed    = nil
local beingCarried  = false

local CARRY_DICT  = 'anim@escape@cop_drag'
local CARRY_CLIP  = 'idle_a'
local VICTIM_DICT = 'missambulance'
local VICTIM_CLIP = 'victim_carried_idle'

-- ─────────────────────────────────────────────────
-- START CARRYING A BODY
-- ─────────────────────────────────────────────────
local function StartCarryingBody(targetServerId)
    if carryingBody or carryingProp then return end

    local targetPlayer = GetPlayerFromServerId(targetServerId)
    local targetPed    = GetPlayerPed(targetPlayer)
    if not DoesEntityExist(targetPed) then return end

    carryingBody  = true
    carriedPlayer = targetServerId
    carriedPed    = targetPed

    local myPed = PlayerPedId()

    RequestAnimDict(CARRY_DICT)
    while not HasAnimDictLoaded(CARRY_DICT) do Wait(10) end

    -- Tell target they are being carried
    TriggerServerEvent('zh-oasis:server:setBeingCarried', targetServerId, true)

    -- Shoulder carry anim on self
    TaskPlayAnim(myPed, CARRY_DICT, CARRY_CLIP, 8.0, -8.0, -1, 49, 0, false, false, false)

    -- Attach target ped to right-shoulder bone
    AttachEntityToEntity(
        targetPed, myPed,
        GetPedBoneIndex(myPed, 24818),
        0.35, 0.65, 0.2,
        0.0, 0.0, 0.0,
        true, true, false, true, 1, true
    )

    -- Tell target client to play victim anim
    TriggerServerEvent('zh-oasis:server:forceBodyAnim', targetServerId, VICTIM_DICT, VICTIM_CLIP)

    CreateThread(function()
        while carryingBody do
            Wait(0)
            DisableControlAction(0, 21, true)
            DisableControlAction(0, 24, true)
            DisableControlAction(0, 25, true)
            lib.showTextUI('[G] Lay Down Gently  |  [X] Drop Roughly')

            if IsControlJustPressed(0, 47) then    -- G
                StopCarryingBody(false)
            elseif IsControlJustPressed(0, 73) then -- X
                StopCarryingBody(true)
            end
        end
        lib.hideTextUI()
    end)
end

-- ─────────────────────────────────────────────────
-- STOP CARRYING A BODY
-- ─────────────────────────────────────────────────
function StopCarryingBody(rough)
    if not carryingBody then return end

    local myPed    = PlayerPedId()
    local target   = carriedPed
    local targetId = carriedPlayer

    if target and DoesEntityExist(target) then
        DetachEntity(target, true, rough)
        if rough then
            local fwd = GetEntityForwardVector(myPed)
            SetEntityVelocity(target, fwd.x * 3.0, fwd.y * 3.0, 1.5)
            SetPedToRagdoll(target, 2000, 2000, 0, false, false, false)
        else
            PlaceObjectOnGroundProperly(target)
        end
    end

    TriggerServerEvent('zh-oasis:server:setBeingCarried', targetId, false)
    ClearPedTasks(myPed)

    carryingBody  = false
    carriedPlayer = nil
    carriedPed    = nil
end

-- ─────────────────────────────────────────────────
-- VICTIM-SIDE: receive carry state
-- ─────────────────────────────────────────────────
RegisterNetEvent('zh-oasis:client:setBeingCarried', function(state)
    beingCarried = state
    if state then
        CreateThread(function()
            while beingCarried do
                Wait(0)
                DisableAllControlActions(0)
            end
        end)
    end
end)

RegisterNetEvent('zh-oasis:client:forceBodyAnim', function(dict, clip)
    RequestAnimDict(dict)
    while not HasAnimDictLoaded(dict) do Wait(10) end
    TaskPlayAnim(cache.ped, dict, clip, 8.0, -8.0, -1, 49, 0, false, false, false)
end)

-- ─────────────────────────────────────────────────
-- OX_TARGET: Carry Body on downed players
-- ─────────────────────────────────────────────────
CreateThread(function()
    local registered = {}

    while true do
        Wait(1000)
        if not carryingBody then
            local myPed    = PlayerPedId()
            local myCoords = GetEntityCoords(myPed)

            for _, playerId in ipairs(GetActivePlayers()) do
                local tPed = GetPlayerPed(playerId)
                if tPed ~= myPed and DoesEntityExist(tPed) then
                    local serverId = GetPlayerServerId(playerId)
                    local dist     = #(myCoords - GetEntityCoords(tPed))
                    local state    = Player(playerId).state
                    local isDowned = IsEntityDead(tPed)
                        or state.isLaststand == true
                        or state.isDead == true

                    if isDowned and dist < 12.0 and not registered[tPed] then
                        exports.ox_target:addLocalEntity(tPed, {
                            {
                                name     = 'carry_body_' .. serverId,
                                icon     = 'fas fa-person-carry-box',
                                label    = 'Carry Body',
                                distance = 2.0,
                                onSelect = function()
                                    StartCarryingBody(serverId)
                                end
                            }
                        })
                        registered[tPed] = true
                    elseif not isDowned and registered[tPed] then
                        exports.ox_target:removeLocalEntity(tPed)
                        registered[tPed] = nil
                    end
                end
            end
        end
    end
end)
