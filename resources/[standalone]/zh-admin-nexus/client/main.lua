-- Nexus Admin: Core Management & Teleportation
    ["pacific"] = { name = "Pacific Standard Siege", coords = vec3(255.0, 225.0, 101.0) },
    ["sirens_hideout"] = { name = "The Siren's Hideout", coords = vec3(-1080.5, 445.2, 85.0) },
}

-- Emergency UI Reset (Global Fix)
RegisterCommand('fixui', function()
    SetNuiFocus(false, false)
    SetNuiFocusKeepInput(false)
    TriggerEvent('qbx_core:client:Notify', "UI Recovery Initiated. Focus cleared.", "inform")
end)

RegisterKeyMapping('fixui', 'Emergency UI Reset', 'keyboard', 'F10')

-- NPC Shop Interaction System
local nexusNPCs = {
    { model = "s_m_m_dockwork_01", coords = vec4(1205.5, -3115.1, 4.5, 270.0), anim = "WORLD_HUMAN_SMOKING", label = "Blackmarket Dealer" },
    { model = "s_m_m_fieldworker_01", coords = vec4(723.1, -1088.8, 21.2, 180.0), anim = "WORLD_HUMAN_WELDING", label = "Assembly Foreman" },
    { model = "s_m_m_security_01", coords = vec4(-1150.0, -1525.5, 3.4, 45.0), anim = "WORLD_HUMAN_GUARD_STAND", label = "The Ghost" },
    { model = "s_f_y_scrubs_01", coords = vec4(-1080.5, 445.2, 84.0, 180.0), anim = "WORLD_HUMAN_SMOKING", label = "The Siren" },
    { model = "s_f_y_waitress_01", coords = vec4(122.5, -1038.5, 28.5, 160.0), anim = "WORLD_HUMAN_STAND_MOBILE", label = "Bean Machine Cashier", shop = "BeanMachine" },
    { model = "s_m_y_burgerux_01", coords = vec4(-1177.5, -890.5, 13.0, 30.0), anim = "WORLD_HUMAN_STAND_MOBILE", label = "Burger Shot Cashier", shop = "BurgerShot" },
    { model = "ig_lestercrest", coords = vec4(1273.8, -1711.0, 54.8, 0.0), anim = "WORLD_HUMAN_STAND_MOBILE", label = "Lester Crest" },
    { model = "s_m_m_cntrybar_01", coords = vec4(-657.4, -857.0, 24.5, 180.0), anim = "WORLD_HUMAN_HANG_OUT_STREET", label = "Digital Den Tech", shop = "DigitalDen" },
    { model = "s_m_m_gaffer_01", coords = vec4(44.3, -1747.5, 29.3, 50.0), anim = "WORLD_HUMAN_WELDING", label = "Hardware Specialist", shop = "AceHardware" },
    { model = "s_m_y_garbage", coords = vec4(2403.0, 3127.0, 48.2, 270.0), anim = "WORLD_HUMAN_BUM_WASH", label = "Scrap Dealer", shop = "ScrapYard" },

    -- Fishing
    { model = "s_m_y_fishman", coords = vec4(-783.0, 6243.5, 1.0, 90.0), anim = "WORLD_HUMAN_STAND_FISHING", label = "Fishing Guide" },

    -- Heist Coordinators
    { model = "ig_patricia", coords = vec4(-1393.0, -1350.0, 4.7, 270.0), anim = "WORLD_HUMAN_SMOKING", label = "The Architect" },       -- Airport Heist Planner
    { model = "ig_bankman", coords = vec4(314.0, -279.5, 54.2, 200.0), anim = "WORLD_HUMAN_STAND_IMPATIENT", label = "The Vault Whisperer" }, -- Bank Jobs
    { model = "ig_paper", coords = vec4(441.0, -977.5, 30.7, 0.0), anim = "WORLD_HUMAN_STAND_MOBILE", label = "The Inside Man" },        -- Police Intel

    -- Special Services
    { model = "s_f_y_clubhouse_01", coords = vec4(-674.0, -1030.0, 20.7, 0.0), anim = "WORLD_HUMAN_STAND_MOBILE", label = "VIP Concierge" },
    { model = "s_m_m_chemwork_01", coords = vec4(1005.0, -2523.0, 20.5, 90.0), anim = "WORLD_HUMAN_CLIPBOARD", label = "Drug Cook" },
    { model = "s_m_y_carclub_01", coords = vec4(428.0, -3010.0, 5.9, 180.0), anim = "WORLD_HUMAN_WELDING", label = "Chop Shop Handler" },
    { model = "s_m_m_paramedic_01", coords = vec4(367.0, -593.0, 28.9, 90.0), anim = "WORLD_HUMAN_CLIPBOARD", label = "Medical Supply" },
}

