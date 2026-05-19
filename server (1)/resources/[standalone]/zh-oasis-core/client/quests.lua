-- Quest NPC: The Fixer (Initiator)
local FixerModel = `g_m_y_salvagoon_01`
local FixerCoords = vec4(113.30, -1961.52, 19.94, 315.0) -- Walkway in front of Davis house
local FixerPed = nil

CreateThread(function()
    local model = GetHashKey('g_m_y_salvagoon_01')
    RequestModel(model)
    while not HasModelLoaded(model) do Wait(50) end
    FixerPed = CreatePed(4, model, FixerCoords.x, FixerCoords.y, FixerCoords.z, FixerCoords.w, false, true)
    SetModelAsNoLongerNeeded(model)
    SetEntityAsMissionEntity(FixerPed, true, true)
    SetBlockingOfNonTemporaryEvents(FixerPed, true)
    SetEntityInvincible(FixerPed, true)
    FreezeEntityPosition(FixerPed, true)
    
    -- Interaction Grid
    exports.ox_target:addLocalEntity(FixerPed, {
        {
            name = 'talk_to_fixer',
            icon = 'fas fa-comments',
            label = 'Inquire about "The Ghost"',
            onSelect = function()
                InitiateDialogue()
            end
        }
    })
end)

function InitiateDialogue()
    -- Enable NUI focus since it is an interactive dialogue menu
    SetNuiFocus(true, true)

    -- Build dynamic dialogue tree
    local initialNode = {
        text = "Connection secured. State your inquiry, operative. The local grid channels are highly active today.",
        choices = {
            {
                label = "What's up around here?",
                nextNode = {
                    text = "Just keeping the network nodes operational... standard and elite operations are currently open. Ready to link?",
                    choices = {
                        {
                            label = "Let's see standard contracts.",
                            nextNode = {
                                text = "Standard grid channels decrypted. Choose your target node:",
                                choices = {
                                    {
                                        label = "Standard: Industrial Sabotage (Reward: 500 XP)",
                                        action = "trigger",
                                        actionId = "sabotage"
                                    },
                                    {
                                        label = "Standard: Tactical Logistics (Reward: 1000 XP)",
                                        action = "trigger",
                                        actionId = "logistics"
                                    },
                                    {
                                        label = "Go Back",
                                        nextNode = "initial"
                                    }
                                }
                            }
                        },
                        {
                            label = "Let's see elite contracts.",
                            nextNode = {
                                text = "Elite grid channels decrypted. Highly secure nodes identified:",
                                choices = {
                                    {
                                        label = "Elite: The Ghost Rig (Reward: Chameleon Rig)",
                                        action = "trigger",
                                        actionId = "ghost_rig"
                                    },
                                    {
                                        label = "Elite: Titanium Vault (Reward: Titanium Crowbar)",
                                        action = "trigger",
                                        actionId = "titanium_vault"
                                    },
                                    {
                                        label = "Go Back",
                                        nextNode = "initial"
                                    }
                                }
                            }
                        },
                        {
                            label = "Go Back",
                            nextNode = "initial"
                        }
                    }
                }
            },
            {
                label = "Decrypt the Handheld Manifest.",
                action = "trigger",
                actionId = "initiation"
            },
            {
                label = "I need to request a contract.",
                nextNode = {
                    text = "Accessing contract manifest... standard or elite, what's your specialty?",
                    choices = {
                        {
                            label = "Standard Contracts",
                            nextNode = {
                                text = "Standard grid channels decrypted. Choose your target node:",
                                choices = {
                                    {
                                        label = "Standard: Industrial Sabotage (Reward: 500 XP)",
                                        action = "trigger",
                                        actionId = "sabotage"
                                    },
                                    {
                                        label = "Standard: Tactical Logistics (Reward: 1000 XP)",
                                        action = "trigger",
                                        actionId = "logistics"
                                    },
                                    {
                                        label = "Go Back",
                                        nextNode = "initial"
                                    }
                                }
                            }
                        },
                        {
                            label = "Elite Contracts",
                            nextNode = {
                                text = "Elite grid channels decrypted. Highly secure nodes identified:",
                                choices = {
                                    {
                                        label = "Elite: The Ghost Rig (Reward: Chameleon Rig)",
                                        action = "trigger",
                                        actionId = "ghost_rig"
                                    },
                                    {
                                        label = "Elite: Titanium Vault (Reward: Titanium Crowbar)",
                                        action = "trigger",
                                        actionId = "titanium_vault"
                                    },
                                    {
                                        label = "Go Back",
                                        nextNode = "initial"
                                    }
                                }
                            }
                        },
                        {
                            label = "Go Back",
                            nextNode = "initial"
                        }
                    }
                }
            },
            {
                label = "Disconnect secure data-link.",
                action = "close"
            }
        }
    }

    SendNUIMessage({
        action = 'openNPCDialogue',
        name = "THE FIXER // GRID INTERMEDIARY",
        initialNode = initialNode
    })
