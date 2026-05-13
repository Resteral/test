-- ZH Hacker OS: USB Program Suite
-- Handles programming & executing all USB hack types

local USB_TIERS = {
    usb_tier1 = { slots = 2, label = 'Mk.I' },
    usb_tier2 = { slots = 4, label = 'Mk.II' },
    usb_tier3 = { slots = 8, label = 'Mk.III' }
}

local HACK_PROGRAMS = {
    GPS_TRACKER   = { slots = 1, time = 5000,  label = 'GPS Vehicle Tracker',     icon = 'fa-location-dot' },
    ATM_OVERRIDE  = { slots = 1, time = 8000,  label = 'ATM Override',            icon = 'fa-money-bill-wave' },
    ALARM_KILL    = { slots = 1, time = 4000,  label = 'Alarm Disabler',          icon = 'fa-bell-slash' },
    ECU_UNLOCK    = { slots = 1, time = 5000,  label = 'ECU Bypass (No Lockpick)', icon = 'fa-car-on' },
    DOOR_BYPASS   = { slots = 2, time = 10000, label = 'Door Bypass',             icon = 'fa-door-open' },
    CAM_LOOP      = { slots = 2, time = 12000, label = 'Camera Loop',             icon = 'fa-camera-slash' },
    RADIO_GHOST   = { slots = 2, time = 10000, label = 'Radio Ghost Relay',       icon = 'fa-tower-broadcast' },
    VAULT_CRACK   = { slots = 3, time = 20000, label = 'Vault Terminal Crack',    icon = 'fa-building-columns' },
    MDT_WIPE      = { slots = 3, time = 25000, label = 'MDT Record Wipe',         icon = 'fa-shield-halved' },
    GPS_JAMMER    = { slots = 2, time = 10000, label = 'GPS Signal Jammer',        icon = 'fa-tower-cell' },
    FLEECA_BACK   = { slots = 2, time = 15000, label = 'Fleeca Branch Exploit',    icon = 'fa-building-columns' },
    PACIFIC_BACK  = { slots = 3, time = 30000, label = 'Pacific Core Exploit',     icon = 'fa-vault' },
    VAULT_MASTER  = { slots = 4, time = 45000, label = 'Global Vault Master',      icon = 'fa-key' },
    GHOST_SIGNAL  = { slots = 3, time = 20000, label = 'Ghost Signal Bypass',       icon = 'fa-ghost' },
}

-- Find USB in inventory
local function getPlayerUSB()
    for tier, _ in pairs(USB_TIERS) do
        local count = exports.ox_inventory:Search('count', tier)
        if count > 0 then return tier end
    end
    return nil
end

-- Programming Menu (with Hacking Laptop)
exports.qbx_core:CreateUseableItem('hacking_laptop', function()
    local usbItem = getPlayerUSB()
    if not usbItem then
        exports.qbx_core:Notify("No USB Drive detected. Purchase one from the Blackmarket.", "error")
        return
    end

    local tier = USB_TIERS[usbItem]
    local metadata = exports.ox_inventory:GetItemByName(usbItem)
    local currentPrograms = metadata and metadata.metadata and metadata.metadata.programs or {}
    local usedSlots = 0
    for _, p in ipairs(currentPrograms) do
        usedSlots = usedSlots + (HACK_PROGRAMS[p] and HACK_PROGRAMS[p].slots or 0)
    end

    local options = {
        {
            title = string.format("USB %s  [%d/%d Slots Used]", tier.label, usedSlots, tier.slots),
            description = "Select a program to compile and load onto the drive.",
            disabled = true
        }
    }

    for progId, prog in pairs(HACK_PROGRAMS) do
        local canFit = (usedSlots + prog.slots) <= tier.slots
        local alreadyLoaded = false
        for _, p in ipairs(currentPrograms) do if p == progId then alreadyLoaded = true end end

        table.insert(options, {
            title = prog.label .. (alreadyLoaded and " ✓" or ""),
            description = string.format("Costs %d slot(s) | Compile time: %ds", prog.slots, prog.time / 1000),
            icon = prog.icon,
            disabled = not canFit or alreadyLoaded,
            onSelect = function()
                CompileProgram(usbItem, progId, prog, currentPrograms)
            end
        })
    end

    lib.registerContext({ id = 'usb_programming_menu', title = 'HACKING_LAPTOP // USB_PROGRAMMER', options = options })
    lib.showContext('usb_programming_menu')
end)

