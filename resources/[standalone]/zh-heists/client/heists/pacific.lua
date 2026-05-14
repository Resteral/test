-- Pacific Standard Siege (Elite Edition)
local pacificCoords = vec3(255.0, 225.0, 101.0)
local cameraTerminal = vec3(241.1, 230.1, 106.3) -- Outside near the side entrance
local frontTerminal = vec3(262.1, 223.1, 101.7)
local firstGate = vec3(257.4, 220.2, 101.7)
local vaultDoor = vec3(263.2, 214.3, 101.7)
local cashStacks = {
    vec3(263.7, 213.3, 101.7),
    vec3(265.1, 213.4, 101.7),
    vec3(265.9, 212.1, 101.7)
}

local isHeistActive = false
local camerasHacked = false

CreateThread(function()
    -- Initial Guard Detail
    SpawnTacticalGuards(pacificCoords, "s_m_m_chemsec_01", "WEAPON_CARBINERIFLE", 6, "HATES_PLAYER")
    
    -- Target: Camera Terminal (External)
    exports.ox_target:addBoxZone({
        coords = cameraTerminal,
        size = vec3(0.8, 0.8, 1.5),
        rotation = 0,
        debug = false,
        options = {
            {
                label = "Hack Bank Cameras",
                icon = "fas fa-video-slash",
                onSelect = function()
                    HackCameras()
                end
            }
        }
    })

    -- Target: Front Terminal (Bypass Security Grid)
    exports.ox_target:addBoxZone({
        coords = frontTerminal,
        size = vec3(0.6, 0.6, 1.2),
        rotation = 340,
        debug = false,
        options = {
            {
                label = "Bypass Security Grid",
                icon = "fas fa-laptop-code",
                onSelect = function()
                    BypassSecurity()
                end
            }
        }
    })
end)

function HackCameras()
    local hasUSB = exports.ox_inventory:Search('slots', 'usb_tier3')
    local validUSB = false

    for _, slot in pairs(hasUSB) do
        if slot.metadata and slot.metadata.program == "camera_bypass" then
            validUSB = true
            break
        end
    end

    if not validUSB then
        exports.qbx_core:Notify("You need a Tier 3 USB with the 'Camera Bypass' program!", "error")
        return
    end

    if lib.progressBar({ duration = 15000, label = 'Uploading Bypass Program...', useWhileDead = false, canCancel = true, anim = { dict = 'anim@heists@prison_heiststation@ig_2_proxy', clip = 'hack_loop' }, disable = { move = true } }) then
        local success = lib.skillCheck({'hard', 'hard'}, {'1', '2', '3', '4'})
        if success then
            camerasHacked = true
            exports.qbx_core:Notify("Cameras neutralized. External feed looping.", "success")
            -- Visual effect of success
            TriggerEvent('zh-heists:client:showCameraFeed', 'pacific_external')
        else
            exports.qbx_core:Notify("Bypass Failed! System trace detected.", "error")
        end
    end
end

function BypassSecurity()
    if isHeistActive then return end
    
    local hasLaptop = exports.ox_inventory:Search('count', 'hacking_laptop')
    if hasLaptop < 1 then
        exports.qbx_core:Notify("Hacking Laptop required for terminal access.", "error")
        return
    end

    if not camerasHacked then
        exports.qbx_core:Notify("Warning: Camera systems still active. Probability of failure high.", "inform")
    end

    if lib.progressBar({ duration = 20000, label = 'Bypassing Security Grid...', useWhileDead = false, canCancel = true, anim = { dict = 'anim@heists@ornate_bank@hack', clip = 'hack_loop' }, disable = { move = true } }) then
        local difficulty = camerasHacked and {'medium', 'medium'} or {'hard', 'hard', 'hard', 'hard'}
        local success = lib.skillCheck(difficulty, {'w', 'a', 's', 'd'})
        
        if success then
            isHeistActive = true
            exports.qbx_core:Notify("SECURITY COMPROMISED. Thermal doors unlocked.", "success")
            TriggerServerEvent('zh-heist:server:startPacificAlarm')
            EnableVaultTargets()
        else
            exports.qbx_core:Notify("Hacking Failed! Local lockdown initiated.", "error")
            SpawnTacticalGuards(pacificCoords, "s_m_m_security_01", "WEAPON_SMG", 4, "HATES_PLAYER")
        end
    end
end

function EnableVaultTargets()
    -- Gate 1 (Thermite)
    exports.ox_target:addBoxZone({
        coords = firstGate,
        size = vec3(1.5, 0.5, 3.0),
        rotation = 70,
        options = {
            {
                label = "Burn Through Lock",
                icon = "fas fa-fire",
                items = "thermite",
                onSelect = function()
                    BreachGate(firstGate)
                end
            }
        }
    })
end

