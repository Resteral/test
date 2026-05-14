-- ZH Heists: LSIA Terminal Breach (Airport Heist)
local isHeistActive = false
local camerasHacked = false
local hangarGate = vec3(-1255.0, -3395.0, 14.0)
local externalTerminal = vec3(-1252.1, -3392.5, 14.0) -- Near the hangar gate
local titanCoords = vec3(-1240.5, -3415.5, 14.0)

CreateThread(function()
    -- Step 1: External Terminal (Hack Cameras)
    exports.ox_target:addBoxZone({
        coords = externalTerminal,
        size = vec3(0.6, 0.6, 1.2),
        rotation = 0,
        debug = false,
        options = {
            {
                label = "Hack LSIA Surveillance",
                icon = "fas fa-video-slash",
                onSelect = function()
                    HackAirportCameras()
                end
            }
        }
    })

    -- Step 2: Hangar Gate (Breach Security)
    exports.ox_target:addBoxZone({
        coords = hangarGate,
        size = vec3(2, 2, 2),
        rotation = 0,
        options = {
            {
                label = "Breach Hangar Security",
                icon = "fas fa-laptop-code",
                items = "hacking_laptop",
                onSelect = function()
                    StartAirportHeist()
                end
            }
        }
    })
end)

function HackAirportCameras()
    local hasUSB = exports.ox_inventory:Search('slots', 'usb_tier3')
    local validUSB = false

    for _, slot in pairs(hasUSB) do
        if slot.metadata and slot.metadata.program == "camera_bypass" then
            validUSB = true
            break
        end
    end

    if not validUSB then
        exports.qbx_core:Notify("You need a Tier 3 USB with 'Camera Bypass' to neutralize LSIA grid!", "error")
        return
    end

    if lib.progressBar({ duration = 12000, label = 'Bypassing Airport Grid...', useWhileDead = false, canCancel = true, anim = { dict = 'anim@heists@prison_heiststation@ig_2_proxy', clip = 'hack_loop' } }) then
        local success = lib.skillCheck({'hard', 'medium'}, {'1', '2', '3', '4'})
        if success then
            camerasHacked = true
            exports.qbx_core:Notify("Hangar cameras looped. Tactical units blinded.", "success")
            TriggerEvent('zh-heists:client:showCameraFeed', 'lsia_hangar')
        else
            exports.qbx_core:Notify("Bypass Failed! High-alert initiated.", "error")
            TriggerServerEvent('zh-heists:server:airportAlarm')
        end
    end
end

function StartAirportHeist()
    if isHeistActive then return end
    
    local difficulty = camerasHacked and {'medium', 'medium'} or {'hard', 'hard', 'hard', 'hard'}
    
    if lib.progressBar({ duration = 15000, label = 'Brute-forcing Hangar Gate...', useWhileDead = false, canCancel = true, anim = { dict = 'anim@heists@ornate_bank@hack', clip = 'hack_loop' } }) then
        local success = lib.skillCheck(difficulty, {'w', 'a', 's', 'd'})
        if success then
            isHeistActive = true
            exports.qbx_core:Notify("Hangar Breach Successful. The Titan is open.", "success")
            TriggerServerEvent('zh-heists:server:spawnAirportGuards')
            SetNewWaypoint(titanCoords.x, titanCoords.y)
            SetupTitanLoot()
        else
            exports.qbx_core:Notify("Breach Failed! Airport Lockdown active.", "error")
            TriggerServerEvent('zh-heists:server:airportAlarm')
        end
    end
end

function SetupTitanLoot()
    exports.ox_target:addBoxZone({
        coords = titanCoords,
        size = vec3(4, 4, 4),
        rotation = 0,
        options = {
            {
                label = "Breach Cargo Container (Drill)",
                icon = "fas fa-bore-hole",
                items = "drill",
                onSelect = function()
                    DrillAirportCargo()
                end
            }
        }
    })
end

function DrillAirportCargo()
    exports.qbx_core:Notify("CARGO LOCK DETECTED. Manual drilling required.", "inform")
    StartDrillingMinigame(function(success)
        if success then
            exports.qbx_core:Notify("Cargo Secure! Get to the Velum!", "success")
            StartCargoGetaway()
            isHeistActive = false
        else
            exports.qbx_core:Notify("Drill stalled. Recalibrate and try again.", "error")
        end
    end)
end

function StartCargoGetaway()
    TriggerServerEvent('zh-heists:server:spawnGetawayPlane', vec4(-1130.0, -3250.0, 13.5, 330.0))
    local dropOff = vec3(1730.0, 3260.0, 41.0)
    SetNewWaypoint(dropOff.x, dropOff.y)
    
    exports.ox_target:addSphereZone({
        coords = dropOff,
        radius = 10.0,
        options = {
            {
                label = "Deliver Cargo to Contact",
                icon = "fas fa-shuttle-van",
                onSelect = function()
                    local veh = GetVehiclePedIsIn(PlayerPedId(), false)
                    if veh ~= 0 then
                        TriggerServerEvent('zh-heists:server:finishCargoGetaway')
                    else
                        exports.qbx_core:Notify("You need the aircraft to deliver the cargo.", "error")
                    end
                end
            }
        }
    })
end