end

RegisterNetEvent('zh-oasis:client:openFixerDialogue', function()
    InitiateDialogue()
end)

-- Dialogue NUI Callbacks
RegisterNUICallback('closeDialogue', function(data, cb)
    SetNuiFocus(false, false)
    cb('ok')
end)

RegisterNUICallback('selectDialogueAction', function(data, cb)
    SetNuiFocus(false, false)
    if data.actionId == "initiation" then
        StartInitiation()
    else
        StartMission(data.actionId)
    end
    cb('ok')
end)

function StartInitiation()
    if lib.progressBar({
        duration = 5000,
        label = 'Decrypting Handheld Manifest...',
        useWhileDead = false,
        canCancel = true,
        disable = { move = true, combat = true },
        anim = { dict = 'amb@world_human_stand_mobile@male@text@base', clip = 'base' }
    }) then
        TriggerServerEvent('zh-oasis:server:startInitiation')
    end
end

function StartMission(id)
    lib.notify({ title = 'Contract Accepted', description = 'Neural mission manifest uploaded. Check your terminal.', type = 'inform' })
    TriggerServerEvent('zh-oasis:server:startMission', id)
end

-- 1. Industrial Sabotage Logic
local SabotageModels = { `prop_elecbox_01a`, `prop_elecbox_02a`, `prop_elecbox_03a` }

CreateThread(function()
    exports.ox_target:addModel(SabotageModels, {
        {
            name = 'sabotage_grid',
            icon = 'fas fa-fire',
            label = 'Sabotage Grid Node',
            items = 'blowtorch',
            canInteract = function()
                local active = exports.qbx_core:GetPlayerData().metadata['zh_active_mission']
                return active and active.id == 'sabotage'
            end,
            onSelect = function(data)
                SabotageNode(data.entity)
            end
        }
    })
end)

function SabotageNode(entity)
    if lib.progressBar({
        duration = 8000,
        label = 'Destabilizing electrical node...',
        useWhileDead = false,
        canCancel = true,
        disable = { move = true, combat = true },
        anim = { dict = 'amb@world_human_welding@male@base', clip = 'base' }
    }) then
        -- Particle Effect: Sparks/Fire
        local coords = GetEntityCoords(entity)
        RequestNamedPtfxAsset('core')
        while not HasNamedPtfxAssetLoaded('core') do Wait(10) end
        UseParticleFxAssetNextCall('core')
        StartNetworkedParticleFxNonLoopedAtCoord('ent_ray_elec_spew', coords.x, coords.y, coords.z, 0.0, 0.0, 0.0, 1.0, false, false, false)
        
        -- Mission Progress Check
        local active = exports.qbx_core:GetPlayerData().metadata['zh_active_mission']
        if active then
            if active.id == 'sabotage' then
                active.progress = active.progress + 1
                if active.progress >= 3 then
                    TriggerServerEvent('zh-oasis:server:completeMission', 'sabotage')
                else
                    TriggerServerEvent('qbx_core:server:SetMetaData', 'zh_active_mission', active)
                    lib.notify({ title = 'Node Sabotaged', description = 'Surveillance destabilized (' .. active.progress .. '/3).', type = 'success' })
                end
            elseif active.id == 'ghost_rig' then
                active.progress = active.progress + 1
                if active.progress >= 5 then
                    TriggerServerEvent('zh-oasis:server:completeMission', 'ghost_rig')
                else
                    TriggerServerEvent('qbx_core:server:SetMetaData', 'zh_active_mission', active)
                    lib.notify({ title = 'Elite Sabotage', description = 'Security node bypassed (' .. active.progress .. '/5).', type = 'success' })
                end
            end
        end
    end
