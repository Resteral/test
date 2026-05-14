local isInventoryOpen = false
local cam = nil

-- Real-time Telemetry Loop
CreateThread(function()
    while true do
        if isInventoryOpen then
            local ped = PlayerPedId()
            local player = exports.qbx_core:GetPlayerData()
            local vitals = {
                health = math.max(0, GetEntityHealth(ped) - 100),
                armor = GetPedArmour(ped),
                stamina = 100 - GetPlayerSprintStaminaRemaining(PlayerId()),
                rc = (player and player.metadata and player.metadata['zh_crypto_balance']) or 0
            }
            SendNUIMessage({
                action = "updateVitals",
                vitals = vitals
            })
        end
        Wait(500)
    end
end)

function OpenInventory()
    if isInventoryOpen then return end
    
    isInventoryOpen = true
    SetNuiFocus(true, true)
    
    -- Audio Feedback
    PlaySoundFrontend(-1, "NAV_LEFT_RIGHT", "HUD_FRONTEND_DEFAULT_SOUNDSET", 1)
    
    -- Sync standard ox_inventory close
    exports.ox_inventory:closeInventory()
    
    -- Animation: Searching pockets/bag
    local ped = PlayerPedId()
    lib.requestAnimDict('anim@heists@prison_heiststation@cop_reactions')
    TaskPlayAnim(ped, 'anim@heists@prison_heiststation@cop_reactions', 'cop_b_idle', 8.0, -8.0, -1, 49, 0, false, false, false)
    
    -- Telemetry Manifest
    local items = exports.ox_inventory:GetPlayerItems()
    local weight = exports.ox_inventory:GetWeight()
    local maxWeight = 15.0 -- Operative threshold
    
    local player = exports.qbx_core:GetPlayerData()
    local vitals = {
        health = math.max(0, GetEntityHealth(ped) - 100),
        armor = GetPedArmour(ped),
        stamina = 100 - GetPlayerSprintStaminaRemaining(PlayerId()),
        rc = (player and player.metadata and player.metadata['zh_crypto_balance']) or 0
    }
    
    SendNUIMessage({
        action = "open",
        items = items,
        weight = weight,
        maxWeight = maxWeight,
        vitals = vitals
    })
    
    -- Visual AR Depth
    SetTimecycleModifier("hud_def_blur")
    SetTimecycleModifierStrength(0.8) -- Slightly lighter for AR visibility
end

function CloseInventory()
    isInventoryOpen = false
    SetNuiFocus(false, false)
    ClearPedTasks(PlayerPedId())
    ClearTimecycleModifier()
    SendNUIMessage({ action = "close" })
end

-- Input Listeners
RegisterKeyMapping('pocket_inv', 'Open Pocket Inventory', 'keyboard', 'TAB')
RegisterCommand('pocket_inv', function()
    if not isInventoryOpen then OpenInventory() else CloseInventory() end
end)

-- NUI Callbacks
RegisterNUICallback('close', function(_, cb)
    CloseInventory()
    cb('ok')
end)

RegisterNUICallback('useItem', function(data, cb)
    TriggerServerEvent('zh-inventory:server:useItem', data.slot)
    cb('ok')
end)

RegisterNUICallback('dropItem', function(data, cb)
    TriggerServerEvent('zh-inventory:server:dropItem', data.slot)
    cb('ok')
end)

-- Tactical Wallet & ATM Interaction Logic
local atmModels = { `prop_atm_01`, `prop_atm_02`, `prop_atm_03`, `prop_ind_atm_01` }

exports.ox_target:addModel(atmModels, {
    {
        name = 'atm_banking',
        icon = 'fas fa-credit-card',
        label = 'Access Secure Terminal',
        onSelect = function()
            -- Check if player has a card or wallet
            if exports.ox_inventory:Search('count', 'credit_card') > 0 then
                ExecuteCommand('nexus') -- Open banking/nexus hub
            else
                lib.notify({ title = 'Terminal Locked', description = 'Biometric or physical card manifest required.', type = 'error' })
            end
        end
    }
})

