-- ============================================================================
-- ZH-DRUGLAB: Client Robbery System
-- Handles breaking into labs, lockpicking, safecracking, and stealing
-- ============================================================================

local isRobbing = false
local robberyTarget = nil

-- ============================================================================
-- LAB DISCOVERY - Find nearby labs to rob
-- ============================================================================

-- Radial menu or command to scan for labs
RegisterCommand('scanlab', function()
    ScanForLabs()
end, false)

function ScanForLabs()
    local playerCoords = GetEntityCoords(cache.ped)
    local nearbyLabs = {}

    for _, lab in pairs(Config.LabLocations) do
        local dist = #(playerCoords - lab.coords)
        if dist <= Config.Robbery.discoveryRadius then
            nearbyLabs[#nearbyLabs + 1] = {
                lab = lab,
                distance = dist,
            }
        end
    end

    if #nearbyLabs == 0 then
        Notify('No suspicious activity detected nearby', 'inform')
        return
    end

    -- Show discovered labs
    local options = {}
    for _, entry in pairs(nearbyLabs) do
        options[#options + 1] = {
            title = '📍 ' .. entry.lab.label,
            description = string.format('Distance: %.0fm | Risk: HIGH', entry.distance),
            icon = 'map-pin',
            onSelect = function()
                -- Set waypoint
                SetNewWaypoint(entry.lab.coords.x, entry.lab.coords.y)
                Notify('Waypoint set to ' .. entry.lab.label, 'inform')
            end,
        }
    end

    lib.registerContext({
        id = 'zh_scan_labs',
        title = '📡 Lab Scanner',
        options = options,
    })
    lib.showContext('zh_scan_labs')
end

-- ============================================================================
-- ROBBERY INITIATION
-- ============================================================================

-- Add robbery target to all lab entrances
CreateThread(function()
    while not LocalPlayer.state.isLoggedIn do
        Wait(500)
    end
    Wait(3000)

    for _, lab in pairs(Config.LabLocations) do
        exports.ox_target:addSphereZone({
            coords = lab.coords,
            radius = 2.0,
            debug = Config.Debug,
            options = {
                {
                    name = 'zh_rob_lab_' .. lab.id,
                    label = '🔓 Break In (Rob Lab)',
                    icon = 'fas fa-lock-open',
                    distance = 2.0,
                    onSelect = function()
                        TriggerEvent('zh-druglab:client:startRobbery', lab.id)
                    end,
                },
            },
        })
    end
end)

-- ============================================================================
-- ROBBERY FLOW
-- ============================================================================

RegisterNetEvent('zh-druglab:client:startRobbery', function(labId)
    if isRobbing then
        Notify('You are already robbing!', 'error')
        return
    end

    -- Find the lab config
    local targetLab = nil
    for _, lab in pairs(Config.LabLocations) do
        if lab.id == labId then
            targetLab = lab
            break
        end
    end

    if not targetLab then
        Notify('Invalid lab', 'error')
        return
    end

    -- Check for required item (lockpick)
    if Config.Robbery.requiredItem then
        local hasItem = exports.ox_inventory:Search('count', Config.Robbery.requiredItem)
        if not hasItem or hasItem < 1 then
            Notify('You need a ' .. Config.Robbery.requiredItem .. ' to break in', 'error')
            return
        end
    end

    -- Check cooldown with server
    TriggerServerEvent('zh-druglab:server:checkRobberyCooldown', labId)
end)