function BreachGate(coords)
    -- If it's the main vault door, use the drilling puzzle
    if #(coords - vaultDoor) < 2.0 then
        exports.qbx_core:Notify("VAULT CORE DETECTED. Manual drilling required.", "inform")
        StartDrillingMinigame(function(success)
            if success then
                TriggerServerEvent('zh-heist:server:openPacificGate', coords)
                exports.qbx_core:Notify("Vault core breached! Secure the assets.", "success")
                EnableLooting()
            else
                exports.qbx_core:Notify("Drill failure. Equipment damaged.", "error")
            end
        end)
        return
    end

    -- Regular gates use thermite
    if lib.progressBar({ duration = 15000, label = 'Setting Thermite...', useWhileDead = false, canCancel = true, anim = { dict = 'anim@heists@ornate_bank@thermal_charge', clip = 'thermal_charge' }, disable = { move = true } }) then
        exports.ox_inventory:useItem('thermite')
        Wait(5000) -- Wait for "burn"
        TriggerServerEvent('zh-heist:server:openPacificGate', coords)
        exports.qbx_core:Notify("Gate breached! Move to the next sector.", "success")
        
        -- Add next gate target (Main Vault)
        exports.ox_target:addBoxZone({
            coords = vaultDoor,
            size = vec3(1.5, 0.5, 3.0),
            rotation = 70,
            options = {
                {
                    label = "Breach Vault Door (Drill)",
                    icon = "fas fa-fire",
                    items = "drill",
                    onSelect = function()
                        BreachGate(vaultDoor)
                    end
                }
            }
        })
    end
end

local drillCallback = nil

function StartDrillingMinigame(cb)
    drillCallback = cb
    SetNuiFocus(true, true)
    SendNUIMessage({ action = 'start' })
end

RegisterNUICallback('drillResult', function(data, cb)
    SetNuiFocus(false, false)
    if drillCallback then
        drillCallback(data.success)
        drillCallback = nil
    end
    cb('ok')
end)

function EnableLooting()
    for i, coords in ipairs(cashStacks) do
        exports.ox_target:addBoxZone({
            coords = coords,
            size = vec3(1.0, 1.0, 1.0),
            options = {
                {
                    label = "Grab Cash Stack",
                    icon = "fas fa-hand-holding-dollar",
                    onSelect = function()
                        LootStack(i, coords)
                    end
                }
            }
        })
    end

    -- Deposit System Terminal (Wall Mounted)
    exports.ox_target:addBoxZone({
        coords = vec3(261.9, 215.1, 101.7), -- Wall panel between boxes
        size = vec3(0.4, 0.4, 1.0),
        rotation = 70,
        options = {
            {
                label = "Hack Deposit Security Grid",
                icon = "fas fa-laptop-code",
                items = "hacking_laptop",
                onSelect = function()
                    HackDepositGrid()
                end
            }
        }
    })
end

function HackDepositGrid()
    if lib.progressBar({ duration = 20000, label = 'Bypassing Deposit Grid...', useWhileDead = false, canCancel = true, anim = { dict = 'anim@heists@ornate_bank@hack', clip = 'hack_loop' }, disable = { move = true } }) then
        local success = lib.skillCheck({'medium', 'hard', 'hard'}, {'1', '2', '3', '4'})
        if success then
            exports.qbx_core:Notify("Deposit Boxes Unlocked!", "success")
            EnableDepositLooting()
        else
            exports.qbx_core:Notify("Grid Breach Failed!", "error")
        end
    end
end

function EnableDepositLooting()
    local depositBoxes = {
        { id = 'deposit_1', coords = vec3(263.8, 216.7, 101.7), rot = 70 },
        { id = 'deposit_2', coords = vec3(262.3, 212.7, 101.7), rot = 250 }
    }

    for _, box in ipairs(depositBoxes) do
        exports.ox_target:addBoxZone({
            coords = box.coords,
            size = vec3(1.2, 0.5, 2.0),
            rotation = box.rot,
            options = {
                {
                    label = "Collect Valuables",
                    icon = "fas fa-hand-holding-dollar",
                    onSelect = function()
                        LootDepositBox(box.id)
                    end
                }
            }
        })
    end
end

function LootDepositBox(id)
    if lib.progressBar({ duration = 5000, label = 'Emptying Box...', useWhileDead = false, canCancel = true, anim = { dict = 'anim@heists@ornate_bank@grab_cash', clip = 'grab' }, disable = { move = true } }) then
        TriggerServerEvent('zh-heist:server:lootDepositBox', id)
        exports.ox_target:removeZone(id)
    end
end

function LootStack(id, coords)
    if lib.progressBar({ duration = 10000, label = 'Grabbing Cash...', useWhileDead = false, canCancel = true, anim = { dict = 'anim@heists@ornate_bank@grab_cash', clip = 'grab' }, disable = { move = true } }) then
        TriggerServerEvent('zh-heist:server:lootPacificStack', id)
        -- Remove target after loot
        exports.ox_target:removeZone(id)
    end
end

-- Camera Feed Event
RegisterNetEvent('zh-heists:client:showCameraFeed', function(camType)
    local camCoords = {
        pacific_external = vec4(241.1, 230.1, 110.0, 200.0),
        pacific_internal = vec4(255.0, 225.0, 105.0, 180.0),
        lsia_hangar = vec4(-1245.0, -3410.0, 20.0, 150.0)
    }
    
    local data = camCoords[camType]
    if not data then return end

    local cam = CreateCam("DEFAULT_SCRIPTED_CAMERA", true)
    SetCamCoord(cam, data.x, data.y, data.z)
    SetCamRot(cam, -20.0, 0.0, data.w, 2)
    RenderScriptCams(true, false, 0, 1, 0)
    SetTimecycleModifier("scanline_cam_cheap")
    SetTimecycleModifierStrength(2.0)
    
    Wait(5000)
    
    RenderScriptCams(false, false, 0, 1, 0)
    DestroyCam(cam, false)
    ClearTimecycleModifier()
end)

-- Police Camera Command
RegisterCommand('bankcams', function()
    local player = exports.qbx_core:GetPlayerData()
    if player.job.name ~= 'police' then return end
    
    -- Show internal feed
    TriggerEvent('zh-heists:client:showCameraFeed', 'pacific_internal')
end)