function CompileProgram(usbItem, progId, prog, currentPrograms)
    local ped = PlayerPedId()
    if IsPedInAnyVehicle(ped) then return end

    if lib.progressBar({
        duration = prog.time,
        label = string.format("Compiling %s...", prog.label),
        useWhileDead = false,
        canCancel = true,
        anim = { dict = 'anim@amb@clubhouse@tutorial@bkr_tut_ig3@', clip = 'machinery_loop_worker' }
    }) then
        table.insert(currentPrograms, progId)
        TriggerServerEvent('zh-hacker:server:writeUSB', usbItem, currentPrograms)
        exports.qbx_core:Notify(string.format("%s compiled and loaded.", prog.label), "success")
    end
end

-- Execute Programs
exports.qbx_core:CreateUseableItem('usb_tier1', function() OpenExecuteMenu('usb_tier1') end)
exports.qbx_core:CreateUseableItem('usb_tier2', function() OpenExecuteMenu('usb_tier2') end)
exports.qbx_core:CreateUseableItem('usb_tier3', function() OpenExecuteMenu('usb_tier3') end)

function OpenExecuteMenu(usbItem)
    local metadata = exports.ox_inventory:GetItemByName(usbItem)
    local programs = metadata and metadata.metadata and metadata.metadata.programs or {}

    if #programs == 0 then
        exports.qbx_core:Notify("USB is blank. Program it using a Hacking Laptop.", "error")
        return
    end

    local options = {}
    for _, progId in ipairs(programs) do
        local prog = HACK_PROGRAMS[progId]
        if prog then
            table.insert(options, {
                title = prog.label,
                icon = prog.icon,
                onSelect = function()
                    ExecuteHack(progId, prog, usbItem)
                end
            })
        end
    end

    lib.registerContext({ id = 'usb_execute_menu', title = 'USB // SELECT_PROGRAM', options = options })
    lib.showContext('usb_execute_menu')
end

function ExecuteHack(progId, prog, usbItem)
    local ped = PlayerPedId()
    local vehicle = GetVehiclePedIsIn(ped, false)

    if progId == 'GPS_TRACKER' then
        -- Target nearest vehicle
        local coords = GetEntityCoords(ped)
        local nearVeh = GetClosestVehicle(coords.x, coords.y, coords.z, 5.0, 0, 71)
        if nearVeh == 0 then exports.qbx_core:Notify("No vehicle nearby.", "error") return end
        DoUSBAction(usbItem, progId, prog, function()
            TriggerServerEvent('zh-hacker:server:plantGPSTracker', VehToNet(nearVeh))
        end)

-- ATM Target Integration
local atmModels = { `prop_atm_01`, `prop_atm_02`, `prop_atm_03`, `prop_ind_atm_01` }
exports.ox_target:addModel(atmModels, {
    {
        label = "Execute ATM Override",
        icon = "fas fa-microchip",
        onSelect = function()
            OpenExecuteMenu(getPlayerUSB())
        end,
        canInteract = function()
            return getPlayerUSB() ~= nil
        end
    }
})