-- Spawn NPCs on Resource Start
CreateThread(function()
    for _, npc in ipairs(nexusNPCs) do
        local modelHash = GetHashKey(npc.model)
        RequestModel(modelHash)
        while not HasModelLoaded(modelHash) do Wait(1) end

        local ped = CreatePed(4, modelHash, npc.coords.x, npc.coords.y, npc.coords.z, npc.coords.w, false, true)
        SetEntityAsMissionEntity(ped, true, true)
        SetBlockingOfNonTemporaryEvents(ped, true)
        SetEntityInvincible(ped, true)
        FreezeEntityPosition(ped, true)
        
        if npc.anim then
            TaskStartScenarioInPlace(ped, npc.anim, 0, true)
        end

        -- Add Target (Ox Target)
        local options = {
            {
                label = "Talk to " .. npc.label,
                icon = "fas fa-comments",
                onSelect = function()
                    exports.qbx_core:Notify("Systems offline. Maintenance in progress.", "error")
                end
            }
        }

        if npc.label == "The Siren" then
            options = {
                {
                    label = "Browse Siren's Boutique",
                    icon = "fas fa-gem",
                    onSelect = function()
                        exports.ox_inventory:openInventory('shop', { type = 'SirenBoutique' })
                    end
                }
            }
        elseif npc.label == "Blackmarket Dealer" then
            options = {
                {
                    label = "Browse Blackmarket Supplies",
                    icon = "fas fa-shopping-cart",
                    onSelect = function()
                        exports.ox_inventory:openInventory('shop', { type = 'BlackmarketShop' })
                    end
                },
                {
                    label = "Begin 'Project Ransom'",
                    icon = "fas fa-skull",
                    onSelect = function()
                        StartRansomQuest()
                    end
                },
                {
                    label = "Hire Syndicate Tracker",
                    icon = "fas fa-search-location",
                    onSelect = function()
                        HireBountyTracker()
                    end
                }
            }
        elseif npc.label == "Assembly Foreman" then
            options = {
                {
                    label = "Access Logistics Hub",
                    icon = "fas fa-truck-loading",
                    onSelect = function()
                        exports.ox_inventory:openInventory('shop', { type = 'NexusLogistics' })
                    end
                }
            }
        elseif npc.label == "Lester Crest" then
            options = {
                {
                    label = "Program Hacking USB",
                    icon = "fas fa-microchip",
                    onSelect = function()
                        ProgramHackingUSB()
                    end
                }
            }
        elseif npc.label == "Fishing Guide" then
            options = {
                {
                    label = "Get Fishing Tips",
                    icon = "fas fa-fish",
                    onSelect = function()
                        ShowManualDetail("Fishing Guide", "Head to any pier or lake. Use a Fishing Rod (buy from Scrap Dealer or Digital Den). Rare catches sell for high prices at the Scrap Yard or can be cooked at home for stat boosts.")
                    end
                },
                {
                    label = "Buy Fishing Rod",
                    icon = "fas fa-shopping-cart",
                    onSelect = function()
                        TriggerServerEvent('zh-nexus:server:buyItem', 'fishing_rod', 150)
                    end
                }
            }
        elseif npc.label == "The Architect" then
            options = {
                {
                    label = "Airport Heist Briefing",
                    icon = "fas fa-plane",
                    onSelect = function()
                        ShowManualDetail("Airport Heist", "Phase 1: Infiltrate the cargo bay using an employee keycard. Phase 2: Hack the manifest terminal with a USB (DOOR_BYPASS + VAULT_CRACK). Phase 3: Secure the crate and use the aerial getaway. Full crew of 4 recommended.")
                    end
                },
                {
                    label = "Purchase Keycard",
                    icon = "fas fa-id-card",
                    onSelect = function()
                        TriggerServerEvent('zh-nexus:server:buyItem', 'airport_keycard', 5000)
                    end
                }
            }
        elseif npc.label == "The Vault Whisperer" then
            options = {
                {
                    label = "Bank Job Briefing",
                    icon = "fas fa-vault",
                    onSelect = function()
                        ShowManualDetail("Bank Heist", "Phase 1: Acquire a Thermite Charge from the Forge. Phase 2: Plant on the vault door and detonate. Phase 3: Use a VAULT_CRACK USB on the inner terminal. Phase 4: Extract via tunnels. Requires: 2+ crew, Radio Silence (Jammer).")
                    end
                }
            }
        elseif npc.label == "The Inside Man" then
            options = {
                {
                    label = "Buy Police Intel",
                    icon = "fas fa-shield-halved",
                    onSelect = function()
                        TriggerServerEvent('zh-nexus:server:buyPoliceIntel')
                    end
                },
                {
                    label = "Purchase Police Uniform",
                    icon = "fas fa-user-shield",
                    onSelect = function()
                        TriggerServerEvent('zh-nexus:server:buyItem', 'police_uniform', 25000)
                    end
                }
            }
        elseif npc.label == "VIP Concierge" then
            options = {
                {
                    label = "Purchase VIP Membership",
                    icon = "fas fa-crown",
                    onSelect = function()
                        OpenVIPMenu()
                    end
                }
            }
        elseif npc.label == "Drug Cook" then
            options = {
                {
                    label = "Browse Lab Supplies",
                    icon = "fas fa-flask",
                    onSelect = function()
                        exports.ox_inventory:openInventory('shop', { type = 'DrugCook' })
                    end
                }
            }
        elseif npc.label == "Chop Shop Handler" then
            options = {
                {
                    label = "Sell Stolen Vehicle",
                    icon = "fas fa-car",
                    onSelect = function()
                        TriggerServerEvent('zh-nexus:server:chopVehicle')
                    end
                }
            }
        elseif npc.label == "Medical Supply" then
            options = {
                {
                    label = "Buy Medical Supplies",
                    icon = "fas fa-kit-medical",
                    onSelect = function()
                        exports.ox_inventory:openInventory('shop', { type = 'MedicalSupply' })
                    end
                }
            }
        elseif npc.shop then
            options = {
                {
                    label = "Browse " .. npc.label .. " Catalog",
                    icon = "fas fa-shopping-basket",
                    onSelect = function()
                        exports.ox_inventory:openInventory('shop', { type = npc.shop })
                    end
                }
            }
        end

        exports.ox_target:addLocalEntity(ped, options)
    end
end)