end

-- 2. Random NPC Clandestine Interaction
local CitizenModels = { `a_m_y_stbla_01`, `a_m_y_business_01`, `a_m_y_vinewood_01`, `a_m_y_soucent_01` }
local RandomNames = { "Jax", "Lola", "Kidd", "Mendez", "Vance", "Kovacs", "Zero-One", "Apex", "Nova", "Cipher", "Slick", "Echo" }
local RandomDrugs = {
    { item = 'ransom_drug', label = 'Ransom Drug' },
    { item = 'meth_baggy', label = 'Meth Baggy' },
    { item = 'coke_baggy', label = 'Coke Baggy' },
    { item = 'weed_baggy', label = 'Weed Baggy' }
}
local RandomQuests = {
    { id = 'retrieval', title = 'Intel Retrieval', desc = 'Retrieve a discarded SSD from the Davis industrial sector.' },
    { id = 'courier', title = 'Clandestine Courier', desc = 'Deliver a suspicious package to the Del Perro Pier.' },
    { id = 'surveillance', title = 'Neural Surveillance', desc = 'Hack a local terminal to exfiltrate traffic data.' },
    { id = 'sell_ransom', title = 'Ransom Exchange', desc = 'Deliver high-grade Ransom to a safehouse dropoff.' }
}

CreateThread(function()
    exports.ox_target:addModel(CitizenModels, {
        {
            name = 'pickpocket_citizen',
            icon = 'fas fa-hand-holding-usd',
            label = "Pickpocket Citizen",
            onSelect = function(data)
                PickpocketNPC(data.entity)
            end
        }
    })
end)

function PickpocketNPC(entity)
    local ped = PlayerPedId()
    
    -- Pickpocket animation & facing
    TaskTurnPedToFaceEntity(ped, entity, 1000)
    Wait(200)
    TaskPlayAnim(ped, "helper_post_office", "card_deliver", 8.0, 8.0, 2000, 48, 0, false, false, false)
    
    if lib.progressBar({
        duration = 4000,
        label = 'Pickpocketing citizen...',
        useWhileDead = false,
        canCancel = true,
        disable = { move = true, combat = true }
    }) then
        TriggerServerEvent('zh-oasis:server:pickpocketCitizen')
    end
end

-- Proximity scanning for civilian E interaction
local closestPed = nil
local closestDist = 999.0

CreateThread(function()
    while true do
        Wait(500)
        if not isHUDDossierActive then
            local playerPed = PlayerPedId()
            local playerCoords = GetEntityCoords(playerPed)
            closestPed = nil
            closestDist = 999.0

            local peds = GetGamePool('CPed')
            for _, ped in ipairs(peds) do
                if DoesEntityExist(ped) and not IsPedAPlayer(ped) and not IsEntityDead(ped) then
                    local model = GetEntityModel(ped)
                    local isCitizen = false
                    for _, citizenModel in ipairs(CitizenModels) do
                        if model == citizenModel then
                            isCitizen = true
                            break
                        end
                    end

                    if isCitizen then
                        local dist = #(playerCoords - GetEntityCoords(ped))
                        if dist < closestDist then
                            closestDist = dist
                            closestPed = ped
                        end
                    end
                end
            end
        end
    end
end)

CreateThread(function()
    local textUiOpen = false
    while true do
        if closestPed and closestDist < 3.0 and not isHUDDossierActive then
            Wait(0)
            if not textUiOpen then
                lib.showTextUI('[E] Scan Pedestrian Profile', { position = 'left-center' })
                textUiOpen = true
            end

            if IsControlJustReleased(0, 38) then -- E key
                lib.hideTextUI()
                textUiOpen = false
                ApproachNPC(closestPed)
                Wait(500) -- throttle
            end
        else
            if textUiOpen then
                lib.hideTextUI()
                textUiOpen = false
            end
            Wait(300)
        end
    end
end)