function ExecuteHack(progId, prog, usbItem)
        local nearVeh = GetClosestVehicle(GetEntityCoords(ped), 5.0, 0, 71)
        if nearVeh == 0 then exports.qbx_core:Notify("No vehicle nearby.", "error") return end
        DoUSBAction(usbItem, progId, prog, function()
            SetVehicleAlarm(nearVeh, false)
            exports.qbx_core:Notify("Alarm disarmed.", "success")
        end)

    elseif progId == 'ECU_UNLOCK' then
        local nearVeh = GetClosestVehicle(GetEntityCoords(ped), 5.0, 0, 71)
        if nearVeh == 0 then exports.qbx_core:Notify("No vehicle nearby.", "error") return end
        DoUSBAction(usbItem, progId, prog, function()
            SetVehicleDoorsLocked(nearVeh, 1)
            exports.qbx_core:Notify("ECU bypassed. Vehicle unlocked.", "success")
        end)

    elseif progId == 'DOOR_BYPASS' then
        DoUSBAction(usbItem, progId, prog, function()
            TriggerServerEvent('zh-hacker:server:doorBypass')
        end)

    elseif progId == 'CAM_LOOP' then
        DoUSBAction(usbItem, progId, prog, function()
            TriggerServerEvent('zh-hacker:server:camLoop')
        end)

    elseif progId == 'RADIO_GHOST' then
        DoUSBAction(usbItem, progId, prog, function()
            TriggerServerEvent('zh-hacker:server:radioGhost')
        end)

    elseif progId == 'VAULT_CRACK' then
        DoUSBAction(usbItem, progId, prog, function()
            TriggerServerEvent('zh-hacker:server:vaultCrack')
        end)

    elseif progId == 'MDT_WIPE' then
        DoUSBAction(usbItem, progId, prog, function()
            TriggerServerEvent('zh-hacker:server:mdtWipe')
        end)

    elseif progId == 'GPS_JAMMER' then
        local veh = GetVehiclePedIsIn(ped, false)
        if veh == 0 then exports.qbx_core:Notify("You must be inside a vehicle to jam signals.", "error") return end
        DoUSBAction(usbItem, progId, prog, function()
            TriggerServerEvent('zh-hacker:server:gpsJam', VehToNet(veh))
        end)

    elseif progId == 'FLEECA_BACK' then
        DoUSBAction(usbItem, progId, prog, function()
            TriggerServerEvent('zh-hacker:server:heistExploit', 'fleeca')
        end)

    elseif progId == 'PACIFIC_BACK' then
        DoUSBAction(usbItem, progId, prog, function()
            TriggerServerEvent('zh-hacker:server:heistExploit', 'pacific')
        end)

    elseif progId == 'VAULT_MASTER' then
        DoUSBAction(usbItem, progId, prog, function()
            TriggerServerEvent('zh-hacker:server:heistExploit', 'vault')
        end)

    elseif progId == 'GHOST_SIGNAL' then
        DoUSBAction(usbItem, progId, prog, function()
            TriggerServerEvent('zh-hacker:server:ghostMode', true)
        end)
    end
end

function DoUSBAction(usbItem, progId, prog, callback)
    if lib.progressBar({
        duration = prog.time,
        label = string.format("Executing: %s...", prog.label),
        useWhileDead = false,
        canCancel = true,
        anim = { dict = 'anim@amb@business@weed@weed_inspecting_lo_med_hi@', clip = 'weed_stand_check_low_dump_v2_inspector' }
    }) then
        callback()
        -- Consume the program slot from the USB
        TriggerServerEvent('zh-hacker:server:consumeProgram', usbItem, progId)
    end
end

-- GPS Tracker Blip (from server)
RegisterNetEvent('zh-hacker:client:createTrackerBlip', function(netId, vehName)
    local vehicle = NetToVeh(netId)
    local blip = AddBlipForEntity(vehicle)
    SetBlipSprite(blip, 225)
    SetBlipColour(blip, 1)
    BeginTextCommandSetBlipName("STRING")
    AddTextComponentString("TRACKED: " .. (vehName or "Vehicle"))
    EndTextCommandSetBlipName(blip)

    SetTimeout(7200000, function() -- 2 hours
        RemoveBlip(blip)
        exports.qbx_core:Notify("GPS signal lost. Tracker battery depleted.", "inform")
    end)
    exports.qbx_core:Notify("GPS lock established on target vehicle.", "success")
end)

RegisterNetEvent('zh-hacker:client:removeTrackerBlips', function(netId)
    local vehicle = NetToVeh(netId)
    local blip = GetBlipFromEntity(vehicle)
    if DoesBlipExist(blip) then
        RemoveBlip(blip)
    end
end)
