local isPhoneOpen = false

function TogglePhone()
    isPhoneOpen = not isPhoneOpen
    SetNuiFocus(isPhoneOpen, isPhoneOpen)

    if isPhoneOpen then
        local playerData = exports.qbx_core:GetPlayerData()
        local installedApps = playerData.metadata['zh_installed_apps'] or { 'messages', 'banking', 'logistics', 'nexus', 'emotes', 'phone', 'admin_core' }
        local timeStr = string.format('%d:%02d', GetClockHours(), GetClockMinutes())
        local isAdmin = false
        pcall(function() isAdmin = IsAceAllowed('command') end)

        SendNUIMessage({
            action  = 'openPhone',
            payload = {
                apps    = installedApps,
                time    = timeStr,
                name    = playerData.charinfo.firstname,
                isAdmin = isAdmin
            }
        })
        PlaySoundFrontend(-1, 'Event_Message_Inbound', 'GTAO_FM_Events_Soundset', 1)
    else
        SendNUIMessage({ action = 'closeUI', ui = 'phone' })
    end
end

RegisterCommand('toggle_ransom_phone', function() TogglePhone() end, false)
RegisterKeyMapping('toggle_ransom_phone', 'Toggle Ransom Phone', 'keyboard', 'M')

-- ── Close UI ─────────────────────────────────────────────────────
RegisterNUICallback('closeUI', function(data, cb)
    local ui = data.ui or 'all'
    if ui == 'phone' or ui == 'all' then
        isPhoneOpen = false
        SetNuiFocus(false, false)
    end
    if ui == 'inventory' or ui == 'all' then
        isInventoryOpen = false
        exports.ox_inventory:closeInventory()
    end
    if ui == 'all' then SetNuiFocus(false, false) end
    cb('ok')
end)

RegisterNUICallback('triggerPhoneFromInv', function(data, cb)
    isPhoneOpen = false
    TogglePhone()
    cb('ok')
end)

-- ── Emotes ───────────────────────────────────────────────────────
RegisterNUICallback('playEmote', function(data, cb)
    local ped  = PlayerPedId()
    local type = data.type
    if type == 'stop' then
        ClearPedTasks(ped)
    elseif type == 'dance1' then
        lib.requestAnimDict("anim@mp_player_intcelebrationmale@li_dance_1")
        TaskPlayAnim(ped, "anim@mp_player_intcelebrationmale@li_dance_1", "li_dance_1", 8.0, -8.0, -1, 1, 0, false, false, false)
    elseif type == 'dance2' then
        lib.requestAnimDict("mini@strip_club@idles@dj@idle_04")
        TaskPlayAnim(ped, "mini@strip_club@idles@dj@idle_04", "idle_04", 8.0, -8.0, -1, 1, 0, false, false, false)
    elseif type == 'handshake' then
        lib.requestAnimDict("mp_ped_interaction")
        TaskPlayAnim(ped, "mp_ped_interaction", "handshake_handshake", 8.0, -8.0, -1, 1, 0, false, false, false)
    end
    cb('ok')
end)

-- ── Messages: Online Players ──────────────────────────────────────
RegisterNUICallback('getOnlineContacts', function(data, cb)
    lib.callback('zh-oasis:server:getOnlinePlayers', false, function(players)
        cb({ contacts = players or {} })
    end)
end)

-- ── Banking: Balance ──────────────────────────────────────────────
RegisterNUICallback('getBalance', function(data, cb)
    local player = exports.qbx_core:GetPlayerData()
    cb({
        rc   = player.metadata['zh_crypto_balance'] or 0,
        cash = player.money['cash'] or 0
    })
end)

-- ── Banking: Transfer RC ──────────────────────────────────────────
RegisterNUICallback('transferRC', function(data, cb)
    TriggerServerEvent('zh-oasis:server:transferRC', data.target, tonumber(data.amount) or 0)
    cb({ success = true })
end)

-- ── Admin Telemetry ───────────────────────────────────────────────
RegisterNUICallback('getAdminData', function(data, cb)
    local coords  = GetEntityCoords(PlayerPedId())
    local heading = GetEntityHeading(PlayerPedId())
    cb({ coords = string.format('vec4(%.1f, %.1f, %.1f, %.1f)', coords.x, coords.y, coords.z, heading) })
end)

RegisterNUICallback('teleportTo', function(data, cb)
    local dests = {
        fixer  = { x = 114.7,   y = -1960.5, z = 20.3, w = 315.0 },
        broker = { x = 1196.5,  y = -3112.5, z = 6.0,  w = 90.0  },
        washer = { x = -1055.5, y = -1450.2, z = 5.0,  w = 300.0 },
    }
    local dest = dests[data.target]
    if dest then
        SetEntityCoords(PlayerPedId(), dest.x, dest.y, dest.z, false, false, false, true)
        SetEntityHeading(PlayerPedId(), dest.w)
    end
    cb('ok')
end)

-- ── Drone Delivery ────────────────────────────────────────────────
RegisterNUICallback('requestDrone', function(data, cb)
    TriggerServerEvent('zh-drone:server:requestDelivery', data.type or 'supplies')
    cb('ok')
end)