function ApproachNPC(entity)
    -- Seed random profile
    math.randomseed(GetGameTimer())
    local name = RandomNames[math.random(1, #RandomNames)] .. " // Cell_" .. math.random(10, 99)
    local drugChoice = RandomDrugs[math.random(1, #RandomDrugs)]
    
    -- Check if player has this drug
    local hasDrug = false
    local count = exports.ox_inventory:Search('count', drugChoice.item)
    if count and count > 0 then
        hasDrug = true
    end

    -- Guaranteed high-stakes clandestine contract assignment (100% chance!)
    local quest = RandomQuests[math.random(1, #RandomQuests)]

    -- Set active HUD variables
    isHUDDossierActive = true
    currentDossierData = {
        entity = entity,
        quest = quest,
        drug = drugChoice.item,
        hasDrug = hasDrug
    }

    -- Open Dossier HUD Card (No NUI Focus!)
    SendNUIMessage({
        action = 'openNPCDossier',
        entity = entity,
        name = name,
        drug = drugChoice.item,
        drugLabel = drugChoice.label,
        hasDrug = hasDrug,
        quest = quest
    })
end

-- Dossier Active Variables
isHUDDossierActive = false
currentDossierData = {}

function CloseNPCDossierHUD()
    isHUDDossierActive = false
    currentDossierData = {}
    SendNUIMessage({ action = 'closeNPCDossier' })
end

-- Proximity Distance & Screen Projection Tracking Loop
CreateThread(function()
    while true do
        if isHUDDossierActive then
            Wait(0) -- Fast tick for 60fps floating screen coordinate projection
            local myPed = PlayerPedId()
            local npcEntity = currentDossierData.entity
            
            if not DoesEntityExist(npcEntity) or IsEntityDead(npcEntity) then
                CloseNPCDossierHUD()
            else
                local myCoords = GetEntityCoords(myPed)
                local npcCoords = GetEntityCoords(npcEntity)
                local dist = #(myCoords - npcCoords)
                
                if dist > 4.5 then
                    CloseNPCDossierHUD()
                else
                    -- Project Z-offset coords (slightly above NPC's head)
                    local floatPos = vec3(npcCoords.x, npcCoords.y, npcCoords.z + 0.95)
                    local onScreen, screenX, screenY = GetScreenCoordFrom3dCoords(floatPos.x, floatPos.y, floatPos.z)
                    
                    if onScreen then
                        SendNUIMessage({
                            action = 'updateDossierPosition',
                            visible = true,
                            x = screenX,
                            y = screenY
                        })
                    else
                        SendNUIMessage({
                            action = 'updateDossierPosition',
                            visible = false
                        })
                    end
                end
            end
        else
            Wait(250)
        end
    end
end)

-- Keyboard Input Prompt Loop
CreateThread(function()
    while true do
        if isHUDDossierActive then
            Wait(0)
            -- Close Dossier: [X] Key (Key Index 73)
            if IsControlJustReleased(0, 73) then
                CloseNPCDossierHUD()
                lib.notify({ title = 'Signal Disconnected', description = 'Secure data-link closed.', type = 'error' })
            end

            -- Deliver Drug: [G] Key (Key Index 47)
            if IsControlJustReleased(0, 47) then
                if currentDossierData.hasDrug then
                    local drug = currentDossierData.drug
                    CloseNPCDossierHUD()
                    TriggerServerEvent('zh-oasis:server:sellDrugToNPC', drug)
                end
            end

            -- Accept Contract: [E] Key (Key Index 38)
            if IsControlJustReleased(0, 38) then
                if currentDossierData.quest then
                    local questId = currentDossierData.quest.id
                    CloseNPCDossierHUD()
                    StartMission(questId)
                end
            end
        else
            Wait(500)
        end
    end
end)

-- 3. Clandestine Quest Completion Loop
CreateThread(function()
    while true do
        Wait(1000)
        local playerData = exports.qbx_core:GetPlayerData()
        if playerData and playerData.metadata then
            local active = playerData.metadata['zh_active_mission']
            if active and active.id then
                local myPos = GetEntityCoords(PlayerPedId())
                
                if active.id == 'retrieval' and #(myPos - vec3(135.0, -1960.0, 20.3)) < 5.0 then
                    TriggerCompletionPrompt('Search Clandestine SSD Container', 'retrieval')
                elseif active.id == 'courier' and #(myPos - vec3(-1580.0, -1024.0, 13.0)) < 5.0 then
                    TriggerCompletionPrompt('Drop Clandestine Package', 'courier')
                elseif active.id == 'surveillance' and #(myPos - vec3(214.0, -810.0, 30.0)) < 5.0 then
                    TriggerCompletionPrompt('Perform Neural Hack', 'surveillance')
                elseif active.id == 'logistics' and #(myPos - vec3(314.5, -238.1, 53.0)) < 5.0 then
                    TriggerCompletionPrompt('Deliver Rucksack', 'logistics')
                elseif active.id == 'sell_ransom' and #(myPos - vec3(1210.0, -3100.0, 5.5)) < 5.0 then
                    -- Check if they have the Ransom drug
                    local count = exports.ox_inventory:Search('count', 'ransom_drug')
                    if count and count > 0 then
                        TriggerCompletionPrompt('Secure Ransom Package Exchange', 'sell_ransom')
                    else
                        lib.showTextUI('[E] Ransom Package Required to Complete Exchange', { position = 'left-center' })
                        Wait(2500)
                        lib.hideTextUI()
                    end
                end
            end
        end
    end
end)

function TriggerCompletionPrompt(label, missionId)
    lib.showTextUI('[E] ' .. label, { position = 'left-center' })
    while true do
        Wait(0)
        local myPos = GetEntityCoords(PlayerPedId())
        local playerData = exports.qbx_core:GetPlayerData()
        local active = playerData and playerData.metadata['zh_active_mission']
        
        -- Break if no longer active or moved away
        if not active or active.id ~= missionId then
            lib.hideTextUI()
            break
        end

        local targetCoords = {
            ['retrieval'] = vec3(135.0, -1960.0, 20.3),
            ['courier'] = vec3(-1580.0, -1024.0, 13.0),
            ['surveillance'] = vec3(214.0, -810.0, 30.0),
            ['logistics'] = vec3(314.5, -238.1, 53.0),
            ['sell_ransom'] = vec3(1210.0, -3100.0, 5.5)
        }
        
        if #(myPos - targetCoords[missionId]) > 5.0 then
            lib.hideTextUI()
            break
        end

        if IsControlJustReleased(0, 38) then -- E key
            lib.hideTextUI()
            StartCompletionProgress(label, missionId)
            break
        end
    end
end

function StartCompletionProgress(label, missionId)
    if lib.progressBar({
        duration = 6000,
        label = label .. ' in progress...',
        useWhileDead = false,
        canCancel = true,
        disable = { move = true, combat = true },
        anim = { dict = 'amb@world_human_stand_mobile@male@text@base', clip = 'base' }
    }) then
        if missionId == 'sell_ransom' then
            TriggerServerEvent('zh-oasis:server:completeRansomQuest')
        else
            TriggerServerEvent('zh-oasis:server:completeMission', missionId)
        end
    end
end

RegisterNetEvent('zh-oasis:client:approachNPC', function(entity)
    ApproachNPC(entity)
end)

RegisterNetEvent('zh-oasis:client:pickpocketAlert', function()
    local playerPed = PlayerPedId()
    local playerCoords = GetEntityCoords(playerPed)
    local handle, ped = FindFirstPed()
    local success
    repeat
        if DoesEntityExist(ped) and not IsPedAPlayer(ped) then
            local dist = #(playerCoords - GetEntityCoords(ped))
            if dist < 4.0 then
                -- Make NPC scream and flee
                TaskSmartFleePed(ped, playerPed, 100.0, -1, false, true)
                PlayAmbientSpeech1(ped, "GENERIC_FRIGHTENED_HIGH", "SPEECH_PARAMS_FORCE_SHOUT")
                break
            end
        end
        success, ped = FindNextPed(handle)
    until not success
    EndFindPed(handle)
end)