-- Nexus Admin Menu / Command
RegisterCommand('nexus', function()
    local options = {}
    
    for id, loc in pairs(importantLocations) do
        table.insert(options, {
            title = 'Teleport to ' .. loc.name,
            description = 'Instant transport to this critical Nexus node',
            onSelect = function()
                TeleportToNexus(loc.coords, loc.name)
            end
        })
    end

    lib.registerContext({
        id = 'nexus_admin_tp',
        title = 'NEXUS // GLOBAL_NAVIGATION',
        options = options
    })

    lib.showContext('nexus_admin_tp')
end)

-- Teleport Logic with Visual Polish
function TeleportToNexus(coords, name)
    DoScreenFadeOut(500)
    Wait(600)
    
    local ped = PlayerPedId()
    SetEntityCoords(ped, coords.x, coords.y, coords.z, false, false, false, true)
    
    Wait(200)
    DoScreenFadeIn(1000)
    exports.qbx_core:Notify('Teleported to: ' .. name, 'success')
end

-- Ransom Intelligence Briefing
function ShowRansomIntel()
    lib.registerContext({
        id = 'ransom_intel',
        title = 'INTEL // RANSOM_SYNTHESIS',
        options = {
            {
                title = 'The Formula',
                description = 'You need Acetone and Pseudoephedrine. Extract the base at the lab terminal.',
                icon = 'flask'
            },
            {
                title = 'The Refinement',
                description = 'Heat the raw compound until it purifies. Do not let it boil over.',
                icon = 'fire'
            },
            {
                title = 'The Packaging',
                description = 'Pack the liquid into baggies. 1 Pure bottle makes 5 doses.',
                icon = 'box'
            },
            {
                title = 'The Lab Location',
                description = 'Head to the Industrial Cocaine Lab near the docks. That is where the hardware is.',
                icon = 'map-marker-alt',
                onSelect = function()
                    TeleportToNexus(vec3(1005.5, -2520.0, 20.5), "Industrial Lab")
                end
            }
        }
    })
    lib.showContext('ransom_intel')
