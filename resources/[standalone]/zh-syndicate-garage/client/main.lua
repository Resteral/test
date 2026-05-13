-- ZH Syndicate Garage: Client-Side Interaction
local garageLocations = {
    { label = "The Forge Garage", coords = vec3(725.5, -1088.0, 22.2), spawn = vec4(723.1, -1088.8, 22.2, 180.0) },
    { label = "Downtown HQ Garage", coords = vec3(-148.5, -622.0, 168.0), spawn = vec4(-140.0, -620.0, 168.0, 90.0) }
}

for _, garage in ipairs(garageLocations) do
    -- Store Vehicle
    exports.ox_target:addSphereZone({
        coords = garage.coords,
        radius = 2.0,
        options = {
            {
                label = "Store Boosted Vehicle",
                icon = "fas fa-warehouse",
                onSelect = function()
                    local veh = GetVehiclePedIsIn(PlayerPedId(), false)
                    if veh ~= 0 then
                        local props = lib.getVehicleProperties(veh)
                        TriggerServerEvent('zh-garage:server:storeVehicle', props, GetEntityModel(veh))
                    else
                        exports.qbx_core:Notify("You must be in a vehicle to store it.", "error")
                    end
                end
            },
            {
                label = "Retrieve Syndicate Vehicle",
                icon = "fas fa-car-side",
                onSelect = function()
                    OpenGarageMenu(garage)
                end
            },
            {
                label = "Syndicate Tuning Hub",
                icon = "fas fa-tools",
                onSelect = function()
                    OpenTuningMenu()
                end
            },
            {
                label = "Scrap Current Vehicle",
                icon = "fas fa-recycle",
                onSelect = function()
                    local veh = GetVehiclePedIsIn(PlayerPedId(), false)
                    if veh ~= 0 then
                        ScrapVehicle(veh)
                    else
                        exports.qbx_core:Notify("You must be inside the vehicle to begin scrapping.", "error")
                    end
                end
            }
        }
    })
end

function ScrapVehicle(veh)
    if lib.progressBar({
        duration = 10000,
        label = 'Dismantling Vehicle Frame...',
        useWhileDead = false,
        canCancel = true,
        anim = { dict = 'anim@amb@clubhouse@tutorial@bkr_tut_ig3@', clip = 'machinery_loop_worker' }
    }) then
        if lib.skillCheck({'easy', 'medium', 'medium'}, {'w', 'a', 's', 'd'}) then
            TriggerServerEvent('zh-garage:server:scrapVehicle')
        else
            exports.qbx_core:Notify("Scrapping failed. Component damage detected.", "error")
        end
    end
end

function OpenGarageMenu(garage)
    lib.callback('zh-garage:server:getVehicles', false, function(vehicles)
        local options = {}
        if #vehicles == 0 then
            table.insert(options, { title = "Garage Empty", description = "No vehicles currently secured in this sector.", disabled = true })
        else
            for _, v in ipairs(vehicles) do
                table.insert(options, {
                    title = GetDisplayNameFromVehicleModel(v.model),
                    description = "Plate: " .. v.plate,
                    onSelect = function()
                        TriggerServerEvent('zh-garage:server:spawnVehicle', v.id, garage.spawn)
                    end
                })
            end
        end

        lib.registerContext({
            id = 'syndicate_garage',
            title = garage.label,
            options = options
        })
        lib.showContext('syndicate_garage')
    end)
end

RegisterNetEvent('zh-garage:client:applyProps', function(veh, props)
    if DoesEntityExist(veh) then
        lib.setVehicleProperties(veh, props)
        SetEntityAsMissionEntity(veh, true, true)
    end
end)