-- ── Group Management (Tab Inventory) ─────────────────────────────
RegisterNUICallback('getGroupInfo', function(data, cb)
    lib.callback('zh-oasis:server:getGroupInfo', false, function(info)
        cb(info or { name = 'UNALIGNED', members = {}, rank = 'OPERATIVE' })
    end)
end)

RegisterNUICallback('groupAction', function(data, cb)
    local action = data.action
    if action == 'leave' then
        TriggerServerEvent('zh-oasis:server:leaveGroup')
    elseif action == 'invite' and data.target then
        TriggerServerEvent('zh-oasis:server:inviteToGroup', tonumber(data.target))
    elseif action == 'kick' and data.target then
        TriggerServerEvent('zh-oasis:server:kickFromGroup', data.target)
    elseif action == 'create' and data.name then
        TriggerServerEvent('zh-oasis:server:createGroup', data.name)
    end
    cb('ok')
end)

RegisterCommand('quit_job', function()
    TriggerServerEvent('zh-oasis:server:quitJob')
end)

-- ── App Triggers ──────────────────────────────────────────────────
RegisterNUICallback('triggerApp', function(data, cb)
    local app = data.app
    if app == 'nexus' then
        ExecuteCommand('toggle_nexus')
    elseif app == 'heists' then
        -- Open NUI Planboard
        local player = exports.qbx_core:GetPlayerData()
        local groupName = player.metadata and player.metadata['zh_group_name'] or "UNALIGNED"
        local isAdmin = false
        pcall(function() isAdmin = IsAceAllowed('command') end)

        SendNUIMessage({
            action = 'openNexus',
            payload = {
                data = {
                    groupName = groupName,
                    group = { revenue = 250000, currentStep = 2 }, -- Mock data for planboard
                    isAdmin = isAdmin
                }
            }
        })
        SetNuiFocus(true, true)
    elseif app == 'logistics' then
        OpenBrokerMenu()
    elseif app == 'contracts' then
        TriggerEvent('zh-oasis:client:openFixerDialogue')
    elseif app == 'hacker' then
        OpenHackerMenu()
    elseif app == 'admin_core' then
        OpenAdminNexus()
    end
    cb('ok')
end)

function OpenHackerMenu()
    lib.registerContext({
        id = 'hacker_app_menu',
        title = 'SPECTRE_OS // EXPLOITS',
        options = {
            {
                title = 'Crypto-Wallet Siphon',
                description = 'Target nearby citizen',
                icon = 'fas fa-wallet',
                onSelect = function()
                    local closestPlayer, closestDistance = exports.qbx_core:GetClosestPlayer()
                    if closestPlayer ~= -1 and closestDistance < 3.0 then
                        InitiateUSBBreach(GetPlayerServerId(closestPlayer))
                    else
                        lib.notify({title='Target Out of Range', description='Move closer to target.', type='error'})
                    end
                end
            },
            {
                title = 'Network Scan',
                description = 'Scan for vulnerable entities',
                icon = 'fas fa-wifi',
                onSelect = function()
                    lib.notify({title='Scan Complete', description='No vulnerable networks detected.', type='error'})
                end
            }
        }
    })
    lib.showContext('hacker_app_menu')
end

exports('useBluetoothMic', function(data, slot)
    if exports.ox_inventory:Search('count', 'phone') > 0 then
        if lib.progressBar({
            duration = 4000, label = 'Syncing SPECTRE Micro-Link...',
            useWhileDead = false, canCancel = true,
            disable = { move = true, car = true },
            anim = { dict = 'anim@amb@business@meth@meth_monitoring_rear@monitoring_loop@', clip = 'monitoring_loop_monitoring' }
        }) then
            local slots  = exports.ox_inventory:Search('slots', 'phone')
            local serial = slots[1] and slots[1].metadata and slots[1].metadata.serial or "UNKNOWN_UNIT"
            TriggerServerEvent('zh-oasis:server:syncTacticalGear', 'spectre_mic', serial)
            lib.notify({ title = 'Link Established', description = 'SPECTRE Mic linked to Phone [' .. serial .. '].', type = 'success' })
        end
    else
        lib.notify({ title = 'Sync Failed', description = 'No cellular manifest detected.', type = 'error' })
    end
end)

-- ── Dial Contact ──────────────────────────────────────────────────
RegisterNUICallback('dialContact', function(data, cb)
    local targetId = data.id
    local name = data.name

    isInventoryOpen = false
    SetNuiFocus(false, false)
    SendNUIMessage({ action = 'closeUI', ui = 'all' })

    PlaySoundFrontend(-1, 'Event_Message_Inbound', 'GTAO_FM_Events_Soundset', 1)

    if targetId == "fixer" then
        exports.qbx_core:Notify("Connecting secure channel to THE FIXER...", "success")
        TriggerEvent('zh-oasis:client:openFixerDialogue')
    elseif targetId == "broker" then
        exports.qbx_core:Notify("Connecting secure channel to THE BROKER...", "success")
        OpenBrokerMenu()
    elseif targetId == "informant" then
        exports.qbx_core:Notify("Establishing link to CELL INFORMANT... Signal offline.", "error")
    else
        exports.qbx_core:Notify("Dialing Operative " .. name .. " (ID: " .. targetId .. ")... Secure channel establishing.", "success")
        TriggerServerEvent('zh-phone:server:initiateCall', tonumber(targetId), name)
    end
    cb('ok')
end)