end

-- Project Ransom: Quest Logic
function StartRansomQuest()
    exports.qbx_core:Notify("PROJECT RANSOM: ACTIVATED", "success")
    
    -- Send Phone Message
    SendNUIMessage({
        action = "addChatMessage",
        sender = "BLACKMARKET",
        message = "MISSION: PROJECT RANSOM. Step 1: Secure 1x Acetone and 2x Pseudo from my shop. Step 2: Head to the Industrial Lab. Tactical Waypoint set.",
        type = "radio"
    })
    
    -- Set Blip to Lab
    local labBlip = AddBlipForCoord(1005.5, -2520.0, 20.5)
    SetBlipSprite(labBlip, 499)
    SetBlipColour(labBlip, 1)
    SetBlipRoute(labBlip, true)
    BeginTextCommandSetBlipName("STRING")
    AddTextComponentString("Industrial Lab")
    EndTextCommandSetBlipName(labBlip)
end

RegisterNetEvent('zh-nexus:client:updateQuest', function(msg)
    SendNUIMessage({
        action = "addChatMessage",
        sender = "BLACKMARKET",
        message = msg,
        type = "radio"
    })
    PlaySoundFrontend(-1, "PIN_BUTTON", "ATM_SOUNDS", 1)
end)

-- Admin Command for Direct Access
RegisterCommand('ntp', function(source, args)
    local target = args[1]
    if importantLocations[target] then
        TeleportToNexus(importantLocations[target].coords, importantLocations[target].name)
    else
        exports.qbx_core:Notify('Invalid Location. Options: blackmarket, assembly, hideout, drug_lab, turf_hq', 'error')
    end
end)

function HireBountyTracker()
    local input = lib.inputDialog('Syndicate Tracking Service', {
        { type = 'number', label = 'Target Player ID', description = 'Enter the signal ID of the target.', icon = 'id-card' }
    })

    if input then
        local targetId = input[1]
        lib.callback('zh-nexus:server:calculateTrackerChance', false, function(chance, success)
            if success then
                exports.qbx_core:Notify("Signal locked. Tactical blip initialized for 120 seconds.", "success")
                TriggerServerEvent('zh-nexus:server:startTracking', targetId)
            else
                exports.qbx_core:Notify("Contact failed to establish link. Chance of success was: " .. math.floor(chance) .. "%", "error")
            end
        end)
    end
end

RegisterNetEvent('zh-nexus:client:createBountyBlip', function(targetCoords)
    local blip = AddBlipForCoord(targetCoords.x, targetCoords.y, targetCoords.z)
    SetBlipSprite(blip, 458)
    SetBlipColour(blip, 1)
    SetBlipScale(blip, 1.2)
    BeginTextCommandSetBlipName("STRING")
    AddTextComponentString("BOUNTY_SIGNAL")
    EndTextCommandSetBlipName(blip)

    SetTimeout(120000, function()
        RemoveBlip(blip)
        exports.qbx_core:Notify("Tactical signal lost. Target went dark.", "inform")
    end)
end)

