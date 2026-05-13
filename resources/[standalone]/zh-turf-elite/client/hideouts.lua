RegisterCommand('sethideout', function()
    local playerPed = PlayerPedId()
    local coords = GetEntityCoords(playerPed)
    
    -- List of known residential areas/houses from robberies.lua
    local houses = {
        vector3(711.6, -825.8, 24.7),
        vector3(15.7, 532.8, 175.7),
        vector3(1966.8, 3816.5, 33.4)
    }

    local nearHouse = false
    for _, housePos in ipairs(houses) do
        if #(coords - housePos) < 30.0 then
            nearHouse = true
            break
        end
    end

    if not nearHouse then
        lib.notify({ title = 'Invalid Location', description = 'You can only establish a hideout near a residential property.', type = 'error' })
        return
    end

    TriggerServerEvent('zh-turfs:server:placeHideout', coords)
end)

RegisterNetEvent('zh-turfs:client:syncHideouts', function(groups)
    -- Remove old zones
    for _, id in pairs(hideoutZones) do
        exports.ox_target:removeZone(id)
    end
    hideoutZones = {}

    local myCitizenId = QBCore.Functions.GetPlayerData().citizenid
    local myGroupId = nil
    
    -- Find player group
    for id, group in pairs(groups) do
        if group.members[myCitizenId] then
            myGroupId = id
            break
        end
    end

    if myGroupId and groups[myGroupId].hideout then
        local coords = groups[myGroupId].hideout
        local zoneId = exports.ox_target:addBoxZone({
            coords = vec3(coords.x, coords.y, coords.z),
            size = vec3(2.0, 2.0, 2.0),
            rotation = 0,
            options = {
                {
                    name = 'enter_hideout',
                    icon = 'fas fa-door-open',
                    label = 'Enter Group Hideout',
                    onSelect = function()
                        TriggerServerEvent('zh-turfs:server:enterHideout')
                        SetupHideoutExit()
                        SetupHideoutStorage(myGroupId)
                    end
                }
            }
        })
        table.insert(hideoutZones, zoneId)
        
        -- Create Blip
        local blip = AddBlipForCoord(coords.x, coords.y, coords.z)
        SetBlipSprite(blip, 40)
        SetBlipColour(blip, 2)
        SetBlipAsShortRange(blip, true)
        BeginTextCommandSetBlipName("STRING")
        AddTextComponentString("Group Hideout")
        EndTextCommandSetBlipName(blip)
    end
end)

function SetupHideoutExit()
    -- Add exit inside the interior
    exports.ox_target:addBoxZone({
        coords = vector3(265.9, -1007.4, -101.0),
        size = vec3(2.0, 2.0, 2.0),
        rotation = 0,
        options = {
            {
                name = 'exit_hideout',
                icon = 'fas fa-door-closed',
                label = 'Exit Hideout',
                onSelect = function()
                    TriggerServerEvent('zh-turfs:server:exitHideout')
                end
            }
        }
    })
end

function SetupHideoutStorage(groupId)
    -- Add storage trunk inside the interior
    -- Interior Coords: vector3(261.0, -1003.0, -101.0)
    exports.ox_target:addBoxZone({
        coords = vector3(261.0, -1003.0, -101.0),
        size = vec3(1.5, 1.5, 1.0),
        rotation = 0,
        options = {
            {
                name = 'hideout_storage',
                icon = 'fas fa-box',
                label = 'Open Group Storage',
                onSelect = function()
                    exports.ox_inventory:openInventory('stash', 'hideout_' .. groupId)
                end
            }
        }
    })
end
