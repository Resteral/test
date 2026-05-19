local drugToxicity = 0.0
local isOverdosing = false
local hasRansomEmpowerment = false

-- Add Toxicity Event
RegisterNetEvent('zh-oasis:client:addToxicity', function(amount)
    drugToxicity = math.min(100.0, drugToxicity + amount)
    lib.notify({ title = 'VITALS INGESTION', description = 'Chemical toxicity levels elevated (+' .. amount .. '%).', type = 'warning' })
end)

-- Set Toxicity Event
RegisterNetEvent('zh-oasis:client:setToxicity', function(amount)
    drugToxicity = amount
    lib.notify({ title = 'NEURAL VOLTAGE', description = 'Vitals forced to critical edge (' .. amount .. '%).', type = 'error' })
end)

-- Grant Ransom Empowerment (Locks Hunger & Thirst)
RegisterNetEvent('zh-oasis:client:grantRansomEmpowerment', function(duration)
    hasRansomEmpowerment = true
    
    -- Start subtle visual filter (cybernetic/neon chromatic aberration edge blur)
    AnimpostfxPlay('RaceTurbo', 0, true)
    
    CreateThread(function()
        Wait(duration * 1000)
        hasRansomEmpowerment = false
        AnimpostfxStop('RaceTurbo')
    end)
end)

-- HUD DATA LOOP
CreateThread(function()
    -- Configure Minimap
    SetRadarBigmapEnabled(false, false)
    SetRadarZoom(1100)
    
    -- Main Sync Loop
    while true do
        local ped = PlayerPedId()
        local player = PlayerId()
        
        -- Native Stats
        local health = (GetEntityHealth(ped) - 100)
        local armor = GetPedArmour(ped)
        local stamina = 100 - GetPlayerSprintStaminaRemaining(player)
        
        -- Toxicity Decay & Check
        if drugToxicity > 0.0 then
            drugToxicity = math.max(0.0, drugToxicity - 0.2) -- Decays by 0.2% every 500ms (0.4% per second)
        end

        -- Check if dead to clear toxicity
        if IsEntityDead(ped) then
            if isOverdosing then
                isOverdosing = false
                AnimpostfxStop('DrugsTrevorClownsFight')
            end
            if hasRansomEmpowerment then
                hasRansomEmpowerment = false
                AnimpostfxStop('RaceTurbo')
            end
            drugToxicity = 0.0
        end

        -- Overdose / Dying Logic: If toxicity reaches 100%
        if drugToxicity >= 100.0 and not IsEntityDead(ped) then
            if not isOverdosing then
                isOverdosing = true
                AnimpostfxPlay('DrugsTrevorClownsFight', 0, true)
                lib.notify({ title = 'NEURAL OVERLOAD', description = 'Toxicity levels critical! Internal systems failing.', type = 'error' })
            end
            
            -- Apply toxicity damage (5 HP every 500ms cycle)
            local currentHealth = GetEntityHealth(ped)
            SetEntityHealth(ped, math.max(0, currentHealth - 6))
            
            -- Strong screen shake
            ShakeGameplayCam('DEATH_FAIL_IN_EFFECT_SHAKE', 1.0)
        else
            if isOverdosing then
                isOverdosing = false
                AnimpostfxStop('DrugsTrevorClownsFight')
                lib.notify({ title = 'SYSTEMS STABILIZED', description = 'Toxicity clearing. Vitals returning to normal.', type = 'success' })
            end
        end

        -- Effects of Moderate/High Toxicity (less than 100)
        if drugToxicity > 60.0 and drugToxicity < 100.0 then
            ShakeGameplayCam('SMALL_EXPLOSION_SHAKE', drugToxicity / 200.0)
            SetWeaponRecoilShakeAmplitude(drugToxicity / 70.0)
        end
        
        -- QBX Status (Hunger/Thirst)
        local pd = exports.qbx_core:GetPlayerData()
        if pd and pd.metadata then
            local status = pd.metadata
            local hunger = status['hunger'] or 100
            local thirst = status['thirst'] or 100
            
            if hasRansomEmpowerment then
                hunger = 100
                thirst = 100
                if math.random(1, 10) == 5 then -- Sync once every 5 seconds on average
                    TriggerServerEvent('zh-oasis:server:setVitalsMax')
                end
            end
            
            -- Get Location Info
            local pos = GetEntityCoords(ped)
            local streetHash, crossingHash = GetStreetNameAtCoord(pos.x, pos.y, pos.z)
            local streetName = GetStreetNameFromHashKey(streetHash)
            local zoneLabel = GetNameOfZone(pos.x, pos.y, pos.z)
            local zoneName = GetLabelText(zoneLabel)
            
            local threatLevel = status['zh_threat_level'] or 0.0
            
            -- Update NUI if visible
            if hudVisible then
                SendNUIMessage({
                    action = 'updateHUD',
                    payload = {
                        health = health,
                        armor = armor,
                        stamina = stamina,
                        hunger = hunger,
                        thirst = thirst,
                        adrenaline = drugToxicity, -- Mapped to NUI's 4th bar
                        street = streetName,
                        zone = zoneName,
                        isBuffed = (GetEntityHealth(ped) > 150),
                        threatLevel = threatLevel
                    }
                })
            end
        end
        
        Wait(500)
    end
end)

-- MINIMAP POSITIONING (Alignment with our CSS HUD)
CreateThread(function()
    RequestStreamedTextureDict("circlemap", false)
    while not HasStreamedTextureDictLoaded("circlemap") do
        Wait(100)
    end

    AddReplaceTexture("platform:/textures/graphics", "radarmasksm", "circlemap", "radarmask_256")
    AddReplaceTexture("platform:/textures/graphics", "radarmasksm", "circlemap", "radarmasksm")

    SetMinimapClipType(1)
    SetMinimapComponentPosition('minimap', 'L', 'B', -0.010, -0.030, 0.180, 0.258)
    SetMinimapComponentPosition('minimap_mask', 'L', 'B', 0.0, 0.032, 0.101, 0.259)
    SetMinimapComponentPosition('minimap_blur', 'L', 'B', -0.01, 0.015, 0.252, 0.338)
    
    local minimap = RequestScaleformMovie("minimap")
    SetRadarBigmapEnabled(true, false)
    Wait(0)
    SetRadarBigmapEnabled(false, false)
end)

-- HUD Toggle Command
hudVisible = true

RegisterCommand('hud', function()
    hudVisible = not hudVisible
    
    SendNUIMessage({
        action = 'toggleHUD',
        payload = { visible = hudVisible }
    })
    
    DisplayRadar(hudVisible)
end, false)