function ProgramHackingUSB()
    if exports.ox_inventory:Search('count', 'electronic_parts') >= 5 then
        if lib.progressBar({
            duration = 10000,
            label = 'Lester is compiling exploits...',
            useWhileDead = false,
            canCancel = true,
            anim = { dict = 'anim@amb@clubhouse@tutorial@bkr_tut_ig3@', clip = 'machinery_loop_worker' }
        }) then
            TriggerServerEvent('zh-nexus:server:programUSB')
        end
    else
        exports.qbx_core:Notify("Lester: I need parts, kid. 5x Electronic Components.", "error")
    end
end

exports.qbx_core:CreateUseableItem('syndicate_manual', function()
    OpenSyndicateManual()
end)

function OpenSyndicateManual()
    lib.registerContext({
        id = 'syndicate_manual_hub',
        title = 'SYNDICATE // OPERATIONAL_MANUAL',
        options = {
            {
                title = 'Economic Mastery',
                description = 'Learn about Drug Sales, Scavenging, and the Blackmarket.',
                icon = 'coins',
                onSelect = function() ShowManualDetail('Economy', 'Sell drugs to NPCs to increase Kingpin level. Use Metal Detectors on beaches for scrap. Visit the Blackmarket Dealer for high-tier gear.') end
            },
            {
                title = 'Tactical Espionage',
                description = 'How to use Signal Jammers, Bugs, and Skimmers.',
                icon = 'user-secret',
                onSelect = function() ShowManualDetail('Espionage', 'Signal Jammers kill GPS and Radio for 5 mins. Acoustic Bugs can be planted on vehicles to listen to radio. ATM Skimmers harvest citizen data.') end
            },
            {
                title = 'Heist Protocols',
                description = 'The Airport Heist and Underground logistics.',
                icon = 'bank',
                onSelect = function() ShowManualDetail('Heists', 'The Airport Heist requires a Laptop and Hacking USB. Secure the vault and use the aerial getaway. Syndicate garages provide elite tuning for your crew.') end
            },
            {
                title = 'Culinary Preparation',
                description = 'Mastering the Elite Cooking system.',
                icon = 'utensils',
                onSelect = function() ShowManualDetail('Cooking', 'Place a Stove and Cutting Board in your home. Read the Syndicate Cookbook to unlock recipes. Tactical Steaks provide Armor buffs.') end
            }
        }
    })
    lib.showContext('syndicate_manual_hub')
end

function ShowManualDetail(title, text)
    lib.alertDialog({
        header = 'INTEL: ' .. title,
        content = text,
        centered = true,
        cancel = false
    })
end

function OpenVIPMenu()
    lib.registerContext({
        id = 'vip_purchase_menu',
        title = 'OASIS // VIP_CONCIERGE',
        options = {
            {
                title = '🔵 BRONZE VIP',
                description = '+25% XP | +$1,000/hr salary | $500,000',
                icon = 'medal',
                onSelect = function()
                    lib.callback('zh-oasis:server:purchaseVIP', false, function(ok, msg)
                        exports.qbx_core:Notify(msg, ok and "success" or "error")
                    end, 'bronze')
                end
            },
            {
                title = '⚪ SILVER VIP',
                description = '+50% XP | +$2,500/hr salary | $1,500,000',
                icon = 'medal',
                onSelect = function()
                    lib.callback('zh-oasis:server:purchaseVIP', false, function(ok, msg)
                        exports.qbx_core:Notify(msg, ok and "success" or "error")
                    end, 'silver')
                end
            },
            {
                title = '🥇 GOLD VIP',
                description = '+100% XP | +$7,500/hr salary | $5,000,000',
                icon = 'medal',
                onSelect = function()
                    lib.callback('zh-oasis:server:purchaseVIP', false, function(ok, msg)
                        exports.qbx_core:Notify(msg, ok and "success" or "error")
                    end, 'gold')
                end
            },
            {
                title = '💎 ELITE SYNDICATE',
                description = '+200% XP | +$25,000/hr salary | $15,000,000',
                icon = 'gem',
                onSelect = function()
                    lib.callback('zh-oasis:server:purchaseVIP', false, function(ok, msg)
                        exports.qbx_core:Notify(msg, ok and "success" or "error")
                    end, 'elite')
                end
            }
        }
    })
    lib.showContext('vip_purchase_menu')
end