-- Server confirms robbery can proceed
RegisterNetEvent('zh-druglab:client:robberyApproved', function(labId)
    local targetLab = nil
    for _, lab in pairs(Config.LabLocations) do
        if lab.id == labId then
            targetLab = lab
            break
        end
    end
    if not targetLab then return end

    isRobbing = true
    robberyTarget = targetLab

    -- Alert notification
    PlayConfigSound(Config.Sounds.robberyStart)
    Notify('⚠️ Breaking into the lab... Stay focused!', 'inform')

    -- ============================
    -- PHASE 1: Lockpicking the door
    -- ============================
    Notify('Pick the lock to get inside...', 'inform')
    Wait(1000)

    -- Lockpicking animation
    local ped = cache.ped
    lib.requestAnimDict(Config.Anims.lockpicking.dict)
    TaskPlayAnim(ped, Config.Anims.lockpicking.dict, Config.Anims.lockpicking.anim, 8.0, -8.0, -1, 1, 0, false, false, false)

    -- Lockpick minigame using ox_lib skillCheck
    local lockSuccess = lib.skillCheck(
        {'easy', 'medium', 'medium'},
        {'w', 'a', 's', 'd'}
    )

    ClearPedTasks(ped)

    if not lockSuccess then
        PlayConfigSound(Config.Sounds.robberyFail)
        Notify('🔒 Lockpick broke! The lock held firm.', 'error')
        -- Consume lockpick
        TriggerServerEvent('zh-druglab:server:consumeLockpick')
        isRobbing = false
        robberyTarget = nil
        return
    end

    PlayConfigSound(Config.Sounds.minigameSuccess)
    Notify('🔓 Lock picked successfully!', 'success')
    Wait(500)

    -- Alert police
    if Config.Robbery.alertPolice then
        TriggerServerEvent('zh-druglab:server:alertPolice', labId)
    end

    -- ============================
    -- PHASE 2: Searching the lab
    -- ============================
    Notify('Search the lab for valuables...', 'inform')

    local searchSuccess = DoProgressBar(
        'Searching the lab...',
        Config.Anims.searching.duration,
        Config.Anims.searching
    )

    if not searchSuccess then
        Notify('Search interrupted!', 'error')
        isRobbing = false
        robberyTarget = nil
        return
    end

    -- ============================
    -- PHASE 3: Hacking the safe (NUI minigame)
    -- ============================
    Notify('Found a safe! Crack the combination...', 'inform')
    Wait(500)

    -- Use the safecracker-style minigame via NUI
    SendNUIMessage({
        action = 'startSafecracker',
        difficulty = Config.Robbery.safeDifficulty,
    })
    SetNuiFocus(true, true)

    -- Wait for NUI callback
    local safeResult = nil
    local safePromise = promise.new()

    RegisterNUICallback('safecrackerResult', function(data, cb)
        SetNuiFocus(false, false)
        safeResult = data.success
        safePromise:resolve(data.success)
        cb('ok')
    end)

    local cracked = Citizen.Await(safePromise)

    if not cracked then
        PlayConfigSound(Config.Sounds.robberyFail)
        Notify('❌ Failed to crack the safe! Alarm triggered!', 'error')
        -- Alert police more aggressively
        TriggerServerEvent('zh-druglab:server:alertPolice', labId, true) -- urgent
        isRobbing = false
        robberyTarget = nil
        return
    end

    PlayConfigSound(Config.Sounds.minigameSuccess)
    Notify('✅ Safe cracked!', 'success')
    Wait(500)

    -- ============================
    -- PHASE 4: Grabbing loot (multiple grab animations)
    -- ============================
    Notify('Grab everything you can!', 'inform')

    local grabCount = 0
    local maxGrabs = math.random(2, Config.Robbery.maxStealableItems)

    for i = 1, maxGrabs do
        -- Each grab requires a quick skillcheck to simulate urgency
        local grabSuccess = lib.skillCheck({'easy', 'easy'}, {'w', 'a', 's', 'd'})

        if not grabSuccess then
            Notify('Fumbled! Moving on...', 'error')
            -- Skip this grab but continue
            goto continue
        end

        -- Grab animation
        local grabbed = DoProgressBar(
            string.format('Grabbing loot (%d/%d)...', i, maxGrabs),
            Config.Robbery.robberAnimTime * 1000,
            Config.Anims.robbing
        )

        if not grabbed then
            Notify('Had to stop grabbing!', 'error')
            break
        end

        grabCount = grabCount + 1

        ::continue::
    end

    -- ============================
    -- PHASE 5: Complete robbery
    -- ============================
    if grabCount > 0 then
        PlayConfigSound(Config.Sounds.robberySuccess)
        TriggerServerEvent('zh-druglab:server:completeRobbery', labId, grabCount)
    else
        Notify('Left empty handed!', 'error')
    end

    isRobbing = false
    robberyTarget = nil
end)

-- ============================================================================
-- ROBBERY COOLDOWN / DENIAL
-- ============================================================================

RegisterNetEvent('zh-druglab:client:robberyDenied', function(reason)
    Notify(reason or 'Cannot rob this lab right now', 'error')
end)

-- ============================================================================
-- ROBBERY SUCCESS FEEDBACK
-- ============================================================================

RegisterNetEvent('zh-druglab:client:robberyComplete', function(loot)
    if not loot or #loot == 0 then
        Notify('The lab was empty - nothing to steal!', 'inform')
        return
    end

    local lootText = {}
    for _, item in pairs(loot) do
        lootText[#lootText + 1] = item.amount .. 'x ' .. item.label
    end

    Notify('💰 Score! Stole: ' .. table.concat(lootText, ', '), 'success')

    -- NUI loot display
    SendNUIMessage({
        action = 'showLootScreen',
        loot = loot,
    })
end)

-- ============================================================================
-- OWNER NOTIFICATION (when someone robs your lab)
-- ============================================================================

RegisterNetEvent('zh-druglab:client:labRobbed', function(labId)
    local labLabel = 'Unknown'
    for _, lab in pairs(Config.LabLocations) do
        if lab.id == labId then
            labLabel = lab.label
            break
        end
    end

    Notify('⚠️ YOUR LAB IS BEING ROBBED! (' .. labLabel .. ')', 'error')

    -- Flash screen red
    SendNUIMessage({
        action = 'robberyAlert',
        labName = labLabel,
    })
end)

-- ============================================================================
-- POLICE BLIP (triggered from server for on-duty police)
-- ============================================================================

RegisterNetEvent('zh-druglab:client:policeBlip', function(coords, urgent)
    if not coords then return end

    local blip = AddBlipForCoord(coords.x, coords.y, coords.z)
    SetBlipSprite(blip, urgent and 161 or 366)
    SetBlipColour(blip, urgent and 1 or 2)
    SetBlipScale(blip, 1.2)
    SetBlipFlashes(blip, true)
    SetBlipAsShortRange(blip, false)
    BeginTextCommandSetBlipName('STRING')
    AddTextComponentString(urgent and '🚨 Break-In (Urgent)' or '📡 Suspicious Activity')
    EndTextCommandSetBlipName(blip)

    -- Remove blip after 2 minutes
    SetTimeout(120000, function()
        if DoesBlipExist(blip) then
            RemoveBlip(blip)
        end
    end)
end)

-- Prevent robbery actions when not in robbery state
AddEventHandler('onResourceStop', function(resource)
    if resource ~= GetCurrentResourceName() then return end
    isRobbing = false
    robberyTarget = nil
end)