exports('useWallet', function(data, slot)
    lib.registerContext({
        id = 'tactical_wallet',
        title = 'SECURE_WALLET_v2.1',
        options = {
            {
                title = 'Manifest Credit Card',
                description = 'Pull physical card for terminal access.',
                icon = 'fas fa-id-card',
                onSelect = function()
                    local ped = PlayerPedId()
                    lib.requestAnimDict('amb@prop_human_atm@male@idle_a')
                    TaskPlayAnim(ped, 'amb@prop_human_atm@male@idle_a', 'idle_b', 8.0, -8.0, 3000, 49, 0, false, false, false)
                    lib.notify({ title = 'Card Manifested', description = 'Physical card retrieved from secure compartment.', type = 'success' })
                end
            },
            {
                title = 'Display Identification',
                description = 'Show operative credentials to nearby personnel.',
                icon = 'fas fa-address-card',
                onSelect = function()
                    local player = exports.qbx_core:GetPlayerData()
                    local name = player.charinfo.firstname .. " " .. player.charinfo.lastname
                    ExecuteCommand('me displays identification: ' .. name)
                end
            }
        }
    })
    lib.showContext('tactical_wallet')
end)

-- Pickpocket System Logic
exports.ox_target:addGlobalPlayer({
    {
        name = 'pickpocket_target',
        icon = 'fas fa-hand-holding-dollar',
        label = 'Attempt Pickpocket',
        canInteract = function(entity)
            return not IsEntityDead(entity) and not IsPedInAnyVehicle(entity, true)
        end,
        onSelect = function(data)
            OpenPickpocketMenu(GetPlayerServerId(NetworkGetPlayerIndexFromPed(data.entity)))
        end
    }
})

function OpenPickpocketMenu(targetId)
    lib.registerContext({
        id = 'pickpocket_zones',
        title = 'TARGET_POCKET_SECTORS',
        options = {
            { title = 'Front Left Pocket', description = 'Target slots 1-4', icon = 'fas fa-hand-point-left', onSelect = function() AttemptPickpocket(targetId, 1, 4) end },
            { title = 'Front Right Pocket', description = 'Target slots 5-8', icon = 'fas fa-hand-point-right', onSelect = function() AttemptPickpocket(targetId, 5, 8) end },
            { title = 'Back Left Pocket', description = 'Target slots 9-12', icon = 'fas fa-hand-point-left', onSelect = function() AttemptPickpocket(targetId, 9, 12) end },
            { title = 'Back Right Pocket', description = 'Target slots 13-16', icon = 'fas fa-hand-point-right', onSelect = function() AttemptPickpocket(targetId, 13, 16) end },
        }
    })
    lib.showContext('pickpocket_zones')
end

function AttemptPickpocket(targetId, minSlot, maxSlot)
    local ped = PlayerPedId()
    lib.requestAnimDict('pickpocket@stealth')
    TaskPlayAnim(ped, 'pickpocket@stealth', 'pickpocket_low', 8.0, -8.0, 3000, 49, 0, false, false, false)
    
    -- Skill Check
    local success = lib.skillCheck({'easy', 'medium'}, {'w', 'a', 's', 'd'})
    
    if success then
        TriggerServerEvent('zh-inventory:server:pickpocket', targetId, minSlot, maxSlot)
    else
        lib.notify({ title = 'Breach Failed', description = 'The target noticed your clumsy attempt.', type = 'error' })
        ExecuteCommand('me clumsily attempts to pickpocket ' .. targetId)
    end
end

-- Clothing/Equipment Exports
exports('useApparel', function(data, slot)
    local playerPed = PlayerPedId()
    local item = data
    local metadata = item.metadata or {}
    
    if lib.progressBar({
        duration = 3000,
        label = 'Syncing Tactical Apparel...',
        useWhileDead = false,
        canCancel = true,
        anim = { dict = 'clothingshirt', clip = 'try_shirt_positive_d' }
    }) then
        if metadata.component == 'prop' then
            if GetPedPropIndex(playerPed, metadata.propId) == metadata.drawable then
                ClearPedProp(playerPed, metadata.propId)
            else
                SetPedPropIndex(playerPed, metadata.propId, metadata.drawable, metadata.texture or 0, true)
            end
        else
            if GetPedDrawableVariation(playerPed, metadata.component) == metadata.drawable then
                SetPedComponentVariation(playerPed, metadata.component, 0, 0, 0)
            else
                SetPedComponentVariation(playerPed, metadata.component, metadata.drawable, metadata.texture or 0, 0)
            end
        end
        lib.notify({ title = 'Apparel Synced', description = item.label .. ' manifest updated.', type = 'success' })
    end
end)
